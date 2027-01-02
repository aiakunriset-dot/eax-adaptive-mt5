"""P01 bounded A0V2 offline comparator. Only normal, split and one-miss complete cases."""
import json
import re
import runpy
from pathlib import Path
from zlib import crc32

ROOT = Path(__file__).resolve().parent
AG = runpy.run_path(str(ROOT/"reference/verify_reference_delta_v2.py"))
V1 = runpy.run_path(str(ROOT.parent/"ar03-p01/verify_p01.py"))
need = V1["require"]
SCHEMA = json.loads((ROOT/"reference/a0_schema_v2.json").read_bytes())


def difference(first, second, error_ms):
    """Conditional per-endpoint absolute error. None means unbounded."""
    if error_ms is None:
        return None
    need(error_ms >= 0 and first[0] <= first[1] and second[0] <= second[1], "interval")
    return second[0]-first[1]-2*error_ms, second[1]-first[0]+2*error_ms


def legacy_checks(text, stream):
    """Supplement v1 only. No new acceptance of archived evidence."""
    rows = [dict(x.split("=") for x in V1["decode"](line).split("|"))
            for line in stream.splitlines(True)]
    for row in rows:
        if row["TYPE"] == "SLOT":
            need(int(row["LATE_MS"]) < 100, "missed")
    need(text is not None, "missing S")
    end = dict(x.split("=") for x in text.splitlines()[-1].split()[1:])
    need(int(end["start"]) < int(rows[2]["HOST_B_MS"]), "prestart")
    polls = []
    for line in text.splitlines():
        if line.startswith("BRK "):
            need(abs(int(re.search(r"drift=(-?\d+)", line)[1])) <= 5000000, "discontinuity")
        if line.startswith("POLL "):
            polls.append(int(re.search(r"bytes=(\d+)", line)[1]))
    # v1 never numbered reads. Only a pinned baseline can identify deleted idle polls.
    archived = ROOT.parent/"ar03-p01"/("restored" if "STEP " in text else "green")/"subject.txt"
    need(text.count("\nPOLL ") == archived.read_text().count("\nPOLL "), "polls")
    pos = fragments = 0
    for stop in polls:
        need(pos <= stop <= len(stream), "polls")
        while pos < stop:
            pos = min(pos+37, stop)
            fragments += stream[pos-1] != 10
    need(pos == len(stream) and fragments == int(end["fragments"]), "fragments")


def number(value):
    need(re.fullmatch(r"0|-?[1-9][0-9]{0,18}", value) and -(1<<63) <= int(value) < 1<<63, "number")
    return int(value)


