"""Offline tests for per-run binding and native replay inputs. No dispatch."""
import runpy
import json
from pathlib import Path
from tempfile import TemporaryDirectory

root = Path(__file__).resolve().parent
stage = runpy.run_path(str(root/"staging.py"))
old = root.parent/"ar03-p01"
stream = (old/"restored/ref_stream.frm").read_bytes()
first, last = stage["replay"](stream)
assert first+last == stream and 200 < len(first) < 4000
assert (first[:-13]).count(b"\n") == 3 and len(first[:-13].split(b"\n")[-1]) == 131
assert stage["replay"]((old/"green/ref_stream.frm").read_bytes())[0] != first
try:
    stage["replay"](stream[:-1])
except ValueError:
    pass
else:
    raise AssertionError("truncated baseline")
with TemporaryDirectory() as folder:
    base = Path(folder)
    seen = set()
    for mode in stage["MODES"]:
        d = base/mode
        rec = stage["bind"](d, mode)
        assert rec["run"] not in seen and 0 < rec["epoch"] <= 2147483647
        seen.add(rec["run"])
        assert rec == json.loads((d/"binding.json").read_text())
        assert (d/"S_binding.mqh").read_text().count(rec["run"]) == 2
        wrapper = (root/"reference"/f"AR03Ref{mode}V2.mq5").read_text()
        for key in ("MAX_PROBES","CADENCE_MS","HARD_STOP_MS"):
            import re
            expected = re.search(rf"#define R_{key}\s+(\d+)", wrapper)[1]
            assert f"#define S_{key} {expected}\n" in (d/"S_binding.mqh").read_text()
        for key in ("R_RUN_ID","R_EPOCH_ID","R_START_GATE_FILE"):
            assert (d/"R_request.txt").read_text().count(key) == 1
        try:
            stage["bind"](d, mode)
        except FileExistsError:
            pass
        else:
            raise AssertionError("reuse")
    try:
        stage["bind"](base/"unknown", "unknown")
    except ValueError:
        pass
    else:
        raise AssertionError("unknown scenario")
print("two archived byte splits, truncated baseline rejected, unique bindings", len(seen),
      "reuse and unknown rejected, dispatch disabled")
