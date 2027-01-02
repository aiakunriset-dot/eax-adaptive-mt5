"""AR02 delta verifier v1. Use python -B -I verify_delta.py from checkout or extracted package."""
import difflib
import hashlib
import json
from pathlib import Path
import re
import runpy
import tempfile
import zipfile

D = Path(__file__).resolve().parent
ZIP = "eax-ar02-native-synth-subject-audit-20270102.zip"
Q = D / "audit.py" if (D / "audit.py").exists() else D.parent / "native-synth-qa/audit.py"
Z = D / ZIP if (D / ZIP).exists() else D.parent / "native-synth-subject" / ZIP


def need(ok, reason):
    if not ok:
        raise ValueError(reason)


def sha(path):
    return hashlib.sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()


need(sha(Q) == "c3e10cb08c1d4cb0381a28acab81faa8f184118c29f5b8389f36d7b3a70192c9", "QA drift")
qa = runpy.run_path(str(Q))
need(hashlib.sha256(Z.read_bytes()).hexdigest() == qa["DIGEST"], "archive drift")


def ownership(msgs, mutant=""):
    pending = 0
    dropping = None
    for m in msgs:
        if dropping is not None:
            need(m.startswith(("KEEP ", "RELEASE ")) and m.endswith("reason=drop")
                 and dropping in m, "drop order" if m.startswith(("KEEP ", "RELEASE ", "HANDLE ")) else "unclosed")
        if m.endswith("reason=drop"):
            tf = int(re.search(r" tf=(\d+) ", m)[1])
            need(dropping or tf == 1, "drop")
            prefix = m.split(" tf=")[0].split(" ", 1)[1]
            dropping = None if tf == 15 else prefix + " tf=" + str({1: 5, 5: 15}[tf]) + " "
        if m.startswith("HANDLE ") and m.endswith("_cand"):
            pending += 1
            need(pending <= 3, "candidate order")
        elif m.startswith("COMMIT "):
            need(pending == 3, "commit")
            pending = 0
        elif m.startswith("ABORT "):
            pending = 0
    need(pending == 0 and dropping is None, "unclosed")
    report = qa["replay"](msgs)
    issues = report["issues"]
    if mutant == "Commit":
        need("retire_old" in issues and "owners" in issues and "last owner" in issues
             and "unclosed" not in issues and "ack" not in issues, "commit mutant")
    elif mutant == "Owner":
        need("last owner" in issues and issues["ack"]["count"] == 9 and
             "unclosed" not in issues and "owners=2 ack=1" in issues["last owner"]["first"][1], "owner mutant")
    elif issues:
        raise ValueError(next(iter(issues)))
    return report


def archived(root):
    with zipfile.ZipFile(Z) as bundle:
        bundle.extractall(root)  # exact externally pinned and previously path-checked bytes only
    sub = root / "subject"
    v = runpy.run_path(str(sub / "verify_subject.py"))
    verified = v["verify"](root / "oracle")
    need(verified == json.loads((sub / "verification.json").read_bytes()), "archived verifier")
    need(verified["f06_negative_controls_count"] == 10, "prior controls")
    summaries, negatives = {}, []
    for family, meta in json.loads((sub / "provenance.json").read_bytes())["sessions"].items():
        streams = v["split_native_file"](sub / meta["normalized_native_file"], meta["services"])
        for svc, tag, msgs in streams:
            key = svc if family == "MUTANTS" else family
            summaries[key] = ownership(msgs, svc.removeprefix("AR02SubMut"))
            if family != "GREEN":
                continue
            parse = v["parse_service_stream"]
            cases = list(qa["challenges"](parse, svc, tag, msgs))
            swapped = msgs.copy()
            swapped[6], swapped[7] = swapped[7], swapped[6]
            need(parse(svc, tag, swapped, True) == parse(svc, tag, msgs, True), "order RED")
            cases.append((swapped, "commit", {"mutation": "commit before third acquisition"}))
            partial = msgs.copy()
            del partial[-3]
            cases.append((partial, "unclosed", {"mutation": "last owner outstanding at END"}))
            for altered, reason, detail in cases:
                try:
                    ownership(altered)
                except ValueError as exc:
                    need(str(exc) == reason, (reason, str(exc)))
                    negatives.append(dict(**detail, rejected=reason))
                else:
                    raise ValueError(detail)
    need(len(summaries) == 9 and len(negatives) == 10, "coverage")
    return dict(replays=summaries, rejected=negatives, prior=verified["f06_negative_controls_passed"])


