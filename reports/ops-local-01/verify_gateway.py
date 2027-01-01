"""Run synthetic denial controls before enabling the single EAX entrypoint."""
import hashlib
import json
import os
import secrets
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[1]
NODE = shutil.which("node")
SERVER = HERE / "gateway.mjs"
NAME = "eax_local_probe"
TOOL = "read_eax_probe"
VERSION = "v26.15.1"
ENTRY = WORKTREE / "docs/notion-migration/START-HERE.md"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def identity(path):
    code = ("const fs=require('node:fs');const p=process.argv[1];"
            "const s=fs.lstatSync(p,{bigint:true});"
            "if(!s.isFile()||s.isSymbolicLink()||s.nlink!==1n)process.exit(2);"
            "console.log(JSON.stringify([fs.realpathSync.native(p),String(s.dev),String(s.ino)]));")
    return json.loads(subprocess.check_output([NODE, "-e", code, str(path)]))


def command(file, scope, pinned=None):
    real, dev, ino = pinned or identity(file)
    if pinned is None:
        assert os.path.normcase(real) == os.path.normcase(str(file)), file
    return [NODE, "--permission", f"--allow-fs-read={SERVER}", f"--allow-fs-read={file}",
            str(SERVER), str(file), dev, ino, scope]


def write_config(path, argv):
    data = {"mcpServers": {NAME: {"command": argv[0], "args": argv[1:]}}}
    with path.open("x", encoding="utf8") as f:
        json.dump(data, f, indent=2)


class Client:
    def __init__(self, argv):
        self.process = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.PIPE, text=True, encoding="utf8")
        self.id = 0

    def send(self, request):
        self.process.stdin.write(json.dumps({"jsonrpc": "2.0", **request}) + "\n")
        self.process.stdin.flush()

    def call(self, method, **args):
        self.id += 1
        self.send({"id": self.id, "method": method, "params": args})
        response = json.loads(self.process.stdout.readline())
        assert response["id"] == self.id
        return response

    def start(self, only_tools=True):
        r = self.call("initialize", protocolVersion="2025-11-25", capabilities={},
                      clientInfo={"name": "eax-ops-local-proof", "version": "1"})
        capabilities = r["result"]["capabilities"]
        assert "tools" in capabilities
        if only_tools:
            assert capabilities == {"tools": {}}
        self.send({"method": "notifications/initialized"})
        return sorted(capabilities)

    def probe(self):
        r = self.call("tools/call", name=TOOL, arguments={})
        return r["result"]["structuredContent"]

    def stop(self):
        self.process.stdin.close()
        try:
            assert self.process.wait(timeout=8) == 0
            assert self.process.stdout.read() == ""
        finally:
            if self.process.poll() is None:
                self.process.kill()
                self.process.wait(timeout=8)
            self.process.stdout.close()
            self.process.stderr.close()


def no_listener(pid):
    output = subprocess.check_output(["netstat", "-ano"], text=True, errors="replace")
    entries = [line.split() for line in output.splitlines()]
    return not any(row and row[0] in ("TCP", "UDP") and row[-1] == str(pid) for row in entries)


def denied(result, code):
    assert result.get("error", {}).get("code") == code and "result" not in result


def access_redirect(alias, pinned):
    c = Client(command(alias, "fixture", pinned))
    try:
        c.start()
        denied(c.call("tools/call", name=TOOL, arguments={}), -32001)
    finally:
        c.stop()


def permission_control(path, excluded):
    code = ("const fs=require('node:fs');"
            "try{if(process.argv[1]==='writeFileSync')fs.writeFileSync(process.argv[2],'write-control');"
            "else fs.readFileSync(process.argv[2]);}"
            "catch(e){console.log(e.code);process.exit(e.code==='ERR_ACCESS_DENIED'?0:2)}"
            "process.exit(3);")
    for operation, target in (("writeFileSync", path), ("readFileSync", excluded)):
        result = subprocess.run([NODE, "--permission", f"--allow-fs-read={path}", "-e", code,
                                 operation, str(target)], capture_output=True, text=True, timeout=8)
        assert result.returncode == 0 and result.stdout.strip() == "ERR_ACCESS_DENIED", operation


def network_permission_control():
    code = ("const report=e=>{console.log(e.code);process.exit(e.code==='ERR_ACCESS_DENIED'?0:2);};"
            "process.once('uncaughtException',report);"
            "const server=require('node:net').createServer().once('error',report);"
            "server.listen(0,'127.0.0.1',()=>{server.close();process.exitCode=3;});")
    result = subprocess.run([NODE, "--permission", "-e", code], capture_output=True, text=True, timeout=8)
    assert result.returncode == 0 and result.stdout.strip() == "ERR_ACCESS_DENIED"


