"""Read-only QA of the pinned AG subject. Run with python -B -I from the PR worktree."""
import difflib
import hashlib
import json
from pathlib import Path
import ntpath
import re
import runpy
import subprocess
import sys
import tempfile
import zipfile
from collections import Counter, defaultdict

SUB = "48e520b3e6f6bcd0aa8cbc6ad6d4f50ea3890599"
FIX = "633922ad50fe4fe28fb362f5adfe31420f953efc"
REF = "a561d25bb12d735901325f83c2b282ac1b0b3810"
BASE = "reports/ar02-20270102/native-synth"
ZIP = BASE + "-subject/eax-ar02-native-synth-subject-audit-20270102.zip"
DIGEST = "371d2ff3153c43551bf9ef33c54046029099880d9e4f20796c464ae4905851e5"
SEAL = "471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264"
TF = (1, 5, 15)


def need(ok, why):
    if not ok:
        raise ValueError(why)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    return subprocess.check_output(["git", *args])


def unpack(root):
    raw = Path(ZIP).read_bytes()
    need(len(raw) == 140359 and sha(raw) == DIGEST and raw == git("show", SUB + ":" + ZIP), "zip")
    with zipfile.ZipFile(ZIP) as z:
        names = z.namelist()
        need(len(names) == len(set(n.casefold() for n in names)) == 54, "inventory")
        for entry in z.infolist():
            n = entry.filename
            need(re.fullmatch(r"(?:fixture/|journal/|subject/|oracle/)?[\w.-]+", n)
                 and not n.endswith(".") and not ntpath.isreserved(n)
                 and (entry.external_attr >> 16) & 0o170000 in (0, 0o100000)
                 and entry.file_size < 2**20, n)
        data = {n: z.read(n) for n in names}
    sums = data["SHA256SUMS"].decode().splitlines()
    need(len(sums) == 53 and set(sums) == {sha(b) + "  " + n for n, b in data.items()
                                          if n != "SHA256SUMS"}, "raw SHA256SUMS")
    counts = {}
    for group, ref, path in (("fixture", FIX, BASE), ("subject", SUB, BASE + "-subject"),
                             ("oracle", REF, BASE + "-oracle"), ("journal", SUB, "docs/journal")):
        tree = git("ls-tree", "-r", ref, "--", path).decode().splitlines()
        blobs = {line.split("\t")[1]: line.split()[2] for line in tree}
        files = {n.split("/")[1]: b for n, b in data.items() if n.startswith(group + "/")}
        counts[group] = len(files)
        for name, b in files.items():
            header = f"blob {len(b)}\0".encode()
            need(blobs[path + "/" + name] == hashlib.sha1(header + b).hexdigest(), name)
        if group in ("subject", "oracle"):
            manifest = json.loads(files["manifest.json"])["files"]
            need(manifest == {n: dict(bytes=len(b), sha256=sha(b)) for n, b in files.items()
                              if n not in ("manifest.json", "verification.json")}, group)
    for n, b in data.items():
        target = root / n
        target.parent.mkdir(exist_ok=True)
        with target.open("xb") as out:
            out.write(b)
    return dict(zip_sha256=DIGEST, size=len(raw), raw_checksums=len(sums), git_blob_matches=counts)


def provenance(root):
    def read(n):
        return (root / n).read_bytes()
    seal = json.loads(read("oracle/oracle_seal.json"))
    pin = json.loads(read("subject/oracle_ref.json"))
    prov = json.loads(read("subject/provenance.json"))
    need(seal.pop("seal_payload_sha256") == pin["oracle_seal_payload_sha256"] == SEAL, "pin")
    need(sha(json.dumps(seal, sort_keys=True, separators=(",", ":")).encode()) == SEAL, "seal")
    need(pin["pr15_commit"] == REF and git("rev-parse", SUB + "^").decode().strip() == FIX, "refs")
    for name, h in seal["sealed_artifacts_sha256"].items():
        need(sha(read("oracle/" + name)) == h, name)
    for name, h in seal["upstream_pinned_sha256"].items():
        b = git("show", FIX + ":" + BASE + "/provenance.json") if name == "codex_provenance.json" else read("fixture/" + name)
        need(sha(b) == h, name)
    for key, item in prov["immutable_binaries_verified_pre_and_post"].items():
        if key != "redistributed_in_git":
            need(item["sha256"] == seal["immutable_binaries_sha256"][key], key)
    for key, name in [("oracle_seal", "oracle_seal"), ("comparator", "comparator"),
                      ("oracle_rows", "oracle_rows"), ("oracle_manifest", "manifest")]:
        need(sha(read("oracle/" + name + ".json")) == pin[key + "_file_sha256"], key)
    red, green = "AR02SubjectRed.mq5", "AR02SubjectKernel.mqh"
    code = [read("subject/" + n).decode().splitlines(True) for n in (red, green)]
    delta = "".join(difflib.unified_diff(*code, red, green)).encode()
    need(delta == read("subject/red-to-green.diff") and sha(delta) == prov["red_to_green_diff_sha256"], "diff")
    need(sha(read("subject/" + green)) == prov["kernel_source_sha256"], "kernel")
    comp = prov["compiled_services"]
    need(len(comp) == 8, "compile inventory")
    for svc, row in comp.items():
        log = read("subject/" + svc + ".compile.txt")
        need(sha(log) == row["redacted_log_sha256"] and row["result_line"].encode() in log
             and log.count(b"Result:") == 1 and b"Result: 0 errors, 0 warnings," in log
             and sha(read("subject/" + svc + ".mq5")) == row["source_sha256"], svc)
    return dict(seal=SEAL, red=sha(read("subject/" + red)), kernel=prov["kernel_source_sha256"],
                diff=sha(delta), clean_compile_logs=len(comp),
                recorded_compiler_exit_codes=sorted({v["exit_code"] for v in comp.values()}))


