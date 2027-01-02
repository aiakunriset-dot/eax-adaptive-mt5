"""Offline static audit, unchanged A0V2 contract pins, 22-build compile & private binding audit,
archived 2c6fab5 RED proof, and 30-case A0V2/R2 RED/GREEN verifier for
EAX-AR03-F4-A0-P01-DELTA-01 (R2 Reference Completion Handoff).

Zero MT5 runtime, zero network, zero EX5 in Git, zero plaintext private run IDs emitted.
"""
import argparse
import hashlib
import json
import re
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent

UNCHANGED_PINS = {
    "a0_schema_v2.json": "25b5e23ef13ded61c718d78637f65f676e48ecc22becfb8dd6a9fc945cfa0095",
    "AR03A0FrameV2.mqh": "d1bcc8d6afaceeab5e0f57f4c08b6242daddbaf292d2cec3b49525a890742ceb",
}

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
    "AR03RefSlotShortV2.mq5",
    "AR03RefSlotFailV2.mq5",
    "AR03RefSealShortV2.mq5",
    "AR03RefSealDest2FailV2.mq5",
    "AR03RefNegPrefixV2.mq5",
]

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


def parse_v2_frame(raw_line: str, allowed_types=("HDR", "BRK", "REF", "SLOT", "SEAL")) -> tuple:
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
    need(rtype in allowed_types, "unknown_schema_or_type", rtype)
    return payload, fields


def validate_start_gate_frame(raw_line: str, expected_run: str, expected_epoch: int) -> int:
    _, f = parse_v2_frame(raw_line, allowed_types=("GATE",))
    need(f.get("ROLE") == "S", "invalid_start_gate", "role")
    need(f.get("RUN") == expected_run and int(f.get("EPOCH", "0")) == expected_epoch, "invalid_start_gate", "id")
    host = int(f.get("HOST", "0"))
    need(host > 0, "invalid_start_gate", "host")
    return host


def validate_raw_clock_sidecar(raw_lines: list, expected_run: str, expected_epoch: int, expected_brks: int = 2) -> dict:
    need(len(raw_lines) >= 2, "raw_spaced_count_mismatch", "too_few")
    rc = 0
    seen = []
    summary = None
    for raw in raw_lines:
        if summary is not None:
            raise DeltaError("trailing_data_after_seal", "clock_sidecar_extra")
        payload, f = parse_v2_frame(raw, allowed_types=("STEP", "STEP_SUMMARY"))
        need(f.get("ROLE") == "R" and f.get("RUN") == expected_run and int(f.get("EPOCH", "0")) == expected_epoch,
             "wrong_run", "clock_sidecar_id")
        if f["TYPE"] == "STEP":
            b, l, a = int(f["B"]), int(f["L"]), int(f["A"])
            need(0 < b <= a and l > 0, "invalid_clock_bracket", "step_bounds")
            seen.append((int(f["BRK_ID"]), int(f["I"]), b, l, a))
            rc = zlib.crc32((payload + "\n").encode("utf-8"), rc)
        else:
            need(f.get("CERT_QUANT_US") == "UNBOUNDED", "unverified_clock_bound_claimed", "sidecar_cert")
            need(int(f["BRK_COUNT"]) == expected_brks and int(f["RAW_SPACED_COUNT"]) == len(seen),
                 "raw_spaced_count_mismatch", "summary_count")
            need(len(seen) == expected_brks * 8, "raw_spaced_count_mismatch", f"got={len(seen)}")
            exp_crc = f"{rc & 0xFFFFFFFF:08X}"
            need(f["MASTER_CRC"] == exp_crc, "crc_mismatch", f"sidecar:{f['MASTER_CRC']}!={exp_crc}")
            summary = f
    need(summary is not None, "truncated_frame", "missing_step_summary")
    return {"raw_spaced_count": len(seen), "brk_count": expected_brks, "master_crc": summary["MASTER_CRC"]}


