"""Offline-only checks for the P01 synthetic fixture. No MT5 or decision authority."""
from pathlib import Path
from hashlib import sha256
from zlib import crc32
from struct import pack
import json
import re

ROOT = Path(__file__).resolve().parent
ID = "|ROLE=R|RUN=P01_SYNTH_GREEN_01|EPOCH=1"
HDR = ("TYPE=HDR|SCHEMA=A0V1|ROLE=R|MODE=SYNTH|RUN=P01_SYNTH_GREEN_01|EPOCH=1"
       "|SYM=EAX_SYN_A0_70102|CADENCE_MS=100|MAX_PROBES=12|HARD_STOP_MS=15000|COMMON_ISO=ISOLATED_3CD2B4B4")


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def pin(path):
    data = path.read_bytes()
    return dict(bytes=len(data), sha256=sha256(data).hexdigest())


def frame(body):
    return f"@A0V1|{body}|CRC={crc32(body.encode()):08X}\n".encode()


def decode(line):
    require(20 < len(line) <= 768 and line.endswith(b"\n"), "length or partial")
    body = line[6:-14].decode("ascii")
    require(frame(body) == line, "frame CRC")
    return body


def fields(text, keys, sep="|"):
    tokens = text.split(sep)
    require([t.partition("=")[0] for t in tokens] == keys.split(), "keys")
    raw = [t.partition("=")[2] for t in tokens]
    require(all(re.fullmatch(r"0|-?[1-9][0-9]{0,18}", x) for x in raw), "integer")
    result = list(map(int, raw))
    require(all(-2**63 <= n < 2**63 for n in result), "range")
    return result


def bracket(data, index, prev):
    i, samples, step, span, repeats, low, high, quant, drift = data
    mid = (low + high) // 2
    require(i == index and samples == 128 and 0 <= step <= 15000 and 0 <= span <= 15000
            and 0 <= repeats <= 127 and (step == 0) == (repeats == 127)
            and quant == (step * 1000 or 16000) and 0 < low <= high
            and drift == (0 if index == 1 else mid - prev), "clock")
    return mid


def synthetic(p):
    def bits(x):
        return int.from_bytes(pack("<d", x), "little")
    b = 2500.0 + 0.05 * p
    return (f"|SRV_MSC={1700000000000+p*1000}|BID_U64={bits(b)}|ASK_U64={bits(b+0.20)}"
            f"|LAST_U64=0|VOL={10+p%5}|FLAGS=6|FEED_SEQ={1000+p}")


def reference(data):
    lines = data.splitlines(True)
    require(len(data) <= 16384 and len(lines) == 26, "frame count")
    bodies = list(map(decode, lines))
    require(bodies[0] == HDR, "header")
    mid = 0
    for n, row in enumerate((bodies[1], bodies[-2]), 1):
        prefix = "TYPE=BRK" + ID + "|"
        require(row.startswith(prefix), "bracket identity")
        mid = bracket(fields(row[len(prefix):], "BRK_ID SAMPLES MIN_STEP_MS MAX_SPAN_MS REPEATS OFF_LOW_US OFF_HIGH_US QUANT_US DRIFT_US"), n, mid)
    idx, prev, local = 2, 0, -1
    refs = []
    for p in range(1, 13):
        status = {5: "AMBIGUOUS_REPEAT", 8: "QUIET"}.get(p, "OK")
        seq = 0
        if status == "OK":
            seq = len(refs) + 1
            head = f"TYPE=REF{ID}|SEQ={seq}|SRC=SYNTH_POLL|OBS_KIND=FIRST_OBSERVED_POLL|"
            row = bodies[idx]
            require(row.startswith(head) and row.endswith(synthetic(p)), "reference identity/tuple")
            rb, loc, ra, unc = fields(row[len(head):-len(synthetic(p))], "HOST_B_MS LOC_US HOST_A_MS POLL_UNC_US")
            require(prev <= rb <= ra and local < loc and unc == 100000 + (ra-rb)*1000, "reference time")
            refs.append((seq, p, rb, ra, idx))
            local = loc
            idx += 1
        row = bodies[idx]
        head = f"TYPE=SLOT{ID}|PROBE={p}|"
        tail = f"|STATUS={status}|REF_SEQ={seq}"
        require(row.startswith(head) and row.endswith(tail), "slot")
        sched, actual, late = fields(row[len(head):-len(tail)], "SCHED_MS ACTUAL_MS LATE_MS")
        if p == 1:
            start = sched
        require(0 <= sched == start + (p-1)*100 and actual >= max(sched, prev)
                and actual < start + 15000 and actual-sched == late, "schedule")
        if seq:
            require(actual <= rb <= ra < start+15000, "slot clock")
        prev = ra if seq else actual
        idx += 1
    chain = crc32("".join(x+"\n" for x in bodies[:-1]).encode())
    head = (f"TYPE=SEAL{ID}|REASON=COMPLETE|FIRST_SEQ=1|LAST_SEQ=10|REF_COUNT=10|SLOT_COUNT=12"
            "|MISSED_SLOTS=0|AMBIG_REPEATS=1|BRK_COUNT=2|")
    tail = f"|MASTER_CRC={chain:08X}"
    require(bodies[-1].startswith(head) and bodies[-1].endswith(tail), "seal")
    end, = fields(bodies[-1][len(head):-len(tail)], "STOP_HOST_MS")
    require(prev <= end < start+15000, "hard stop")
    require(f"master_crc={chain:08X}" in (ROOT/"logs/R_native.txt").read_text(), "R journal")
    return refs, end


