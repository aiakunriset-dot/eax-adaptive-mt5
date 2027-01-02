"""Offline packet verification. No terminal, dependency installation or network."""
from hashlib import sha256
from pathlib import Path
import difflib
import json
import subprocess
import sys
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
OLD = HERE.parent/"ar03-p01"
REF = HERE/"reference"


def require(ok, name):
    if not ok:
        raise ValueError(name)


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def run(script, *args):
    return subprocess.check_output([sys.executable, "-B", "-I", str(script), *args],
                                   cwd=HERE).replace(b"\r\n", b"\n")


def main():
    require(not sys.flags.optimize, "assertions required")
    manifest = json.loads((HERE/"manifest.json").read_bytes())
    paths = {x.relative_to(HERE).as_posix(): digest(x) for x in HERE.rglob("*") if x.is_file()
             and x not in (HERE/"manifest.json", HERE/"AR03-DELTA-BLOCKED.zip")}
    require(paths == manifest, "delta inventory or digest")
    archive = OLD/"EAX-AR03-F4-A0-P01.zip"
    require(digest(archive) == "61a0d47f2194775175dcf400578f42f831d8332b14725ff54400567617a353f4", "v1 ZIP")
    with zipfile.ZipFile(archive) as z:
        require(len(z.namelist()) == 48 and all((OLD/name).read_bytes() == z.read(name)
                for name in z.namelist()), "archived members")
    require(digest(REF/"manifest.json") == "d2182e50d58aee9f2e28a4b6cd5735cb58027ebf846b09427b6ba8ec19caed6c"
            and digest(REF/"verification.json") == "624896da32e395bdfacb88214cdb1c742ce6f14874eb6f2daf9c0c8e62cd5029", "AG")
    for patch in sorted(REF.glob("*.diff")):
        lines = patch.read_text(encoding="utf8").splitlines(True)
        a, b = [x[4:].strip() for x in lines[:2]]
        before = (OLD/"reference"/Path(a).name).read_text(encoding="utf8").splitlines(True)
        after = (REF/Path(b).name).read_text(encoding="utf8").splitlines(True)
        require(lines == list(difflib.unified_diff(before,after,a,b)), patch.name)
    baseline = json.loads(run(OLD/"verify_p01.py"))
    v1 = json.loads(run(OLD/"reference/verify_reference_p01.py"))
    v2 = json.loads(run(REF/"verify_reference_delta_v2.py", "--archived-ref", OLD/"green/ref_stream.frm"))
    require(v2 == json.loads((REF/"verification.json").read_bytes()), "AG result")
    require(v1["red_green_case_count"] == 14 and v1["manifest_verified"] and
            v2["v2_red_green_case_count"] == 26 and v2["manifest_verified"] and
            len(baseline["offline_rejections"]) == 23, "prior controls")
    # Exercise original integrity() against a disposable altered member.
    import runpy
    old = runpy.run_path(str(OLD/"verify_p01.py"))
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder).resolve()
        name = "P01Subject.mq5"
        (path/name).write_bytes((OLD/name).read_bytes()+b"!")
        try:
            old["integrity"](path, {name:old["pin"](OLD/name)})
        except ValueError as exc:
            require(str(exc) == "pin "+name, "negative control reason")
        else:
            raise ValueError("altered member accepted")
    print(run(HERE/"test_staging.py").decode().strip())
    print(run(HERE/"test_source.py").decode().strip())
    builds = json.loads((HERE/"builds.json").read_bytes())
    require(len(builds) == 18 and len({b["binding"]["run"] for b in builds}) == 18, "build inventory")
    ag = json.loads((REF/"ag_ref_delta_attestation.json").read_bytes())
    for b in builds:
        binding = b["binding"]
        require(b["compiler_sha256"] == ag["compiler_sha256"] and
                b["header_sha256"] == digest(REF/"AR03A0FrameV2.mqh") and
                sha256(b["include"].encode()).hexdigest() == binding["hashes"]["S_binding.mqh"],
                "build input")
        if b["status"] == "compile_only":
            require(b["source_sha256"] == digest(HERE/"SubjectDelta.mq5") and
                    "Result: 0 errors, 0 warnings," in b["log"] and
                    binding["wrapper_sha256"] == digest(REF/("AR03Ref"+binding["scenario"]+"V2.mq5")),
                    "compile log")
    require(sum(b["status"]=="compile_only" for b in builds) == 16, "final builds")
    print("16 final S builds 0/0 in recorded compiler logs, 2 superseded")
    check = run(HERE/"test_delta.py")
    require(check == (HERE/"results.txt").read_bytes(), "delta canonical output")
    data = json.loads(check.split(b"\n",1)[1])
    print("delta files", len(paths), "v1 controls 14+23, AG V2 26, altered member rejected")
    print("v1 RED to rejection",len(data["v1"]), "synthetic complete",len(data["positive"]),
          "negative",len(data["rejections"]), "native BLOCKED")


if __name__ == "__main__":
    main()
