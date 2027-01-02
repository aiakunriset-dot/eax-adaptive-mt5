"""Offline verification of NSG01 artifacts. No terminal or provider access."""
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def data(name):
    return (ROOT / name).read_bytes().replace(b"\r\n", b"\n")


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def row_key(phase, minute, provider, width):
    b = 2 if provider in (2, 3) else 0
    close = 978307200 + minute * 60
    return ("EAX_SYN_AR02_70102", phase, minute, provider, width, close - 60*width,
            close, (phase-minute)//width + 1, b, b+1)


def check_key(expected, actual):
    require(expected == actual, "key")


def verify():
    spec = data("fixture.json")
    require(hashlib.sha256(spec).hexdigest() ==
            "4e067d780bc14cddac1e34af337895597aa259ed30fc07fe0cb73648d78b116a", "preregistration")
    proof = json.loads(data("provenance.json"))
    generated = subprocess.check_output([sys.executable, "-B", "-I", str(ROOT/"fixture.py")])
    require(json.loads(generated) == json.loads(spec), "grid hashes")
    for service, rec in proof["compile"].items():
        require(hashlib.sha256(data(service+".mq5")).hexdigest() == rec["source"], "source")
        require(b"Result: 0 errors, 0 warnings," in data(service+".compile.txt"), "build")
    require(proof["compile"]["AR02Grid"]["dispatched"] and
            not proof["compile"]["AR02Reference"]["dispatched"], "scope")
    messages = []
    for line in data("grid.native.txt").decode().splitlines():
        m = re.fullmatch(r"\w{2}\t0\t[\d:.]+\tAR02Grid\tFIX\|(.+)", line)
        require(m, "format")
        messages.append(m[1])
    expected = ["BEGIN EAX_SYN_AR02_70102",
                "PROPERTIES custom=1 digits=2 point=0.01 step=0.01 contract=1 trade=disabled sessions=7x24"]
    for g in json.loads(spec)["grids"]:
        phase, w, n = g["phase"], g["tf"], g["closed"]
        require(n >= 82, "minimum closed depth")
        if w == 1:
            expected.append("WRITE first=0 last=1440 count=1441 error=0" if phase == 1440 else
                            "WRITE first=1441 last=1500 count=60 error=0")
        expected.extend([f"GRID last={phase} tf={w} copied={n+1} sync=1 err=0",
                         f"PASS last={phase} tf={w} first={g['first']} closed={n} "
                         f"last_closed={g['last_closed']} context={g['context']}"])
    require(messages == expected+["END grids=6"], "native grid inventory")
    terminal = data("grid.terminal.txt").decode()
    require(re.findall("service 'AR02Grid' (\\w+)", terminal) == ["started","stopped","disabled"]
            and terminal.rstrip().endswith("shutdown with 0"), "lifecycle")
    require(hashlib.sha256(data("staging.json")).hexdigest() == proof["stage_sha256"], "preflight")
    stage = json.loads(data("staging.json"))
    require(stage["wrong_bytes"]["rejected"] == "size_or_sha256" and not stage["dispatched"], "guard")
    require(set(stage["roots"]) == {"NSR1", "NSR2", "NSS0"}, "roots")
    for rows in stage["roots"].values():
        require(len(rows) == len(stage["pins"]) == 3, "inventory")
        for row, (k, ver, _, name, size, digest) in zip(rows, stage["pins"]):
            path = f"MQL5/Indicators/EAX_AR02/v{ver}/{digest}/{name}"
            require(row["provider"] == k and row["path"] == path and row["readonly"]
                    and row["absolute_path_chars"] < 260 and
                    row["original_before"] == row["staged"] == row["original_after_copy"] ==
                    [size, digest], "identity record")
            require(digest.encode() in data("AR02Reference.mq5"), "reference path")
    keys = [row_key(phase, minute, p, w) for phase in (1440, 1500)
            for w in (1, 5, 15) for p in range(5) for minute in range(1440, phase+1, 15)]
    require(len(keys) == len(set(keys)) == 90, "key inventory")
    k = keys[0]
    check_key(k, k)
    for bad in (k[:4]+(5,)+k[5:], k[:5]+(k[5]-60,k[6]-60,k[7]+1)+k[8:], k[:-2]+k[-2:][::-1]):
        try:
            check_key(k, bad)
        except ValueError as exc:
            require(str(exc) == "key", "reason")
        else:
            raise ValueError("false key accepted")
    return dict(run="NSG01", native_grids=6, minimum_closed_M15=96, staged_hash_records=9,
                negative_pre_dispatch="wrong bytes rejected", offline_key_negatives=["TF","bar","buffer"],
                expected_reference_keys=len(keys), observed_reference_rows=0, independent_seal="NOT VERIFIED",
                native_provider_warmup="NOT VERIFIED", subject="BLOCKED", full_B3_B4="BLOCKED")


if __name__ == "__main__":
    print(json.dumps(verify(), indent=2))
