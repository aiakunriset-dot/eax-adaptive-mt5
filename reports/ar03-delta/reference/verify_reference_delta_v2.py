"""Offline static audit, archived 2c6fab5 RED proof, and 26-case A0V2 RED/GREEN verifier
for EAX-AR03-F4-A0-P01-DELTA-01 (Antigravity Independent Reference Remediation).

Covers F-02, F-04, F-05, F-06, F-08. Zero MT5 runtime, zero network, zero EX5 in Git.
"""
import argparse
import hashlib
import json
import re
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent

MQL_FILES = [
    "AR03A0FrameV2.mqh",
    "AR03RefKernelV2.mqh",
    "AR03RefObserverV2.mq5",
    "AR03RefSplitAppendV2.mq5",
    "AR03RefHardStopV2.mq5",
    "AR03RefPartialStopV2.mq5",
    "AR03RefMissedSlotV2.mq5",
    "AR03RefWriteFailV2.mq5",
    "AR03RefClockFaultV2.mq5",
    "AR03RefNegPrefixV2.mq5",
]

SERVICES = [f[:-4] for f in MQL_FILES if f.endswith(".mq5")]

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

MAX_DRIFT_US = 5_000_000


class DeltaError(ValueError):
    def __init__(self, code: str, detail: str = ""):
        self.code = code
        super().__init__(f"{code}: {detail}" if detail else code)


def need(cond: bool, code: str, detail: str = "") -> None:
    if not cond:
        raise DeltaError(code, detail)


def strip_mql_comments(src: str) -> str:
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    src = re.sub(r"//[^\n]*", "", src)
    return src


def crc32_hex(payload: str) -> str:
    return f"{zlib.crc32(payload.encode('utf-8')) & 0xFFFFFFFF:08X}"


def frame_v2(payload: str) -> str:
    return f"@A0V2|{payload}|CRC={crc32_hex(payload)}\n"


def parse_v2_frame(raw_line: str) -> tuple:
    need(raw_line.endswith("\n"), "truncated_frame", "missing_lf")
    line = raw_line[:-1]
    if not line.startswith("@"):
        raise DeltaError("trailing_data_after_seal", line[:24])
    if "|CRC=" not in line:
        raise DeltaError("truncated_frame", "missing_crc_trailer")
    head, crc_str = line.rsplit("|CRC=", 1)
    if head.startswith("@A0V1|"):
        raise DeltaError("old_schema_v1", "archived_A0V1_rejected_by_strict_A0V2")
    if not head.startswith("@A0V2|"):
        raise DeltaError("unknown_schema_or_type", head[:12])
    need(bool(re.fullmatch(r"[0-9A-F]{8}", crc_str)), "truncated_frame", "bad_crc_fmt")
    payload = head[len("@A0V2|"):]
    need(crc32_hex(payload) == crc_str, "crc_mismatch", f"{crc_str}!={crc32_hex(payload)}")
    fields = {}
    for tok in payload.split("|"):
        need("=" in tok, "unknown_schema_or_type", tok)
        k, v = tok.split("=", 1)
        need(k not in fields, "unknown_schema_or_type", f"dup:{k}")
        fields[k] = v
    rtype = fields.get("TYPE", "")
    need(rtype in ("HDR", "BRK", "REF", "SLOT", "SEAL"), "unknown_schema_or_type", rtype)
    return payload, fields


