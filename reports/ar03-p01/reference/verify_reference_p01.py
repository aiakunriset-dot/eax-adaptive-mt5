"""Offline static audit, framing/CRC verifier, and 14-case RED/GREEN test suite
for EAX-AR03-F4-A0-P01 Independent Reference Observer (Antigravity R custody).

Zero MT5 runtime, zero broker login, zero network, zero external dependencies.
"""
import hashlib
import json
import re
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent

PROHIBITED_API_PATTERNS = [
    (r"\bOrderSend\b", "trade_api:OrderSend"),
    (r"\bOrderSendAsync\b", "trade_api:OrderSendAsync"),
    (r"\bOrderCheck\b", "trade_api:OrderCheck"),
    (r"\bOrderCalcMargin\b", "trade_api:OrderCalcMargin"),
    (r"\bOrderCalcProfit\b", "trade_api:OrderCalcProfit"),
    (r"\bPositionSelect\b", "trade_api:PositionSelect"),
    (r"\bCTrade\b", "trade_api:CTrade"),
    (r"\bTrade\\Trade\.mqh", "trade_api:Trade.mqh"),
    (r"\bCopyRates\b", "history_api:CopyRates"),
    (r"\bCopyTicks\b", "history_api:CopyTicks"),
    (r"\bCopyTicksRange\b", "history_api:CopyTicksRange"),
    (r"\bCopyTime\b", "history_api:CopyTime"),
    (r"\bCopyOpen\b", "history_api:CopyOpen"),
    (r"\bCopyHigh\b", "history_api:CopyHigh"),
    (r"\bCopyLow\b", "history_api:CopyLow"),
    (r"\bCopyClose\b", "history_api:CopyClose"),
    (r"\biTime\b", "history_api:iTime"),
    (r"\biClose\b", "history_api:iClose"),
    (r"\biCustom\b", "indicator_api:iCustom"),
    (r"\biMACD\b", "indicator_api:iMACD"),
    (r"\bChartOpen\b", "chart_api:ChartOpen"),
    (r"\bSymbolSelect\b", "symbol_api:SymbolSelect"),
    (r"\bSymbolInfoTick\b", "live_tick_api:SymbolInfoTick_prohibited_in_P01"),
    (r"\bOnTick\b", "event_handler:OnTick_prohibited_in_service"),
    (r"^\s*#import\b", "dll_import:#import"),
    (r"\bWebRequest\b", "network_api:WebRequest"),
    (r"\bSocketCreate\b", "network_api:SocketCreate"),
    (r"\bSendFTP\b", "network_api:SendFTP"),
    (r"\bSendMail\b", "network_api:SendMail"),
    (r"\bSendNotification\b", "network_api:SendNotification"),
]


class FrameError(ValueError):
    def __init__(self, code: str, detail: str = ""):
        self.code = code
        super().__init__(f"{code}: {detail}" if detail else code)


def need(cond: bool, code: str, detail: str = "") -> None:
    if not cond:
        raise FrameError(code, detail)


def strip_mql_comments(src: str) -> str:
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    src = re.sub(r"//[^\n]*", "", src)
    return src


def crc32_hex(payload: str) -> str:
    return f"{zlib.crc32(payload.encode('utf-8')) & 0xFFFFFFFF:08X}"


def frame_line(payload: str) -> str:
    return f"@A0V1|{payload}|CRC={crc32_hex(payload)}\n"


def parse_frame(raw_line: str) -> tuple:
    need(raw_line.endswith("\n"), "truncated_frame", "missing_lf")
    line = raw_line[:-1]
    if not line.startswith("@"):
        raise FrameError("unknown_schema_or_type", "missing_at")
    if "|CRC=" not in line:
        raise FrameError("truncated_frame", "missing_crc_trailer")
    head, crc_str = line.rsplit("|CRC=", 1)
    if not head.startswith("@A0V1|"):
        raise FrameError("unknown_schema_or_type", head[:12])
    need(bool(re.fullmatch(r"[0-9A-F]{8}", crc_str)), "truncated_frame", "bad_crc_len")
    payload = head[len("@A0V1|"):]
    need(crc32_hex(payload) == crc_str, "crc_mismatch", f"{crc_str}!={crc32_hex(payload)}")
    fields = {}
    for tok in payload.split("|"):
        need("=" in tok, "unknown_schema_or_type", tok)
        k, v = tok.split("=", 1)
        need(k not in fields, "unknown_schema_or_type", f"dup_key:{k}")
        fields[k] = v
    rtype = fields.get("TYPE", "")
    need(rtype in ("HDR", "BRK", "REF", "SLOT", "SEAL"), "unknown_schema_or_type", rtype)
    return payload, fields