COMMON = ("clock_start red_count red_header red_first_prefix duplicate gap old_epoch role crc partial "
          "missing late backdate cache_renewal inverted uncertainty prospective ").split()
EXTRA = ("wrong_run unknown_field unknown_schema truncated flags_domain out_of_order tuple bad_clock "
         "bad_type missing_slot status_domain seal_count chain hard_limit complete").split()


def subject(text, stream=None, strict=False):
    require(text.endswith("\n"), "journal truncated")
    lines = text.splitlines()
    timed = stream is None
    expected = COMMON + (["deadline"] if timed else (["step_trace"] if strict else []) + EXTRA) + ["clock_end"]
    require([x for x in lines if x.startswith("CHECK")] == ["CHECK "+k+" 1" for k in expected], "checks")
    require(lines[-1].startswith("END ") and lines[-2] == "CHECK clock_end 1", "end")
    start, limit, end, tests, failed, frames, count, slots, parts, eligible = fields(
        lines[-1][4:], "start limit end tests failed frames refs slots fragments eligible", " ")
    require(tests == len(expected) and failed == eligible == 0 and start > 0, "results")
    brks = [i for i, x in enumerate(lines) if x.startswith("BRK ")]
    require(brks == [0, len(lines)-3], "brackets")
    mid = 0
    for j, i in enumerate(brks, 1):
        row = fields(lines[i][4:], "id samples step span repeats lo hi quant drift bounded", " ")
        require(row[-1] == 0, "unbounded clock")
        mid = bracket(row[:-1], j, mid)
    require("P01|"+lines[-1] in (ROOT/"logs/S_native.txt").read_text(), "S journal")
    if timed:
        require(len(lines) == tests+3 and limit == start+400 <= end
                and (frames, count, slots, parts) == (0, 0, 0, 0), "deadline")
        return dict(checks=tests, wake_after_limit_ms=end-limit)
    refs, finish = reference(stream)
    require(start < end < limit == start+15000 and (frames, count, slots) == (26, 10, 12)
            and parts > 0, "counts")
    prev, local, seen, pos, manufactured = start, -1, 0, 0, 0
    steps, delays, gaps, tails = [], [], [], []
    overlap = False
    for line in lines[1:-3]:
        kind, content = line.split(" ", 1)
        if kind == "CHECK":
            continue
        if kind == "STEP":
            i, b, l, a = fields(content, "i b local a", " ")
            require(i == len(steps) and not manufactured and prev <= b <= a and l > local, "step")
            steps.append(b)
            prev, local = a, l
        elif kind == "SYNTH":
            data, sep, suffix = content.partition("|")
            p, b, l, a = fields(data, "p sb sl sa", " ")
            require(not seen and manufactured < len(refs) and p == refs[manufactured][1] and
                    sep+suffix == synthetic(p) and prev <= b <= a and l > local, "manufacture")
            manufactured += 1
            prev, local = a, l
        elif kind == "RECEIPT":
            seq, p, rb, ra, eb, el, ea, decision, flag = fields(content, "seq p rb ra eb el ea d eligible", " ")
            require(manufactured == 10 and seen < 10 and (seq, p, rb, ra) == refs[seen][:4], "join")
            require(max(ra, prev) <= eb <= ea <= decision < limit and local < el and flag == 0
                    and (decision > ea or not strict), "availability")
            seen += 1
            delays.append(ea-ra)
            gaps.append(decision-ea)
            prev, local = decision, el
        elif kind == "POLL":
            h, n, whole, partial = fields(content, "host bytes frames partial", " ")
            require(prev <= h <= end and pos <= n <= len(stream), "cursor")
            chunk = stream[:n]
            require(chunk.count(b"\n") == whole and len(chunk.split(b"\n")[-1]) == partial
                    and seen == sum(x[-1] < whole for x in refs), "prefix")
            overlap |= h < finish and n < len(stream)
            if partial:
                tails.append(partial)
            pos, prev = n, h
        else:
            raise ValueError("unknown row")
    require(seen == 10 and overlap and pos == len(stream) and prev <= end
            and len(steps) == (128 if strict else 0) and (tails or not strict), "continuity")
    diff = [b-a for a, b in zip(steps, steps[1:])]
    return dict(checks=tests, joined=seen, fragments=parts, partial_bytes=tails,
                observed_positive_step_min_ms=min((x for x in diff if x), default=None),
                step_repeats=diff.count(0), step_max_ms=max(diff, default=None),
                host_EA_minus_RA_ms=delays, host_D_minus_EA_ms=gaps, eligibility=0)


