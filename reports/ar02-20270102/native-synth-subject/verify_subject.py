"""Offline verification of EAX-AR02-NATIVE-SYNTH-SUBJECT-01 artifacts (F-01..F-06).

No MT5 terminal, broker, network, or EX5 binary access.
Usage: python -B -I verify_subject.py [--oracle-dir <dir>]
"""
import argparse
import copy
import hashlib
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DIGEST_RE = re.compile(r"^[0-9a-f]{64}$")

PINNED_ORACLE = {
    "seal_payload_sha256": "471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264",
    "oracle_seal.json": "ab2f63b55cc441898d955b33780492a9e81ca31c4a3cccc133a86d910ab594e3",
    "comparator.json": "23a1dc8f743c3f147ccf749f3478ac9ac0c3f152aeaa603fd08725834f19584c",
    "oracle_rows.json": "d07c0a3f29cd653a44b9b9a4880eb3be222ca60cfb96c16c6e16e210795280e5",
}

EXPECTED_CHECKS_FULL = [
    "oracle90_capture_complete",
    "setup_peer_macd",
    "setup_active_macd",
    "F01_pre_baseline_rejected",
    "F01_equal_baseline_rejected",
    "F01_post_baseline_once",
    "F01_restart_reinit_baseline",
    "F02_failed_replace_preserves",
    "F02_reconfirm_unready_blocks",
    "F02_reconfirm_reprobe_restores",
    "F03_genuine_missing_provider",
    "F03_genuine_oninit_builtin",
    "F03_genuine_copybuffer_short",
    "F03_genuine_wrong_closed_bar",
    "F03_genuine_wrong_marker",
    "F03_genuine_bc_probe_logged",
    "F03_injected_fault_matrix",
    "F04_invalid_static_denies_fresh",
    "F04_commit_barrier_atomic",
    "F05_ownership_peer_reads",
    "F05_typed_change_j20_to_j205",
    "F05_ledger_aba_no_renew",
    "F05_ledger_dir_change_no_renew",
    "F05_ledger_slot_tf_independent",
    "F05_ledger_capacity_fail_closed",
    "logical_and_native_balance",
]
EXPECTED_CHECKS_MUT = EXPECTED_CHECKS_FULL[1:]

EXPECTED_FAILS = {
    "RED": [
        "F01_pre_baseline_rejected",
        "F01_equal_baseline_rejected",
        "F01_restart_reinit_baseline",
        "F02_reconfirm_unready_blocks",
        "F05_ledger_capacity_fail_closed",
    ],
    "GREEN": [],
    "RESTORED_GREEN": [],
    "AR02SubMutBaseline": [
        "F01_pre_baseline_rejected",
        "F01_equal_baseline_rejected",
        "F01_restart_reinit_baseline",
    ],
    "AR02SubMutReconfirm": ["F02_reconfirm_unready_blocks"],
    "AR02SubMutAuth": ["F04_invalid_static_denies_fresh"],
    "AR02SubMutReadiness": [
        "F02_failed_replace_preserves",
        "F02_reconfirm_unready_blocks",
        "F02_reconfirm_reprobe_restores",
        "F03_genuine_wrong_marker",
        "F03_injected_fault_matrix",
    ],
    "AR02SubMutCommit": [
        "F02_failed_replace_preserves",
        "F03_injected_fault_matrix",
        "F04_commit_barrier_atomic",
        "F05_ownership_peer_reads",
        "F05_typed_change_j20_to_j205",
    ],
    "AR02SubMutOwner": [
        "F02_failed_replace_preserves",
        "F02_reconfirm_reprobe_restores",
        "F03_injected_fault_matrix",
        "F04_invalid_static_denies_fresh",
        "F05_ownership_peer_reads",
        "F05_typed_change_j20_to_j205",
        "F05_ledger_aba_no_renew",
        "F05_ledger_dir_change_no_renew",
        "F05_ledger_slot_tf_independent",
        "F05_ledger_capacity_fail_closed",
        "logical_and_native_balance",
    ],
}

