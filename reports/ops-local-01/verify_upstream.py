"""Compare the exact upstream release with the narrow EAX gateway on synthetic data."""
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.parse import urlparse

from verify_gateway import Client, HERE, NODE, no_listener

PACKAGE = "@modelcontextprotocol/server-filesystem"
VERSION = "2.6.0"
INTEGRITY = "sha512-F3+4O9CY/jEehp3k6vhmi//tD7/ZQ5WafKpfLfeoxS7MgwXpZR/uPqhLckaapy7Sbb0wGwwRPGy1rlIwHed8Fg=="


def main():
    staged = len(sys.argv) == 2
    directory = Path(sys.argv[1]).resolve() if staged else Path(tempfile.mkdtemp(prefix="eax-upstream-filesystem-")).resolve()
    package_json = directory / "package.json"
    lock = HERE / "upstream-package-lock.json"
    if not staged:
        package_json.write_text(json.dumps({"private": True, "dependencies": {PACKAGE: VERSION}}))
        if lock.exists():
            shutil.copyfile(lock, directory / lock.name.replace("upstream-", ""))
        npm = shutil.which("npm.cmd")
        operation = "ci" if lock.exists() else "install"
        subprocess.run([npm, operation, "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error",
                        "--registry=https://registry.npmjs.org"], cwd=directory, timeout=95, check=True)
    lock_bytes = (directory / "package-lock.json").read_bytes()
    packages = json.loads(lock_bytes)["packages"]
    exact = packages["node_modules/" + PACKAGE]
    assert exact["version"] == VERSION and exact["integrity"] == INTEGRITY
    assert all(urlparse(p["resolved"]).hostname == "registry.npmjs.org" and p["integrity"]
               for name, p in packages.items() if name)
    modules = directory / "node_modules"
    source = modules / PACKAGE / "dist/index.js"
    assert not lock.exists() or lock.read_bytes() == lock_bytes
    fixture_dir = Path(tempfile.mkdtemp(prefix="synthetic-", dir=directory))
    fixture = fixture_dir / "readable.txt"
    fixture.write_text("upstream synthetic data only\n", encoding="utf8")
    client = Client([NODE, "--permission", f"--allow-fs-read={modules}",
                     f"--allow-fs-read={fixture_dir}", str(source),
                     "--read-only", "--confine-roots", str(fixture_dir)])
    try:
        capabilities = client.start(only_tools=False)
        listed = client.call("tools/list")["result"]["tools"]
        assert listed and all(t.get("annotations", {}).get("readOnlyHint") for t in listed)
        read = client.call("tools/call", name="read_text_file", arguments={"path": str(fixture)})
        assert "upstream synthetic data only" in json.dumps(read) and not read["result"].get("isError")
        denial = client.call("tools/call", name="write_file",
                             arguments={"path": str(fixture), "content": "should be denied"})
        assert "error" in denial or denial.get("result", {}).get("isError")
        assert fixture.read_text().strip() == "upstream synthetic data only" and no_listener(client.process.pid)
    finally:
        client.stop()
    if not lock.exists():
        lock.write_bytes(lock_bytes)
    result = {"version": VERSION, "integrity": INTEGRITY, "locked_packages": len(packages)-1,
              "lock_sha256": hashlib.sha256(lock_bytes).hexdigest(),
              "runtime_tool_names": [t["name"] for t in listed], "write_denied": True,
              "capabilities": capabilities,
              "transport": "stdio", "network_endpoints": 0, "test_scope": "synthetic_only"}
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
