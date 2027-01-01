"""Verify native delta evidence and exercise its rejection paths in memory."""
import argparse
import difflib
import hashlib
import json
import math
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ARCHIVE = HERE.parent
sys.path.insert(0, str(ARCHIVE))
# Import by file path because both verifiers have the same filename.
from importlib.util import module_from_spec, spec_from_file_location
from run_delta import render

legacy_spec = spec_from_file_location("d05c_archive_verify", ARCHIVE / "verify.py")
legacy = module_from_spec(legacy_spec)
legacy_spec.loader.exec_module(legacy)

RED = "D05CDeltaRed-chart"
CHART = "D05CDeltaProof-chart"
TESTER = "D05CDeltaProof-tester"
TAGS = (RED, CHART, TESTER)
BASE_CHECKS = {
    "chart": (42, "087a917be2e9df288864d9c0f5098208180369b815ce2dd9996279d695b8bae3"),
    "tester": (38, "7d31ec0d4790cbb17a86c6e6fab8380783a291ae4a0961ba33637882f7076cc3"),
}
SUFFIXES = set("""
buy_accept sell_accept none_accept_no_delivery high_direction low_direction buy_mismatch
sell_mismatch none_mismatch buffer_mismatch invalid_value incomplete
invalid_preserves_first_delivery sell_delivery
""".split())
PROVIDERS = ("ar01_macd_", "ar01_jack_")
ADDED = {provider + suffix for provider in PROVIDERS for suffix in SUFFIXES}
RED_FAILURES = {provider + suffix for provider in PROVIDERS for suffix in """
high_direction low_direction buy_mismatch sell_mismatch none_mismatch buffer_mismatch
invalid_preserves_first_delivery
""".split()}
KINDS = {
    RED: ("chart", "closed", "compile", "hashes", "journal"),
    CHART: ("chart", "closed", "compile", "hashes", "journal"),
    TESTER: ("run", "wait", "report", "hashes", "journal"),
}
LABELS = ("native_before", "jack_early", "jack_late", "jack_period_change", "native_after")
FRAMES = ("1", "5", "15")
CHECK = re.compile(r"CHECK ([a-z0-9_]+) ok=([01])")
END = re.compile(r"END failures=(\d+) stage=(\d+) created=(\d+) released=(\d+) kept=(\d+) ack=(\d+) rejected=(\d+)")
END_KEYS = ("failures", "stage", "created", "released", "kept", "ack", "rejected")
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


def log(tag, kind):
    return f"logs/{tag}-{kind}.json"


PATHS = {log(tag, kind) for tag, kinds in KINDS.items() for kind in kinds} | {
    "D05CDeltaRed.mq5", "D05CDeltaProof.mq5", "source.diff", "direction-cases.mqh",
    "run_delta.py", "verify.py", "red_verifier.py", "ar05-red.json",
}


def read_evidence():
    return {path: (HERE / path).read_bytes() for path in sorted(PATHS) if (HERE / path).is_file()}


def load(data, path):
    try:
        return json.loads(data[path])
    except (UnicodeError, json.JSONDecodeError) as error:
        raise EvidenceError("malformed_json", path) from error


def check_manifest(data, manifest):
    need(set(manifest) == PATHS, "manifest_inventory")
    for path, expected in manifest.items():
        if path not in data:
            raise EvidenceError("missing_journal" if path.endswith("-journal.json") else "missing_artifact", path)
        need(isinstance(expected, str) and DIGEST.fullmatch(expected) and sha(data[path]) == expected,
             "artifact_hash_mismatch", path)


def expected_checks(mode):
    count, expected_hash = BASE_CHECKS[mode]
    raw = (ARCHIVE / log(f"D05CProof-{mode}", "journal")).read_bytes()
    need(sha(raw) == expected_hash, "archived_journal_hash_mismatch", mode)
    ids = {
        match[1] for row in json.loads(raw)["records"]
        if (match := CHECK.fullmatch(strip_tag(row["message"], "D05CProof", mode)))
    }
    need(len(ids) == count and not ids & ADDED, "archived_assertion_inventory", mode)
    return ids | ADDED