def runners(root):
    output = {}
    records = {}
    for script in ("audit_offline.py", "oracle/verify_oracle.py", "subject/verify_subject.py"):
        args = [script] + (["--oracle-dir", "oracle"] if script.startswith("subject") else [])
        proc = subprocess.run([sys.executable, "-B", "-I", *args], cwd=root, capture_output=True)
        need(proc.returncode == 0, proc.stderr.decode(errors="replace"))
        obj = json.loads(proc.stdout)
        records[script] = dict(exit=proc.returncode, stdout_sha256=sha(proc.stdout),
                               stdout_lf_sha256=sha(proc.stdout.replace(b"\r\n", b"\n")))
        if "/" in script:
            need(obj == json.loads((root / script).with_name("verification.json").read_bytes()), script)
        output[script.split("/")[0]] = obj
    a, o, s = (output[k] for k in ("audit_offline.py", "oracle", "subject"))
    need(a == dict(bundle_checksums_verified=53, oracle_status=o["independent_oracle_status"],
                   oracle_rows=o["total_reference_rows"], oracle_negatives=o["negative_controls_count"],
                   subject_status=s["subject_status"], subject_green_oracle_match=s["oracle_rows_matched_green"],
                   subject_restored_green_oracle_match=s["oracle_rows_matched_restored_green"],
                   subject_f06_negatives=s["f06_negative_controls_count"],
                   full_afterprime_B3_B4=s["full_afterprime_B3_B4"]), "wrapper")
    return dict(commands=records, wrapper=a, both_verification_json_equal=True)


def challenges(parse, svc, tag, msgs):
    original = parse(svc, tag, msgs, True)
    for event, field, wrong, reason in [
        ("RELEASE", "handle", 99999, "retire_old"),
        ("COMMIT", "h0", 99999, "commit"),
        ("HANDLE", "owners", 9, "owners"),
        ("KEEP", "tf", 5, "drop"),
        ("ABORT", "gen", 99, "abort"),
        ("HANDLE", "phase", 1500, "context"),
        ("RELEASE", "gen", 2, "retire_old"),
        ("COMMIT", "p", 4, "commit"),
    ]:
        copy = msgs.copy()
        i = next(i for i, m in enumerate(copy) if m.startswith(event + " "))
        copy[i] = re.sub(rf"\b{field}=\d+", f"{field}={wrong}", copy[i])
        need(copy[i] != msgs[i] and parse(svc, tag, copy, True) == original, "parser behavior changed")
        yield copy, reason, dict(index_1based=i + 1, before=msgs[i], after=copy[i])