def stop_evidence(raw, run, epoch, tag):
    rows, _, cutoff, cleanup = reference(raw, run, epoch, tag, "stop")
    return dict(reason="HARD_STOP", refs=len(rows[2:-3])//2, cleanup_after_cutoff_ms=cleanup-cutoff)


def reference(raw, run, epoch, tag, mode):
    stopped = mode == "stop"
    need(mode in ("normal", "missed", "split", "stop"), "unsupported case")
    need(0 < len(raw) <= 16384, "size")
    lines = raw.decode("ascii").splitlines(True)
    for line in lines:
        need(len(line) <= 768 and re.fullmatch(r"[!-~]+\n", line), "frame")
    try:
        AG["validate_v2_stream"](lines, SCHEMA, allow_hard_stop=stopped)
        rows = [AG["parse_v2_frame"](x)[1] for x in lines]
    except AG["DeltaError"] as exc:
        raise ValueError(exc.code) from exc
    symbolic = {"TYPE","SCHEMA","ROLE","MODE","RUN","SYM","COMMON_ISO","SRC","OBS_KIND",
                "CERT_QUANT_US","POLL_GAP_STATUS","STATUS","REASON","MASTER_CRC"}
    for row in rows:
        need(list(row) == SCHEMA["record_types"][row["TYPE"]]["required_fields"], "shape")
        for key, value in row.items():
            if key not in symbolic:
                number(value)
    hdr = rows[0]
    cadence = 250 if mode == "split" else 100
    start, cutoff = int(hdr["START_HOST_MS"]), int(hdr["HARD_END_MS"])
    need((hdr["RUN"], int(hdr["EPOCH"]), hdr["COMMON_ISO"]) == (run, epoch, tag), "identity")
    need(hdr["MODE"] == "SYNTH" and hdr["SYM"] == "EAX_SYN_A0_70102" and
         int(hdr["CADENCE_MS"]) == cadence and hdr["MAX_PROBES"] == ("3600" if stopped else "12") and
         hdr["HARD_STOP_MS"] == ("350" if stopped else "15000") and start > 0, "header")
    mid = None
    for i, brk in enumerate((rows[1], rows[-2]), 1):
        need(brk["TYPE"] == "BRK" and int(brk["BRK_ID"]) == i and brk["SPACED_N"] == "8"
             and brk["CLOCK_OK"] == "1" and 0 <= int(brk["REPEATS"]) <= 127
             and 0 <= int(brk["MIN_POS_STEP_MS"]) <= int(brk["MAX_POS_STEP_MS"]) <= 15000
             and 0 <= int(brk["MAX_SPAN_MS"]) <= 15000, "bracket")
        center = (int(brk["RAW_OFF_MIN_US"])+int(brk["RAW_OFF_MAX_US"]))//2
        need(int(brk["DIAG_DRIFT_US"]) == (0 if mid is None else center-mid), "drift")
        mid = center
    first_mid = (int(rows[1]["RAW_OFF_MIN_US"])+int(rows[1]["RAW_OFF_MAX_US"]))//2
    idx, last, count = 2, start, 0
    if stopped:
        need(len(rows) == 13 and rows[-1]["REASON"] == "HARD_STOP", "stop inventory")
    for probe in range(1, 5 if stopped else 13):
        status = {5:"AMBIGUOUS_REPEAT", 8:"QUIET"}.get(probe, "OK")
        if mode == "missed" and probe == 6:
            status = "MISSED"
        if status == "OK":
            count += 1
            need(idx < len(rows)-2 and rows[idx]["TYPE"] == "REF", "ref order")
            ref = rows[idx]
            need(ref["SRC"] == "SYNTH_POLL" and int(ref["SEQ"]) == count and
                 lines[idx][:-14].endswith(V1["synthetic"](probe)), "tuple")
            need(int(ref["LOC_US"]) >= 0 and all(
                abs(int(ref[k])*1000-int(ref["LOC_US"])-first_mid) <= 5000000
                for k in ("HOST_B_MS", "HOST_A_MS")), "R drift")
            idx += 1
        need(idx < len(rows)-2 and rows[idx]["TYPE"] == "SLOT", "slot order")
        slot = rows[idx]
        due = start+(probe-1)*cadence
        need(int(slot["SCHED_MS"]) == due and max(due,last) <= int(slot["ACTUAL_MS"])
             <= int(slot["ACTUAL_END_MS"]) < cutoff, "schedule")
        need(slot["STATUS"] == status and int(slot["REF_SEQ"]) == (count if status=="OK" else 0), "slot link")
        last = int(slot["ACTUAL_END_MS"])
        idx += 1
    stop = int(rows[-1]["STOP_HOST_MS"])
    if stopped:
        marker = rows[idx]
        need(marker["TYPE"] == "SLOT" and marker["STATUS"] == "HARD_STOP"
             and int(marker["SCHED_MS"]) == start+400 and
             cutoff <= int(marker["ACTUAL_MS"]) <= int(marker["ACTUAL_END_MS"]) <= stop, "stop timing")
        return rows, start, cutoff, stop
    need(idx == len(rows)-2 and last <= stop < cutoff, "seal time")
    return rows, start, cutoff, stop


def compare(raw, master, trace, run, epoch, tag, mode):
    need(mode != "stop", "stop is never complete")
    need(raw == master, "master")
    need(re.fullmatch("P01D_[0-9A-F]{32}", run) and 0 < epoch <= 2147483647
         and re.fullmatch("EXACT_[0-9A-F]{8}", tag), "launcher")
    rows, start, cutoff, stop = reference(raw, run, epoch, tag, mode)
    need(0 < len(trace) <= 1048576, "trace size")
    events = iter(trace.splitlines(True))
    prefix = f"|ROLE=S|RUN={run}|EPOCH={epoch}|"

    def take(kind, keys):
        line = next(events, b"")
        need(20 < len(line) <= 768 and re.fullmatch(b"[!-~]+\n", line), "missing "+kind)
        body = line[6:-14].decode("ascii")
        head = "TYPE="+kind+prefix
        need(AG["frame_v2"](body).encode() == line and body.startswith(head), "order "+kind)
        tokens = body[len(head):].split("|")
        need([t.partition("=")[0] for t in tokens] == keys.split(), "fields "+kind)
        return [v if k in ("COMMON_ISO","PREFIX") else number(v)
                for k, v in (t.split("=", 1) for t in tokens)]

    began, limit, common = take("START", "HOST LIMIT COMMON_ISO")
    need(common == tag and 0 < began < start and began+15000 == limit, "S start")
    host, local, offset = began, -1, None

    def tick(b, l, a):
        nonlocal host, local, offset
        need(host <= b <= a < limit and local < l, "S clock")
        if offset is None:
            offset = b*1000-l
        need(max(abs(t*1000-l-offset) for t in (b,a)) <= 5000000, "S drift")
        host, local = a, l

    for j in range(8):
        i, b, l, a = take("STEP", "I B L A")
        need(i == j, "step index")
        tick(b, l, a)
    gate, = take("GATE", "HOST")
    need(host <= gate < start, "gate")
    host = gate
    pos = n = frames = parts = refs = 0
    split_seen = False
    while pos < len(raw):
        n += 1
        index, h, size, digest = take("READ", "N HOST BYTES PREFIX")
        need(n <= 2048 and index == n and host <= h < limit and pos <= size <= len(raw), "read")
        chunk = raw[:size]
        need(digest == f"{crc32(chunk):08X}", "prefix")
        host, pos = h, size
        whole, tail = chunk.count(b"\n"), len(chunk.split(b"\n")[-1])
        parts += int(tail > 0)
        if tail and whole < len(rows) and rows[whole]["TYPE"] == "REF" and rows[whole]["SEQ"] == "3":
            split_seen = True
        for row in rows[frames:whole]:
            kind = row["TYPE"]
            if kind == "HDR":
                need(start <= h, "future header")
            elif kind == "SLOT":
                need(int(row["ACTUAL_END_MS"]) <= h, "future slot")
            elif kind == "SEAL":
                need(stop <= h, "future seal")
            elif kind == "REF":
                refs += 1
                need(int(row["HOST_A_MS"]) <= h, "future REF")
                for event in ("E","COMMIT","D"):
                    seq, when, micros, flag = take(event, "SEQ HOST LOCAL ELIGIBLE")
                    need(seq == refs and flag == 0 and when < cutoff, "receipt")
                    tick(when, micros, when)
        frames = whole
        j, total, partial, polled = take("POLL", "N FRAMES TAIL HOST")
        need((j,total,partial) == (n,frames,tail) and host <= polled < limit, "poll")
        host = polled
    ended, *summary = take("END", "HOST READS FRAMES REFS SLOTS FRAGMENTS ELIGIBLE")
    need(host <= ended < limit and summary == [n,frames,refs,12,parts,0] and
         next(events,None) is None, "summary")
    need(mode != "split" or split_seen, "no staged split")
    return dict(frames=frames, slots=12, receipts=refs, reads=n, fragments=parts, eligibility=0)