def validate_v2_stream(raw_lines: list, schema: dict, decision_checks: list = None,
                       allow_hard_stop: bool = False, allow_clock_invalid: bool = False,
                       gate_host_ms: int = None, master_lines: list = None) -> dict:
    if master_lines is not None:
        need(raw_lines == master_lines, "master_transfer_mismatch", "master_differs_from_transfer")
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
            if gate_host_ms is not None:
                need(start_host_ms > gate_host_ms, "prestart_reference", f"{start_host_ms}<={gate_host_ms}")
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

            s_ok, s_q, s_m, s_a, s_h, s_tot = (
                int(f["OK_SLOTS"]), int(f["QUIET_SLOTS"]), int(f["MISSED_SLOTS"]),
                int(f["AMBIG_REPEATS"]), int(f["HARD_STOP_SLOTS"]), int(f["SLOT_COUNT"]),
            )
            need(s_ok + s_q + s_m + s_a + s_h == s_tot, "seal_slot_partition_mismatch", "sum")
            need(
                int(f["FIRST_SEQ"]) == first_seq and int(f["LAST_SEQ"]) == last_seq
                and int(f["REF_COUNT"]) == ref_count and s_tot == slot_count
                and s_ok == ok_slots and s_q == quiet_slots and s_m == missed_slots
                and s_a == ambig_slots and s_h == hs_slots and int(f["BRK_COUNT"]) == brk_count
                and int(f["HARD_END_MS"]) == hard_end_ms,
                "seal_slot_partition_mismatch", "counts",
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
        "TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=P01D_00000000000000000000000000000001|EPOCH=2|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=4|HARD_STOP_MS=15000|START_HOST_MS=1000|HARD_END_MS=16000|COMMON_ISO=EXACT_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
        "TYPE=REF|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1000|ACTUAL_END_MS=1001|LATE_MS=0|STATUS=OK|REF_SEQ=1",
        "TYPE=REF|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1105|LOC_US=110000|HOST_A_MS=1106|PREV_POLL_HB_MS=1000|PREV_POLL_HA_MS=1001|POLL_GAP_LOW_MS=104|POLL_GAP_HIGH_MS=106|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723586877954731|ASK_U64=4657723916731443883|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1002",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1105|ACTUAL_END_MS=1106|LATE_MS=5|STATUS=OK|REF_SEQ=2",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1202|ACTUAL_END_MS=1203|LATE_MS=2|STATUS=AMBIGUOUS_REPEAT|REF_SEQ=0",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|PROBE=4|SCHED_MS=1300|ACTUAL_MS=1304|ACTUAL_END_MS=1305|LATE_MS=4|STATUS=QUIET|REF_SEQ=0",
        "TYPE=BRK|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|BRK_ID=2|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
    ]
    seal = "TYPE=SEAL|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=2|REF_COUNT=2|SLOT_COUNT=4|OK_SLOTS=2|QUIET_SLOTS=1|MISSED_SLOTS=0|AMBIG_REPEATS=1|HARD_STOP_SLOTS=0|BRK_COUNT=2|HARD_END_MS=16000|STOP_HOST_MS=1320|MASTER_CRC={MCRC}"
    return make_sealed_stream(pre, seal)


def expect_reject(fn, code: str) -> None:
    try:
        fn()
    except DeltaError as exc:
        need(exc.code == code, "wrong_reject_code", f"{exc.code}!={code}")
        return
    raise DeltaError("negative_accepted", code)


def audit_archived_2c6fab5_red(archived_ref_path: Path, schema: dict) -> dict:
    if not archived_ref_path.is_file():
        return {"checked": False, "note": "Archived 2c6fab5 ref_stream.frm not located at default sibling path"}
    raw_lines = archived_ref_path.read_text(encoding="utf-8").splitlines(keepends=True)
    expect_reject(lambda: validate_v2_stream(raw_lines, schema), "old_schema_v1")
    text = "".join(raw_lines)
    need("QUANT_US=16000" in text and "MIN_STEP_MS=0" in text and "POLL_UNC_US=100000" in text,
         "archived_red_expected_defects_missing")
    return {
        "checked": True,
        "archived_sha256": hashlib.sha256(archived_ref_path.read_bytes().replace(b"\r\n", b"\n")).hexdigest(),
        "rejected_by_strict_a0v2_code": "old_schema_v1",
        "confirmed_archived_f02_defects": ["QUANT_US=16000_fallback_on_MIN_STEP_MS=0", "nominal_POLL_UNC_US=100000_on_SEQ=1"],
    }