def replay(messages):
    """Bounded to these service traces. A label change need not end a claim."""
    events, lifetimes = Counter(), Counter()
    live, active, generation = defaultdict(list), defaultdict(list), Counter()
    pending, retiring, probes, rolled = [], [], [], []
    issues = {}
    aliases = 0
    slots = dict(reg=(1, 2), reinit=(3,), f02=(1,), f03=(9,), f03inj=(1,), f04=(1,),
                 f04bar=(1,), f05=(1,), cap=(4,), caprec=(4,), oracle90=(10,))

    def check(ok, why):
        if not ok:
            issues.setdefault(why, []).append([i, msg])

    for i, msg in enumerate(messages, 1):
        op, *tokens = msg.split()
        if op not in ("HANDLE", "KEEP", "RELEASE", "ABORT", "COMMIT"):
            continue
        events[op] += 1
        d = dict(t.split("=") for t in tokens)
        run = d["run"]
        phase, slot, gen = (int(d[k]) for k in ("phase", "slot", "gen"))
        tf, h, p, owners = (int(d.get(k, -1)) for k in ("tf", "handle", "p", "owners"))
        ctx = run, phase, slot
        current = generation[slot]
        # Retirement is labelled with the phase of the replacing commit.
        phase_gen = current + (op in ("HANDLE", "COMMIT"))
        check(slot in slots[run] and phase == (1440 if slot == 10 and phase_gen <= 5 else 1500), "context")
        why = d.get("reason")
        if retiring:
            check(why == "retire_old", "retirement order")
        if rolled:
            check(why == "abort" or op == "ABORT", "rollback order")
        if op == "HANDLE":
            # Acquisition index distinguishes repeated numeric handles, even for the same key.
            c = (tf, h, gen, p, ctx, i)
            check(gen == current + 1, "generation")
            if why == "reuse_cand":
                aliases += 1
                check(bool(live[h]) and all((x[0], x[3]) == (tf, p) for x in live[h]), "alias")
            else:
                check(not live[h], "live numeric reuse")
                lifetimes[h] += 1
            live[h].append(c)
            check(owners == len(live[h]), "owners")
            if run == "f03":
                check((tf, p, why) == [(1, 0, "new_f03_a"), (1, 1, "new_f03_b"),
                                        (15, 2, "new_f03_j")][len(probes)], "probe")
                probes.append(c)
            else:
                check(why in ("new_cand", "reuse_cand") and tf == TF[len(pending)]
                      and all(x[3:5] == (p, ctx) for x in pending), "candidate")
                pending.append(c)
        elif op == "COMMIT":
            check(gen == current + 1 and len(pending) == 3 and all(
                c[:5] == (TF[j], int(d[f"h{j}"]), gen, p, ctx)
                for j, c in enumerate(pending)), "commit")
            retiring, active[slot], pending = active[slot], pending, []
            retire_ctx = ctx
            generation[slot] = gen
        elif op == "ABORT":
            # Abort logs the retained generation. An init failure acquires no failing TF.
            index, fault = int(d["tf_index"]), int(d["fault"])
            reconfirm = not rolled and current and run == "f02" and fault == 2 and index == 1
            check(gen == current and not pending and all(x[4] == ctx for x in rolled), "abort")
            # Missing candidates can also mean failure before a claim was logged.
            check(reconfirm or len(rolled) == index + (fault != 1), "unexplained abort prefix")
            rolled.clear()
        else:
            pool = {"abort": pending, "drop": active[slot], "retire_old": retiring, "f03_done": probes}[why]
            check(bool(pool), why)
            if not pool:
                continue
            c = pool.pop(0)
            check(c[:3] == (tf, h, gen + (why == "abort")) and c[4][2] == slot, why)
            if why == "abort":
                check(gen == current and c[4] == ctx, "abort")
                rolled.append(c)
            elif why == "retire_old":
                check(ctx == retire_ctx and gen == current - 1, why)
            elif why == "drop":
                check(run in ("reg", "reinit", "oracle90", "cap", "caprec") and gen == current, why)
                if not pool:
                    generation[slot] = 0
            else:
                check(c[4] == ctx, why)
            # Continue after a mutant mismatch against the expected logical claim.
            live[c[1]].remove(c)
            left = len(live[c[1]])
            check(left == owners, "owners")
            check((op == "KEEP") == (left > 0), "last owner")
            if op == "RELEASE":
                check(d["ack"] == "1", "ack")
    check(not any(live.values()) and not any(active.values()) and not any(
        (pending, rolled, retiring, probes)), "unclosed")
    return dict(events=events, aliases=aliases, numeric_reuses=sum(lifetimes.values()) - len(lifetimes),
                issues={k: dict(count=len(v), first=v[0]) for k, v in issues.items()})