def strip_tag(message, name, mode):
    prefix = re.escape(name + "|")
    if mode == "tester":
        prefix = r"\d{4}\.\d{2}\.\d{2} \d{2}:\d{2}:\d{2}\s+" + prefix
    match = re.match(prefix, message) if isinstance(message, str) else None
    need(match is not None, "journal_record", name)
    return message[match.end():]


def journal_lines(data, tag):
    journal = load(data, log(tag, "journal"))
    need(journal.get("truncated") is False, "truncated_journal", tag)
    rows = journal.get("records")
    need(isinstance(rows, list) and type(journal.get("records_count")) is int
         and journal["records_count"] == len(rows) and rows, "journal_record_count", tag)
    name, mode = tag.split("-")
    return [strip_tag(row.get("message") if isinstance(row, dict) else None, name, mode) for row in rows]


def assertions(lines, tag, mode):
    checks = {}
    for line in lines:
        if not line.startswith("CHECK"):
            continue
        match = CHECK.fullmatch(line)
        need(match is not None, "malformed_assertion_result", line)
        name, result = match.groups()
        need(name not in checks, "duplicate_assertion", name)
        checks[name] = result
    expected = expected_checks(mode)
    need(expected <= checks.keys(), "missing_mandatory_assertion", sorted(expected - checks.keys()))
    need(len(checks) == len(expected), "unexpected_assertion_count", sorted(checks.keys() - expected))
    failures = {name for name, result in checks.items() if result == "0"}
    need(failures == (RED_FAILURES if tag == RED else set()), "assertion_outcomes", sorted(failures))
    ends = [line for line in lines if line.startswith("END")]
    need(len(ends) == 1 and lines[-1] == ends[0] and END.fullmatch(ends[0]), "invalid_end", tag)
    resources = dict(zip(END_KEYS, map(int, END.fullmatch(ends[0]).groups())))
    need(resources["rejected"] == 0, "final_release_rejected", tag)
    need(resources["stage"] == 4 and resources["failures"] == len(failures), "incomplete_run", tag)
    need(resources["created"] == resources["released"] == resources["kept"] + resources["ack"]
         and resources["kept"] > 0 and resources["ack"] > 0, "resource_balance", tag)
    return {"checks": len(checks), "failed_assertions": sorted(failures), "resources": resources}


def samples(lines):
    rows = {}
    for line in lines:
        if not line.startswith("SAMPLE "):
            continue
        label = line.split()[1]
        row = legacy.fields(line)
        key = label, row["tf"]
        need(label in LABELS and row["tf"] in FRAMES and key not in rows, "sample_identity", key)
        tf, opened, closed, cutoff, first, bars, shift = (
            int(row[k]) for k in ("tf", "open", "close", "cutoff", "first", "bars", "shift")
        )
        duration = 60 * tf
        need(0 < first <= opened and closed == opened + duration == cutoff // duration * duration
             and shift >= 1 and bars - shift >= (82 if label.startswith("jack") else 35),
             "sample_alignment", key)
        need(row["dir"] in {"-1", "0", "1"} and all(math.isfinite(float(row[k])) for k in ("a", "b")),
             "sample_value", key)
        rows[key] = row
    need(rows.keys() == {(label, tf) for label in LABELS for tf in FRAMES}, "sample_coverage")
    return rows