def validate_v2_stream(raw_lines: list, schema: dict, decision_checks: list = None,
                       allow_hard_stop: bool = False, allow_clock_invalid: bool = False) -> dict:
    need(len(raw_lines) >= 3, "truncated_frame", "too_few_lines")
    running_crc = 0
    hdr = None
    active_epoch = None
    cadence_ms = 0
    max_probes = 0
    start_host_ms = 0
    hard_end_ms = 0

    last_seq = 0
    first_seq = 0
    last_probe = 0
    ref_count = 0
    slot_count = 0
    ok_slots = 0
    quiet_slots = 0
    missed_slots = 0
    ambig_slots = 0
    hs_slots = 0
    brk_count = 0
    any_clock_bad = False

    have_prev_poll = False
    prev_poll_hb = 0
    prev_poll_ha = 0
    prev_loc = -1
    seen_tuples = {}
    ref_by_seq = {}
    seal = None

    for idx, raw in enumerate(raw_lines):
        if seal is not None:
            raise DeltaError("trailing_data_after_seal", f"extra_line_at_{idx}")
        payload, f = parse_v2_frame(raw)
        rtype = f["TYPE"]
        req = schema["record_types"][rtype]["required_fields"]
        need(all(k in f for k in req), "unknown_schema_or_type", f"missing:{rtype}")

        if idx == 0:
            need(rtype == "HDR", "unknown_schema_or_type", "first_not_hdr")
            need(f["SCHEMA"] == "A0V2", "unknown_schema_or_type", f["SCHEMA"])
            need(f["ROLE"] == "R", "wrong_role", f["ROLE"])
            cadence_ms = int(f["CADENCE_MS"])
            max_probes = int(f["MAX_PROBES"])
            hard_stop_ms = int(f["HARD_STOP_MS"])
            start_host_ms = int(f["START_HOST_MS"])
            hard_end_ms = int(f["HARD_END_MS"])
            need(1 <= max_probes <= 3600 and 1 <= hard_stop_ms <= 3600000, "hard_stop_exceeded")
            need(hard_end_ms == start_host_ms + hard_stop_ms, "hard_stop_exceeded", "hdr_cutoff_mismatch")
            need(f["COMMON_ISO"].startswith("EXACT_"), "weak_isolation_tag", f["COMMON_ISO"])
            hdr = f
            active_epoch = int(f["EPOCH"])
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)
            continue

        need(f["ROLE"] == "R", "wrong_role", f["ROLE"])
        need(f["RUN"] == hdr["RUN"], "wrong_run", f["RUN"])
        need(int(f["EPOCH"]) == active_epoch, "stale_epoch", f["EPOCH"])

        if rtype == "BRK":
            need(int(f["RAPID_N"]) == 128 and int(f["SPACED_N"]) >= 0, "invalid_clock_bracket", "samples")
            need(f["CERT_QUANT_US"] == "UNBOUNDED", "unverified_clock_bound_claimed", f["CERT_QUANT_US"])
            lo, hi = int(f["RAW_OFF_MIN_US"]), int(f["RAW_OFF_MAX_US"])
            drift = int(f["DIAG_DRIFT_US"])
            need(lo <= hi, "invalid_clock_bracket", "raw_bounds")
            clk_ok = int(f["CLOCK_OK"])
            if abs(drift) > MAX_DRIFT_US or (hi - lo) > MAX_DRIFT_US:
                if clk_ok == 1:
                    raise DeltaError("clock_discontinuity", f"drift={drift}")
                any_clock_bad = True
            elif clk_ok == 0:
                any_clock_bad = True
            brk_count += 1
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)

        elif rtype == "REF":
            need(f["OBS_KIND"] == "FIRST_OBSERVED_POLL", "unknown_schema_or_type", f["OBS_KIND"])
            seq = int(f["SEQ"])
            if seq <= last_seq:
                raise DeltaError("duplicate_or_nonmonotonic_seq", f"{seq}<={last_seq}")
            if seq != last_seq + 1:
                raise DeltaError("seq_gap", f"{seq}!={last_seq + 1}")
            hb, ha, loc = int(f["HOST_B_MS"]), int(f["HOST_A_MS"]), int(f["LOC_US"])
            need(hb <= ha, "invalid_clock_bracket", "ref_hb_gt_ha")
            need(ha < hard_end_ms, "hard_stop_exceeded", "ref_at_or_after_hard_end")
            need(loc > prev_loc, "invalid_clock_bracket", "loc_nonmonotonic")

            # F-02: Actual consecutive poll spacing & first-observation unavailable without predecessor
            p_hb, p_ha = int(f["PREV_POLL_HB_MS"]), int(f["PREV_POLL_HA_MS"])
            g_lo, g_hi = int(f["POLL_GAP_LOW_MS"]), int(f["POLL_GAP_HIGH_MS"])
            g_st = f["POLL_GAP_STATUS"]
            if not have_prev_poll:
                need(g_st == "UNAVAILABLE_NO_PREDECESSOR" and g_lo == -1 and g_hi == -1 and p_hb == 0 and p_ha == 0,
                     "first_obs_poll_gap_fabricated", g_st)
            else:
                need(g_st == "OBSERVED_DETECTION_WINDOW", "first_obs_poll_gap_fabricated", g_st)
                need(p_hb == prev_poll_hb and p_ha == prev_poll_ha, "poll_gap_understated", "prev_mismatch")
                exp_lo = max(0, hb - prev_poll_ha)
                exp_hi = ha - prev_poll_hb
                need(g_lo == exp_lo and g_hi == exp_hi and g_hi >= g_lo, "poll_gap_understated", f"{g_hi}!={exp_hi}")

            tup = (f["SRV_MSC"], f["BID_U64"], f["ASK_U64"], f["LAST_U64"], f["VOL"], f["FLAGS"], f["FEED_SEQ"])
            if tup in seen_tuples:
                raise DeltaError("cache_renewal_rejected", f"seq={seq}")
            seen_tuples[tup] = seq
            last_seq = seq
            if first_seq == 0:
                first_seq = seq
            ref_count += 1
            ref_by_seq[seq] = {"r_low_ms": hb, "r_high_ms": ha, "loc_us": loc, "fields": f}
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)

        elif rtype == "SLOT":
            probe = int(f["PROBE"])
            need(1 <= probe <= max_probes and probe == last_probe + 1, "hard_stop_exceeded", f"probe={probe}")
            sched_ms = int(f["SCHED_MS"])
            actual_ms = int(f["ACTUAL_MS"])
            actual_end_ms = int(f["ACTUAL_END_MS"])
            late_ms = int(f["LATE_MS"])
            st = f["STATUS"]
            rseq = int(f["REF_SEQ"])
            need(st in ("OK", "QUIET", "MISSED", "AMBIGUOUS_REPEAT", "HARD_STOP"), "unknown_schema_or_type", st)
            need(actual_ms <= actual_end_ms, "invalid_clock_bracket", "slot_bracket_inverted")
            need(actual_ms - sched_ms == late_ms, "unknown_schema_or_type", "late_arith")

            # F-04/F-07: Reject late slot (>= cadence) disguised as OK (Claude 13.9s counterexample!)
            if st != "HARD_STOP" and late_ms >= cadence_ms:
                need(st == "MISSED" and rseq == 0, "missed_slot_disguised_as_ok", f"probe={probe} late={late_ms} st={st}")

            if st == "OK":
                need(rseq in ref_by_seq and actual_end_ms < hard_end_ms, "unknown_schema_or_type", "ok_ref_link")
                need(actual_ms == ref_by_seq[rseq]["r_low_ms"] and actual_end_ms == ref_by_seq[rseq]["r_high_ms"],
                     "invalid_clock_bracket", "slot_ref_bracket_mismatch")
                ok_slots += 1
                prev_poll_hb = actual_ms
                prev_poll_ha = actual_end_ms
                prev_loc = ref_by_seq[rseq]["loc_us"]
                have_prev_poll = True
            elif st == "QUIET":
                need(rseq == 0 and actual_end_ms < hard_end_ms, "unknown_schema_or_type", "quiet_link")
                quiet_slots += 1
                prev_poll_hb = actual_ms
                prev_poll_ha = actual_end_ms
                have_prev_poll = True
            elif st == "AMBIGUOUS_REPEAT":
                need(rseq == 0 and actual_end_ms < hard_end_ms, "unknown_schema_or_type", "ambig_link")
                ambig_slots += 1
                prev_poll_hb = actual_ms
                prev_poll_ha = actual_end_ms
                have_prev_poll = True
            elif st == "MISSED":
                need(rseq == 0 and late_ms >= cadence_ms, "missed_slot_disguised_as_ok", "missed_rule")
                missed_slots += 1
            elif st == "HARD_STOP":
                need(rseq == 0 and actual_ms >= hard_end_ms, "hard_stop_exceeded", "early_hs")
                hs_slots += 1

            last_probe = probe
            slot_count += 1
            running_crc = zlib.crc32((payload + "\n").encode("utf-8"), running_crc)

        elif rtype == "SEAL":
            need(brk_count >= 1, "invalid_clock_bracket", "no_brk")
            reason = f["REASON"]
            need(reason in ("COMPLETE", "HARD_STOP", "WRITE_FAILED", "CLOCK_INVALID"), "unknown_schema_or_type", reason)
            if reason == "COMPLETE":
                need(not any_clock_bad and hs_slots == 0 and slot_count == max_probes, "complete_after_fault", reason)
            elif reason == "HARD_STOP":
                need(allow_hard_stop, "hard_stop_exceeded", "unexpected_hard_stop")
            elif reason == "CLOCK_INVALID":
                need(allow_clock_invalid and any_clock_bad, "clock_discontinuity", "clock_invalid_stream")
            elif reason == "WRITE_FAILED":
                raise DeltaError("write_failed", "stream_seal_write_failed")

            s_ok = int(f["OK_SLOTS"])
            s_q = int(f["QUIET_SLOTS"])
            s_m = int(f["MISSED_SLOTS"])
            s_a = int(f["AMBIG_REPEATS"])
            s_h = int(f["HARD_STOP_SLOTS"])
            s_tot = int(f["SLOT_COUNT"])
            need(s_ok + s_q + s_m + s_a + s_h == s_tot, "seal_slot_partition_mismatch", "sum")
            need(
                int(f["FIRST_SEQ"]) == first_seq
                and int(f["LAST_SEQ"]) == last_seq
                and int(f["REF_COUNT"]) == ref_count
                and s_tot == slot_count
                and s_ok == ok_slots
                and s_q == quiet_slots
                and s_m == missed_slots
                and s_a == ambig_slots
                and s_h == hs_slots
                and int(f["BRK_COUNT"]) == brk_count
                and int(f["HARD_END_MS"]) == hard_end_ms,
                "seal_slot_partition_mismatch",
                "counts",
            )
            exp_mcrc = f"{running_crc & 0xFFFFFFFF:08X}"
            need(f["MASTER_CRC"] == exp_mcrc, "crc_mismatch", f"master:{f['MASTER_CRC']}!={exp_mcrc}")
            seal = f

    need(seal is not None, "truncated_frame", "missing_seal")

    if decision_checks:
        for dc in decision_checks:
            seq = dc["seq"]
            need(seq in ref_by_seq, "ref_unavailable_at_D", f"seq={seq}")
            r = ref_by_seq[seq]
            need(dc["e_high_ms"] >= r["r_low_ms"], "impossible_backdated_E")
            need(dc["e_high_ms"] <= dc["d_low_ms"], "ref_after_D")

    return {
        "run": hdr["RUN"],
        "reason": seal["REASON"],
        "refs": ref_count,
        "slots": slot_count,
        "missed_slots": missed_slots,
        "hard_stop_slots": hs_slots,
        "brks": brk_count,
        "master_crc": seal["MASTER_CRC"],
    }


