"""Launcher inputs only. Never open a terminal, a common channel or an AG source for writing."""
import json
import runpy
import secrets
import re
from hashlib import sha256
from pathlib import Path

OLD = Path(__file__).resolve().parent.parent/"ar03-p01"
MODES = ("Observer", "SplitAppend", "HardStop", "PartialStop", "MissedSlot", "WriteFail", "ClockFault")


def replay(stream):
    """Split exact prior bytes at SLOT 1. Restored Observe withholds its own 13 bytes."""
    v1 = runpy.run_path(str(OLD/"verify_p01.py"))
    v1["reference"](stream)
    if stream not in [(OLD/k/"ref_stream.frm").read_bytes() for k in ("restored","green")]:
        raise ValueError("unrecognized replay source")
    cut = sum(map(len, stream.splitlines(True)[:4]))
    if not 200 < cut < 4000:
        raise ValueError("no split")
    return stream[:cut], stream[cut:]


def bind(directory, mode, fault="S_NONE"):
    """Prepare a unique S include and a matching text request for AG custody."""
    if fault not in ("S_NONE", "S_FAIL_E", "S_SHORT_E", "S_FAIL_POLL", "S_FAIL_END", "S_RENEW",
                     "S_CLOCK_RESET", "S_CLOCK_JUMP", "S_STALE", "S_WRONG"):
        raise ValueError("unknown fault")
    if mode not in MODES:
        raise ValueError("unsupported scenario")
    directory.mkdir(exist_ok=False)
    run = "P01D_"+secrets.token_hex(16).upper()
    epoch = secrets.randbelow(2147483647)+1
    gate = "EAX_AR03_A0_R2S\\\\"+run+"_start.frm"
    record = dict(run=run, epoch=epoch, scenario=mode, fault=fault, dispatch="BLOCKED", hashes={})
    for role, file in [("S","S_binding.mqh"), ("R","R_request.txt")]:
        buf = (f'#define {role}_RUN_ID "{run}"\n#define {role}_EPOCH_ID {epoch}\n'
               f'#define {role}_START_GATE_FILE "{gate}"\n').encode()
        if role == "S":
            ref = Path(__file__).resolve().parent/"reference"/f"AR03Ref{mode}V2.mq5"
            record["wrapper_sha256"] = sha256(ref.read_bytes()).hexdigest()
            for key in ("MAX_PROBES","CADENCE_MS","HARD_STOP_MS"):
                value, = re.findall(rf"^#define R_{key}\s+(\d+)$",ref.read_text(encoding="utf8"),re.M)
                buf += f"#define S_{key} {value}\n".encode()
            buf += f"#define S_MISS {int(mode == 'MissedSlot')}\n#define S_FAULT {fault}\n".encode()
        with (directory/file).open("xb") as f:
            f.write(buf)
        record["hashes"][file] = sha256(buf).hexdigest()
    with (directory/"binding.json").open("x", encoding="ascii") as f:
        json.dump(record, f, sort_keys=True, indent=2)
    return record
