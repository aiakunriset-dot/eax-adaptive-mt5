"""Check native D05-C logs and preserve bounded verification metrics."""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
LOGS = HERE / "logs"
TOL = 1e-10
STATIC = {"invalid_period_preserved", "invalid_rms_preserved", "duplicate_tf_preserved"}
GENERATION = {"stale_generation", "old_native_rejected_after_restore"}
EXPECTED = {
    "D05CRed": STATIC | GENERATION | {"freshness_advanced_quote", "duplicate_signal", "old_source_gap"},
    "D05CGreen": set(),
    "D05CProof": set(),
    "D05CStatic": STATIC,
    "D05CFresh": {"freshness_advanced_quote", "changed_quote_no_delivery"},
    "D05CGeneration": GENERATION,
    "D05CDuplicate": {"duplicate_signal"},
    "D05CAlign": {"old_source_gap"},
}


def read(tag, kind):
    return json.loads((LOGS / f"{tag}-{kind}.json").read_bytes())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def fields(line):
    return dict(piece.split("=", 1) for piece in line.split() if "=" in piece)


def sample_delta(a, b):
    stable = ("tf", "open", "close", "cutoff", "dir")
    assert all(a[key] == b[key] for key in stable), (a, b)
    return max(abs(float(a[k]) - float(b[k])) for k in ("a", "b"))


def inspect(name, mode):
    tag = f"{name}-{mode}"
    journal = read(tag, "journal")
    assert not journal["truncated"] and len(journal["records"]) == journal["records_count"]
    lines = [r["message"].split("|", 1)[1] for r in journal["records"]]
    checks = [line.split() for line in lines if line.startswith("CHECK ")]
    assert len({p[1] for p in checks}) == len(checks)
    failed = {p[1] for p in checks if p[2] == "ok=0"}
    present = {p[1] for p in checks}
    required = STATIC | GENERATION | {
        "native_shared_handles", "native_to_custom", "old_native_block", "peer_after_custom_bind",
        "wrong_tf", "wrong_identity", "old_source_gap", "forming_source", "incomplete",
        "empty_buffer", "freshness_positive_fixture", "freshness_advanced_quote",
        "freshness_old_epoch", "same_config_no_op", "typed_input_rebind",
        "prefix_closed_samples_stable", "partial_rebind_fail_closed", "rollback_shared_handle_kept",
        "peer_after_rollback", "custom_to_native", "native_regression", "release_balance",
    }
    assert required <= present
    if name == "D05CProof":
        assert {"warmup_boundary", "detect_planted_closed_bar_revision",
                "native_unattested_no_delivery", "changed_quote_no_delivery", "duplicate_signal"} <= present
        if mode == "chart":
            assert {"custom_native_parameter_metadata", "changed_native_parameter_metadata",
                    "missing_indicator", "failed_initialization_no_data"} <= present
    end, = [fields(line) for line in lines if line.startswith("END ")]
    assert int(end["failures"]) == len(failed) and int(end["stage"]) == 4
    assert int(end["created"]) == int(end["released"])
    assert int(end["released"]) == sum(int(end[k]) for k in ("kept", "ack", "rejected"))
    assert "timeout" not in failed
    if name == "D05CShared":
        assert "rollback_shared_handle_kept" in failed
        assert failed <= {"rollback_shared_handle_kept", "peer_after_custom_bind", "peer_after_rollback"}
    else:
        assert failed == EXPECTED[name], (tag, failed)
    if mode == "chart":
        chart = read(tag, "chart")
        assert chart["account_type"] == "demo"
        assert read(tag, "closed") == {"ok": True, "chart_id": chart["chart_id"]}
        assert "Compilation succeeded: 0 errors, 0 warnings" in json.dumps(read(tag, "compile"))
    hashes = read(tag, "hashes")
    assert hashes["source"] == digest(HERE / f"{name}.mq5")
    assert hashes["vendor_ex5"] == read("vendor", "hashes")["ex5"]
    if mode == "chart":
        missing, = [fields(line) for line in lines if line.startswith("MISSING ")]
        assert missing["handle"] == "-1" and missing["error"] == "4802"
        bad, = [fields(line) for line in lines if line.startswith("INVALID_INIT ")]
        assert int(bad["handle"]) == -1 or (int(bad["copied"]) != 1 and int(bad["bars"]) <= 0)
    else:
        assert "HOST native_load_failures=chart_only" in lines
        missing = bad = "chart_only"
    samples = {}
    labels = {"native_before", "jack_early", "jack_late", "jack_period_change", "native_after"}
    for line in lines:
        if not line.startswith("SAMPLE "):
            continue
        label = line.split()[1]
        assert label in labels
        row = fields(line)
        assert (label, row["tf"]) not in samples
        tf, bar_open, close, cutoff, bars, shift, first = (
            int(row[key]) for key in ("tf", "open", "close", "cutoff", "bars", "shift", "first")
        )
        assert tf in (1, 5, 15) and 0 < first <= bar_open
        assert close == bar_open + 60 * tf == cutoff // (60 * tf) * (60 * tf)
        assert shift >= 1 and bars - shift >= (82 if label.startswith("jack") else 35)
        samples[label, row["tf"]] = row
    assert samples.keys() == {(label, str(tf)) for label in labels for tf in (1, 5, 15)}
    summary = {"checks": len(checks), "failed_assertions": sorted(failed),
               "journal_rows": len(lines), "resources": end, "hashes": hashes,
               "missing": missing, "invalid_initialization": bad}
    return summary, samples