def make_sealed_stream(payloads_before_seal: list, seal_template: str) -> list:
    rc = 0
    for p in payloads_before_seal:
        rc = zlib.crc32((p + "\n").encode("utf-8"), rc)
    seal_p = seal_template.replace("{MCRC}", f"{rc & 0xFFFFFFFF:08X}")
    return [frame_v2(p) for p in payloads_before_seal + [seal_p]]


def build_valid_v2_stream() -> list:
    pre = [
        "TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=P01D_UNIT|EPOCH=2|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=4|HARD_STOP_MS=15000|START_HOST_MS=1000|HARD_END_MS=16000|COMMON_ISO=EXACT_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01D_UNIT|EPOCH=2|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
        "TYPE=REF|ROLE=R|RUN=P01D_UNIT|EPOCH=2|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01D_UNIT|EPOCH=2|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1000|ACTUAL_END_MS=1001|LATE_MS=0|STATUS=OK|REF_SEQ=1",
        "TYPE=REF|ROLE=R|RUN=P01D_UNIT|EPOCH=2|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1105|LOC_US=110000|HOST_A_MS=1106|PREV_POLL_HB_MS=1000|PREV_POLL_HA_MS=1001|POLL_GAP_LOW_MS=104|POLL_GAP_HIGH_MS=106|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723586877954731|ASK_U64=4657723916731443883|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1002",
        "TYPE=SLOT|ROLE=R|RUN=P01D_UNIT|EPOCH=2|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1105|ACTUAL_END_MS=1106|LATE_MS=5|STATUS=OK|REF_SEQ=2",
        "TYPE=SLOT|ROLE=R|RUN=P01D_UNIT|EPOCH=2|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1202|ACTUAL_END_MS=1203|LATE_MS=2|STATUS=AMBIGUOUS_REPEAT|REF_SEQ=0",
        "TYPE=SLOT|ROLE=R|RUN=P01D_UNIT|EPOCH=2|PROBE=4|SCHED_MS=1300|ACTUAL_MS=1304|ACTUAL_END_MS=1305|LATE_MS=4|STATUS=QUIET|REF_SEQ=0",
        "TYPE=BRK|ROLE=R|RUN=P01D_UNIT|EPOCH=2|BRK_ID=2|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
    ]
    seal = "TYPE=SEAL|ROLE=R|RUN=P01D_UNIT|EPOCH=2|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=2|REF_COUNT=2|SLOT_COUNT=4|OK_SLOTS=2|QUIET_SLOTS=1|MISSED_SLOTS=0|AMBIG_REPEATS=1|HARD_STOP_SLOTS=0|BRK_COUNT=2|HARD_END_MS=16000|STOP_HOST_MS=1320|MASTER_CRC={MCRC}"
    return make_sealed_stream(pre, seal)


