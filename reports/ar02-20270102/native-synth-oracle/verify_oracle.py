"""Offline verification of independent native oracle NSR1/NSR2 and comparator.

No MT5 terminal, broker, network, or provider binary access.
"""
import copy
import hashlib
import json
import math
import re
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SYMBOL = "EAX_SYN_AR02_70102"
EPOCH = 978307200
EMPTY_VALUE = 1.7976931348623157e308
MARKER_A_BITS = 4652016544738862694  # 1001.05
MARKER_B_BITS = 4656519924573858798  # 2002.050025

PINNED_UPSTREAM = {
    "fixture.json": "4e067d780bc14cddac1e34af337895597aa259ed30fc07fe0cb73648d78b116a",
    "fixture.py": "1b8a2add52f99692ec4a8bfa5606df852fc010b1d9925919c64b2f96fd85dde7",
    "Manufactured.mqh": "9bc779cdca2cf35239615f0de02587c78116a2c4ce35367504240d19ba6a93b5",
    "AR02Reference.mq5": "1a6d10ac782a0d624c8ca6c9c6f3d95a92b46cd34248ce0f5ae5b15f49d10abd",
    "staging.json": "8c8489448cc73e3b0e0da90967ce85086830f3838f97e395f3b3de3178687613",
    "codex_provenance.json": "011a18f09b78b845546b04017ede65898a02822ef7e95f3497bf65dfc7276c56",
}

PINNED_BINARIES = {
    "terminal64.exe": (121120528, "fd9bbf7214ed3583c49af6816f243ff68245c1754e054b7a3dfb7b82e544cd82"),
    "AR02Reference.ex5": (16408, "4f81dbad8fcb9b94610f2023b7f1bc75c2ee470f2b95800c27b8f4deb44bf68b"),
    "TPV_PinProviderA.ex5": (8448, "3b61bab77aa48754fdb2fe3bbd9bdabde0b7d237f3a5fa015285ba3e9051e4f6"),
    "TPV_PinProviderB.ex5": (8324, "c56756fc2580c1ac3780482b65c0ba374e30273ce326bf13d357020e22c46cd9"),
    "JackJill(bar)_MTF.ex5": (43802, "66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6"),
}


def read_lf(name: str) -> bytes:
    return (ROOT / name).read_bytes().replace(b"\r\n", b"\n")


def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def require(cond: bool, reason: str) -> None:
    if not cond:
        raise ValueError(reason)


def close_units(i: int) -> int:
    return 10000 + 3 * (i % 137) - 2 * (i % 67) + ((i * 17 + 3) % 23)