def validate_stream(raw_lines: list, schema: dict, decision_checks: list = None) -> dict:
    """Validate complete framed A0V1 reference stream and optional prospective availability at D.

    decision_checks: list of dicts {seq, e_low_ms, e_high_ms, d_low_ms, d_high_ms}
    """
    need(len(raw_lines) >= 3, "truncated_frame", "too_few_lines")
    running_crc = 0
    hdr = None
    active_epoch = None
    last_seq = 0
    first_seq = 0
    ref_count = 0
    slot_count = 0
    ambig_count = 0
    brk_count = 0
    seen_tuples = {}
    ref_by_seq = {}
    seal = None

    for idx, raw in enumerate(raw_lines):
        payload, f = parse_frame(raw)
        rtype = f["TYPE"]
        req = schema["record_types"][rtype]["required_fields"]
        need(all(k in f for k in req), "unknown_schema_or_type", f"missing_fields:{rtype}")

        if idx == 0:
            need(rtype == "HDR", "unknown_schema_or_type", "first_not_hdr")
            need(f["SCHEMA"] == "A0V1", "unknown_schema_or_type", f["SCHEMA"])
            need(f["ROLE"] == "R", "wrong_role", f["ROLE"])
            max_p = int(f["MAX_PROBES"])
            hard_ms = int(f["HARD_STOP_MS"])
            need(1 <= max_p <= 3600 and 1 <= hard_ms <= 3600000, "hard_stop_exceeded")
            hdr = f
            active_epoch = int(f["EPOCH"])
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)
            continue

        need(seal is None, "unknown_schema_or_type", "record_after_seal")
        need(f["ROLE"] == "R", "wrong_role", f["ROLE"])
        ep = int(f["EPOCH"])
        need(ep == active_epoch, "stale_epoch", f"{ep}!={active_epoch}")

        if rtype == "BRK":
            need(int(f["SAMPLES"]) == 128, "invalid_clock_bracket", "samples")
            need(int(f["OFF_LOW_US"]) <= int(f["OFF_HIGH_US"]) and int(f["QUANT_US"]) >= 0, "invalid_clock_bracket", "bounds")
            brk_count += 1
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)
        elif rtype == "REF":
            need(f["OBS_KIND"] == "FIRST_OBSERVED_POLL", "unknown_schema_or_type", f["OBS_KIND"])
            seq = int(f["SEQ"])
            if seq <= last_seq:
                raise FrameError("duplicate_or_nonmonotonic_seq", f"{seq}<={last_seq}")
            if seq != last_seq + 1:
                raise FrameError("seq_gap", f"{seq}!={last_seq + 1}")
            hb, ha = int(f["HOST_B_MS"]), int(f["HOST_A_MS"])
            need(hb <= ha and int(f["POLL_UNC_US"]) >= 0, "invalid_clock_bracket", "ref_host_bracket")
            tup = (f["SRV_MSC"], f["BID_U64"], f["ASK_U64"], f["LAST_U64"], f["VOL"], f["FLAGS"], f["FEED_SEQ"])
            if tup in seen_tuples:
                raise FrameError("cache_renewal_rejected", f"tuple_reemitted_seq={seq}")
            seen_tuples[tup] = seq
            last_seq = seq
            if first_seq == 0:
                first_seq = seq
            ref_count += 1
            ref_by_seq[seq] = {"r_low_ms": hb, "r_high_ms": ha, "fields": f}
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)
        elif rtype == "SLOT":
            probe = int(f["PROBE"])
            need(1 <= probe <= int(hdr["MAX_PROBES"]), "hard_stop_exceeded", f"probe={probe}")
            need(f["STATUS"] in ("OK", "QUIET", "MISSED", "AMBIGUOUS_REPEAT", "HARD_STOP"), "unknown_schema_or_type", f["STATUS"])
            if f["STATUS"] == "AMBIGUOUS_REPEAT":
                ambig_count += 1
            slot_count += 1
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)
        elif rtype == "SEAL":
            need(brk_count >= 1, "invalid_clock_bracket", "no_brk")
            need(f["REASON"] in ("HARD_STOP", "COMPLETE"), "unknown_schema_or_type", f["REASON"])
            need(
                int(f["FIRST_SEQ"]) == first_seq
                and int(f["LAST_SEQ"]) == last_seq
                and int(f["REF_COUNT"]) == ref_count
                and int(f["SLOT_COUNT"]) == slot_count
                and int(f["AMBIG_REPEATS"]) == ambig_count
                and int(f["BRK_COUNT"]) == brk_count,
                "truncated_frame",
                "seal_counts",
            )
            exp_mcrc = f"{running_crc & 0xFFFFFFFF:08X}"
            need(f["MASTER_CRC"] == exp_mcrc, "crc_mismatch", f"master:{f['MASTER_CRC']}!={exp_mcrc}")
            seal = f

    need(seal is not None, "truncated_frame", "missing_seal")

    # Prospective reference availability validation at decision D
    if decision_checks:
        for dc in decision_checks:
            seq = dc["seq"]
            need(seq in ref_by_seq, "ref_unavailable_at_D", f"seq={seq}")
            r = ref_by_seq[seq]
            # Causal order: E cannot be backdated before R (E_high >= R_low),
            # AND E must be available strictly/prospectively by D (E_high <= D_low).
            need(dc["e_high_ms"] >= r["r_low_ms"], "impossible_backdated_E", f"E_high={dc['e_high_ms']}<R_low={r['r_low_ms']}")
            need(dc["e_high_ms"] <= dc["d_low_ms"], "ref_after_D", f"E_high={dc['e_high_ms']}>D_low={dc['d_low_ms']}")

    return {
        "run": hdr["RUN"],
        "epoch": active_epoch,
        "refs": ref_count,
        "slots": slot_count,
        "ambig_repeats": ambig_count,
        "brks": brk_count,
        "master_crc": seal["MASTER_CRC"],
    }


