"""Inventory original resource Git blobs without checking out or loading them."""
import hashlib
import json
import re
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
BASE = "283abc76d6841392e4c34f34bac8a8978b25191e"
REF = "6ea9a765b7ae285cbaa8fea395914d8dff9edb9c"
ROOT = "research/pin-resources/"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=HERE)


def text(payload):
    if payload.startswith((b"\xff\xfe", b"\xfe\xff")):
        return payload.decode("utf-16")
    try:
        return payload.decode("utf-8-sig")
    except UnicodeDecodeError:
        return payload.decode("cp1252")


def source_fields(source):
    properties = dict(re.findall(r'(?m)^\s*#property\s+([a-z_0-9]+)\s+([^\r\n]+)', source))
    inputs = [dict(type=kind, name=name, default=value)
              for kind, name, value in re.findall(
        r'(?m)^\s*input\s+(?!group\b)(\w+)\s+(\w+)\s*=\s*((?:"[^"\r\n]*"|[^;"\r\n])+);', source)]
    buffers = [dict(index=int(i), name=n, kind=k) for i, n, k in re.findall(
        r'SetIndexBuffer\(\s*(\d+)\s*,\s*(\w+)\s*,\s*(\w+)', source)]
    dependencies = re.findall(r'(?m)^\s*#include\s+([^\r\n]+)', source)
    calls = set(re.findall(r'\b(i(?:ADX|RSI|CCI|Stochastic|MACD|Ichimoku|ATR|MA|Custom|Open|Close|Time|BarShift)'
                           r'|CopyRates|CopyBuffer|SymbolSelect|EventSetTimer|OnChartEvent|SendNotification'
                           r'|SendMail|ChartSetSymbolPeriod|ObjectCreate)\s*\(', source))
    flags = [name for name, pattern in {
        "imports": r'(?m)^\s*#import\b',
        "web_request": r'\bWebRequest\s*\(',
        "order_api": r'\bOrderSend\s*\(',
        "license_notice": r'(?i)\b(?:SPDX-License-Identifier|GNU General Public License|MIT License|Apache License)\b',
    }.items() if re.search(pattern, source)]
    return {"properties": properties, "inputs": inputs, "buffer_bindings": buffers,
            "includes": dependencies, "api_mentions": sorted(calls), "flags": flags}


def main():
    manifest = json.loads(git("show", REF + ":" + ROOT + "manifest.json"))
    expected = {ROOT + row["path"]: row for row in manifest["files"]}
    checksums = dict(line.split(maxsplit=1)[::-1]
                     for line in git("show", REF + ":" + ROOT + "SHA256SUMS").decode().splitlines() if line)
    rows = []
    for entry in git("ls-tree", "--full-tree", "-r", "-z", REF).decode().split("\0"):
        if not entry:
            continue
        spec, path = entry.split("\t", 1)
        if not path.lower().endswith((".mq5", ".ex5")) or path.startswith("mql5/"):
            continue
        blob = spec.split()[2]
        raw = git("cat-file", "blob", blob)
        row = {"path": path, "git_blob": blob, "bytes": len(raw),
               "sha256": hashlib.sha256(raw).hexdigest(), "runtime_status": "NOT VERIFIED"}
        if path in expected:
            original = expected[path]
            assert (blob, row["sha256"], len(raw)) == (
                original["git_blob_sha1"], original["sha256"], original["bytes"])
            assert checksums[original["path"]] == row["sha256"]
            assert git("show", manifest["source_commit"] + ":" + Path(path).name) == raw
            row["provenance"] = "Owner-uploaded fixture declared in resource manifest"
        else:
            row["provenance"] = "Owner-directed root upload in resource tip"
        if path.endswith(".mq5"):
            row["source"] = source_fields(text(raw))
        else:
            row["inspection"] = "Opaque EX5; version, inputs, buffers and source equivalence are unverified"
        rows.append(row)
    assert expected.keys() <= {r["path"] for r in rows}
    print(json.dumps({"baseline": BASE, "resource_commit": REF,
                      "original_upload_commit": manifest["source_commit"], "manifest_verified": len(expected),
                      "files": rows}, indent=2))


if __name__ == "__main__":
    main()
