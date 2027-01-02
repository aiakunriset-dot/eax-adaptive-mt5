"""Verify native output and build the evidence manifest for the bounded delta."""
import hashlib
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
LOGS = HERE / "logs"
GREEN = "D05DeltaGreen"
RED = "D05DeltaRed2"
TOLERANCE = 1e-10
EXPECTED_MUTATIONS = {
    "D05DeltaR01": {
        "period_only_rebind", "tf_only_rebind", "native_changed_identity_read",
        "restored_but_old_observation_rejected",
    },
    "D05DeltaR02": {
        "controlled_unattested_positive_inputs", "disconnect", "unsynchronized",
        "causal_data_required", "old_epoch", "old_generation",
        "wrong_attested_quote", "reconnect_rejects_old_r1_attestation",
    },
    "D05DeltaR03": {"drop_keeps_peer_alias", "rollback_keeps_peer_alias", "peer_reads_after_drop_and_rollback"},
    "D05DeltaR04": {"missing_directional_frame", "missing_permission_frame", "duplicate_frame"},
    "D05DeltaR06": {"prior_bar_gap"},
}


def read(stem, kind):
    return json.loads((LOGS / f"{stem}-{kind}.json").read_bytes())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def fields(line):
    return dict(piece.split("=", 1) for piece in line.split() if "=" in piece)


def inspect(name, mode):
    stem = f"{name}-{mode}"
    journal = read(stem, "journal")
    assert not journal["truncated"], stem
    lines = [row["message"].split("|", 1)[1] for row in journal["records"]]
    assert len([x for x in lines if x.startswith("INIT ")]) == 1
    ends = [fields(x) for x in lines if x.startswith("END ")]
    assert len(ends) == 1, stem
    end = {key: int(value) for key, value in ends[0].items()}
    assert end["stage"] == (2 if name == RED else 4), (stem, end)
    assert end["created"] == end["released"] and end["owned"] == 0
    assert end["attempts_release"] == end["acks"] + end["rejects"]
    assert end["created"] == end["attempts_release"] + end["kept"]
    checks = [line.split(" ") for line in lines if line.startswith("CHECK ")]
    assert len({entry[2] for entry in checks}) == len(checks)
    failed = {entry[2] for entry in checks if entry[3] == "ok=0"}
    assert "timeout" not in failed and end["failures"] == len(failed)
    hashes = read(stem, "hashes")
    assert hashes["local"] == digest(HERE / f"{name}.mq5")
    assert all(re.fullmatch("[a-f0-9]{64}", value) for value in hashes.values())
    assert any(line.startswith("SHARED native_equal=1 ") for line in lines)
    if mode == "chart":
        compile_result = read(stem, "compile")
        assert "Compilation succeeded: 0 errors, 0 warnings" in json.dumps(compile_result)
        chart = read(stem, "chart")
        assert chart["account_type"] == "demo"
        closed = read(stem, "closed")
        assert closed["ok"] and closed["chart_id"] == chart["chart_id"], stem
    samples = {}
    for line in lines:
        if not line.startswith("SAMPLE "):
            continue
        label = line.split()[1]
        row = fields(line)
        tf = int(row["tf"])
        first, bar_open, bar_close, cutoff, bars, shift = (
            int(row[key]) for key in ("history_first", "open", "close", "cutoff", "bars", "shift")
        )
        duration = 60 * tf
        assert first <= bar_open < bar_close <= cutoff and bars > shift >= 1
        assert bar_close == bar_open + duration == cutoff // duration * duration
        assert (label, tf) not in samples
        samples[label, tf] = row
    return {"checks": len(checks), "failed": sorted(failed), "journal_rows": len(lines),
            "samples": samples, "resources": end, "hashes": hashes}


def main():
    chart = inspect(GREEN, "chart")
    tester = inspect(GREEN, "tester")
    red = inspect(RED, "chart")
    assert {"period_only_rebind", "controlled_unattested_positive_inputs",
            "drop_keeps_peer_alias", "rollback_keeps_peer_alias", "duplicate_frame",
            "prior_bar_gap"} <= set(red["failed"])
    assert not chart["failed"] and not tester["failed"]
    assert chart["resources"]["rejects"] == 0 and chart["resources"]["kept"] == 2
    assert chart["hashes"] == tester["hashes"]
    assert chart["samples"].keys() == tester["samples"].keys()
    exact = ("g", "open", "close", "cutoff", "dir", "perm", "key")
    max_delta = 0.0
    identities = set()
    cutoffs = set()
    for sample, row in chart["samples"].items():
        peer = tester["samples"][sample]
        assert all(row[key] == peer[key] for key in exact), sample
        for key in ("main", "signal"):
            max_delta = max(max_delta, abs(float(row[key]) - float(peer[key])))
        # The active-set suffix is a binding identity. A native sample is
        # unique by provider/input, timeframe and source bar.
        identities.add((row["key"].split("|ENUM_TIMEFRAMES:", 1)[0], row["tf"], row["open"]))
        cutoffs.add(row["cutoff"])
    assert max_delta <= TOLERANCE, max_delta
    cases = {f"{RED}-chart": red, f"{GREEN}-chart": chart, f"{GREEN}-tester": tester}
    for name, expected in EXPECTED_MUTATIONS.items():
        outcome = inspect(name, "chart")
        assert set(outcome["failed"]) == expected, (name, outcome["failed"])
        cases[f"{name}-chart"] = outcome
    stem = f"{GREEN}-tester"
    run = read(stem, "run")
    wait = read(stem, "wait")
    report = read(stem, "report")
    assert wait["status"] == "stopped" and str(run["run_id"]) == str(report["run_id"])
    assert report["deals"] == report["trades"] == 0
    assert report["generated_bars"] > 0 and report["generated_ticks"] > 0
    for case in cases.values():
        case["sample_rows"] = len(case.pop("samples"))
    print(json.dumps({
        "runs": cases,
        "parity": {"rows": chart["sample_rows"], "unique_samples": len(identities),
                   "cutoffs": sorted(cutoffs), "max_buffer_delta": max_delta, "tolerance": TOLERANCE},
        "tester_report": report,
        "sha256": {path.relative_to(HERE).as_posix(): digest(path) for path in sorted(HERE.rglob("*"))
                   if path.is_file() and path.name not in {"verification.json", "VERIFY.txt", "SHA256.json"}
                   and "__pycache__" not in path.parts},
    }, indent=2))


if __name__ == "__main__":
    main()