def build_valid_synthetic_stream() -> list:
    payloads = [
        "TYPE=HDR|SCHEMA=A0V1|ROLE=R|MODE=SYNTH|RUN=P01_SYNTH_UNIT|EPOCH=2|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=4|HARD_STOP_MS=15000|COMMON_ISO=ISOLATED_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|BRK_ID=1|SAMPLES=128|MIN_STEP_MS=15|MAX_SPAN_MS=1|REPEATS=127|OFF_LOW_US=-16000|OFF_HIGH_US=17000|QUANT_US=15000|DRIFT_US=0",
        "TYPE=REF|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|POLL_UNC_US=101000|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1001|LATE_MS=1|STATUS=OK|REF_SEQ=1",
        "TYPE=REF|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1100|LOC_US=105000|HOST_A_MS=1101|POLL_UNC_US=101000|SRV_MSC=1700000002000|BID_U64=4657723586877954731|ASK_U64=4657723916731443883|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1002",
        "TYPE=SLOT|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1101|LATE_MS=1|STATUS=OK|REF_SEQ=2",
        "TYPE=SLOT|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1201|LATE_MS=1|STATUS=AMBIGUOUS_REPEAT|REF_SEQ=0",
        "TYPE=SLOT|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|PROBE=4|SCHED_MS=1300|ACTUAL_MS=1301|LATE_MS=1|STATUS=QUIET|REF_SEQ=0",
        "TYPE=BRK|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|BRK_ID=2|SAMPLES=128|MIN_STEP_MS=15|MAX_SPAN_MS=1|REPEATS=127|OFF_LOW_US=-16000|OFF_HIGH_US=17000|QUANT_US=15000|DRIFT_US=0",
    ]
    rc = 0
    for p in payloads:
        rc = zlib.crc32((p + "\n").encode("utf-8"), rc)
    payloads.append(
        f"TYPE=SEAL|ROLE=R|RUN=P01_SYNTH_UNIT|EPOCH=2|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=2|REF_COUNT=2|SLOT_COUNT=4|MISSED_SLOTS=0|AMBIG_REPEATS=1|BRK_COUNT=2|STOP_HOST_MS=1350|MASTER_CRC={rc & 0xFFFFFFFF:08X}"
    )
    return [frame_line(p) for p in payloads]


def expect_reject(fn, code: str) -> None:
    try:
        fn()
    except FrameError as exc:
        need(exc.code == code, "wrong_reject_code", f"{exc.code}!={code}")
        return
    raise FrameError("negative_accepted", code)