def main():
    chart_summary, chart = inspect("D05CProof", "chart")
    tester_summary, tester = inspect("D05CProof", "tester")
    assert chart_summary["hashes"] == tester_summary["hashes"]
    parity = max(sample_delta(chart[k], tester[k]) for k in chart)
    assert parity <= TOL, parity
    changed = []
    replay = []
    for tf in ("1", "5", "15"):
        early, late = tester["jack_early", tf], tester["jack_late", tf]
        assert int(late["now"]) > int(early["now"])
        assert int(late["shift"]) > int(early["shift"])
        assert late["first"] == early["first"]
        replay.append(sample_delta(early, late))
        change = tester["jack_period_change", tf]
        assert all(early[k] == change[k] for k in ("tf", "open", "close", "cutoff"))
        changed.append(abs(float(early["a"]) - float(change["a"])))
        assert sample_delta(tester["native_before", tf], tester["native_after", tf]) <= TOL
    assert max(replay) <= TOL and max(changed) > TOL
    recovered = HERE.parent / "wp01-20270101/closure/proof/d05b/logs/D05BProof-chart-journal.json"
    baseline = json.loads(recovered.read_bytes())
    macd = {}
    for record in baseline["records"]:
        line = record["message"].split("|", 1)[1]
        if line.startswith("SAMPLE macd_initial "):
            row = fields(line)
            row.update(a=row["main"], b=row["signal"])
            macd[row["tf"]] = row
    assert set(macd) == {"1", "5", "15"}
    regression = max(sample_delta(macd[tf], chart["native_before", tf]) for tf in macd)
    assert regression <= TOL
    report = read("D05CProof-tester", "report")
    run = read("D05CProof-tester", "run")
    assert str(report["run_id"]) == str(run["run_id"])
    assert report["trades"] == report["deals"] == 0
    assert report["generated_bars"] > 0 and report["generated_ticks"] > 0
    configs = {"native_before": "MACD", "native_after": "MACD",
               "jack_early": "Jack20", "jack_late": "Jack20", "jack_period_change": "Jack20.5"}
    unique_samples = {(configs[label], tf, row["open"]) for (label, tf), row in chart.items()}
    runs = {"D05CProof-chart": chart_summary, "D05CProof-tester": tester_summary}
    for name in ("D05CRed", "D05CGreen", "D05CStatic", "D05CFresh", "D05CGeneration", "D05CDuplicate", "D05CAlign", "D05CShared"):
        runs[name + "-chart"], _ = inspect(name, "chart")
    result = {
        "runs": runs,
        "vendor": read("vendor", "hashes"),
        "tester_report": report,
        "parity": {"rows": len(chart), "unique_native_samples": len(unique_samples), "cutoff": next(iter(chart.values()))["cutoff"],
                   "max_abs_delta": parity, "tolerance": TOL, "prior_d05b_macd_delta": regression},
        "right_extension": {"tester_closed_bars": 3, "max_abs_delta": max(replay),
                            "period_change_max_abs_delta": max(changed)},
        "initial_tester_attempt": read("D05CGreen-tester", "report"),
        "sha256": {p.relative_to(HERE).as_posix(): digest(p) for p in sorted(HERE.rglob("*"))
                   if p.is_file() and p.name != "verification.json" and "__pycache__" not in p.parts},
    }
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
