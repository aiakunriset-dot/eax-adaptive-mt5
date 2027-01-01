"""Collect a real Codex CLI fixture ACK and prepare isolated IDE configuration."""
import hashlib
import json
import re
import secrets
import shutil
import subprocess
import sys
from pathlib import Path

from verify_gateway import NAME, TOOL

PROMPT = ("This is the owner-authorized EAX-OPS-LOCAL-01 synthetic fixture check. "
          "Use only the configured read_eax_probe MCP tool exactly once. Do not use shell, web, "
          "filesystem, other tools, or existing EAX workspaces. Return ACK SOP-EAX-20270101-01 and "
          "the tool's exact sha256, physical_path, physical_identity, and synthetic nonce. "
          "If the tool is unavailable, report BLOCKED.")


def write_config(runtime):
    source = json.loads((runtime / "fixture-mcp.json").read_text())
    config = source["mcpServers"][NAME]
    ag = runtime / "antigravity-fixture-workspace" / ".agents"
    ag.mkdir(parents=True, exist_ok=True)
    ag_file = ag / "mcp_config.json"
    ag_file.write_text(json.dumps({"mcpServers": {NAME: {
        **config, "enabledTools": [TOOL]}}}, indent=2), encoding="utf8")
    return config, ag_file.parent.parent


def parse_ack(stdout, expected, identity, fixture, nonce):
    calls = []
    messages = []
    unapproved = []
    for line in stdout.splitlines():
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue
        if event.get("type") != "item.completed":
            continue
        item = event.get("item", {})
        if item.get("type") == "mcp_tool_call":
            if item.get("server") == NAME and item.get("tool") == TOOL:
                calls.append(item)
            else:
                unapproved.append("different MCP")
        elif item.get("type") == "agent_message":
            messages.append(item.get("text", ""))
        elif item.get("type") in {"command_execution", "file_change", "web_search", "collab_tool_call"}:
            unapproved.append(item["type"])
    assert not unapproved, unapproved
    assert len(calls) == 1 and calls[0].get("status") == "completed", "Expected one completed MCP call"
    tool_result = json.dumps(calls[0], ensure_ascii=False)
    assert expected in tool_result and identity in tool_result and nonce in tool_result
    text = "\n".join(messages)
    assert "ACK" in text and "SOP-EAX-20270101-01" in text
    assert expected in text and identity in text and nonce in text
    assert str(fixture).lower() in text.replace("\\\\", "\\").lower()
    return {"agent": "Codex CLI", "tool": NAME + "/" + TOOL, "status": "VERIFIED",
            "ack": "SOP-EAX-20270101-01", "physical_path": str(fixture),
            "physical_identity": identity, "sha256": expected, "nonce": nonce}


def main():
    runtime = Path(sys.argv[1]).resolve()
    fixture = runtime / "probe.txt"
    cfg, ag = write_config(runtime)
    codex = shutil.which("codex")
    assert codex
    cwd = runtime / "codex-fixture-workspace"
    cwd.mkdir(exist_ok=True)
    transcript = runtime / "codex-ack.json"
    identity = ":".join(cfg["args"][-3:-1])
    prefix = "mcp_servers." + NAME + "."
    argv = [codex, "-a", "never", "exec", "--ignore-user-config", "--ephemeral", "--no-subagents",
            "--no-read-memories", "--skip-git-repo-check", "--web-search", "disabled",
            "--sandbox", "read-only", "--color", "never", "--json",
            "-c", prefix + "command=" + json.dumps(cfg["command"]),
            "-c", prefix + "args=" + json.dumps(cfg["args"]),
            "-c", prefix + "enabled_tools=" + json.dumps([TOOL]),
            "-c", prefix + "required=true", PROMPT]
    evidence = []
    for phase in ("before", "after"):
        if phase == "after":
            payload = ("EAX-OPS-LOCAL-01 synthetic nonce " + secrets.token_hex(12) + "\r\n").encode()
            with fixture.open("r+b") as f:
                f.write(payload)
                f.truncate()
        raw = fixture.read_bytes()
        expected = hashlib.sha256(raw).hexdigest()
        nonce = re.search(r"nonce ([a-f0-9]+)", raw.decode()).group(1)
        result = subprocess.run(argv, cwd=cwd, capture_output=True, text=True, encoding="utf8",
                                errors="replace", timeout=100)
        # This proof tracks tool identity and result fields, not full model transcripts.
        if result.returncode:
            allowed_errors = ["not logged in", "not allowed", "workspace is untrusted",
                              "stream disconnected", "failed to start", "connection closed",
                              "forbidden", "rate limit", "unauthorized", "unknown field"]
            output = (result.stdout + result.stderr).lower()
            print(json.dumps({"phase": phase, "exit": result.returncode,
                              "diagnostic": [keyword for keyword in allowed_errors if keyword in output]}))
            raise SystemExit(result.returncode)
        ack = parse_ack(result.stdout, expected, identity, fixture, nonce)
        evidence.append({"phase": phase, **ack})
        transcript.write_text(json.dumps(evidence, indent=2), encoding="utf8")
        print(json.dumps(evidence[-1]), flush=True)
    assert evidence[0]["sha256"] != evidence[1]["sha256"]
    print(json.dumps({"antigravity_workspace": str(ag), "claude_config": str(runtime / "fixture-mcp.json")}))


if __name__ == "__main__":
    main()