def inspect(data, tag, vendor):
    mode = tag.rsplit("-", 1)[1]
    lines = journal_lines(data, tag)
    result = assertions(lines, tag, mode)
    name = tag.split("-")[0]
    hashes = load(data, log(tag, "hashes"))
    need(hashes.get("source") == sha(data[f"{name}.mq5"]), "source_hash_mismatch", tag)
    need(DIGEST.fullmatch(hashes.get("ex5", "")) and hashes.get("vendor_ex5") == vendor, "binary_identity", tag)
    init = [legacy.fields(line) for line in lines if line.startswith("INIT ")]
    need(len(init) == 1 and init[0].get("source_ex5") == vendor
         and init[0].get("tester") == str(int(mode == "tester")), "runtime_identity", tag)
    if mode == "chart":
        chart = load(data, log(tag, "chart"))
        need(chart["account_type"] == "demo" and load(data, log(tag, "closed"))
             == {"ok": True, "chart_id": chart["chart_id"]}, "chart_cleanup", tag)
        compile_result = load(data, log(tag, "compile"))
        need(compile_result.get("isError") is False
             and "Compilation succeeded: 0 errors, 0 warnings" in json.dumps(compile_result), "compile", tag)
        missing, = [legacy.fields(line) for line in lines if line.startswith("MISSING ")]
        bad, = [legacy.fields(line) for line in lines if line.startswith("INVALID_INIT ")]
        need(missing["handle"] == "-1" and missing["error"] == "4802", "missing_indicator")
        need(bad["handle"] == "-1" or (int(bad["copied"]) != 1 and int(bad["bars"]) <= 0), "initialization_failure")
    else:
        need("HOST native_load_failures=chart_only" in lines, "tester_host_scope")
    return {**result, "journal_rows": len(lines), "hashes": hashes}, samples(lines)


def verify(data, manifest):
    check_manifest(data, manifest)
    pinned = legacy.read("vendor", "hashes")
    runs = {}
    observations = {}
    for tag in TAGS:
        runs[tag], observations[tag] = inspect(data, tag, pinned["ex5"])
    need(runs[CHART]["hashes"] == runs[TESTER]["hashes"], "chart_tester_identity")
    chart, tester = observations[CHART], observations[TESTER]
    parity = max(legacy.sample_delta(chart[key], tester[key]) for key in chart)
    replay, period_change = [], []
    for tf in FRAMES:
        early, late = tester["jack_early", tf], tester["jack_late", tf]
        need(int(late["now"]) > int(early["now"]) and int(late["shift"]) > int(early["shift"])
             and late["first"] == early["first"], "prefix_extension", tf)
        replay.append(legacy.sample_delta(early, late))
        changed = tester["jack_period_change", tf]
        need(all(early[key] == changed[key] for key in ("tf", "open", "close", "cutoff")), "period_change_alignment", tf)
        period_change.append(abs(float(early["a"]) - float(changed["a"])))
        need(legacy.sample_delta(tester["native_before", tf], tester["native_after", tf]) <= legacy.TOL,
             "native_restore_parity", tf)
    need(parity <= legacy.TOL and max(replay) <= legacy.TOL and max(period_change) > legacy.TOL, "sample_regression")
    prior_path = ARCHIVE.parent / "wp01-20270101/closure/proof/d05b/logs/D05BProof-chart-journal.json"
    prior = {}
    for record in json.loads(prior_path.read_bytes())["records"]:
        if "|SAMPLE macd_initial " in record["message"]:
            row = legacy.fields(record["message"])
            prior[row["tf"]] = {**row, "a": row["main"], "b": row["signal"]}
    need(prior.keys() == set(FRAMES), "d05b_macd_coverage")
    macd_delta = max(legacy.sample_delta(prior[tf], chart["native_before", tf]) for tf in FRAMES)
    need(macd_delta <= legacy.TOL, "d05b_macd_regression")
    report, run, wait = (load(data, log(TESTER, kind)) for kind in ("report", "run", "wait"))
    need(run["ok"] is True and wait["ok"] is True and wait["timed_out"] is False
         and wait["status"] == "stopped" and report["run_id"] == run["run_id"] == wait["run_id"]
         and report["symbol"] == "EURUSD" and report["generated_bars"] > 0 and report["generated_ticks"] > 0
         and all(type(report[key]) is int and report[key] == 0 for key in ("trades", "deals")), "tester_report")
    red_path, green_path = "D05CDeltaRed.mq5", "D05CDeltaProof.mq5"
    red, green = render("red"), render("green")
    need(data[red_path] == red and data[green_path] == green, "source_reproduction")
    diff = "".join(difflib.unified_diff(red.decode().splitlines(True), green.decode().splitlines(True),
                                        red_path, green_path)).encode()
    need(data["source.diff"] == diff, "source_diff")
    return {"runs": runs, "vendor": pinned, "tester_report": report,
            "parity": {"rows": len(chart), "max_abs_delta": parity, "tolerance": legacy.TOL,
                       "prior_d05b_macd_delta": macd_delta},
            "right_extension": {"max_abs_delta": max(replay), "period_change_max_abs_delta": max(period_change)}}