def delta(root):
    v = runpy.run_path(str(root / "subject/verify_subject.py"))
    oracle = [(root / "oracle" / f"nsr{i}.native.txt").read_text() for i in (1, 2)]
    def rows(t):
        return re.findall(r"\|ROW (.+)", t)
    ref = rows(oracle[0])
    need(len(ref) == 90 and ref == rows(oracle[1]), "oracle")
    prov = json.loads((D / "provenance.json").read_bytes())
    services = "Restart Baseline Reconfirm Auth Ready Commit Owner Causal Ledger Forget".split()
    inventory = dict(ND01=["Red"], ND02=["Green"], ND03=services, ND04=["Green"])
    builds = prov["builds"]
    need(set(builds) == {"Delta" + k for k in services + ["Red", "Green", "Forbidden"]}, "builds")
    for svc, info in builds.items():
        log = (D / (svc + ".compile.txt")).read_text()
        need(sha(D / (svc + ".mq5")) == info["source"], svc)
        if svc == "DeltaForbidden":
            need("undeclared identifier 'TestSeamDeliver'" in log and not info["ex5"], "seam")
        else:
            need("Result: 0 errors, 0 warnings," in log and len(info["ex5"]) == 64, svc)
    old = (root / "subject/AR02SubjectKernel.mqh").read_text().splitlines(True)
    new = (D / "DeltaKernel.mqh").read_text().splitlines(True)
    need("".join(difflib.unified_diff(old, new, "AR02SubjectKernel.mqh", "DeltaKernel.mqh"))
         == (D / "kernel.diff").read_text(), "diff")
    mandatory = dict(Green=(66, 0, ""), Restart=(2, 0, ""), Ledger=(25, 0, ""),
                     Baseline=(2, 2, "baseline_unused"), Reconfirm=(23, 1, "F02_reconfirm_unready_blocks"),
                     Auth=(23, 1, "F04_invalid_static_denies_fresh"), Ready=(23, 5, "F03_injected_fault_matrix"),
                     Commit=(23, 5, "F04_commit_barrier_atomic"), Owner=(23, 9, "F05_ownership_peer_reads"),
                     Forget=(25, 1, "F05_ledger_aba_no_renew"), Causal=(65, 12, "stale_1500_m1"))
    expected = {f"{case}_{cut}_m{w}" for case in ("stale", "reverse") for cut in (1499, 1500) for w in (1, 5, 15)}
    out = {}
    end = 0
    pids = set()
    pins = json.loads((root / "oracle/oracle_seal.json").read_bytes())["immutable_binaries_sha256"]
    for run, names in inventory.items():
        meta = prov["sessions"][run]
        need(meta["pid"] not in pids and end < meta["created_unix"] < meta["termination_observed_unix"]
             and meta["exit"] == meta["accounts_dat"] == meta["charts"] == 0 and meta["algo_checked"] is False, run)
        pids.add(meta["pid"])
        end = meta["termination_observed_unix"]
        for k, h in pins.items():
            if k != "AR02Reference.ex5":
                need(meta["hashes"][k] == h, k)
        terminal = (D / (run + ".terminal.txt")).read_text()
        native = (D / (run + ".native.txt")).read_text()
        need("shutdown with 0" in terminal and meta["services"] == ["Delta" + n for n in names], run)
        need(re.findall(r"service '(\w+)' (\w+)", terminal) ==
             [(s, a) for s in meta["services"] for a in ("started", "stopped", "disabled")], run)
        for name in names:
            svc = "Delta" + name
            need(meta["hashes"][svc + ".ex5"] == builds[svc]["ex5"], svc)
            msgs = [line.split("|", 1)[1] for line in native.splitlines() if "\t"+svc+"\t"+svc+"|" in line]
            key = run + "/" + svc
            if name == "Red":
                need("ready=1 old=978396240 current=978397140 baseline=978395340 dir=1 gen=1 cut=1500 ledger=0" in msgs
                     and "stale_accepted=1 delivered=1 ledger=1" in msgs and "reverse=1 cut=1485" in msgs
                     and msgs[-1] == "END", "RED")
                out[key] = msgs[7:10]
                continue
            starts = [m for m in msgs if m.startswith(("START ", "NEXT "))]
            # CONTROLLED is a distinct category. Use the archived grammar for the remaining fields.
            if name not in ("Baseline", "Restart"):
                need([m.split()[2] for m in msgs if m.startswith("FAULT class=CONTROLLED ")]
                     == ["kind=WRONG_CLOSED_BAR", "kind=WRONG_MARKER"], "controlled fault classification")
            normalized = [m.replace("FAULT class=CONTROLLED ", "FAULT class=INJECTED ") for m in msgs if m not in starts]
            parsed = v["parse_service_stream"](svc, svc, normalized, name not in ("Owner", "Commit"))
            replayed = ownership(msgs, name)
            count, nfail, target = mandatory[name]
            failed = parsed["failed"]
            need(len(parsed["checks"]) == count and len(failed) == nfail and (not target or target in failed), key)
            if name in ("Green", "Causal"):
                need(expected <= parsed["checks"].keys(), key)
                need(set(failed) == (expected if name == "Causal" else set()), key)
            if name == "Green":
                need(rows(native) == ref and "NEXT cut=1485 slot=1 tf=1 open=978396240 dir=1 delivered=1 duplicate=0 ledger=1" in starts, key)
            elif name == "Restart":
                need(starts == ["START cut=1485 slot=1 tf=1 open=978396240 gen=1 dir=1 equal=0 ledger=0",
                                "NEXT cut=1500 slot=1 tf=1 open=978397140 dir=-1 delivered=1 duplicate=0 ledger=1"], key)
            elif name == "Baseline":
                need(starts[0].endswith("open=978396240 gen=1 dir=1 equal=1 ledger=1"), key)
            elif name == "Ledger":
                need({"F05_ledger_aba_no_renew", "F05_ledger_dir_change_no_renew",
                      "F05_ledger_slot_tf_independent"} <= parsed["checks"].keys(), key)
            out[key] = dict(checks=count, failed=failed, rows=len(parsed["rows"]), restart=starts, ownership=replayed)
    return out


def verify():
    manifest = json.loads((D / "manifest.json").read_bytes())
    for name, digest in manifest.items():
        need(Path(name).name == name and sha(D / name) == digest, name)
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        return dict(archive=archived(root), native=delta(root), manifest_entries=len(manifest))


if __name__ == "__main__":
    print(json.dumps(verify(), indent=2))