def expect_reject(fn, code: str) -> None:
    try:
        fn()
    except DeltaError as exc:
        need(exc.code == code, "wrong_reject_code", f"{exc.code}!={code}")
        return
    raise DeltaError("negative_accepted", code)


def audit_archived_2c6fab5_red(archived_ref_path: Path, schema: dict) -> dict:
    """Prove stricter A0V2/F-02/F-04 rules reject archived 2c6fab5 A0V1 ref_stream.frm."""
    if not archived_ref_path.is_file():
        return {"checked": False, "note": "Archived 2c6fab5 ref_stream.frm not located at default sibling path"}
    raw_lines = archived_ref_path.read_text(encoding="utf-8").splitlines(keepends=True)
    # 1. Strict A0V2 rejects A0V1 framing outright
    expect_reject(lambda: validate_v2_stream(raw_lines, schema), "old_schema_v1")
    # 2. Check specific F-02 defects present in archived 2c6fab5 ref_stream.frm
    text = "".join(raw_lines)
    has_quant_16000 = "QUANT_US=16000" in text and "MIN_STEP_MS=0" in text
    has_nominal_first = "SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL" in text and "POLL_UNC_US=100000" in text
    need(has_quant_16000 and has_nominal_first, "archived_red_expected_defects_missing")
    return {
        "checked": True,
        "archived_sha256": hashlib.sha256(archived_ref_path.read_bytes().replace(b"\r\n", b"\n")).hexdigest(),
        "rejected_by_strict_a0v2_code": "old_schema_v1",
        "confirmed_archived_f02_defects": ["QUANT_US=16000_fallback_on_MIN_STEP_MS=0", "nominal_POLL_UNC_US=100000_on_SEQ=1"],
    }