def controls(stream, text):
    rejects = []

    def reject(reason, fn, *args):
        try:
            fn(*args)
        except ValueError as err:
            require(str(err) == reason, f"{reason} vs {err}")
            rejects.append(reason)
            return
        raise ValueError("accepted "+reason)

    lines = stream.splitlines(True)
    reject("length or partial", reference, stream[:-1])
    reject("frame CRC", reference, stream.replace(b"FLAGS=6", b"FLAGS=8", 1))
    reject("frame count", reference, b"".join(lines[:3]+lines[4:]))
    for i, old, new, reason in [
        (0, "V1", "V2", "header"), (0, "GREEN", "OTHER", "header"),
        (1, "SAMPLES=128", "SAMPLES=127", "clock"),
        (2, "ROLE=R", "ROLE=S", "reference identity/tuple"),
        (2, "EPOCH=1", "EPOCH=0", "reference identity/tuple"),
        (2, "FLAGS=6", "FLAGS=9", "reference identity/tuple"),
        (2, "LOC_US", "OTHER", "keys"), (2, "LOC_US=", "LOC_US=x", "integer"),
        (4, "SEQ=2|", "SEQ=1|", "reference identity/tuple"),
        (4, "SEQ=2|", "SEQ=3|", "reference identity/tuple"),
        (3, "STATUS=OK", "STATUS=QUIET", "slot"),
        (25, "SLOT_COUNT=12", "SLOT_COUNT=11", "seal")]:
        row = decode(lines[i])
        require(old in row, "mutant not applied")
        reject(reason, reference, stream.replace(lines[i], frame(row.replace(old, new, 1))))
    reject("reference identity/tuple", reference, b"".join(lines[:2]+lines[4:6]+lines[2:4]+lines[6:]))
    reject("checks", subject, text.replace("CHECK crc 1\n", ""), stream, True)
    reject("checks", subject, text.replace("CHECK crc 1", "CHECK crc 1\nCHECK crc 1"), stream, True)
    reject("journal truncated", subject, text[:-1], stream, True)
    reject("availability", subject, re.sub(r" d=\d+", " d=0", text, count=1), stream, True)
    reject("availability", subject, re.sub(r" eb=\d+", " eb=0", text, count=1), stream, True)
    reject("join", subject, text.replace("RECEIPT seq=2 ", "RECEIPT seq=1 "), stream, True)
    reject("prefix", subject, text.replace("partial=131", "partial=0"), stream, True)
    return rejects


def integrity(folder, records):
    for name, expected in records.items():
        path = folder / name
        require(path.resolve().is_relative_to(folder) and pin(path) == expected, "pin "+name)


