"""Run the targeted D05-C controls with the archived native MCP driver."""
import json
import os
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
ARCHIVE = HERE.parent
OUTPUT = Path(os.environ.get("EAX_D05C_DELTA_OUTPUT", str(HERE))).resolve()
sys.path.insert(0, str(ARCHIVE))
import run_native as native

BASE_SHA = "3cfb7a60847bed60764e97548bc805ca0fa8654036b2b62a0b7531c99e4035d7"
NAMES = {"red": "D05CDeltaRed", "green": "D05CDeltaProof"}
SUITE = "EAX_D05C_Delta_01"
DIRECTION = """bool BufferDirection(Provider provider,double a,double b,int &direction)
{
   if(!NativeValue(a)||!NativeValue(b))return false;
   if(provider==MACD)
   {
      direction=a>b?1:(a<b?-1:0);
      return true;
   }
   if(provider!=JACK)return false;
   direction=Side(a);
   return b==direction;
}
"""


def replace_one(source, old, new):
    if source.count(old) != 1:
        raise ValueError(f"Expected one source anchor: {old}")
    return source.replace(old, new, 1)


def render(phase):
    name = NAMES[phase]
    baseline = (ARCHIVE / "D05CProof.mq5").read_bytes()
    assert native.sha(baseline) == BASE_SHA
    source = baseline.decode("utf8")
    source = replace_one(source, '#define TAG "D05CProof|"', f'#define TAG "{name}|"')
    cases = (HERE / "direction-cases.mqh").read_text(encoding="utf8")
    source = replace_one(source, "bool Snapshot(", cases + "\nbool Snapshot(")
    for label, array, scenario in (
        ("ar01_macd_", "native", "native_before"),
        ("ar01_jack_", "prefix", "jack_early"),
    ):
        anchor = f'if(!Snapshot(e,{array},"{scenario}"))return;'
        source = replace_one(source, anchor, anchor + f'\n      DirectionCases("{label}",{array}[1],{array}[2]);')
    if phase == "green":
        side = "int Side(double value){return value>0.0?1:(value<0.0?-1:0);}\n"
        source = replace_one(source, side, side + "\n" + DIRECTION)
        source = replace_one(source, "||!NativeValue(s.a)||!NativeValue(s.b)", "")
        anchor = "      return (MODE==3||s.generation==generation)"
        source = replace_one(source, anchor, """      int expected_direction;
      if(!BufferDirection(provider,s.a,s.b,expected_direction)||s.direction!=expected_direction)return false;
""" + anchor)
        source = replace_one(
            source,
            "      int direction=Side(provider==JACK?a[0]:a[0]-b[0]);\n"
            "      if(provider==JACK&&b[0]!=direction)return false;",
            "      int direction;\n      if(!BufferDirection(provider,a[0],b[0],direction))return false;",
        )
    return source.encode("utf8")


def pinned_vendor(root):
    evidence = json.loads((ARCHIVE / "logs/vendor-hashes.json").read_bytes())
    original = subprocess.check_output(["git", "show", f"{native.REF}:{native.VENDOR}"], cwd=HERE)
    dest = root / "Indicators" / native.SUITE / Path(native.VENDOR).name
    assert evidence["commit"] == native.REF and evidence["source"] == native.sha(original) == native.VENDOR_SHA
    assert dest.read_bytes() == original
    assert native.sha(dest.with_suffix(".ex5").read_bytes()) == evidence["ex5"]
    return evidence["ex5"]


def run(phase, mode):
    name = NAMES[phase]
    assert mode == "chart" or (phase, mode) == ("green", "tester")
    (OUTPUT / "logs").mkdir(parents=True, exist_ok=True)
    native.HERE = OUTPUT
    call = native.terminal()
    native.demo(call)
    root = Path(call("get_workspace_info")["workspace"]["mql5_folder"])
    vendor_hash = pinned_vendor(root)
    expert = root / "Experts" / SUITE / (name + ".mq5")
    binary = expert.with_suffix(".ex5")
    source = render(phase)
    generated = OUTPUT / (name + ".mq5")
    tag = f"{name}-{mode}"
    if mode == "chart":
        assert not binary.exists()
        if not generated.exists():
            native.write_once(generated, source)
        assert generated.read_bytes() == source
        native.write_once(expert, source)
        native.compile_native(expert, tag)
    assert expert.read_bytes() == source == generated.read_bytes()
    hashes = {"source": native.sha(source), "ex5": native.sha(binary.read_bytes()), "vendor_ex5": vendor_hash}
    if mode == "tester":
        assert hashes == json.loads((OUTPUT / "logs" / f"{name}-chart-hashes.json").read_bytes())
    native.save(tag + "-hashes", hashes)
    native.demo(call)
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
            native.save(tag + "-chart", {"chart_id": chart, "account_type": "demo"})
            call("chart_add_expert", chart_id=chart, expert_path=str(binary))
            for _ in range(30):
                time.sleep(2)
                journal = call("get_expert_journal", mql5_program_name=name, **time_window())
                if any("|END " in row["message"] for row in journal["records"]):
                    break
        finally:
            native.save(tag + "-closed", call("chart_close", chart_id=chart))
    else:
        config = root / "Profiles/Tester" / ("EAX_" + name + ".ini")
        assert not config.exists()
        call("tester_prepare_config", mql5_program_path=str(binary), output_path=str(config), symbol="EURUSD",
             timeframe="M1", model="open prices", optimization=False, genetic=False, forward_mode=0,
             from_date="2026-12-16T00:00:00", to_date="2026-12-17T00:00:00",
             leverage=200, deposit=10000, deposit_currency="USD", execution_delay=0)
        run_info = call("tester_run_backtest", config_path=str(config), wait=False)
        native.save(tag + "-run", run_info)
        status = call("tester_wait", run_id=run_info["run_id"], timeout_sec=60)
        native.save(tag + "-wait", status)
        assert status["status"] == "stopped"
        native.save(tag + "-report", call("tester_get_report", run_id=run_info["run_id"], file_format="json"))
        journal = call("get_tester_journal", **time_window())
    native.save(tag + "-journal", journal)
    for row in journal["records"]:
        if "|END " in row["message"] or "|CHECK " in row["message"] and " ok=0" in row["message"]:
            print(row["message"])
    assert not journal["truncated"] and any("|END " in row["message"] for row in journal["records"])


if __name__ == "__main__":
    run(*sys.argv[1:])