def run_static_and_compile_audits() -> tuple:
    static_out = {}
    for name in MQL_FILES:
        b = (ROOT / name).read_bytes().replace(b"\r\n", b"\n")
        clean = strip_mql_comments(b.decode("utf-8"))
        hits = [lbl for pat, lbl in PROHIBITED_API_PATTERNS if re.search(pat, clean, flags=re.M)]
        need(not hits, "prohibited_api", f"{name}: {hits}")
        if name.endswith(".mq5"):
            need("#property service" in clean, "not_service", name)
        static_out[name] = {"bytes": len(b), "sha256": hashlib.sha256(b).hexdigest(), "prohibited_hits": 0}

    compile_out = {}
    for svc in SERVICES:
        cname = f"{svc}.compile.txt"
        b = (ROOT / cname).read_bytes().replace(b"\r\n", b"\n")
        t = b.decode("utf-8")
        need("Result: 0 errors, 0 warnings," in t, "compile_not_clean", cname)
        need("C:\\" not in t and "Users\\" not in t, "compile_path_leak", cname)
        compile_out[cname] = {"bytes": len(b), "sha256": hashlib.sha256(b).hexdigest(), "clean": True}
    return static_out, compile_out


def run_24_case_suite(schema: dict) -> list:
    good = build_valid_v2_stream()
    passed = []

    # 1. Valid complete A0V2 stream + prospective E before D
    r = validate_v2_stream(good, schema, [{"seq": 1, "e_low_ms": 1002, "e_high_ms": 1003, "d_low_ms": 1005, "d_high_ms": 1006}])
    need(r["refs"] == 2 and r["slots"] == 4 and r["reason"] == "COMPLETE", "case1_fail")
    passed.append("01_valid_complete_a0v2_and_prospective_E_before_D")

    # 2..14: Core framing, sequence, epoch, role, prospective, cache, bracket, hard-stop controls
    b2 = list(good); b2[2] = "@A0V2|TYPE=REF|ROLE=R|PARTIAL\n"
    expect_reject(lambda: validate_v2_stream(b2, schema), "truncated_frame")
    passed.append("02_reject_truncated_frame")

    b3 = list(good); b3[2] = b3[2].replace("VOL=10", "VOL=99")
    expect_reject(lambda: validate_v2_stream(b3, schema), "crc_mismatch")
    passed.append("03_reject_corrupted_crc")

    b4 = list(good); b4[2] = "@A0V9|TYPE=UNKNOWN|ROLE=R|CRC=00000000\n"
    expect_reject(lambda: validate_v2_stream(b4, schema), "unknown_schema_or_type")
    passed.append("04_reject_unknown_schema_or_type")

    b5 = list(good); b5[2] = frame_v2(good[2][6:].rsplit("|CRC=", 1)[0].replace("|ROLE=R|", "|ROLE=S|"))
    expect_reject(lambda: validate_v2_stream(b5, schema), "wrong_role")
    passed.append("05_reject_wrong_role")

    b6 = list(good); b6[4] = frame_v2(good[4][6:].rsplit("|CRC=", 1)[0].replace("|SEQ=2|", "|SEQ=1|"))
    expect_reject(lambda: validate_v2_stream(b6, schema), "duplicate_or_nonmonotonic_seq")
    passed.append("06_reject_duplicate_seq")

    b7 = list(good); b7[4] = frame_v2(good[4][6:].rsplit("|CRC=", 1)[0].replace("|SEQ=2|", "|SEQ=3|"))
    expect_reject(lambda: validate_v2_stream(b7, schema), "seq_gap")
    passed.append("07_reject_seq_gap")

    b8 = list(good); b8[4] = frame_v2(good[4][6:].rsplit("|CRC=", 1)[0].replace("|EPOCH=2|", "|EPOCH=1|"))
    expect_reject(lambda: validate_v2_stream(b8, schema), "stale_epoch")
    passed.append("08_reject_stale_epoch")

    expect_reject(lambda: validate_v2_stream(good, schema, [{"seq": 99, "e_low_ms": 1002, "e_high_ms": 1003, "d_low_ms": 1005, "d_high_ms": 1006}]), "ref_unavailable_at_D")
    passed.append("09_block_ref_unavailable_at_D")

    expect_reject(lambda: validate_v2_stream(good, schema, [{"seq": 1, "e_low_ms": 1010, "e_high_ms": 1011, "d_low_ms": 1005, "d_high_ms": 1006}]), "ref_after_D")
    passed.append("10_block_ref_arriving_after_D")

    expect_reject(lambda: validate_v2_stream(good, schema, [{"seq": 1, "e_low_ms": 990, "e_high_ms": 995, "d_low_ms": 1005, "d_high_ms": 1006}]), "impossible_backdated_E")
    passed.append("11_reject_backdated_E_before_R")

    b12 = list(good)
    p1 = good[2][6:].rsplit("|CRC=", 1)[0]
    p2_dup = p1.replace("|SEQ=1|", "|SEQ=2|").replace("HOST_B_MS=1000", "HOST_B_MS=1105").replace("LOC_US=5000", "LOC_US=110000").replace("HOST_A_MS=1001", "HOST_A_MS=1106").replace("PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR", "PREV_POLL_HB_MS=1000|PREV_POLL_HA_MS=1001|POLL_GAP_LOW_MS=104|POLL_GAP_HIGH_MS=106|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW")
    b12[4] = frame_v2(p2_dup)
    expect_reject(lambda: validate_v2_stream(b12, schema), "cache_renewal_rejected")
    passed.append("12_reject_cache_reread_timestamp_renewal")

    b13 = list(good); b13[2] = frame_v2(good[2][6:].rsplit("|CRC=", 1)[0].replace("HOST_A_MS=1001", "HOST_A_MS=999"))
    expect_reject(lambda: validate_v2_stream(b13, schema), "invalid_clock_bracket")
    passed.append("13_reject_inverted_clock_bracket")

    b14 = list(good); b14[7] = frame_v2(good[7][6:].rsplit("|CRC=", 1)[0].replace("PROBE=4", "PROBE=5"))
    expect_reject(lambda: validate_v2_stream(b14, schema), "hard_stop_exceeded")
    passed.append("14_reject_max_probes_exceeded")

    # 15. Claude F-04/F-07 counterexample: 13.9s late slot falsely marked OK
    b15 = list(good)
    b15[5] = frame_v2("TYPE=SLOT|ROLE=R|RUN=P01D_UNIT|EPOCH=2|PROBE=2|SCHED_MS=1100|ACTUAL_MS=15000|ACTUAL_END_MS=15001|LATE_MS=13900|STATUS=OK|REF_SEQ=2")
    expect_reject(lambda: validate_v2_stream(b15, schema), "missed_slot_disguised_as_ok")
    passed.append("15_reject_claude_13_9s_late_slot_falsely_ok")

    # 16. Claude F-02/F-07 counterexample: +1h clock discontinuity with CLOCK_OK=1
    b16 = list(good)
    b16[8] = frame_v2(good[8][6:].rsplit("|CRC=", 1)[0].replace("DIAG_DRIFT_US=0", "DIAG_DRIFT_US=3600000000"))
    expect_reject(lambda: validate_v2_stream(b16, schema), "clock_discontinuity")
    passed.append("16_reject_claude_1h_clock_drift")

    # 17. F-02: reject fabricated certified 16ms quantization bound
    b17 = list(good)
    b17[1] = frame_v2(good[1][6:].rsplit("|CRC=", 1)[0].replace("CERT_QUANT_US=UNBOUNDED", "CERT_QUANT_US=16000"))
    expect_reject(lambda: validate_v2_stream(b17, schema), "unverified_clock_bound_claimed")
    passed.append("17_reject_fabricated_16ms_certified_quant")

    # 18. F-02: reject first observation claiming OBSERVED_DETECTION_WINDOW without predecessor
    b18 = list(good)
    b18[2] = frame_v2(good[2][6:].rsplit("|CRC=", 1)[0].replace("POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR", "POLL_GAP_LOW_MS=100|POLL_GAP_HIGH_MS=100|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW"))
    expect_reject(lambda: validate_v2_stream(b18, schema), "first_obs_poll_gap_fabricated")
    passed.append("18_reject_first_obs_nominal_poll_gap")

    # 19. F-02: reject understated poll gap (nominal 100ms when actual gap was 106ms)
    b19 = list(good)
    b19[4] = frame_v2(good[4][6:].rsplit("|CRC=", 1)[0].replace("POLL_GAP_HIGH_MS=106", "POLL_GAP_HIGH_MS=100"))
    expect_reject(lambda: validate_v2_stream(b19, schema), "poll_gap_understated")
    passed.append("19_reject_understated_poll_gap")

    # 20. F-04: reject REASON=COMPLETE after CLOCK_OK=0
    b20_pre = [l[6:].rsplit("|CRC=", 1)[0] for l in good[:-1]]
    b20_pre[8] = b20_pre[8].replace("CLOCK_OK=1", "CLOCK_OK=0")
    b20 = make_sealed_stream(b20_pre, good[-1][6:].rsplit("|CRC=", 1)[0].rsplit("|MASTER_CRC=", 1)[0] + "|MASTER_CRC={MCRC}")
    expect_reject(lambda: validate_v2_stream(b20, schema), "complete_after_fault")
    passed.append("20_reject_complete_after_clock_fault")

    # 21. F-04: reject seal slot-partition mismatch
    b21_pre = [l[6:].rsplit("|CRC=", 1)[0] for l in good[:-1]]
    b21 = make_sealed_stream(b21_pre, good[-1][6:].rsplit("|CRC=", 1)[0].replace("OK_SLOTS=2", "OK_SLOTS=1").rsplit("|MASTER_CRC=", 1)[0] + "|MASTER_CRC={MCRC}")
    expect_reject(lambda: validate_v2_stream(b21, schema), "seal_slot_partition_mismatch")
    passed.append("21_reject_seal_slot_partition_mismatch")

    # 22. F-05: reject trailing bytes/data after SEAL
    b22 = list(good) + ["TRAILING_GARBAGE_AFTER_SEAL\n"]
    expect_reject(lambda: validate_v2_stream(b22, schema), "trailing_data_after_seal")
    passed.append("22_reject_trailing_bytes_after_seal")

    # 23. F-05: reject mutated consumed prefix (valid line CRC, breaks MASTER_CRC)
    b23 = list(good)
    b23[2] = frame_v2(good[2][6:].rsplit("|CRC=", 1)[0].replace("VOL=10", "VOL=99"))
    expect_reject(lambda: validate_v2_stream(b23, schema), "crc_mismatch")
    passed.append("23_reject_changed_consumed_prefix_via_master_crc")

    # 24. F-04/F-06: accept valid stream with MISSED slot + cooperative HARD_STOP
    pre24 = [
        "TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=P01D_HS_UNIT|EPOCH=3|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=3600|HARD_STOP_MS=350|START_HOST_MS=1000|HARD_END_MS=1350|COMMON_ISO=EXACT_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
        "TYPE=REF|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1000|ACTUAL_END_MS=1001|LATE_MS=0|STATUS=OK|REF_SEQ=1",
        "TYPE=SLOT|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1240|ACTUAL_END_MS=1241|LATE_MS=140|STATUS=MISSED|REF_SEQ=0",
        "TYPE=SLOT|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1355|ACTUAL_END_MS=1355|LATE_MS=155|STATUS=HARD_STOP|REF_SEQ=0",
        "TYPE=BRK|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|BRK_ID=2|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
    ]
    seal24 = "TYPE=SEAL|ROLE=R|RUN=P01D_HS_UNIT|EPOCH=3|REASON=HARD_STOP|FIRST_SEQ=1|LAST_SEQ=1|REF_COUNT=1|SLOT_COUNT=3|OK_SLOTS=1|QUIET_SLOTS=0|MISSED_SLOTS=1|AMBIG_REPEATS=0|HARD_STOP_SLOTS=1|BRK_COUNT=2|HARD_END_MS=1350|STOP_HOST_MS=1362|MASTER_CRC={MCRC}"
    s24 = make_sealed_stream(pre24, seal24)
    r24 = validate_v2_stream(s24, schema, allow_hard_stop=True)
    need(r24["reason"] == "HARD_STOP" and r24["missed_slots"] == 1 and r24["hard_stop_slots"] == 1, "case24_fail")
    passed.append("24_accept_valid_missed_slot_and_cooperative_hard_stop")

    # 25. F-02: CLOCK_INVALID rejected by default, accepted only with allow_clock_invalid=True
    b25_pre = [l[6:].rsplit("|CRC=", 1)[0] for l in good[:-1]]
    b25_pre[8] = b25_pre[8].replace("DIAG_DRIFT_US=0", "DIAG_DRIFT_US=3600000000").replace("CLOCK_OK=1", "CLOCK_OK=0")
    b25 = make_sealed_stream(
        b25_pre,
        good[-1][6:].rsplit("|CRC=", 1)[0].replace("REASON=COMPLETE", "REASON=CLOCK_INVALID").rsplit("|MASTER_CRC=", 1)[0] + "|MASTER_CRC={MCRC}",
    )
    expect_reject(lambda: validate_v2_stream(b25, schema), "clock_discontinuity")
    r25 = validate_v2_stream(b25, schema, allow_clock_invalid=True)
    need(r25["reason"] == "CLOCK_INVALID", "case25_fail")
    passed.append("25_reject_clock_invalid_by_default_and_audit_when_allowed")

    # 26. F-02/F-04: Non-zero QUIET/AMBIGUOUS_REPEAT (ACTUAL_MS, ACTUAL_END_MS) bracket propagates to next REF
    pre26 = [
        "TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=P01D_BRKPROP|EPOCH=4|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=3|HARD_STOP_MS=15000|START_HOST_MS=1000|HARD_END_MS=16000|COMMON_ISO=EXACT_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
        "TYPE=REF|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1000|ACTUAL_END_MS=1001|LATE_MS=0|STATUS=OK|REF_SEQ=1",
        "TYPE=SLOT|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1102|ACTUAL_END_MS=1118|LATE_MS=2|STATUS=QUIET|REF_SEQ=0",
        "TYPE=REF|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1205|LOC_US=210000|HOST_A_MS=1206|PREV_POLL_HB_MS=1102|PREV_POLL_HA_MS=1118|POLL_GAP_LOW_MS=87|POLL_GAP_HIGH_MS=104|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723586877954731|ASK_U64=4657723916731443883|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1002",
        "TYPE=SLOT|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1205|ACTUAL_END_MS=1206|LATE_MS=5|STATUS=OK|REF_SEQ=2",
        "TYPE=BRK|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|BRK_ID=2|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
    ]
    seal26 = "TYPE=SEAL|ROLE=R|RUN=P01D_BRKPROP|EPOCH=4|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=2|REF_COUNT=2|SLOT_COUNT=3|OK_SLOTS=2|QUIET_SLOTS=1|MISSED_SLOTS=0|AMBIG_REPEATS=0|HARD_STOP_SLOTS=0|BRK_COUNT=2|HARD_END_MS=16000|STOP_HOST_MS=1220|MASTER_CRC={MCRC}"
    s26 = make_sealed_stream(pre26, seal26)
    r26 = validate_v2_stream(s26, schema)
    need(r26["refs"] == 2 and r26["slots"] == 3, "case26_fail")
    passed.append("26_propagate_nonzero_quiet_slot_bracket_to_next_ref")

    return passed