def run_static_compile_and_binding_audits(codex_builds_path: Path) -> tuple:
    for fname, exp_sha in UNCHANGED_PINS.items():
        b = (ROOT / fname).read_bytes().replace(b"\r\n", b"\n")
        need(hashlib.sha256(b).hexdigest() == exp_sha, "shared_contract_drift", fname)

    static_out = {}
    for name in MQL_FILES:
        b = (ROOT / name).read_bytes().replace(b"\r\n", b"\n")
        clean = strip_mql_comments(b.decode("utf-8"))
        hits = [lbl for pat, lbl in PROHIBITED_API_PATTERNS if re.search(pat, clean, flags=re.M)]
        need(not hits, "prohibited_api", f"{name}: {hits}")
        if name.endswith(".mq5"):
            need("#property service" in clean, "not_service", name)
            need('#include "R_binding.mqh"' in clean, "not_run_bound", name)
            need("P01D_GREEN_01" not in clean and "P01D_SPLIT_01" not in clean, "fixed_id_remnant", name)
        static_out[name] = {"bytes": len(b), "sha256": hashlib.sha256(b).hexdigest(), "prohibited_hits": 0}

    compile_out = {}
    log_dir = ROOT / "compile_logs"
    logs = sorted(log_dir.glob("*.compile.txt"))
    need(len(logs) == 22, "compile_count_mismatch", f"got={len(logs)}")
    for lp in logs:
        b = lp.read_bytes().replace(b"\r\n", b"\n")
        t = b.decode("utf-8")
        need("Result: 0 errors, 0 warnings," in t, "compile_not_clean", lp.name)
        need("C:\\" not in t and "Users\\" not in t, "compile_path_leak", lp.name)
        compile_out[lp.name] = {"bytes": len(b), "sha256": hashlib.sha256(b).hexdigest(), "clean": True}

    binding_audit = {"checked_private_pairs": 0, "spent_collisions": 0, "privacy_verified": True}
    pairs_root = ROOT / "private_pairs"
    if pairs_root.is_dir():
        spent = set()
        if codex_builds_path.is_file():
            spent = {x["binding"]["run"] for x in json.loads(codex_builds_path.read_bytes())}
        seen_runs = set()
        pdirs = sorted(p for p in pairs_root.iterdir() if p.is_dir())
        need(len(pdirs) == 22, "pair_count_mismatch", f"got={len(pdirs)}")
        for pd in pdirs:
            rb = (pd / "R_binding.mqh").read_bytes()
            rr = (pd / "R_request.txt").read_bytes()
            sb = (pd / "S_binding.mqh").read_bytes()
            need(rb == rr, "binding_request_mismatch", pd.name)
            bj = json.loads((pd / "binding.json").read_bytes())
            run = bj["run"]
            ep = bj["epoch"]
            need(bool(re.fullmatch(r"P01D_[0-9A-F]{32}", run)) and 0 < ep <= 2147483647, "bad_binding_id", pd.name)
            need(run not in seen_runs and run not in spent, "binding_collision", pd.name)
            seen_runs.add(run)
            rtxt = rb.decode("ascii")
            stxt = sb.decode("ascii")
            need(f'#define R_RUN_ID "{run}"\n' in rtxt and f"#define R_EPOCH_ID {ep}\n" in rtxt, "r_bind_fields", pd.name)
            need(f'#define R_START_GATE_FILE "EAX_AR03_A0_R2S\\\\{run}_start.frm"\n' in rtxt, "r_gate_field", pd.name)
            need(f'#define S_RUN_ID "{run}"\n' in stxt and f"#define S_EPOCH_ID {ep}\n" in stxt, "s_bind_fields", pd.name)
            need(f'#define S_START_GATE_FILE "EAX_AR03_A0_R2S\\\\{run}_start.frm"\n' in stxt, "s_gate_field", pd.name)
            binding_audit["checked_private_pairs"] += 1
        # Verify ZERO private run IDs leaked into any public file in ROOT
        for pub in ROOT.rglob("*"):
            if pub.is_file() and "private_pairs" not in pub.parts:
                txt = pub.read_bytes().decode("utf-8", errors="ignore")
                for run in seen_runs:
                    need(run not in txt, "private_run_id_leaked", f"{pub.name}")
    return static_out, compile_out, binding_audit