GENUINE_FAULT_KINDS = [
    "MISSING_PROVIDER",
    "ONINIT_BUILTIN",
    "COPYBUFFER_BAD_BUF",
    "COPYBUFFER_SHORT_OOR",
    "WRONG_CLOSED_BAR",
    "WRONG_MARKER",
    "BARS_CALC_INITIAL_PROBE",
]

ALLOWED_INDICATORS = {"TPV_PinProviderA", "TPV_PinProviderB", "JackJill(bar)_MTF"}


class VerifyError(ValueError):
    def __init__(self, code: str, detail: str = ""):
        self.code = code
        super().__init__(f"{code}: {detail}" if detail else code)


def need(cond: bool, code: str, detail: str = "") -> None:
    if not cond:
        raise VerifyError(code, detail)


def read_lf(path: Path) -> bytes:
    return path.read_bytes().replace(b"\r\n", b"\n")


def sha256_b(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def resolve_oracle_dir(explicit: str) -> Path:
    candidates = []
    if explicit:
        candidates.append(Path(explicit))
    candidates.extend([
        ROOT.parent / "oracle",
        ROOT / "oracle",
        ROOT.parents[3] / "eax-ar02-xauusd-data-01" / "reports" / "ar02-20270102" / "native-synth-oracle",
    ])
    for c in candidates:
        if (c / "oracle_rows.json").exists() and (c / "comparator.json").exists() and (c / "oracle_seal.json").exists():
            return c
    raise VerifyError("oracle_dir_missing", "Supply --oracle-dir pointing to sealed PR #15 oracle artifacts")


def load_and_verify_oracle(oracle_dir: Path) -> tuple:
    for fname in ("oracle_seal.json", "comparator.json", "oracle_rows.json"):
        b = read_lf(oracle_dir / fname)
        need(sha256_b(b) == PINNED_ORACLE[fname], "oracle_hash_drift", fname)
    seal = json.loads(read_lf(oracle_dir / "oracle_seal.json"))
    payload = {k: v for k, v in seal.items() if k != "seal_payload_sha256"}
    canon = json.dumps(payload, separators=(",", ":"), sort_keys=True, ensure_ascii=True).encode("utf-8")
    need(sha256_b(canon) == PINNED_ORACLE["seal_payload_sha256"] == seal["seal_payload_sha256"], "oracle_hash_drift", "seal_payload")
    comp = json.loads(read_lf(oracle_dir / "comparator.json"))
    rows = json.loads(read_lf(oracle_dir / "oracle_rows.json"))["rows"]
    need(len(rows) == 90, "oracle_row_count")
    return seal, comp, rows


def compare_oracle_rows(expected_rows: list, actual_rows: list) -> None:
    need(len(actual_rows) == len(expected_rows) == 90, "row_count")
    seen = set()
    for row in actual_rows:
        tk = tuple(row["key"])
        need(tk not in seen, "duplicate_key")
        seen.add(tk)
    for exp, act in zip(expected_rows, actual_rows):
        need(act["key"] == exp["key"], "key")
        need(act["bitsA_u64"] == exp["bitsA_u64"] and act["bitsB_u64"] == exp["bitsB_u64"], "bits")
        need(act["dir"] == exp["dir"], "dir")
        need(act["bars_calculated"] == exp["bars_calculated"], "bars_calculated")
        need(act["copyA"] == exp["copyA"] == 1 and act["copyB"] == exp["copyB"] == 1, "copy_count")


def parse_service_stream(svc: str, tag: str, msgs: list, strict_ownership: bool) -> dict:
    need(bool(msgs) and msgs[0].startswith("BEGIN "), "truncated_stream", svc)
    need(msgs[-1].startswith("END "), "truncated_stream", svc)

    checks = {}
    rows = []
    genuine_faults = []
    injected_faults = []
    handles_acq = 0
    keeps = 0
    releases = 0
    acks = 0
    rej_acks = 0
    commits = 0
    aborts = 0
    params = 0
    bad_owner_releases = 0

    for msg in msgs[1:-1]:
        if msg.startswith("CHECK "):
            m = re.fullmatch(r"CHECK (\w+) ok=([01])", msg)
            need(bool(m), "malformed_check", msg)
            cid, ok = m.group(1), int(m.group(2))
            need(cid not in checks, "duplicate_check", cid)
            checks[cid] = ok
        elif msg.startswith("ROW "):
            f = msg.split()
            need(len(f) == 17, "malformed_row", msg)
            rows.append({
                "key": [f[1], int(f[2]), int(f[3]), int(f[4]), int(f[5]),
                        int(f[6]), int(f[7]), int(f[8]), int(f[9]), int(f[10])],
                "bitsA_u64": int(f[11]),
                "bitsB_u64": int(f[12]),
                "dir": int(f[13]),
                "bars_calculated": int(f[14]),
                "copyA": int(f[15]),
                "copyB": int(f[16]),
            })
        elif msg.startswith("HANDLE "):
            m = re.fullmatch(r"HANDLE run=\S+ phase=\d+ slot=\d+ tf=\d+ p=\d+ gen=\d+ handle=\d+ owners=(\d+) reason=\S+", msg)
            need(bool(m) and int(m.group(1)) >= 1, "malformed_handle", msg)
            handles_acq += 1
        elif msg.startswith("PARAM "):
            m = re.fullmatch(r"PARAM run=\S+ phase=\d+ slot=\d+ tf=\d+ p=\d+ kind=\d+ count=\d+ offset=\d+", msg)
            need(bool(m), "malformed_param", msg)
            params += 1
        elif msg.startswith("COMMIT "):
            m = re.fullmatch(r"COMMIT run=\S+ phase=\d+ slot=\d+ gen=\d+ p=\d+ h0=\d+ h1=\d+ h2=\d+", msg)
            need(bool(m), "malformed_commit", msg)
            commits += 1
        elif msg.startswith("ABORT "):
            m = re.fullmatch(r"ABORT run=\S+ phase=\d+ slot=\d+ gen=\d+ tf_index=[012] fault=\d+ class=(GENUINE|INJECTED)", msg)
            need(bool(m), "malformed_abort", msg)
            aborts += 1
        elif msg.startswith("KEEP "):
            m = re.fullmatch(r"KEEP run=\S+ phase=\d+ slot=\d+ tf=\d+ gen=\d+ handle=\d+ owners=(\d+) reason=\S+", msg)
            need(bool(m) and int(m.group(1)) >= 1, "impossible_keep", msg)
            keeps += 1
        elif msg.startswith("RELEASE "):
            m = re.fullmatch(r"RELEASE run=\S+ phase=\d+ slot=\d+ tf=\d+ gen=\d+ handle=\d+ owners=(-?\d+) ack=([01]) reason=\S+", msg)
            need(bool(m), "malformed_release", msg)
            owners, ack = int(m.group(1)), int(m.group(2))
            if strict_ownership:
                need(owners == 0, "impossible_release_owners_gt_0", msg)
                need(ack == 1, "failed_release_ack", msg)
            else:
                if owners > 0:
                    bad_owner_releases += 1
            releases += 1
            if ack == 1:
                acks += 1
            else:
                rej_acks += 1
        elif msg.startswith("FAULT "):
            m = re.fullmatch(r"FAULT class=(GENUINE|INJECTED) kind=(\S+) tf=\d+ call=\S+ handle=-?\d+ err=\d+ bc=-?\d+ copied=-?\d+ obs_open=\d+ exp_open=\d+ valA=-?[\d.]+ valB=-?[\d.]+ rejected=([01])", msg)
            need(bool(m), "malformed_fault", msg)
            if m.group(1) == "GENUINE":
                genuine_faults.append(m.group(2))
            else:
                injected_faults.append(m.group(2))
        else:
            raise VerifyError("unexpected_record", msg)

    m_end = re.fullmatch(
        r"END mode=\S+ rows=(\d+) checks=(\d+) failures=(\d+) acquired=(\d+) kept=(\d+) released=(\d+) acks=(\d+) rejected_acks=(\d+)",
        msgs[-1],
    )
    need(bool(m_end), "malformed_end", msgs[-1])
    e_rows, e_checks, e_fails, e_acq, e_kept, e_rel, e_acks, e_rej = map(int, m_end.groups())
    failed_list = [k for k, v in checks.items() if v == 0]
    need(
        e_rows == len(rows)
        and e_checks == len(checks)
        and e_fails == len(failed_list)
        and e_acq == handles_acq
        and e_kept == keeps
        and e_rel == releases
        and e_acks == acks
        and e_rej == rej_acks,
        "end_counter_mismatch",
        svc,
    )
    if strict_ownership:
        need(e_acq == e_kept + e_rel and e_rel == e_acks and e_rej == 0, "handle_balance", svc)

    return {
        "service": svc,
        "rows": rows,
        "checks": checks,
        "failed": failed_list,
        "genuine_faults": genuine_faults,
        "injected_faults_count": len(injected_faults),
        "acquired": e_acq,
        "kept": e_kept,
        "released": e_rel,
        "acks": e_acks,
        "rejected_acks": e_rej,
        "commits": commits,
        "aborts": aborts,
        "params": params,
        "bad_owner_releases": bad_owner_releases,
    }


def split_native_file(path: Path, expected_services: list) -> list:
    runs = []
    cur_svc = None
    cur_tag = None
    cur_msgs = []
    cur_mt5_errs = []
    for line in read_lf(path).decode("utf-8").splitlines():
        m = re.fullmatch(r"\w{2}\t([02])\t\d{2}:\d{2}:\d{2}\.\d{3}\t(\w+)\t(.+)", line)
        need(bool(m), "native_line_format", line[:60])
        lvl, svc, payload = m.groups()
        if lvl == "2":
            need(
                cur_svc == svc
                and (
                    payload == r"cannot load custom indicator '\Indicators\EAX_AR02\v0.00\0000000000000000000000000000000000000000000000000000000000000000\NonExistentAR02' (EAX_SYN_AR02_70102) [4802]"
                    or payload == "cannot load indicator 'MACD' (EAX_SYN_AR02_70102) [4002]"
                ),
                "unexpected_mt5_error_line",
                payload[:80],
            )
            cur_mt5_errs.append(payload)
            continue
        if payload.startswith("FIX|"):
            continue
        need("|" in payload, "missing_tag", payload[:40])
        tag, body = payload.split("|", 1)
        if body.startswith("BEGIN "):
            if cur_svc is not None:
                need(len(cur_mt5_errs) == 2, "missing_mt5_genuine_errors", cur_svc)
                runs.append((cur_svc, cur_tag, cur_msgs))
            cur_svc, cur_tag, cur_msgs, cur_mt5_errs = svc, tag, [body], []
        else:
            need(cur_svc == svc and cur_tag == tag, "interleaved_service", svc)
            cur_msgs.append(body)
    if cur_svc is not None:
        need(len(cur_mt5_errs) == 2, "missing_mt5_genuine_errors", cur_svc)
        runs.append((cur_svc, cur_tag, cur_msgs))
    need([r[0] for r in runs] == expected_services, "service_inventory", str([r[0] for r in runs]))
    return runs


def verify_terminal_file(path: Path, expected_services: list) -> dict:
    text = read_lf(path).decode("utf-8")
    expected_life = []
    for svc in expected_services:
        expected_life.extend([(svc, "started"), (svc, "stopped"), (svc, "disabled")])
    actual_life = re.findall(r"service '(\w+)' (\w+)", text)
    need(actual_life == expected_life, "terminal_lifecycle", f"{path.name}: {actual_life}")
    need("exit with code 0" in text and "stopped with 0" in text and text.rstrip().endswith("shutdown with 0"), "terminal_shutdown", path.name)
    need("MQL5.community\tauthorization failed" in text, "offline_marker", path.name)
    for bad in ("authorized on", "login on", "order ", "deal ", "position ", "AutoTrading enabled", "C:\\", "Users\\"):
        need(bad.lower() not in text.lower(), "forbidden_terminal_text", f"{path.name}:{bad}")
    loads = re.findall(r"Indicators\tcustom indicator ([^\t]+) loaded succesfully", text)
    removes = re.findall(r"Indicators\tcustom indicator ([^\t]+) removed", text)
    names = sorted(set(x.split(" (")[0] for x in loads))
    need(set(names) <= ALLOWED_INDICATORS and len(names) == 3, "unexpected_custom_indicator", str(names))
    return {"loads": len(loads), "removals": len(removes), "indicators": names}


def expect_reject(fn, code: str) -> None:
    try:
        fn()
    except VerifyError as exc:
        need(exc.code == code, "negative_wrong_code", f"{exc.code}!={code}")
        return
    raise VerifyError("negative_control_accepted", code)


def run_f06_negative_controls(oracle_rows: list, green_msgs: list, oracle_dir: Path) -> list:
    # 1. truncated_stream
    expect_reject(lambda: parse_service_stream("AR02SubjectGreen", "AR02SubGreen", green_msgs[:-1], True), "truncated_stream")
    # 2. duplicate_check
    ci = next(i for i, m in enumerate(green_msgs) if m.startswith("CHECK "))
    expect_reject(lambda: parse_service_stream("AR02SubjectGreen", "AR02SubGreen", green_msgs[:ci] + [green_msgs[ci]] + green_msgs[ci:], True), "duplicate_check")
    # 3. missing_check
    def check_missing():
        r = parse_service_stream("AR02SubjectGreen", "AR02SubGreen", green_msgs[:ci] + green_msgs[ci + 1:], True)
        need(list(r["checks"]) == EXPECTED_CHECKS_FULL, "missing_check")
    expect_reject(lambda: (
        need(list(parse_service_stream("AR02SubjectGreen", "AR02SubGreen",
                                       green_msgs[:ci] + green_msgs[ci + 1:-1] + [green_msgs[-1].replace("checks=26", "checks=25")],
                                       True)["checks"]) == EXPECTED_CHECKS_FULL, "missing_check")
    ), "missing_check")
    # 4. malformed_check
    bad_chk = list(green_msgs)
    bad_chk[ci] = "CHECK oracle90_capture_complete ok=x"
    expect_reject(lambda: parse_service_stream("AR02SubjectGreen", "AR02SubGreen", bad_chk, True), "malformed_check")
    # 5. impossible_release_owners_gt_0
    ri = next(i for i, m in enumerate(green_msgs) if m.startswith("RELEASE "))
    bad_own = list(green_msgs)
    bad_own[ri] = bad_own[ri].replace("owners=0", "owners=1")
    expect_reject(lambda: parse_service_stream("AR02SubjectGreen", "AR02SubGreen", bad_own, True), "impossible_release_owners_gt_0")
    # 6. failed_release_ack
    bad_ack = list(green_msgs)
    bad_ack[ri] = bad_ack[ri].replace("ack=1", "ack=0")
    expect_reject(lambda: parse_service_stream("AR02SubjectGreen", "AR02SubGreen", bad_ack, True), "failed_release_ack")
    # 7. mutated_oracle_bit
    mut_bit = copy.deepcopy(oracle_rows)
    mut_bit[0]["bitsA_u64"] ^= 1
    expect_reject(lambda: compare_oracle_rows(oracle_rows, mut_bit), "bits")
    # 8. wrong_oracle_tf
    mut_tf = copy.deepcopy(oracle_rows)
    mut_tf[0]["key"][4] = 5
    expect_reject(lambda: compare_oracle_rows(oracle_rows, mut_tf), "key")
    # 9. swapped_oracle_buffers
    mut_buf = copy.deepcopy(oracle_rows)
    mut_buf[0]["key"][8], mut_buf[0]["key"][9] = mut_buf[0]["key"][9], mut_buf[0]["key"][8]
    expect_reject(lambda: compare_oracle_rows(oracle_rows, mut_buf), "key")
    # 10. oracle_hash_drift
    orig_hash = PINNED_ORACLE["oracle_rows.json"]
    try:
        PINNED_ORACLE["oracle_rows.json"] = "0" * 64
        expect_reject(lambda: load_and_verify_oracle(oracle_dir), "oracle_hash_drift")
    finally:
        PINNED_ORACLE["oracle_rows.json"] = orig_hash

    return [
        "truncated_stream", "duplicate_check", "missing_check", "malformed_check",
        "impossible_release_owners_gt_0", "failed_release_ack", "mutated_oracle_bit",
        "wrong_oracle_tf", "swapped_oracle_buffers", "oracle_hash_drift",
    ]


def verify(oracle_dir: Path) -> dict:
    _, _, oracle_rows = load_and_verify_oracle(oracle_dir)
    oref = json.loads(read_lf(ROOT / "oracle_ref.json"))
    need(
        oref["oracle_seal_payload_sha256"] == PINNED_ORACLE["seal_payload_sha256"]
        and oref["comparator_file_sha256"] == PINNED_ORACLE["comparator.json"]
        and oref["oracle_rows_file_sha256"] == PINNED_ORACLE["oracle_rows.json"]
        and oref["tolerance_relaxation_allowed"] is False
        and oref["pr15_modified"] is False,
        "oracle_ref_mismatch",
    )

    prov = json.loads(read_lf(ROOT / "provenance.json"))
    fw = prov["firewall_and_isolation"]
    need(
        fw["reparse_points_on_nss0_path"] == 0
        and fw["allow_rules_matching_terminal64"] == 0
        and fw["pre_outbound_block_count"] == 3
        and fw["active_store_temp_rule_count_during_run"] == 4
        and fw["wfp_block_filters_connect_and_recv_accept"] == 24
        and fw["shgetfolderpathw_redirected_to_nss0_profile"] is True
        and fw["total_remote_established_tcp_observed"] == 0
        and fw["total_child_processes_observed"] == 0
        and fw["fixture_processes_alive_before_rule_removal"] == 0
        and fw["post_temp_rule_count"] == 0
        and fw["post_outbound_block_count"] == 3
        and len(fw["codex_rules_preserved"]) == 3,
        "firewall_provenance",
    )
    need(prov["immutable_binaries_verified_pre_and_post"]["redistributed_in_git"] is False, "no_binary_redistribution")
    need(prov["nsreject01_pre_dispatch_negative_control"]["decision"] == "REJECTED_BEFORE_DISPATCH"
         and prov["nsreject01_pre_dispatch_negative_control"]["launched"] is False, "nsreject01")

    # Verify all 8 compile logs = 0 errors, 0 warnings
    for svc in prov["compiled_services"]:
        clog = read_lf(ROOT / f"{svc}.compile.txt").decode("utf-8")
        need("Result: 0 errors, 0 warnings," in clog, "compile_errors_or_warnings", svc)

    # Verify sessions RED, GREEN, MUTANTS, RESTORED_GREEN
    session_specs = [
        ("RED", "red", ["AR02SubjectRed"]),
        ("GREEN", "green", ["AR02SubjectGreen"]),
        ("MUTANTS", "mutants", ["AR02SubMutBaseline", "AR02SubMutReconfirm", "AR02SubMutAuth", "AR02SubMutReadiness", "AR02SubMutCommit", "AR02SubMutOwner"]),
        ("RESTORED_GREEN", "restored_green", ["AR02SubjectGreen"]),
    ]

    run_summaries = {}
    term_summaries = {}
    green_msgs = None
    green_rows = None
    restored_rows = None

    for sess_name, pref, svcs in session_specs:
        smeta = prov["sessions"][sess_name]
        nat_path = ROOT / f"{pref}.native.txt"
        trm_path = ROOT / f"{pref}.terminal.txt"
        need(sha256_b(read_lf(nat_path)) == smeta["normalized_native_sha256"], "nat_sha", sess_name)
        need(sha256_b(read_lf(trm_path)) == smeta["normalized_terminal_sha256"], "trm_sha", sess_name)
        term_summaries[sess_name] = verify_terminal_file(trm_path, svcs)
        streams = split_native_file(nat_path, svcs)

        for svc, tag, msgs in streams:
            run_key = sess_name if sess_name in ("RED", "GREEN", "RESTORED_GREEN") else svc
            strict_own = run_key in ("RED", "GREEN", "RESTORED_GREEN", "AR02SubMutBaseline", "AR02SubMutReconfirm", "AR02SubMutAuth", "AR02SubMutReadiness")
            res = parse_service_stream(svc, tag, msgs, strict_own)

            exp_checks = EXPECTED_CHECKS_FULL if sess_name in ("RED", "GREEN", "RESTORED_GREEN") else EXPECTED_CHECKS_MUT
            need(list(res["checks"]) == exp_checks, "check_inventory", run_key)
            need(res["failed"] == EXPECTED_FAILS[run_key], "unexpected_fail_set", f"{run_key}: {res['failed']}")
            need(res["genuine_faults"] == GENUINE_FAULT_KINDS, "genuine_fault_inventory", run_key)
            min_inj = 15 if strict_own else 1
            need(res["injected_faults_count"] >= min_inj, "injected_fault_inventory", run_key)

            if sess_name in ("RED", "GREEN", "RESTORED_GREEN"):
                compare_oracle_rows(oracle_rows, res["rows"])
                if sess_name == "GREEN":
                    green_msgs = msgs
                    green_rows = res["rows"]
                elif sess_name == "RESTORED_GREEN":
                    restored_rows = res["rows"]
            elif run_key == "AR02SubMutOwner":
                need(res["bad_owner_releases"] > 0 and res["rejected_acks"] > 0 and res["kept"] == 0, "owner_mutant_weak")

            run_summaries[run_key] = {
                "rows": len(res["rows"]),
                "checks": len(res["checks"]),
                "failed": res["failed"],
                "acquired": res["acquired"],
                "kept": res["kept"],
                "released": res["released"],
                "acks": res["acks"],
                "rejected_acks": res["rejected_acks"],
                "commits": res["commits"],
                "aborts": res["aborts"],
                "genuine_faults": len(res["genuine_faults"]),
                "injected_faults": res["injected_faults_count"],
            }

    need(green_rows == restored_rows == [
        {k: r[k] for k in ("key", "bitsA_u64", "bitsB_u64", "dir", "bars_calculated", "copyA", "copyB")}
        for r in oracle_rows
    ], "green_restored_oracle_mismatch")

    f06_negs = run_f06_negative_controls(oracle_rows, green_msgs, oracle_dir)

    manifest_verified = False
    man_path = ROOT / "manifest.json"
    if man_path.exists():
        man = json.loads(read_lf(man_path))
        for fname, rec in man["files"].items():
            need(Path(fname).name == fname and bool(DIGEST_RE.fullmatch(rec["sha256"])), "manifest_format", fname)
            b = read_lf(ROOT / fname)
            need(len(b) == rec["bytes"] and sha256_b(b) == rec["sha256"], "manifest_hash_drift", fname)
        manifest_verified = True

    return {
        "task_id": "EAX-AR02-NATIVE-SYNTH-SUBJECT-01",
        "oracle_seal_payload_sha256": PINNED_ORACLE["seal_payload_sha256"],
        "oracle_rows_matched_green": 90,
        "oracle_rows_matched_restored_green": 90,
        "green_vs_restored_green_bitwise_equal": True,
        "compiled_services_0_err_0_warn": 8,
        "runs": run_summaries,
        "terminal_audits": term_summaries,
        "f06_negative_controls_passed": f06_negs,
        "f06_negative_controls_count": len(f06_negs),
        "firewall_isolation_and_cleanup_verified": True,
        "nsreject01_rejected_before_dispatch": True,
        "manifest_verified": manifest_verified,
        "subject_status": "VERIFIED_WITHIN_SYNTHETIC_SCOPE_PENDING_CLAUDE_INDEPENDENT_AUDIT",
        "full_afterprime_B3_B4": "BLOCKED",
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--oracle-dir", default="")
    args = ap.parse_args()
    res = verify(resolve_oracle_dir(args.oracle_dir))
    print(json.dumps(res, indent=2))


if __name__ == "__main__":
    main()