def negative_controls(data, manifest):
    path = log(CHART, "journal")
    reasons = (
        "missing_mandatory_assertion", "duplicate_assertion", "malformed_assertion_result",
        "unexpected_assertion_count", "final_release_rejected", "source_hash_mismatch",
        "artifact_hash_mismatch", "missing_journal", "truncated_journal",
    )
    results = {}
    for reason in reasons:
        changed, resealed = dict(data), dict(manifest)
        if reason == "missing_journal":
            changed.pop(path)
        elif reason == "artifact_hash_mismatch":
            changed[log(CHART, "compile")] += b" "
        elif reason == "source_hash_mismatch":
            source = "D05CDeltaProof.mq5"
            changed[source] += b"\n"
            resealed[source] = sha(changed[source])
        else:
            journal = load(data, path)
            rows = journal["records"]
            ix = next(i for i, row in enumerate(rows) if "|CHECK freshness_unattested " in row["message"])
            if reason == "missing_mandatory_assertion":
                rows.pop(ix)
            elif reason == "duplicate_assertion":
                rows.insert(ix, rows[ix].copy())
            elif reason == "malformed_assertion_result":
                rows[ix]["message"] = rows[ix]["message"].replace("ok=1", "ok=2")
            elif reason == "unexpected_assertion_count":
                rows.insert(ix, {**rows[ix], "message": "D05CDeltaProof|CHECK unexpected ok=1"})
            elif reason == "final_release_rejected":
                ending = rows[-1]["message"]
                rows[-1]["message"] = re.sub(r"ack=(\d+) rejected=0$", lambda m: f"ack={int(m[1]) - 1} rejected=1", ending)
            elif reason == "truncated_journal":
                journal["truncated"] = True
            journal["records_count"] = len(rows)
            changed[path] = json.dumps(journal).encode()
            resealed[path] = sha(changed[path])
        try:
            verify(changed, resealed)
        except EvidenceError as error:
            need(error.code == reason, "wrong_control_rejection", str(error))
            results[reason] = {"observed": error.code, "detail": str(error)}
        else:
            raise EvidenceError("control_accepted", reason)
    return results


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--seal", action="store_true", help="Capture once, from newly collected native evidence")
    args = parser.parse_args()
    data = read_evidence()
    path = HERE / "manifest.json"
    if args.seal:
        manifest = {name: sha(raw) for name, raw in data.items()}
    else:
        manifest = json.loads(path.read_bytes())
    result = verify(data, manifest)
    result["negative_controls"] = negative_controls(data, manifest)
    archive = json.loads((ARCHIVE / "verification.json").read_bytes())["sha256"]
    for name, expected in archive.items():
        need(sha((ARCHIVE / name).read_bytes()) == expected, "historical_artifact_hash_mismatch", name)
    historical_controls = {}
    for name in sorted(legacy.EXPECTED.keys() | {"D05CShared"}):
        outcome, _ = legacy.inspect(name, "chart")
        historical_controls[name] = outcome["failed_assertions"]
    result["archive"] = {"artifacts_matched": len(archive), "chart_failure_controls": historical_controls}
    if args.seal:
        with path.open("x", encoding="utf8", newline="\n") as file:
            json.dump(manifest, file, indent=2, sort_keys=True)
            file.write("\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