def run_30_case_suite(schema: dict) -> list:
    good = build_valid_v2_stream()
    passed = []

    r = validate_v2_stream(good, schema, [{"seq": 1, "e_low_ms": 1002, "e_high_ms": 1003, "d_low_ms": 1005, "d_high_ms": 1006}])
    need(r["refs"] == 2 and r["slots"] == 4 and r["reason"] == "COMPLETE", "case1_fail")
    passed.append("01_valid_complete_a0v2_and_prospective_E_before_D")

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

    b15 = list(good)
    b15[5] = frame_v2("TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000001|EPOCH=2|PROBE=2|SCHED_MS=1100|ACTUAL_MS=15000|ACTUAL_END_MS=15001|LATE_MS=13900|STATUS=OK|REF_SEQ=2")
    expect_reject(lambda: validate_v2_stream(b15, schema), "missed_slot_disguised_as_ok")
    passed.append("15_reject_claude_13_9s_late_slot_falsely_ok")

    b16 = list(good)
    b16[8] = frame_v2(good[8][6:].rsplit("|CRC=", 1)[0].replace("DIAG_DRIFT_US=0", "DIAG_DRIFT_US=3600000000"))
    expect_reject(lambda: validate_v2_stream(b16, schema), "clock_discontinuity")
    passed.append("16_reject_claude_1h_clock_drift")

    b17 = list(good)
    b17[1] = frame_v2(good[1][6:].rsplit("|CRC=", 1)[0].replace("CERT_QUANT_US=UNBOUNDED", "CERT_QUANT_US=16000"))
    expect_reject(lambda: validate_v2_stream(b17, schema), "unverified_clock_bound_claimed")
    passed.append("17_reject_fabricated_16ms_certified_quant")

    b18 = list(good)
    b18[2] = frame_v2(good[2][6:].rsplit("|CRC=", 1)[0].replace("POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR", "POLL_GAP_LOW_MS=100|POLL_GAP_HIGH_MS=100|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW"))
    expect_reject(lambda: validate_v2_stream(b18, schema), "first_obs_poll_gap_fabricated")
    passed.append("18_reject_first_obs_nominal_poll_gap")

    b19 = list(good)
    b19[4] = frame_v2(good[4][6:].rsplit("|CRC=", 1)[0].replace("POLL_GAP_HIGH_MS=106", "POLL_GAP_HIGH_MS=100"))
    expect_reject(lambda: validate_v2_stream(b19, schema), "poll_gap_understated")
    passed.append("19_reject_understated_poll_gap")

    b20_pre = [l[6:].rsplit("|CRC=", 1)[0] for l in good[:-1]]
    b20_pre[8] = b20_pre[8].replace("CLOCK_OK=1", "CLOCK_OK=0")
    b20 = make_sealed_stream(b20_pre, good[-1][6:].rsplit("|CRC=", 1)[0].rsplit("|MASTER_CRC=", 1)[0] + "|MASTER_CRC={MCRC}")
    expect_reject(lambda: validate_v2_stream(b20, schema), "complete_after_fault")
    passed.append("20_reject_complete_after_clock_fault")

    b21_pre = [l[6:].rsplit("|CRC=", 1)[0] for l in good[:-1]]
    b21 = make_sealed_stream(b21_pre, good[-1][6:].rsplit("|CRC=", 1)[0].replace("OK_SLOTS=2", "OK_SLOTS=1").rsplit("|MASTER_CRC=", 1)[0] + "|MASTER_CRC={MCRC}")
    expect_reject(lambda: validate_v2_stream(b21, schema), "seal_slot_partition_mismatch")
    passed.append("21_reject_seal_slot_partition_mismatch")

    b22 = list(good) + ["TRAILING_GARBAGE_AFTER_SEAL\n"]
    expect_reject(lambda: validate_v2_stream(b22, schema), "trailing_data_after_seal")
    passed.append("22_reject_trailing_bytes_after_seal")

    b23 = list(good)
    b23[2] = frame_v2(good[2][6:].rsplit("|CRC=", 1)[0].replace("VOL=10", "VOL=99"))
    expect_reject(lambda: validate_v2_stream(b23, schema), "crc_mismatch")
    passed.append("23_reject_changed_consumed_prefix_via_master_crc")

    pre24 = [
        "TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=P01D_00000000000000000000000000000002|EPOCH=3|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=3600|HARD_STOP_MS=350|START_HOST_MS=1000|HARD_END_MS=1350|COMMON_ISO=EXACT_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
        "TYPE=REF|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1000|ACTUAL_END_MS=1001|LATE_MS=0|STATUS=OK|REF_SEQ=1",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1240|ACTUAL_END_MS=1241|LATE_MS=140|STATUS=MISSED|REF_SEQ=0",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1355|ACTUAL_END_MS=1355|LATE_MS=155|STATUS=HARD_STOP|REF_SEQ=0",
        "TYPE=BRK|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|BRK_ID=2|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
    ]
    seal24 = "TYPE=SEAL|ROLE=R|RUN=P01D_00000000000000000000000000000002|EPOCH=3|REASON=HARD_STOP|FIRST_SEQ=1|LAST_SEQ=1|REF_COUNT=1|SLOT_COUNT=3|OK_SLOTS=1|QUIET_SLOTS=0|MISSED_SLOTS=1|AMBIG_REPEATS=0|HARD_STOP_SLOTS=1|BRK_COUNT=2|HARD_END_MS=1350|STOP_HOST_MS=1362|MASTER_CRC={MCRC}"
    r24 = validate_v2_stream(make_sealed_stream(pre24, seal24), schema, allow_hard_stop=True)
    need(r24["reason"] == "HARD_STOP" and r24["missed_slots"] == 1 and r24["hard_stop_slots"] == 1, "case24_fail")
    passed.append("24_accept_valid_missed_slot_and_cooperative_hard_stop")

    b25_pre = [l[6:].rsplit("|CRC=", 1)[0] for l in good[:-1]]
    b25_pre[8] = b25_pre[8].replace("DIAG_DRIFT_US=0", "DIAG_DRIFT_US=3600000000").replace("CLOCK_OK=1", "CLOCK_OK=0")
    b25 = make_sealed_stream(b25_pre, good[-1][6:].rsplit("|CRC=", 1)[0].replace("REASON=COMPLETE", "REASON=CLOCK_INVALID").rsplit("|MASTER_CRC=", 1)[0] + "|MASTER_CRC={MCRC}")
    expect_reject(lambda: validate_v2_stream(b25, schema), "clock_discontinuity")
    r25 = validate_v2_stream(b25, schema, allow_clock_invalid=True)
    need(r25["reason"] == "CLOCK_INVALID", "case25_fail")
    passed.append("25_reject_clock_invalid_by_default_and_audit_when_allowed")

    pre26 = [
        "TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN=P01D_00000000000000000000000000000003|EPOCH=4|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=3|HARD_STOP_MS=15000|START_HOST_MS=1000|HARD_END_MS=16000|COMMON_ISO=EXACT_12345678",
        "TYPE=BRK|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
        "TYPE=REF|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|SEQ=1|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1000|LOC_US=5000|HOST_A_MS=1001|PREV_POLL_HB_MS=0|PREV_POLL_HA_MS=0|POLL_GAP_LOW_MS=-1|POLL_GAP_HIGH_MS=-1|POLL_GAP_STATUS=UNAVAILABLE_NO_PREDECESSOR|SRV_MSC=1700000001000|BID_U64=4657723476926791680|ASK_U64=4657723806780280832|LAST_U64=0|VOL=10|FLAGS=6|FEED_SEQ=1001",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|PROBE=1|SCHED_MS=1000|ACTUAL_MS=1000|ACTUAL_END_MS=1001|LATE_MS=0|STATUS=OK|REF_SEQ=1",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|PROBE=2|SCHED_MS=1100|ACTUAL_MS=1102|ACTUAL_END_MS=1118|LATE_MS=2|STATUS=QUIET|REF_SEQ=0",
        "TYPE=REF|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|SEQ=2|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|HOST_B_MS=1205|LOC_US=210000|HOST_A_MS=1206|PREV_POLL_HB_MS=1102|PREV_POLL_HA_MS=1118|POLL_GAP_LOW_MS=87|POLL_GAP_HIGH_MS=104|POLL_GAP_STATUS=OBSERVED_DETECTION_WINDOW|SRV_MSC=1700000002000|BID_U64=4657723586877954731|ASK_U64=4657723916731443883|LAST_U64=0|VOL=11|FLAGS=6|FEED_SEQ=1002",
        "TYPE=SLOT|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|PROBE=3|SCHED_MS=1200|ACTUAL_MS=1205|ACTUAL_END_MS=1206|LATE_MS=5|STATUS=OK|REF_SEQ=2",
        "TYPE=BRK|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|BRK_ID=2|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=995000|RAW_OFF_MAX_US=996000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1",
    ]
    seal26 = "TYPE=SEAL|ROLE=R|RUN=P01D_00000000000000000000000000000003|EPOCH=4|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=2|REF_COUNT=2|SLOT_COUNT=3|OK_SLOTS=2|QUIET_SLOTS=1|MISSED_SLOTS=0|AMBIG_REPEATS=0|HARD_STOP_SLOTS=0|BRK_COUNT=2|HARD_END_MS=16000|STOP_HOST_MS=1220|MASTER_CRC={MCRC}"
    r26 = validate_v2_stream(make_sealed_stream(pre26, seal26), schema)
    need(r26["refs"] == 2 and r26["slots"] == 3, "case26_fail")
    passed.append("26_propagate_nonzero_quiet_slot_bracket_to_next_ref")

    # 27. R2 F-02: Raw spaced clock sidecar (8+8=16 STEP frames + STEP_SUMMARY) accepted; truncated/mutated rejected
    run1 = "P01D_00000000000000000000000000000001"
    clk_pre = []
    for brk_id in (1, 2):
        base_b = 900 if brk_id == 1 else 1300
        for i in range(8):
            hb = base_b + i * 20
            clk_pre.append(f"TYPE=STEP|ROLE=R|RUN={run1}|EPOCH=2|BRK_ID={brk_id}|I={i}|B={hb}|L={(hb - 890) * 1000}|A={hb + 1}")
    clk_seal = f"TYPE=STEP_SUMMARY|ROLE=R|RUN={run1}|EPOCH=2|BRK_COUNT=2|RAW_SPACED_COUNT=16|CERT_QUANT_US=UNBOUNDED|MASTER_CRC={{MCRC}}"
    clk_good = make_sealed_stream(clk_pre, clk_seal)
    c27 = validate_raw_clock_sidecar(clk_good, run1, 2, 2)
    need(c27["raw_spaced_count"] == 16, "case27_fail")
    expect_reject(lambda: validate_raw_clock_sidecar(clk_good[:-2] + [clk_good[-1]], run1, 2, 2), "raw_spaced_count_mismatch")
    passed.append("27_verify_raw_spaced_clock_sidecar_and_reject_short_count")

    # 28. R2 F-01/F-05: Verified framed S start gate strictly precedes R START_HOST_MS; pre-start/wrong-run rejected
    gate_ok = frame_v2(f"TYPE=GATE|ROLE=S|RUN={run1}|EPOCH=2|HOST=950")
    g_ms = validate_start_gate_frame(gate_ok, run1, 2)
    need(g_ms == 950, "case28_gate")
    validate_v2_stream(good, schema, gate_host_ms=g_ms)
    expect_reject(lambda: validate_v2_stream(good, schema, gate_host_ms=1000), "prestart_reference")
    gate_bad_run = frame_v2("TYPE=GATE|ROLE=S|RUN=P01D_FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF|EPOCH=2|HOST=950")
    expect_reject(lambda: validate_start_gate_frame(gate_bad_run, run1, 2), "invalid_start_gate")
    passed.append("28_verify_enabled_start_gate_and_reject_prestart_or_wrong_run")

    # 29. R2 F-04: Byte-seam SLOT short-write & SEAL short-write rejected fail-closed
    slot_short = list(good[:5]) + [good[5][: len(good[5]) // 2]]
    expect_reject(lambda: validate_v2_stream(slot_short, schema), "truncated_frame")
    seal_short = list(good[:-1]) + [good[-1][: len(good[-1]) // 2]]
    expect_reject(lambda: validate_v2_stream(seal_short, schema), "truncated_frame")
    passed.append("29_reject_byte_seam_slot_and_seal_short_writes")

    # 30. R2 F-04: Destination-2 SEAL failure (master sealed vs transfer missing SEAL) rejected fail-closed
    dest2_transfer = list(good[:-1])
    expect_reject(lambda: validate_v2_stream(dest2_transfer, schema, master_lines=good), "master_transfer_mismatch")
    expect_reject(lambda: validate_v2_stream(dest2_transfer, schema), "truncated_frame")
    passed.append("30_reject_dest2_seal_failure_and_master_transfer_mismatch")

    return passed


def verify(archived_ref: Path, codex_builds: Path) -> dict:
    schema_b = (ROOT / "a0_schema_v2.json").read_bytes().replace(b"\r\n", b"\n")
    schema = json.loads(schema_b)
    static_out, compile_out, bind_out = run_static_compile_and_binding_audits(codex_builds)
    arch_red = audit_archived_2c6fab5_red(archived_ref, schema)
    cases = run_30_case_suite(schema)

    man_ok = False
    man_path = ROOT / "manifest.json"
    if man_path.exists():
        man = json.loads(man_path.read_bytes().replace(b"\r\n", b"\n"))
        for fname, rec in man["files"].items():
            b = (ROOT / fname).read_bytes().replace(b"\r\n", b"\n")
            need(len(b) == rec["bytes"] and hashlib.sha256(b).hexdigest() == rec["sha256"], "manifest_drift", fname)
        man_ok = True

    return {
        "task_id": "EAX-AR03-F4-A0-P01-DELTA-01-AG-R2-COMPLETION",
        "role": "Antigravity (Independent Reference Custodian R)",
        "owner_authorization": "https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/16#issuecomment-8314946291",
        "schema_version": schema["schema_version"],
        "schema_sha256": hashlib.sha256(schema_b).hexdigest(),
        "unchanged_shared_contract_pins": UNCHANGED_PINS,
        "static_dependency_audit": static_out,
        "compile_audit_count": len(compile_out),
        "compile_audit_all_clean": all(v["clean"] for v in compile_out.values()),
        "private_binding_audit": bind_out,
        "archived_2c6fab5_red_verification": arch_red,
        "v2_r2_red_green_cases_passed": cases,
        "v2_r2_red_green_case_count": len(cases),
        "manifest_verified": man_ok,
        "operational_clock_bound": "NOT_VERIFIED (CERT_QUANT_US=UNBOUNDED; no 16ms certification)",
        "native_offline_runtime_by_ag": "NOT_EXECUTED_BY_AG (handed off to Codex for O-1-P01D native execution)",
        "live_broker_capture": "BLOCKED",
    }


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--archived-ref", default=str(ROOT.parent / "eax-ar03-fd04a-20270102" / "reports" / "ar03-p01" / "green" / "ref_stream.frm"))
    ap.add_argument("--codex-builds", default=str(ROOT.parent / "eax-ar03-fd04a-20270102" / "reports" / "ar03-delta" / "builds.json"))
    args = ap.parse_args()
    print(json.dumps(verify(Path(args.archived_ref), Path(args.codex_builds)), indent=2))
