"""Deterministic semantic mutations of pristine P01 inputs. Never change an archived byte."""
import hashlib
import json
import re
import runpy
import tempfile
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
OLD = HERE.parent / "ar03-p01"


def examples(old):
    s = (OLD/"green/subject.txt").read_text()
    r = (OLD/"green/ref_stream.frm").read_bytes()
    # Keep the exact v1 checks. Move the start and manufacture to just after REF 1.
    yield "prestart", re.sub(r"548143406\b", "548145454", s).replace("548158406", "548160454"), r
    polls = [x for x in s.splitlines(True) if x.startswith("POLL ")]
    yield "polls", "".join(x for x in s.splitlines(True)
                           if not x.startswith("POLL ") or x in (polls[0], polls[-1])), r
    yield "fragments", s.replace("fragments=148", "fragments=999"), r
    yield "discontinuity", s.replace("548143374913", "551743374913").replace(
        "548143406935", "551743406935").replace("drift=-2896", "drift=3599997104"), r
    # Reference interface in isolation. Preserve counts and recompute all CRCs.
    rows = [old["decode"](x) for x in r.splitlines(True)]
    for index, host, late in [(20, "548160353", 13900), (22, "548160363", 13810)]:
        rows[index] = re.sub(r"(HOST_[BA]_MS=)\d+", r"\g<1>"+host, rows[index])
        rows[index+1] = re.sub("LATE_MS=[0-9]+", f"LATE_MS={late}",
                               re.sub("ACTUAL_MS=[0-9]+", "ACTUAL_MS="+host, rows[index+1]))
    crc = zlib.crc32("".join(x+"\n" for x in rows[:-1]).encode())
    rows[-1] = rows[-1].replace("548146562", "548160363").replace("645918D8", f"{crc:08X}")
    yield "missed", None, b"".join(map(old["frame"], rows))


def reproduce(check=None):
    old = runpy.run_path(str(OLD/"verify_p01.py"))
    result = {}
    with tempfile.TemporaryDirectory() as folder:
        # Supply matching, explicitly synthetic journal cross-references only in temp.
        root = Path(folder)
        (root/"logs").mkdir()
        old["subject"].__globals__["ROOT"] = root
        for name, text, data in examples(old):
            digest = hashlib.sha256(data+(text or "").encode()).hexdigest()
            (root/"logs/R_native.txt").write_text("master_crc="+data[-22:-14].decode())
            if text:
                (root/"logs/S_native.txt").write_text("P01|"+text.splitlines()[-1])
                old["subject"](text, data)
            else:
                old["reference"](data)
            result[name] = {"v1_semantic": "ACCEPTED", "sha256": digest}
            if check:
                try:
                    check(text, data)
                except ValueError as exc:
                    if str(exc) != name:
                        raise
                    result[name]["delta"] = "REJECTED"
                else:
                    raise AssertionError(name)
    return result


if __name__ == "__main__":
    print(json.dumps(reproduce(), indent=2))