def run_static_audit() -> dict:
    mql_files = ["AR03A0Frame.mqh", "AR03RefObserver.mq5", "AR03RefObserverRed.mq5"]
    audited = {}
    for name in mql_files:
        raw = (ROOT / name).read_bytes().replace(b"\r\n", b"\n")
        clean = strip_mql_comments(raw.decode("utf-8"))
        hits = []
        for pat, label in PROHIBITED_API_PATTERNS:
            if re.search(pat, clean, flags=re.M):
                hits.append(label)
        need(not hits, "prohibited_api", f"{name}: {hits}")
        if name.endswith(".mq5"):
            need("#property service" in clean and "void OnStart()" in clean, "not_service_onstart", name)
        audited[name] = {"bytes": len(raw), "sha256": hashlib.sha256(raw).hexdigest(), "prohibited_hits": 0}
    return audited


def run_compile_audit() -> dict:
    logs = {}
    for name in ("AR03RefObserver.compile.txt", "AR03RefObserverRed.compile.txt"):
        raw = (ROOT / name).read_bytes().replace(b"\r\n", b"\n")
        text = raw.decode("utf-8")
        need("Result: 0 errors, 0 warnings," in text, "compile_not_clean", name)
        need("C:\\" not in text and "Users\\" not in text, "compile_path_leak", name)
        logs[name] = {"bytes": len(raw), "sha256": hashlib.sha256(raw).hexdigest(), "clean": True}
    return logs


def run_14_case_suite(schema: dict) -> list:
    good = build_valid_synthetic_stream()
    passed = []

    # 1. Valid complete stream + valid prospective availability (R <= E <= D)
    res = validate_stream(good, schema, [{"seq": 1, "e_low_ms": 1002, "e_high_ms": 1003, "d_low_ms": 1005, "d_high_ms": 1006}])
    need(res["refs"] == 2 and res["slots"] == 4 and res["ambig_repeats"] == 1, "valid_stream_failed")
    passed.append("01_valid_complete_stream_and_prospective_E_before_D")

    # 2. Partial/truncated frame (missing CRC trailer)
    bad2 = list(good)
    bad2[2] = "@A0V1|TYPE=REF|ROLE=R|PARTIAL\n"
    expect_reject(lambda: validate_stream(bad2, schema), "truncated_frame")
    passed.append("02_reject_truncated_frame")

    # 3. Corrupted CRC
    bad3 = list(good)
    bad3[2] = bad3[2].replace("VOL=10", "VOL=99")
    expect_reject(lambda: validate_stream(bad3, schema), "crc_mismatch")
    passed.append("03_reject_corrupted_crc")

    # 4. Unknown schema / malformed type
    bad4 = list(good)
    bad4[2] = "@A0V9|TYPE=UNKNOWN|ROLE=R|CRC=00000000\n"
    expect_reject(lambda: validate_stream(bad4, schema), "unknown_schema_or_type")
    passed.append("04_reject_unknown_schema_or_type")

    # 5. Wrong role identity (ROLE=S in R stream)
    bad5 = list(good)
    bad5[2] = frame_line(good[2][6:].rsplit("|CRC=", 1)[0].replace("ROLE=R", "ROLE=S"))
    expect_reject(lambda: validate_stream(bad5, schema), "wrong_role")
    passed.append("05_reject_wrong_role_identity")

    # 6. Duplicate SEQ
    bad6 = list(good)
    bad6[4] = frame_line(good[4][6:].rsplit("|CRC=", 1)[0].replace("|SEQ=2|", "|SEQ=1|"))
    expect_reject(lambda: validate_stream(bad6, schema), "duplicate_or_nonmonotonic_seq")
    passed.append("06_reject_duplicate_seq")

    # 7. Out-of-order / gap SEQ (1 -> 3)
    bad7 = list(good)
    bad7[4] = frame_line(good[4][6:].rsplit("|CRC=", 1)[0].replace("|SEQ=2|", "|SEQ=3|"))
    expect_reject(lambda: validate_stream(bad7, schema), "seq_gap")
    passed.append("07_reject_seq_gap")

    # 8. Stale epoch
    bad8 = list(good)
    bad8[4] = frame_line(good[4][6:].rsplit("|CRC=", 1)[0].replace("EPOCH=2", "EPOCH=1"))
    expect_reject(lambda: validate_stream(bad8, schema), "stale_epoch")
    passed.append("08_reject_stale_epoch")

    # 9. Reference unavailable before decision D (missing SEQ=99)
    expect_reject(lambda: validate_stream(good, schema, [{"seq": 99, "e_low_ms": 1002, "e_high_ms": 1003, "d_low_ms": 1005, "d_high_ms": 1006}]), "ref_unavailable_at_D")
    passed.append("09_block_ref_unavailable_at_D")

    # 10. Reference arrives after decision D (E_high > D_low)
    expect_reject(lambda: validate_stream(good, schema, [{"seq": 1, "e_low_ms": 1010, "e_high_ms": 1011, "d_low_ms": 1005, "d_high_ms": 1006}]), "ref_after_D")
    passed.append("10_block_ref_arriving_after_D")

    # 11. Retrospective backdated E (E_high < R_low)
    expect_reject(lambda: validate_stream(good, schema, [{"seq": 1, "e_low_ms": 990, "e_high_ms": 995, "d_low_ms": 1005, "d_high_ms": 1006}]), "impossible_backdated_E")
    passed.append("11_reject_backdated_E_before_R")

    # 12. Cache reread timestamp renewal (identical tick tuple re-emitted as SEQ=2)
    bad12 = list(good)
    p1 = good[2][6:].rsplit("|CRC=", 1)[0]
    p2_dup_tup = p1.replace("|SEQ=1|", "|SEQ=2|").replace("HOST_B_MS=1000", "HOST_B_MS=1100").replace("HOST_A_MS=1001", "HOST_A_MS=1101")
    bad12[4] = frame_line(p2_dup_tup)
    expect_reject(lambda: validate_stream(bad12, schema), "cache_renewal_rejected")
    passed.append("12_reject_cache_reread_timestamp_renewal")

    # 13. Inverted clock bracket (HOST_B_MS > HOST_A_MS)
    bad13 = list(good)
    bad13[2] = frame_line(good[2][6:].rsplit("|CRC=", 1)[0].replace("HOST_A_MS=1001", "HOST_A_MS=999"))
    expect_reject(lambda: validate_stream(bad13, schema), "invalid_clock_bracket")
    passed.append("13_reject_inverted_clock_bracket")

    # 14. Hard stop / MAX_PROBES exceeded
    bad14 = list(good)
    bad14[7] = frame_line(good[7][6:].rsplit("|CRC=", 1)[0].replace("PROBE=4", "PROBE=5"))
    expect_reject(lambda: validate_stream(bad14, schema), "hard_stop_exceeded")
    passed.append("14_reject_hard_stop_or_max_probes_exceeded")

    return passed