def synthetic(runtime):
    fixture = runtime / "probe.txt"
    fixture.write_text("EAX-OPS-LOCAL-01 synthetic nonce " + secrets.token_hex(12) + "\n", encoding="utf8")
    excluded = runtime / "excluded.txt"
    excluded.write_text("synthetic excluded sentinel\n", encoding="utf8")
    before = digest(fixture)
    client = Client(command(fixture, "fixture"))
    try:
        denied(client.call("tools/list"), -32000)
        client.start()
        tools = client.call("tools/list")["result"]["tools"]
        assert [t["name"] for t in tools] == [TOOL] and tools[0]["annotations"]["readOnlyHint"]
        read = client.probe()
        assert read["sha256"] == before and read["physical_path"] == str(fixture)
        for action in ("write_file", "edit_file", "create_directory", "shell", "list_directory"):
            denied(client.call("tools/call", name=action, arguments={}), -32602)
        for value in ("..\\excluded.txt", "../excluded.txt", str(excluded), ".git/config",
                      ".env", "credentials.json", "account-data.json", "G7/sealed.bin", "MT5/terminal64.exe"):
            denied(client.call("tools/call", name=TOOL, arguments={"path": value}), -32602)
        denied(client.call("tools/call", name=TOOL, path=str(excluded)), -32602)
        denied(client.call("resources/read", uri=excluded.as_uri()), -32601)
        assert no_listener(client.process.pid)
        permission_control(fixture, excluded)
        network_permission_control()
        assert digest(fixture) == before
    finally:
        client.stop()

    pinned = identity(fixture)
    link = runtime / "symlink.txt"
    os.symlink(fixture, link)
    assert link.is_symlink()
    access_redirect(link, pinned)
    real_dir = runtime / "junction-target"
    real_dir.mkdir()
    real_file = real_dir / "marker.txt"
    real_file.write_text("synthetic junction sentinel", encoding="utf8")
    junction = runtime / "junction"
    env = {**os.environ, "EAX_TEST_JUNCTION": str(junction), "EAX_TEST_JUNCTION_TARGET": str(real_dir)}
    subprocess.run(["powershell.exe", "-NoProfile", "-NonInteractive", "-Command",
                    "New-Item -ItemType Junction -Path $env:EAX_TEST_JUNCTION "
                    "-Target $env:EAX_TEST_JUNCTION_TARGET -ErrorAction Stop | Out-Null"],
                   env=env, check=True, timeout=15)
    assert (junction / real_file.name).is_file()
    access_redirect(junction / real_file.name, identity(real_file))
    hard_target = runtime / "hard-target.txt"
    hard_target.write_text("synthetic hardlink sentinel", encoding="utf8")
    hard_identity = identity(hard_target)
    os.link(hard_target, runtime / "hard-alias.txt")
    access_redirect(hard_target, hard_identity)
    write_config(runtime / "fixture-mcp.json", command(fixture, "fixture"))
    return read


def main():
    assert NODE and subprocess.check_output([NODE, "--version"], text=True).strip() == VERSION
    runtime = Path(tempfile.mkdtemp(prefix="eax-ops-local-01-")).resolve()
    print(f"runtime={runtime}", flush=True)
    fixture = synthetic(runtime)
    entry = Client(command(ENTRY, "eax-entrypoint"))
    try:
        entry.start()
        result = entry.probe()
        expected = subprocess.check_output(["git", "show", "origin/main:docs/notion-migration/START-HERE.md"], cwd=WORKTREE)
        assert result["sha256"] == hashlib.sha256(expected.replace(b"\n", b"\r\n")).hexdigest() or (
            result["sha256"] == hashlib.sha256(expected).hexdigest())
        assert no_listener(entry.process.pid)
        denied(entry.call("tools/call", name=TOOL, arguments={"path": ".git/config"}), -32602)
    finally:
        entry.stop()
    write_config(runtime / "eax-entrypoint-mcp.json", command(ENTRY, "eax-entrypoint"))
    print(json.dumps({"runtime": str(runtime), "node": VERSION, "fixture": fixture, "eax_entrypoint": {
        key: value for key, value in result.items() if key != "text"},
        "controls": ["initialization", "tool-allowlist", "denied-writes", "excluded-and-traversal",
                     "resource-uri-denied", "windows-symlink", "windows-junction", "windows-hardlink",
                     "node-read-write-permissions", "node-network-permission", "no-listener", "stdio-eof"],
    }, indent=2))


if __name__ == "__main__":
    main()
