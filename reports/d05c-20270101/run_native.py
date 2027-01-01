"""Run the isolated D05-C fixture through the existing native MCP backend."""
import hashlib
import json
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "tooling-20270101"))
import native_benchmark as backend

REF = "6ea9a765b7ae285cbaa8fea395914d8dff9edb9c"
VENDOR = "research/pin-resources/jackjill/JackJill(bar)_MTF.mq5"
VENDOR_SHA = "f134768c53df9acfab85da4c9a871931d13eff93bccda1ee94134ee18d1385f3"
SUITE = "EAX_D05C_20270101"
MODES = {"D05CRed": -1, "D05CGreen": 0, "D05CProof": 0, "D05CStatic": 1, "D05CFresh": 2,
         "D05CGeneration": 3, "D05CDuplicate": 4, "D05CAlign": 5, "D05CShared": 6}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def save(name, data):
    with (HERE / "logs" / (name + ".json")).open("x", encoding="utf8") as f:
        json.dump(data, f, indent=2)


def terminal():
    c = backend.Editor.__new__(backend.Editor)
    config = json.loads(backend.CONFIG.read_text(encoding="utf-8-sig"))
    c.config = next(v for v in config["mcpServers"].values()
                    if v.get("serverUrl") == "http://127.0.0.1:22346/mcp")
    c.headers = {**c.config.get("headers", {}), "Content-Type": "application/json",
                 "Accept": "application/json, text/event-stream"}
    c.seq = 0
    c.rpc("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                         "clientInfo": {"name": "d05c-proof", "version": "1"}})
    c.rpc("notifications/initialized", {}, notification=True)
    allowed = {
        "get_trading_account_info", "get_workspace_info", "chart_open", "chart_add_expert",
        "get_expert_journal", "chart_close", "tester_prepare_config", "tester_run_backtest",
        "tester_wait", "tester_get_report", "get_tester_journal",
    }

    def call(tool, **args):
        if tool not in allowed:
            raise ValueError(tool)
        r = c.rpc("tools/call", {"name": tool, "arguments": args})
        if r.get("isError"):
            raise RuntimeError(tool)
        return r.get("structuredContent") or json.loads(next(x["text"] for x in r["content"] if x["type"] == "text"))
    return call


def demo(call):
    if call("get_trading_account_info")["account"]["type"] != "demo":
        raise SystemExit("STOP non-demo")


def write_once(path, payload):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("xb") as f:
        f.write(payload)
    assert path.read_bytes() == payload


def compile_native(path, tag, clean=True):
    result = backend.Editor().tool("compile_file", {"path": str(path)})
    save(tag + "-compile", result)
    summary = "\n".join(x.get("text", "") for x in result.get("content", []))
    print(summary, flush=True)
    if clean:
        assert "Compilation succeeded: 0 errors, 0 warnings" in summary
    else:
        assert "Compilation succeeded: 0 errors" in summary
    assert path.with_suffix(".ex5").is_file()


def vendor(root):
    original = subprocess.check_output(["git", "show", f"{REF}:{VENDOR}"], cwd=HERE)
    assert sha(original) == VENDOR_SHA
    dest = root / "Indicators" / SUITE / Path(VENDOR).name
    binary = dest.with_suffix(".ex5")
    manifest = HERE / "logs/vendor-hashes.json"
    if not manifest.exists():
        assert not binary.exists()
        write_once(dest, original)
        compile_native(dest, "vendor", clean=False)
        save("vendor-hashes", {"commit": REF, "source": VENDOR_SHA, "ex5": sha(binary.read_bytes())})
    hashes = json.loads(manifest.read_bytes())
    assert dest.read_bytes() == original and hashes["ex5"] == sha(binary.read_bytes())
    return hashes["ex5"]


def main():
    name, mode = sys.argv[1:]
    assert name in MODES and mode in ("chart", "tester")
    assert mode == "chart" or name in ("D05CGreen", "D05CProof")
    (HERE / "logs").mkdir(exist_ok=True)
    call = terminal()
    demo(call)
    print(f"ACCOUNT_TYPE demo {name} {mode}", flush=True)
    root = Path(call("get_workspace_info")["workspace"]["mql5_folder"])
    vendor_hash = vendor(root)
    tag = f"{name}-{mode}"
    if name == "D05CRed":
        source_path = HERE / "red.mq5.in"
    elif name == "D05CProof":
        source_path = HERE / "proof.mq5.in"
    else:
        source_path = HERE / "initial_green.mq5.in"
    source = source_path.read_text(encoding="utf8")
    cases_path = HERE / ("red_cases.mqh" if source_path.name == "red.mq5.in" else "cases.mqh")
    source = source.replace("%CASES%", cases_path.read_text()).replace("%EX5SHA%", vendor_hash)
    source = source.replace("%TAG%", name).replace("%MODE%", str(MODES[name])).encode("utf8")
    expert = root / "Experts" / SUITE / (name + ".mq5")
    binary = expert.with_suffix(".ex5")
    compiled_source = HERE / (name + ".mq5")
    if mode == "chart":
        assert not binary.exists()
        write_once(compiled_source, source)
        write_once(expert, source)
        compile_native(expert, tag)
    assert expert.read_bytes() == source == compiled_source.read_bytes()
    hashes = {"source": sha(source), "ex5": sha(binary.read_bytes()), "vendor_ex5": vendor_hash}
    if mode == "tester":
        assert hashes == json.loads((HERE / "logs" / f"{name}-chart-hashes.json").read_bytes())
    save(tag + "-hashes", hashes)
    demo(call)
    start = datetime.now()

    def time_window():
        return dict(datetime_from=(start - timedelta(seconds=1)).isoformat(timespec="seconds"),
                    datetime_to=(datetime.now() + timedelta(seconds=1)).isoformat(timespec="seconds"),
                    filter=name + "|", limit=10000)

    if mode == "chart":
        template = root / "Profiles/Templates/Default.tpl"
        if template.exists():
            raw = template.read_bytes()
            decoded = raw.decode("utf-16" if raw.startswith(b"\xff\xfe") else "utf-8-sig")
            assert "<expert" not in decoded.lower()
        chart = str(call("chart_open", symbol="EURUSD", period="M1")["chart_id"])
        try:
            save(tag + "-chart", {"chart_id": chart, "account_type": "demo"})
            call("chart_add_expert", chart_id=chart, expert_path=str(binary))
            for _ in range(30):
                time.sleep(2)
                journal = call("get_expert_journal", mql5_program_name=name, **time_window())
                if any("|END " in r["message"] for r in journal["records"]):
                    break
        finally:
            save(tag + "-closed", call("chart_close", chart_id=chart))
    else:
        config = root / "Profiles/Tester" / ("EAX_" + name + ".ini")
        assert not config.exists()
        call("tester_prepare_config", mql5_program_path=str(binary), output_path=str(config), symbol="EURUSD",
             timeframe="M1", model="open prices", optimization=False, genetic=False, forward_mode=0,
             from_date="2026-12-16T00:00:00", to_date="2026-12-17T00:00:00",
             leverage=200, deposit=10000, deposit_currency="USD", execution_delay=0)
        run = call("tester_run_backtest", config_path=str(config), wait=False)
        save(tag + "-run", run)
        status = call("tester_wait", run_id=run["run_id"], timeout_sec=60)
        save(tag + "-wait", status)
        assert status["status"] == "stopped"
        save(tag + "-report", call("tester_get_report", run_id=run["run_id"], file_format="json"))
        journal = call("get_tester_journal", **time_window())
    save(tag + "-journal", journal)
    for row in journal["records"]:
        if any(f"|{key} " in row["message"] for key in ("END", "CHECK", "WAIT", "INVALID_INIT")):
            print(row["message"])
    assert not journal["truncated"] and any("|END " in r["message"] for r in journal["records"])


if __name__ == "__main__":
    main()