def local(root):
    """Optional hash-only checks on this machine. Never launch or copy a binary."""
    import os
    from datetime import datetime, timedelta, timezone
    prov = json.loads((root / "subject/provenance.json").read_bytes())
    seal = json.loads((root / "oracle/oracle_seal.json").read_bytes())
    build = Path(os.environ["TEMP"]).resolve() / "EAX-AR02-NativeSubject-20270102"
    sandbox = Path(BASE).parent / "disposable-mt5-fixture"
    matches = {}
    times = {}

    def match(file, digest, label):
        need(file.is_file() and file.resolve() == file.absolute(), file.name)
        h = sha(file.read_bytes())
        need(h == digest, label)
        matches[label] = h

    for name, item in prov["compiled_services"].items():
        for ext, key in [(".log", "raw_log_sha256"), (".mq5", "source_sha256"), (".ex5", "ex5_sha256")]:
            path = build / (name + ext)
            match(path, item[key], "build/" + path.name)
            times[path.name] = datetime.fromtimestamp(path.stat().st_mtime, timezone(timedelta(hours=7))).isoformat()
    for name, folder in (("AR02SubjectKernel.mqh", "subject"), ("Manufactured.mqh", "fixture")):
        match(build / name, sha((root / folder / name).read_bytes()), "build/" + name)
    for run in ("NSR1", "NSR2", "NSS0"):
        d = sandbox / run
        for name, h in seal["immutable_binaries_sha256"].items():
            if name == "terminal64.exe":
                file = d / name
            elif name == "AR02Reference.ex5":
                if run == "NSS0":
                    continue
                file = d / "MQL5/Services" / name
            else:
                base = d / "MQL5/Indicators/EAX_AR02"
                file, = base.glob("*/" + h + "/" + name)
            match(file, h, run + "/" + name)
        for kind, directory in (("terminal", "logs"), ("mql", "MQL5/logs")):
            key = "raw_" + kind + "_log_sha256"
            h = (prov["sessions"]["RESTORED_GREEN"][key] if run == "NSS0"
                 else seal["raw_logs_sha256"][run.lower() + "_" + key.removesuffix("_sha256")])
            match(d / directory / "20270102.log", h, run + "/" + kind)
    return dict(matches=len(matches), sha256=matches, build_mtimes_wib=times)


def traces(root):
    subject = root / "subject"
    v = runpy.run_path(str(subject / "verify_subject.py"))
    published = json.loads((subject / "verification.json").read_bytes())["runs"]
    sessions = json.loads((subject / "provenance.json").read_bytes())["sessions"]
    rows = json.loads((root / "oracle/oracle_rows.json").read_bytes())["rows"]
    expected = [" ".join(map(str, r["key"] + [r[k] for k in (
        "bitsA_u64", "bitsB_u64", "dir", "bars_calculated", "copyA", "copyB")])) for r in rows]
    need(len(expected) == len(set(expected)) == 90, "row inventory")
    for n in ("nsr1", "nsr2"):
        lines = (root / "oracle" / (n + ".native.txt")).read_text().splitlines()
        need([l.split("|ROW ")[1] for l in lines if "|ROW " in l] == expected, n)
    result, tests = {}, []
    previous = ""
    for name in ("RED", "GREEN", "MUTANTS", "RESTORED_GREEN"):
        session = sessions[name]
        path = subject / session["normalized_native_file"]
        lines = path.read_text().splitlines()
        times = [l.split("\t")[2] for l in lines]
        need(previous < times[0] and times == sorted(times), name)
        previous = times[-1]
        for svc, tag, msgs in v["split_native_file"](path, session["services"]):
            key = svc if name == "MUTANTS" else name
            raw = [l.split("\t", 4) for l in lines if l.split("\t")[3] == svc and "\t" + tag + "|" in l]
            need(msgs == [r[4].split("|", 1)[1] for r in raw], key)
            checks = [m.split()[1] for m in msgs if m.startswith("CHECK ")]
            failed = [m.split()[1] for m in msgs if m.startswith("CHECK ") and m.endswith("ok=0")]
            need(len(checks) == len(set(checks)) == (25 if name == "MUTANTS" else 26)
                 and failed == published[key]["failed"] and bool(failed) == (name in ("RED", "MUTANTS")), key)
            actual = [m[4:] for m in msgs if m.startswith("ROW ")]
            need(actual == ([] if name == "MUTANTS" else expected), key)
            report = replay(msgs)
            issues = report["issues"]
            if key == "AR02SubMutCommit":
                need("retire_old" in issues, key)
            elif key == "AR02SubMutOwner":
                need("last owner" in issues and issues["ack"]["count"] == 9, key)
            else:
                need(not issues, (key, issues))
            probe = next(m for m in msgs if "kind=BARS_CALC_INITIAL_PROBE " in m)
            result[key] = dict(start=raw[0][2], end=raw[-1][2], rows=len(actual), checks=len(checks),
                               failed=failed, probe=probe, replay=report)
            if name == "GREEN":
                for copy, reason, test in challenges(v["parse_service_stream"], svc, tag, msgs):
                    first = next(iter(replay(copy)["issues"]), None)
                    need(first == reason, (first, test))
                    tests.append(dict(**test, original_parser_same_result=True, replay_first_rejection=first))
    need(len(result) == 9 and len(tests) == 8, "trace inventory")
    return dict(sessions=result, green_parser_counterexamples=tests)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        report = dict(subject=SUB, fixture=FIX, oracle=REF, python=sys.version.split()[0],
                      archive=unpack(root), provenance=provenance(root), offline=runners(root),
                      **traces(root))
        need(sys.argv[1:] in ([], ["--local"]), "usage: audit.py [--local]")
        if sys.argv[1:]:
            report["local"] = local(root)
        print(json.dumps(report, indent=2))