def verify(archived_ref: Path) -> dict:
    schema_b = (ROOT / "a0_schema_v2.json").read_bytes().replace(b"\r\n", b"\n")
    schema = json.loads(schema_b)
    static_out, compile_out = run_static_and_compile_audits()
    arch_red = audit_archived_2c6fab5_red(archived_ref, schema)
    cases = run_24_case_suite(schema)

    man_ok = False
    man_path = ROOT / "manifest.json"
    if man_path.exists():
        man = json.loads(man_path.read_bytes().replace(b"\r\n", b"\n"))
        for fname, rec in man["files"].items():
            b = (ROOT / fname).read_bytes().replace(b"\r\n", b"\n")
            need(len(b) == rec["bytes"] and hashlib.sha256(b).hexdigest() == rec["sha256"], "manifest_drift", fname)
        man_ok = True

    return {
        "task_id": "EAX-AR03-F4-A0-P01-DELTA-01-AG-REFERENCE",
        "role": "Antigravity (Independent Reference Custodian R)",
        "findings_addressed": ["F-02", "F-04", "F-05", "F-06", "F-08"],
        "schema_version": schema["schema_version"],
        "schema_sha256": hashlib.sha256(schema_b).hexdigest(),
        "static_dependency_audit": static_out,
        "compile_audit": compile_out,
        "archived_2c6fab5_red_verification": arch_red,
        "v2_red_green_cases_passed": cases,
        "v2_red_green_case_count": len(cases),
        "manifest_verified": man_ok,
        "operational_clock_bound": "NOT_VERIFIED (CERT_QUANT_US=UNBOUNDED; no 16ms certification)",
        "native_offline_runtime_by_ag": "NOT_EXECUTED_BY_AG (handed off to Codex for CodexSandboxOffline native execution)",
        "live_broker_capture": "BLOCKED",
    }


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--archived-ref", default=str(ROOT.parent / "eax-ar03-fd04a-20270102" / "reports" / "ar03-p01" / "green" / "ref_stream.frm"))
    args = ap.parse_args()
    print(json.dumps(verify(Path(args.archived_ref)), indent=2))