def verify() -> dict:
    schema_bytes = (ROOT / "a0_schema_v1.json").read_bytes().replace(b"\r\n", b"\n")
    schema = json.loads(schema_bytes)
    static_audit = run_static_audit()
    compile_audit = run_compile_audit()
    suite = run_14_case_suite(schema)

    manifest_ok = False
    man_path = ROOT / "manifest.json"
    if man_path.exists():
        man = json.loads(man_path.read_bytes().replace(b"\r\n", b"\n"))
        for fname, rec in man["files"].items():
            b = (ROOT / fname).read_bytes().replace(b"\r\n", b"\n")
            need(len(b) == rec["bytes"] and hashlib.sha256(b).hexdigest() == rec["sha256"], "manifest_drift", fname)
        manifest_ok = True

    return {
        "task_id": "EAX-AR03-F4-A0-P01-AG-REFERENCE",
        "role": "Antigravity (Independent Reference Custodian R)",
        "schema_version": schema["schema_version"],
        "schema_sha256": hashlib.sha256(schema_bytes).hexdigest(),
        "static_dependency_audit": static_audit,
        "compile_audit": compile_audit,
        "red_green_cases_passed": suite,
        "red_green_case_count": len(suite),
        "manifest_verified": manifest_ok,
        "native_offline_runtime_by_ag": "NOT_EXECUTED_BY_AG (no network-capable launch or firewall/account changes permitted in P-01; compiled EX5 handed off to Codex for CodexSandboxOffline synthetic runtime)",
        "live_broker_capture": "BLOCKED",
    }


if __name__ == "__main__":
    print(json.dumps(verify(), indent=2))
