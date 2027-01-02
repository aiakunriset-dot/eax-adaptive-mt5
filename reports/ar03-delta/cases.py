"""Synthetic-only scenarios. No native observations or durability claims."""
import runpy
from pathlib import Path
from zlib import crc32

ROOT = Path(__file__).resolve().parent
V1 = runpy.run_path(str(ROOT.parent/"ar03-p01/verify_p01.py"))
AG = runpy.run_path(str(ROOT/"reference/verify_reference_delta_v2.py"))
RUN = "P01D_0123456789ABCDEF0123456789ABCDEF"
TAG = "EXACT_01234567"
RID = f"|ROLE=R|RUN={RUN}|EPOCH=17"
SID = f"|ROLE=S|RUN={RUN}|EPOCH=17"


def seal(rows):
    return "".join(AG["make_sealed_stream"](rows[:-1], rows[-1])).encode()


def journal(rows):
    return "".join(AG["frame_v2"](row) for row in rows).encode()


def fixture(miss=False, split=False):
    cadence = 250 if split else 100
    r = [f"TYPE=HDR|SCHEMA=A0V2|ROLE=R|MODE=SYNTH|RUN={RUN}|EPOCH=17|SYM=EAX_SYN_A0_70102"
         f"|CADENCE_MS={cadence}|MAX_PROBES=12|HARD_STOP_MS=15000|START_HOST_MS=10000"
         f"|HARD_END_MS=25000|COMMON_ISO={TAG}"]
    brk = (f"TYPE=BRK{RID}|BRK_ID=1|RAPID_N=128|SPACED_N=8|MIN_POS_STEP_MS=15"
           "|MAX_POS_STEP_MS=31|MAX_SPAN_MS=1|REPEATS=127|RAW_OFF_MIN_US=9490000"
           "|RAW_OFF_MAX_US=9510000|DIAG_DRIFT_US=0|CERT_QUANT_US=UNBOUNDED|CLOCK_OK=1")
    r.append(brk)
    prev = end = seq = 0
    for p in range(1, 13):
        sched = 10000+(p-1)*cadence
        late = {6: 135, 7: 40}.get(p, 0) if miss else 0
        b = sched+late
        a = b+1
        status = {5: "AMBIGUOUS_REPEAT", 8: "QUIET"}.get(p, "OK")
        if late >= cadence:
            status = "MISSED"
        if status == "OK":
            seq += 1
            gap = "OBSERVED_DETECTION_WINDOW" if prev else "UNAVAILABLE_NO_PREDECESSOR"
            r.append(f"TYPE=REF{RID}|SEQ={seq}|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL"
                     f"|HOST_B_MS={b}|LOC_US={(b-9500)*1000}|HOST_A_MS={a}"
                     f"|PREV_POLL_HB_MS={prev}|PREV_POLL_HA_MS={end}"
                     f"|POLL_GAP_LOW_MS={b-end if prev else -1}|POLL_GAP_HIGH_MS={a-prev if prev else -1}"
                     f"|POLL_GAP_STATUS={gap}"+V1["synthetic"](p))
        r.append(f"TYPE=SLOT{RID}|PROBE={p}|SCHED_MS={sched}|ACTUAL_MS={b}|ACTUAL_END_MS={a}"
                 f"|LATE_MS={late}|STATUS={status}|REF_SEQ={seq if status=='OK' else 0}")
        if status != "MISSED":
            prev, end = b, a
    r.append(brk.replace("BRK_ID=1", "BRK_ID=2"))
    r.append(f"TYPE=SEAL{RID}|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ={seq}|REF_COUNT={seq}|SLOT_COUNT=12"
             f"|OK_SLOTS={seq}|QUIET_SLOTS=1|MISSED_SLOTS={int(miss)}|AMBIG_REPEATS=1|HARD_STOP_SLOTS=0"
             f"|BRK_COUNT=2|HARD_END_MS=25000|STOP_HOST_MS={end+200}|MASTER_CRC={{MCRC}}")
    stream = seal(r)
    s = [f"TYPE=START{SID}|HOST=9000|LIMIT=24000|COMMON_ISO={TAG}"]
    for i in range(8):
        h = 9000+i*16
        s.append(f"TYPE=STEP{SID}|I={i}|B={h}|L={(h-9000)*1000}|A={h}")
    s.append(f"TYPE=GATE{SID}|HOST=9130")
    pos = reads = parts = 0
    now = 10000
    for i, line in enumerate(stream.splitlines(True)):
        rec = AG["parse_v2_frame"](line.decode())[1]
        is_ref = rec["TYPE"] == "REF"
        now = max(now, int(rec.get("HOST_A_MS", rec.get("ACTUAL_END_MS", rec.get("STOP_HOST_MS", 0)))))
        partial = split and is_ref and rec["SEQ"] == "3"
        for n in ([pos+len(line)//2, pos+len(line)] if partial else [pos+len(line)]):
            reads += 1
            parts += int(stream[n-1] != 10)
            s.append(f"TYPE=READ{SID}|N={reads}|HOST={now}|BYTES={n}|PREFIX={crc32(stream[:n]):08X}")
            if stream[n-1] != 10:
                now += 180
        pos += len(line)
        if is_ref:
            for kind in ["E", "COMMIT", "D"]:
                now += 1
                s.append(f"TYPE={kind}{SID}|SEQ={rec['SEQ']}|HOST={now}|LOCAL={(now-9000)*1000}|ELIGIBLE=0")
        s.append(f"TYPE=POLL{SID}|N={reads}|FRAMES={i+1}|TAIL=0|HOST={now}")
        if partial:
            s.insert(-5, f"TYPE=POLL{SID}|N={reads-1}|FRAMES={i}|TAIL={len(line)//2}|HOST={now-183}")
    s.append(f"TYPE=END{SID}|HOST={now}|READS={reads}|FRAMES={len(r)}|REFS={seq}|SLOTS=12"
             f"|FRAGMENTS={parts}|ELIGIBLE=0")
    return r, s


def mutations():
    r, s = fixture()
    e = next(i for i, line in enumerate(s) if line.startswith("TYPE=E|"))
    for name, index, a, b in [
        ("wrong_run", 0, RUN, RUN[:-1]+"E"), ("epoch", 1, "EPOCH=17", "EPOCH=16"),
        ("duplicate", 2, "SEQ=1|", "SEQ=1|SEQ=1|"), ("extra", 1, "ROLE=R", "ROLE=R|X=1"),
        ("missing", 1, "|CLOCK_OK=1", ""), ("order", 1, "BRK_ID=1", "BRK_ID=2"),
        ("quant", 1, "UNBOUNDED", "16000"), ("first_gap", 2, "LOW_MS=-1", "LOW_MS=0"),
        ("delay", 4, "HIGH_MS=101", "HIGH_MS=100"), ("duplicate_seq", 4, "SEQ=2|", "SEQ=1|"),
        ("tuple", 2, "FLAGS=6", "FLAGS=7"), ("schedule", 3, "SCHED_MS=10000", "SCHED_MS=9999"),
        ("prestart", 0, "START_HOST_MS=10000", "START_HOST_MS=8999"),
        ("regression", 4, "LOC_US=600000", "LOC_US=100"), ("deadline", -1, "11301", "25000"),
        ("partition", -1, "OK_SLOTS=10", "OK_SLOTS=9"), ("drift", -2, "DRIFT_US=0", "DRIFT_US=3600000000"),
        ("clock_bad", -2, "CLOCK_OK=1", "CLOCK_OK=0"), ("write", -1, "COMPLETE", "WRITE_FAILED")
    ]:
        rows = r.copy()
        assert a in rows[index], name
        rows[index] = rows[index].replace(a, b, 1)
        yield name, seal(rows), journal(s)
    for name, rows in [
        ("E_missing", s[:e]+s[e+1:]), ("no_commit", s[:e+1]+s[e+2:]),
        ("D_before_commit", s[:e+1]+[s[e+2],s[e+1]]+s[e+3:]),
        ("renewal", s[:e+3]+s[e:e+3]+s[e+3:]), ("duplicate_D", s[:e+3]+s[e+2:]),
        ("deleted_polls", [x for x in s if "TYPE=POLL" not in x]),
        ("fragment_total", s[:-1]+[s[-1].replace("FRAGMENTS=0","FRAGMENTS=999")]),
        ("local_reset", s[:e+2]+[s[e+2].replace("LOCAL=1004000","LOCAL=0")]+s[e+3:]),
        ("partial_E", s[:e]), ("partial_commit", s[:e+1]), ("unsealed_S", s[:-1]),
        ("replayed_read", s[:12]+s[10:]), ("late_S", [s[0].replace("9000","11000")]+s[1:]),
        ("bad_prefix", [x.replace("PREFIX=", "PREFIX=F") for x in s])
    ]:
        assert rows != s, name
        yield name, seal(r), journal(rows)
    for name, data in [("truncation", seal(r)[:-1]), ("unsealed", journal(r[:-1])),
                       ("trailing", seal(r)+b"x"), ("full_replay", seal(r)*2),
                       ("partial_replay", seal(r)+seal(r)[:99]), ("corruption", seal(r).replace(b"VOL=11",b"VOL=77"))]:
        yield name, data, journal(s)