def expected_key(phase: int, cut: int, provider: int, tf: int) -> list:
    b = 2 if provider in (2, 3) else 0
    close_t = EPOCH + cut * 60
    return [SYMBOL, phase, cut, provider, tf, close_t - 60 * tf, close_t, (phase - cut) // tf + 1, b, b + 1]


def decode_u64_double(u: int) -> float:
    return struct.unpack("<d", struct.pack("<Q", u))[0]


def parse_native_stream(lines: list, comp: dict) -> dict:
    payloads = []
    for line in lines:
        m = re.fullmatch(r"\w{2}\t0\t\d{2}:\d{2}:\d{2}\.\d{3}\tAR02Reference\t(.+)", line)
        require(bool(m), "format")
        payloads.append(m.group(1))
    require(len(payloads) >= 4, "truncated_stream")
    require(payloads[0] == f"REF|BEGIN {SYMBOL}", "begin")
    require(payloads[-1] == "REF|END rows=90", "end")

    writes = []
    acquires = []
    params = []
    releases = []
    rows = []
    active = None
    pnames = {0: "A", 1: "B", 2: "J20", 3: "J20.5", 4: "MACD"}

    for msg in payloads[1:-1]:
        if msg.startswith("FIX|WRITE "):
            require(active is None, "write_during_acquire")
            writes.append(msg)
        elif msg.startswith("REF|ACQUIRE "):
            require(active is None, "nested_acquire")
            m = re.fullmatch(r"REF\|ACQUIRE phase=(\d+) tf=(\d+) p=(\d+) handle=(\d+) err=(\d+)", msg)
            require(bool(m), "acquire_format")
            phase, tf, p, handle, err = map(int, m.groups())
            require(err == 0, "acquire_err")
            active = (phase, tf, p, handle)
            acquires.append(active)
        elif msg.startswith("REF|PARAM "):
            require(active is not None, "param_without_acquire")
            m = re.fullmatch(r"REF\|PARAM p=(\d+) kind=(\d+) count=(\d+) offset=(\d+)", msg)
            require(bool(m), "param_format")
            p, kind, count, offset = map(int, m.groups())
            require(p == active[2], "param_provider")
            sig = comp["provider_contracts"][str(p)]["param_signature"]
            require(kind == sig["kind"] and count == sig["count"] and offset == sig["offset"], "param_sig")
            params.append((p, kind, count, offset))
        elif msg.startswith("REF|ROW "):
            require(active is not None, "row_without_acquire")
            f = msg.split()
            require(len(f) == 17, "row_fields")
            bitsA, bitsB = int(f[11]), int(f[12])
            rows.append({
                "key": [f[1], int(f[2]), int(f[3]), int(f[4]), int(f[5]),
                        int(f[6]), int(f[7]), int(f[8]), int(f[9]), int(f[10])],
                "provider_name": pnames[int(f[4])],
                "bitsA_u64": bitsA,
                "bitsB_u64": bitsB,
                "valA": decode_u64_double(bitsA),
                "valB": decode_u64_double(bitsB),
                "dir": int(f[13]),
                "bars_calculated": int(f[14]),
                "copyA": int(f[15]),
                "copyB": int(f[16]),
            })
        elif msg.startswith("REF|RELEASE "):
            require(active is not None, "release_without_acquire")
            m = re.fullmatch(r"REF\|RELEASE phase=(\d+) tf=(\d+) p=(\d+) handle=(\d+) ack=(\d+)", msg)
            require(bool(m), "release_format")
            phase, tf, p, handle, ack = map(int, m.groups())
            require((phase, tf, p, handle) == active, "release_mismatch")
            require(ack == 1, "release_ack")
            releases.append((phase, tf, p, handle, ack))
            active = None
        else:
            raise ValueError(f"unexpected_msg:{msg[:20]}")

    require(active is None, "unreleased_handle")
    require(writes == [
        "FIX|WRITE first=0 last=1440 count=1441 error=0",
        "FIX|WRITE first=1441 last=1500 count=60 error=0",
    ], "writes")
    require(len(acquires) == 30 and len(releases) == 30 and len(params) == 30, "pair_count")
    return {"payloads": payloads, "writes": writes, "acquires": acquires, "params": params, "releases": releases, "rows": rows}


def compare_row_sets(expected_rows: list, actual_rows: list) -> None:
    require(len(actual_rows) == len(expected_rows) == 90, "row_count")
    seen = set()
    for row in actual_rows:
        tk = tuple(row["key"])
        require(tk not in seen, "duplicate_key")
        seen.add(tk)
    for exp, act in zip(expected_rows, actual_rows):
        require(act["key"] == exp["key"], "key")
        require(act["bitsA_u64"] == exp["bitsA_u64"] and act["bitsB_u64"] == exp["bitsB_u64"], "bits")
        require(act["dir"] == exp["dir"], "dir")
        require(act["bars_calculated"] == exp["bars_calculated"], "bars_calculated")
        require(act["copyA"] == exp["copyA"] == 1 and act["copyB"] == exp["copyB"] == 1, "copy_count")


def check_prefix_stability(rows: list) -> int:
    pref = {(r["key"][3], r["key"][4]): r for r in rows if r["key"][1] == 1440 and r["key"][2] == 1440}
    ext = {(r["key"][3], r["key"][4]): r for r in rows if r["key"][1] == 1500 and r["key"][2] == 1440}
    require(len(pref) == 15 and len(ext) == 15, "stability_count")
    for (p, tf), a in pref.items():
        b = ext[(p, tf)]
        require(
            a["key"][5] == b["key"][5]
            and a["key"][6] == b["key"][6]
            and a["key"][8] == b["key"][8]
            and a["key"][9] == b["key"][9]
            and a["bitsA_u64"] == b["bitsA_u64"]
            and a["bitsB_u64"] == b["bitsB_u64"]
            and a["dir"] == b["dir"]
            and b["key"][7] == a["key"][7] + 60 // tf
            and b["bars_calculated"] == 1500 // tf + 1,
            "stability",
        )
    return 15


def verify_provider_math(rows: list) -> dict:
    # Precompute closes and independent MACD for each (phase, tf)
    closes_map = {}
    macd_map = {}
    for phase in (1440, 1500):
        for tf in (1, 5, 15):
            n = phase // tf + 1
            closes = [close_units(min(phase, (j + 1) * tf - 1)) / 100.0 for j in range(n)]
            closes_map[(phase, tf)] = closes
            a12, a26 = 2.0 / 13.0, 2.0 / 27.0
            e12, e26 = [closes[0]], [closes[0]]
            for c in closes[1:]:
                e12.append(c * a12 + e12[-1] * (1.0 - a12))
                e26.append(c * a26 + e26[-1] * (1.0 - a26))
            main = [x - y for x, y in zip(e12, e26)]
            sig = [sum(main[max(0, i - 8):i + 1]) / (i - max(0, i - 8) + 1) for i in range(n)]
            macd_map[(phase, tf)] = (main, sig)

    expected_keys = [
        expected_key(phase, cut, p, tf)
        for phase in (1440, 1500)
        for tf in (1, 5, 15)
        for p in range(5)
        for cut in range(1440, phase + 1, 15)
    ]
    require([r["key"] for r in rows] == expected_keys, "key_inventory")

    by_p = {p: {} for p in range(5)}
    max_macd_main_err = 0.0
    max_macd_sig_err = 0.0

    for r in rows:
        _, phase, cut, p, tf, _, _, _, _, _ = r["key"]
        idx = cut // tf - 1
        require(r["bars_calculated"] == phase // tf + 1, "bars_calculated")
        require(math.isfinite(r["valA"]) and math.isfinite(r["valB"]), "finite")
        require(r["valA"] != EMPTY_VALUE and r["valB"] != EMPTY_VALUE, "not_empty")
        by_p[p][(phase, cut, tf)] = r

        if p in (0, 1):
            closes = closes_map[(phase, tf)]
            delta = closes[idx] - closes[idx - 5]
            exp_dir = (1 if delta > 0 else -1 if delta < 0 else 0) * (1 if p == 0 else -1)
            exp_marker = MARKER_A_BITS if p == 0 else MARKER_B_BITS
            require(r["dir"] == exp_dir and r["valA"] == float(exp_dir) and r["bitsB_u64"] == exp_marker, "ab_math")
        elif p in (2, 3):
            exp_dir = 1 if r["valA"] > 0.0 else -1 if r["valA"] < 0.0 else 0
            require(r["dir"] == exp_dir and r["valB"] == float(exp_dir), "j_math")
        elif p == 4:
            exp_dir = 1 if r["valA"] > r["valB"] else -1 if r["valA"] < r["valB"] else 0
            require(r["dir"] == exp_dir, "macd_dir")
            py_main, py_sig = macd_map[(phase, tf)]
            err_m = abs(r["valA"] - py_main[idx])
            err_s = abs(r["valB"] - py_sig[idx])
            max_macd_main_err = max(max_macd_main_err, err_m)
            max_macd_sig_err = max(max_macd_sig_err, err_s)
            require(err_m <= 1e-12 and err_s <= 1e-12, "macd_python_crosscheck")

    # Verify A and B exact opposite signs on all 18 points
    for k in by_p[0]:
        require(by_p[0][k]["dir"] == -by_p[1][k]["dir"], "ab_opposite")

    # Verify J20 vs J20.5 distinct bitsA on all 18 points (proves double 20.0 vs 20.5 preserved)
    j_distinct = sum(1 for k in by_p[2] if by_p[2][k]["bitsA_u64"] != by_p[3][k]["bitsA_u64"])
    require(j_distinct == 18, "j20_vs_j20_5_distinct")

    # Verify non-trivial mixed directions for every provider
    dir_summary = {}
    for p in range(5):
        dirs = [r["dir"] for r in by_p[p].values()]
        require(1 in dirs and -1 in dirs, f"trivial_dir_p{p}")
        dir_summary[str(p)] = {"pos": dirs.count(1), "neg": dirs.count(-1), "zero": dirs.count(0)}

    return {
        "j20_vs_j20_5_distinct_pairs": j_distinct,
        "independent_macd_max_main_err": max_macd_main_err,
        "independent_macd_max_sig_err": max_macd_sig_err,
        "provider_dir_summary": dir_summary,
    }


def verify_terminal_log(text: str, comp: dict) -> dict:
    require(re.findall(r"service 'AR02Reference' (\w+)", text) == comp["lifecycle_rules"]["service_events"], "service_lifecycle")
    require("exit with code 0" in text and "stopped with 0" in text and text.rstrip().endswith("shutdown with 0"), "terminal_shutdown")
    require("MQL5.community\tauthorization failed" in text, "offline_isolation_marker")
    for bad in comp["lifecycle_rules"]["forbidden_terminal_substrings"]:
        require(bad.lower() not in text.lower(), f"forbidden_terminal:{bad}")
    require("C:\\" not in text and "Users\\" not in text, "path_leak")
    loads = len(re.findall(r"Indicators\tcustom indicator .+ loaded succesfully", text))
    removes = len(re.findall(r"Indicators\tcustom indicator .+ removed", text))
    require(loads == comp["expected_custom_indicator_loads_per_run"] == 24, "ind_loads")
    require(removes == comp["expected_custom_indicator_removals_per_run"] == 24, "ind_removes")
    return {"custom_indicator_loads": loads, "custom_indicator_removals": removes}


def expect_reject(fn, expected_reason: str) -> None:
    try:
        fn()
    except ValueError as exc:
        require(str(exc) == expected_reason, f"wrong_reject_reason:{exc}!={expected_reason}")
        return
    raise ValueError(f"negative_control_accepted:{expected_reason}")


def run_negative_controls(oracle_rows: list, nsr1_lines: list, comp: dict) -> list:
    # 1. wrong_tf
    bad_tf = copy.deepcopy(oracle_rows)
    bad_tf[0]["key"][4] = 5
    expect_reject(lambda: compare_row_sets(oracle_rows, bad_tf), "key")

    # 2. adjacent_bar
    bad_bar = copy.deepcopy(oracle_rows)
    bad_bar[0]["key"][5] -= 60
    bad_bar[0]["key"][6] -= 60
    bad_bar[0]["key"][7] += 1
    expect_reject(lambda: compare_row_sets(oracle_rows, bad_bar), "key")

    # 3. swapped_buffers
    bad_buf = copy.deepcopy(oracle_rows)
    bad_buf[0]["key"][8], bad_buf[0]["key"][9] = bad_buf[0]["key"][9], bad_buf[0]["key"][8]
    expect_reject(lambda: compare_row_sets(oracle_rows, bad_buf), "key")

    # 4. mutated_ieee754_bit
    bad_bit = copy.deepcopy(oracle_rows)
    bad_bit[2]["bitsA_u64"] ^= 1
    expect_reject(lambda: compare_row_sets(oracle_rows, bad_bit), "bits")

    # 5. mutated_direction
    bad_dir = copy.deepcopy(oracle_rows)
    bad_dir[0]["dir"] = -bad_dir[0]["dir"]
    expect_reject(lambda: compare_row_sets(oracle_rows, bad_dir), "dir")

    # 6. truncated_row_count
    expect_reject(lambda: compare_row_sets(oracle_rows, oracle_rows[:-1]), "row_count")

    # 7. duplicate_row_key
    bad_dup = copy.deepcopy(oracle_rows)
    bad_dup[1] = copy.deepcopy(bad_dup[0])
    expect_reject(lambda: compare_row_sets(oracle_rows, bad_dup), "duplicate_key")

    # 8. failed_release_ack
    bad_rel = list(nsr1_lines)
    for i, l in enumerate(bad_rel):
        if "REF|RELEASE " in l:
            bad_rel[i] = l.replace("ack=1", "ack=0")
            break
    expect_reject(lambda: parse_native_stream(bad_rel, comp), "release_ack")

    # 9. wrong_param_signature
    bad_prm = list(nsr1_lines)
    for i, l in enumerate(bad_prm):
        if "REF|PARAM p=2 " in l:
            bad_prm[i] = l.replace("count=17", "count=16")
            break
    expect_reject(lambda: parse_native_stream(bad_prm, comp), "param_sig")

    # 10. prefix_stability_drift
    bad_stab = copy.deepcopy(oracle_rows)
    for r in bad_stab:
        if r["key"][1] == 1500 and r["key"][2] == 1440 and r["key"][3] == 2 and r["key"][4] == 1:
            r["bitsA_u64"] ^= 1
            break
    expect_reject(lambda: check_prefix_stability(bad_stab), "stability")

    return [
        "wrong_tf", "adjacent_bar", "swapped_buffers", "mutated_ieee754_bit",
        "mutated_direction", "truncated_row_count", "duplicate_row_key",
        "failed_release_ack", "wrong_param_signature", "prefix_stability_drift",
    ]


def verify() -> dict:
    comp = json.loads(read_lf("comparator.json"))
    prov = json.loads(read_lf("provenance.json"))
    orows_doc = json.loads(read_lf("oracle_rows.json"))

    # Verify pinned upstream hashes & immutable binaries
    require(prov["upstream_pinned_sha256"] == PINNED_UPSTREAM, "upstream_pins")
    bins = prov["immutable_binaries_verified_pre_and_post"]
    require(bins["redistributed_in_git"] is False, "no_binary_redistribution")
    for bname, (bsize, bsha) in PINNED_BINARIES.items():
        rec = bins[bname]
        require(rec["bytes"] == bsize and rec["sha256"] == bsha and rec["nsr1_match"] and rec["nsr2_match"], f"bin:{bname}")

    # Verify firewall isolation provenance
    fw = prov["firewall_isolation"]
    require(
        fw["reparse_points_on_fixture_path"] == 0
        and fw["pre_outbound_block_count"] == 3
        and fw["active_store_temp_rule_count_during_run"] == 8
        and fw["wfp_matching_filter_lines_during_run"] == 72
        and fw["fixture_processes_alive_before_removal"] == 0
        and fw["post_temp_rule_count"] == 0
        and fw["post_outbound_block_count"] == 3
        and len(fw["codex_rules_preserved"]) == 3,
        "firewall_provenance",
    )

    # Verify canonical oracle_rows.json hash
    oracle_rows = orows_doc["rows"]
    canon = json.dumps(oracle_rows, separators=(",", ":"), ensure_ascii=True).encode("utf-8")
    require(sha256_bytes(canon) == orows_doc["rows_canonical_sha256"], "oracle_rows_sha256")
    require(orows_doc["row_count"] == len(oracle_rows) == 90, "oracle_row_count")

    # Verify NSR1 and NSR2 normalized native & terminal logs
    parsed = {}
    term_stats = {}
    raw_lines = {}
    for run in ("NSR1", "NSR2"):
        tag = run.lower()
        rmeta = prov["runs"][run]
        require(
            rmeta["allow_algo_trading"] is False
            and rmeta["child_processes_observed"] == 0
            and rmeta["service_instances_before_cleanup"] == 1
            and rmeta["service_instances_after_cleanup"] == 0
            and rmeta["process_exit_code"] == 0
            and rmeta["accounts_dat_count"] == 0
            and rmeta["chr_files_count"] == 0
            and len(rmeta["synthetic_store_files"]) == 5,
            f"run_meta:{run}",
        )
        nat_bytes = read_lf(f"{tag}.native.txt")
        trm_bytes = read_lf(f"{tag}.terminal.txt")
        require(sha256_bytes(nat_bytes) == rmeta["normalized_native_sha256"], f"nat_sha:{run}")
        require(sha256_bytes(trm_bytes) == rmeta["normalized_terminal_sha256"], f"trm_sha:{run}")

        lines = nat_bytes.decode("utf-8").splitlines()
        raw_lines[run] = lines
        parsed[run] = parse_native_stream(lines, comp)
        compare_row_sets(oracle_rows, parsed[run]["rows"])
        term_stats[run] = verify_terminal_log(trm_bytes.decode("utf-8"), comp)

    # Bitwise repeatability across NSR1 and NSR2
    require(parsed["NSR1"]["payloads"] == parsed["NSR2"]["payloads"], "nsr1_nsr2_payload_drift")
    require(parsed["NSR1"]["rows"] == parsed["NSR2"]["rows"], "nsr1_nsr2_row_drift")

    # Closed-bar prefix vs extension stability & provider math
    stable_pairs = check_prefix_stability(oracle_rows)
    math_stats = verify_provider_math(oracle_rows)

    # Negative controls (must all reject cleanly)
    negatives = run_negative_controls(oracle_rows, raw_lines["NSR1"], comp)

    # Optional self-check of oracle_seal.json & manifest.json when present
    seal_checked = False
    seal_path = ROOT / "oracle_seal.json"
    if seal_path.exists():
        seal = json.loads(read_lf("oracle_seal.json"))
        for fname, digest in seal["sealed_artifacts_sha256"].items():
            require(sha256_bytes(read_lf(fname)) == digest, f"seal_file:{fname}")
        seal_payload = {k: v for k, v in seal.items() if k != "seal_payload_sha256"}
        canon_seal = json.dumps(seal_payload, separators=(",", ":"), sort_keys=True, ensure_ascii=True).encode("utf-8")
        require(sha256_bytes(canon_seal) == seal["seal_payload_sha256"], "seal_payload_sha256")
        seal_checked = True

    manifest_checked = False
    man_path = ROOT / "manifest.json"
    if man_path.exists():
        man = json.loads(read_lf("manifest.json"))
        for fname, rec in man["files"].items():
            b = read_lf(fname)
            require(len(b) == rec["bytes"] and sha256_bytes(b) == rec["sha256"], f"manifest:{fname}")
        manifest_checked = True

    return {
        "task_id": "EAX-AR02-NATIVE-SYNTH-ORACLE-01",
        "runs": ["NSR1", "NSR2"],
        "total_reference_rows": len(parsed["NSR1"]["rows"]) + len(parsed["NSR2"]["rows"]),
        "unique_rows_per_run": len(oracle_rows),
        "total_acquire_release_pairs": len(parsed["NSR1"]["acquires"]) + len(parsed["NSR2"]["acquires"]),
        "total_param_records": len(parsed["NSR1"]["params"]) + len(parsed["NSR2"]["params"]),
        "custom_indicator_loads_per_run": term_stats["NSR1"]["custom_indicator_loads"],
        "custom_indicator_removals_per_run": term_stats["NSR1"]["custom_indicator_removals"],
        "nsr1_nsr2_bitwise_identical": True,
        "prefix_vs_extension_stable_pairs": stable_pairs,
        "j20_vs_j20_5_distinct_pairs": math_stats["j20_vs_j20_5_distinct_pairs"],
        "independent_macd_max_main_err": math_stats["independent_macd_max_main_err"],
        "independent_macd_max_sig_err": math_stats["independent_macd_max_sig_err"],
        "provider_dir_summary": math_stats["provider_dir_summary"],
        "negative_controls_passed": negatives,
        "negative_controls_count": len(negatives),
        "firewall_cleanup_verified": True,
        "seal_verified": seal_checked,
        "manifest_verified": manifest_checked,
        "independent_oracle_status": "SEALED",
        "subject_execution": "BLOCKED_PENDING_ARCHITECTURE_DESK_SEAL_ACCEPTANCE",
        "full_afterprime_B3_B4": "BLOCKED",
    }


if __name__ == "__main__":
    print(json.dumps(verify(), indent=2))
