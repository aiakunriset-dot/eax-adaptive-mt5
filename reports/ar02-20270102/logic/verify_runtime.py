"""Offline evidence check only. Reuse D05C Delta verify.py checks for AR02 service logs."""
import hashlib
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
DIGEST = re.compile(r"[0-9a-f]{64}")


class EvidenceError(ValueError):
    def __init__(self, code, detail=""):
        self.code = code
        super().__init__(f"{code}: {detail}")


def need(condition, code, detail=""):
    if not condition:
        raise EvidenceError(code, detail)


def sha(data):
    return hashlib.sha256(data).hexdigest()


RED = """peer_setup active_setup B1_precondition B1_fault_injected B1_preserve B1_peer
B2_first B2_immediate_duplicate B2_switch B2_return B2_precondition B2_replay logical_balance""".split()
GREEN = RED[:6] + "failed_request_blocked noop_restore baseline".split() + RED[6:-1]
GREEN += "identity_only generation_only static_period static_duplicate_tf".split()
GREEN += [f"abort_{fault}_tf{index}" for fault in range(1, 6) for index in range(3)]
GREEN += """abort_alias abort_candidate_alias reconfirm invalid none stale_freshness independent_slot
independent_tf commit_alias provider_direction_replay typed_change commit_baseline new_bar_once
old_causal_replay old_consumed_key drop_peer logical_balance""".split()
EXPECTED = {
    "Red": ["B1_preserve", "B2_replay"],
    "Green": [],
    "Identity": ["identity_only"],
    "Generation": ["generation_only"],
    "Ledger": ["B2_replay", "provider_direction_replay", "old_consumed_key"],
}


def check_run(name, lines):
    red = name == "Red"
    need(lines and lines[0] == "BEGIN synthetic lifecycle " + ("RED" if red else "GREEN"), "begin")
    need(lines[-1].startswith("END "), "truncated")
    checks = {}
    releases = set()
    kept = 0
    for text in lines[1:-1]:
        if text.startswith("CHECK"):
            m = re.fullmatch(r"CHECK (\w+) ok=([01])", text)
            need(m, "malformed")
            need(m[1] not in checks, "duplicate")
            checks[m[1]] = int(m[2])
        elif text.startswith("RELEASE"):
            m = re.fullmatch(r"RELEASE slot=[12] handle=(\d+) ack=1", text)
            need(m and m[1] not in releases, "release")
            releases.add(m[1])
        elif text.startswith("KEEP "):
            kept += 1
        else:
            need(text.startswith(("B1 ", "B2 ", "HANDLE ", "ABORT ")), "unexpected_record")
    need(list(checks) == (RED if red else GREEN), "inventory")
    failed = [k for k, v in checks.items() if not v]
    need(failed == EXPECTED[name], "verdict")
    b1 = "bound=0 gen=1->2 handle=104->-1 accepts=0" if red else "bound=1 gen=1->1 handle=104->104 accepts=1"
    need(lines.count("B1 switched=0 " + b1) == 1, "B1")
    duplicate = int(name in ("Red", "Ledger"))
    need(lines.count(f"B2 open=1797416100 gen=1->3 identity_match=1 accepts=1 second_delivery={duplicate}") == 1, "B2")
    total = 13 if red else 50
    need(kept == (0 if red else 6) and len(releases) + kept == total, "balance")
    need(lines[-1] == f"END failures={len(failed)} created={total} released={total} kept={kept} synthetic_acks={len(releases)}", "end")
    return dict(service=name, checks=len(checks), failed=failed, released=total, kept=kept)


def decode(phase, names):
    runs = []
    life = []
    for line in (HERE / (phase + ".native.txt")).read_text().splitlines():
        m = re.fullmatch(r"\w{2}\t0\t[\d:.]+\tAR02(\w+)\tAR02\1\|(.+)", line)
        need(m, "record")
        name, msg = m.groups()
        if msg.startswith("BEGIN "):
            runs.append((name, []))
            life.extend((name, action) for action in ("started", "stopped", "disabled"))
        need(runs and name == runs[-1][0], "service")
        runs[-1][1].append(msg)
    need([n for n, _ in runs] == names, "run_inventory")
    terminal = (HERE / (phase + ".terminal.txt")).read_text()
    need(re.findall(r"service 'AR02(\w+)' (\w+)", terminal) == life, "lifecycle")
    need("shutdown with 0" in terminal, "shutdown")
    return runs


def main():
    manifest = json.loads((HERE / "manifest.json").read_text())
    for path, expected in manifest.items():
        need(Path(path).name == path and DIGEST.fullmatch(expected), "manifest")
        need(sha((HERE / path).read_bytes()) == expected, "hash", path)
    for name in EXPECTED:
        log = "compile.log.txt" if name == "Red" else f"AR02{name}.compile.txt"
        need("Result: 0 errors, 0 warnings," in (HERE / log).read_text(), "compile", log)
    runs = decode("RED", ["Red"]) + decode("GREEN", ["Green", "Identity", "Generation", "Ledger", "Green"])
    results = [check_run(*r) for r in runs]
    good = runs[1][1]
    pos = next(i for i, v in enumerate(good) if v.startswith("CHECK "))
    negatives = {
        "truncated": good[:-1],
        "duplicate": good[:pos] + [good[pos]] + good[pos:],
        "inventory": good[:pos] + good[pos+1:],
        "malformed": good[:pos] + ["CHECK peer_setup ok=x"] + good[pos+1:],
        "release": [x.replace(" ack=1", " ack=0") for x in good],
    }
    for reason, bad in negatives.items():
        try:
            check_run("Green", bad)
        except EvidenceError as exc:
            need(exc.code == reason, "wrong_rejection", reason)
        else:
            raise EvidenceError("accepted_bad_log", reason)
    print(json.dumps(dict(scope="synthetic MQL5 services only", runs=results,
                          rejected_controls=list(negatives), artifacts=len(manifest),
                          B3_B4="BLOCKED"), indent=2))


if __name__ == "__main__":
    main()
