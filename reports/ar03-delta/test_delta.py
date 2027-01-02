"""Run with python -B -I test_delta.py, no terminal or account required."""
import json
import runpy
from pathlib import Path

ROOT = Path(__file__).resolve().parent
c = runpy.run_path(str(ROOT/"cases.py"))
legacy = runpy.run_path(str(ROOT/"legacy_red.py"))
ag = c["AG"]
schema = json.loads((ROOT/"reference/a0_schema_v2.json").read_bytes())
r, s = c["fixture"]()
assert ag["validate_v2_stream"](c["seal"](r).decode().splitlines(True), schema)["refs"] == 10
exposed = []
for name, data, _ in c["mutations"]():
    if name in ("extra", "order", "tuple", "deadline"):
        ag["validate_v2_stream"](data.decode().splitlines(True), schema)
        exposed.append(name)
print("R-only interface accepted", exposed, flush=True)

delta = runpy.run_path(str(ROOT/"delta.py"))
check = delta["compare"]
identity = (c["RUN"], 17, c["TAG"])
result = {"v1": legacy["reproduce"](delta["legacy_checks"]), "R_only_accepts": exposed}
result["positive"] = {}
for kind in ("normal", "split", "missed"):
    rows, trace = c["fixture"](kind=="missed", kind=="split")
    raw = c["seal"](rows)
    result["positive"][kind] = check(raw, raw, c["journal"](trace), *identity, kind)
for label in ("green", "restored"):
    path = legacy["OLD"]/label
    try:
        delta["legacy_checks"]((path/"subject.txt").read_text(), (path/"ref_stream.frm").read_bytes())
    except ValueError as exc:
        assert label == "restored" and str(exc) == "missed"
        result[label] = str(exc)
    else:
        assert label == "green"
        result[label] = "legacy subset only"

negative = {}
def reject(name, *args):
    try:
        check(*args)
    except ValueError as exc:
        negative[name] = str(exc)
        return
    raise AssertionError(name)

for name, data, text in c["mutations"]():
    reject(name, data, data, text, *identity, "normal")
data = c["seal"](r)
trace = c["journal"](s)
reject("prior_complete", data, data, trace, c["RUN"], 18, c["TAG"], "normal")
reject("master_changed", data, data[:-1], trace, *identity, "normal")
reject("different_path", data, data, trace, c["RUN"], 17, "EXACT_88888888", "normal")
reject("partial_publication", data, data, trace[:-10], *identity, "normal")
# Change only the last local timestamp. R-local monotonicity alone cannot detect this.
jump = r.copy()
jump[-4] = jump[-4].replace("LOC_US=1600000", "LOC_US=3601600000")
assert jump[-4] != r[-4]
try:
    delta["reference"](c["seal"](jump), *identity, "normal")
except ValueError as exc:
    assert str(exc) == "R drift"
else:
    raise AssertionError("R local discontinuity")

split_r, split_s = c["fixture"](split=True)
split_raw = c["seal"](split_r)
cut = next(i for i,x in enumerate(split_s) if "TAIL=0|" not in x and x.startswith("TYPE=POLL"))
for label, field in [("shrink", "BYTES=1"), ("changed", "PREFIX=00000000")]:
    import re
    tmp = split_s.copy()
    tmp[cut+1] = re.sub(field.split("=")[0]+"=[A-F0-9]+", field, tmp[cut+1])
    reject(label, split_raw, split_raw, c["journal"](tmp), *identity, "split")
premature = split_s.copy()
premature[cut:cut+5] = premature[cut+2:cut+5]+premature[cut:cut+2]
reject("early_D", split_raw, split_raw, c["journal"](premature), *identity, "split")
reject("no_split", split_raw, split_raw, c["journal"](split_s[:cut-1]+split_s[cut+1:]), *identity, "split")
# R-only cooperative cutoff. This is a negative stream, never accepted as COMPLETE.
hard = [x.replace("MAX_PROBES=12","MAX_PROBES=3600").replace("HARD_STOP_MS=15000","HARD_STOP_MS=350")
        .replace("HARD_END_MS=25000","HARD_END_MS=10350") for x in r[:10]]
hard += [f"TYPE=SLOT{c['RID']}|PROBE=5|SCHED_MS=10400|ACTUAL_MS=10356|ACTUAL_END_MS=10356"
         "|LATE_MS=-44|STATUS=HARD_STOP|REF_SEQ=0",r[-2],
         f"TYPE=SEAL{c['RID']}|REASON=HARD_STOP|FIRST_SEQ=1|LAST_SEQ=4|REF_COUNT=4|SLOT_COUNT=5"
         "|OK_SLOTS=4|QUIET_SLOTS=0|MISSED_SLOTS=0|AMBIG_REPEATS=0|HARD_STOP_SLOTS=1"
         "|BRK_COUNT=2|HARD_END_MS=10350|STOP_HOST_MS=10516|MASTER_CRC={MCRC}"]
raw = c["seal"](hard)
reject("hard_stop_not_complete", raw, raw, trace, *identity, "normal")
result["R_stop"] = delta["stop_evidence"](raw, *identity)
for name, index, before, after in [("early_cleanup",-1,"10516","10349"),("post_cutoff",8,"10301","10350"),
                                    ("false_complete",-1,"REASON=HARD_STOP","REASON=COMPLETE")]:
    altered = hard.copy()
    altered[index] = altered[index].replace(before,after)
    assert altered != hard
    try:
        delta["stop_evidence"](c["seal"](altered), *identity)
    except ValueError as exc:
        negative[name] = str(exc)
    else:
        raise AssertionError(name)
result["rejections"] = negative
gap = delta["difference"]
assert gap((15,16), (30,32), 16) == (-18,49)
assert gap((15,16), (30,32), None) is None
result["sensitivity_ms"] = gap((15,16), (30,32), 16)
result["eligibility"] = 0
result["native"] = "BLOCKED"
print(json.dumps(result, indent=2, sort_keys=True))