def audit():
    ref = ROOT/"reference"
    require(pin(ref/"manifest.json")["sha256"] == "0fd0d4c285768c3a16eb7e2cf96d2cf01c205d2ff4e40e17e2cf26b4eb6b43a3", "AG manifest")
    ag = json.loads((ref/"manifest.json").read_bytes())["files"]
    integrity(ref, ag)
    require(json.loads((ref/"verification.json").read_bytes())["red_green_case_count"] == 14, "AG verification")
    host = json.loads((ROOT/"host.json").read_bytes())
    att = json.loads((ref/"ag_ref_custody_attestation.json").read_bytes())
    require(host["compiler"]["sha256"] == att["compiler_sha256"], "editor")
    services = {}
    for key, item in host["builds"].items():
        log = (ROOT/f"logs/{key}.compile.txt").read_text()
        require(log.strip().endswith(item["result"]), "compile evidence")
        if key.startswith("compile01_"):
            continue
        require("Result: 0 errors, 0 warnings," in item["result"], "compile")
        require(pin(ROOT/(key.replace("green_", "green/")+".mq5")) == item["source"], "source")
        services[key] = item["ex5"]
    for key, item in att["compiled_reference_services"].items():
        log = (ref/(key+".compile.txt")).read_text()
        require(item["result_line"] in log and "0 errors, 0 warnings," in log, "AG compile")
        services[key] = dict(bytes=item["ex5_bytes"], sha256=item["ex5_sha256"])
    procs = host["processes"]
    require(procs["S"]["pid"] != procs["R"]["pid"] and
            max(x["start"] for x in procs.values()) < min(x["wait_returned"] for x in procs.values()), "processes")
    for role, proc in procs.items():
        require(proc["exit"] == 0 and proc["guard"] == "100" and proc["config"] == pin(ROOT/"offline.ini")
                and proc["terminal"]["sha256"] == "fd9bbf7214ed3583c49af6816f243ff68245c1754e054b7a3dfb7b82e544cd82", "root")
        log = (ROOT/f"logs/{role}_terminal.txt").read_text()
        require("shutdown with 0" in log, "exit")
        names = (["P01Path","P01Red","P01Stop","P01Subject"] if role == "S" else
                 ["P01Path","AR03RefObserverRed","AR03RefObserver"])
        require(proc["services"] == {k:services[k] for k in names}, "post-build")
        for name in names:
            require([log.count(f"service '{name}' "+x) for x in ("started","stopped","disabled")] ==
                    [1 if name in ("P01Path","P01Red","AR03RefObserverRed") else 2]*3, "lifecycle "+name)
    sources = sorted(ROOT.rglob("*.mq[5h]"))
    for path in sources:
        code = re.sub(r"/\*.*?\*/|//[^\n]*", "", path.read_text(encoding="utf-8-sig"), flags=re.S)
        require(not re.search(r"#import|\b(?:CTrade|OnTick|WebRequest|Socket\w+|Order\w+|Position\w+|Account\w+|"
                              r"History\w+|Symbol\w+|MarketBook\w+|Copy(?:Ticks|Rates|Buffer|Series|Time|Close|Open|High|Low)\w*|"
                              r"i(?:Custom|Bars|Time|Close|Open|High|Low)|Chart\w+|Send\w+|ShellExecute\w*)\s*\(", code), "API "+path.name)
        if path.parent != ref:
            require("r_master" not in code and all("FILE_READ" in row and "FILE_WRITE" not in row
                    for row in code.splitlines() if "FILE_COMMON" in row), "subject access")
    red = (ROOT/"ref_red_faults.frm").read_bytes().splitlines(True)
    require(len(red) == 8 and sum(x.startswith(b"@A0V1|TYPE=REF|") for x in red) == 7
            and not red[-1].endswith(b"\n") and "RED frames=8 refs_admitted=7 expected=1 eligibility=0"
            in (ROOT/"logs/S_native.txt").read_text(), "red")
    require([re.search(r"ROLE=(.)\|RUN=P01_RED_01\|EPOCH=(.)\|SEQ=(.)", decode(x)).groups()
             for x in red[1:6]] == [("R","2","1"),("R","2","1"),("R","2","3"),("R","1","2"),("S","2","2")], "RED faults")
    require(frame(red[6][6:-14].decode()) != red[6], "RED CRC")
    result = dict(ag_files=len(ag), clean_builds=len(services), static_sources=len(sources), red_prefix_admissions=7,
                  clock_error_bound="NOT VERIFIED", capture="BLOCKED", status="PARTIALLY VERIFIED")
    for label in ["green", "restored"]:
        folder = ROOT/label
        stream = (folder/"ref_stream.frm").read_bytes()
        require(stream == (folder/"r_master.frm").read_bytes(), "master mismatch")
        text = (folder/"subject.txt").read_text()
        result[label] = subject(text, stream, label == "restored")
        stop = (ROOT if label == "green" else folder)/"stop.txt"
        result[label]["stop"] = subject(stop.read_text())
    result["offline_rejections"] = controls(stream, text)
    return result


if __name__ == "__main__":
    pins = json.loads((ROOT/"manifest.json").read_bytes())
    require(set(pins) == {p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*") if p.is_file()
                          and p.relative_to(ROOT).as_posix() not in {"manifest.json", "verification.json", "EAX-AR03-F4-A0-P01.zip"}}, "inventory")
    integrity(ROOT, pins)
    data = audit()
    data["files_verified"] = len(pins)
    data["manifest_sha256"] = pin(ROOT/"manifest.json")["sha256"]
    output = json.dumps(data, sort_keys=True, indent=2) + "\n"
    archived = ROOT/"verification.json"
    if archived.exists():
        require(archived.read_bytes() == output.encode(), "archived result")
    print(output, end="")
