# EAX-AR02-NATIVE-SYNTH-QA-01 · PARTIALLY VERIFIED

**Final subject acceptance BLOCKED.** The frozen evidence reproduces. The parser accepts impossible ownership histories, a restart was not tested and native RED overstates its lineage. No unexplained ownership break in the three full traces. Relay the unchanged ZIP to Claude now. No repeat of passing native cases.

## Authority and ACK

- Codex, Technical Proof & QA, 2027-01-02 21:10 WIB. One writer resumes after Antigravity's subject handoff. AG retains sealed reference custody. I authored the earlier fixture. This QA is separate from AG's subject implementation. Claude remains the mandatory independent final auditor.
- Repository [aiakunriset-dot/eax-adaptive-mt5](https://github.com/aiakunriset-dot/eax-adaptive-mt5), PR #14, `proof/eax-ar02-immutable-ex5-20270102`. Clean entry and pinned subject `48e520b3e6f6bcd0aa8cbc6ad6d4f50ea3890599`, parent fixture `633922ad50fe4fe28fb362f5adfe31420f953efc`. Main `aac2856e5a58d298e43b1045c10fdd3bcccfe8aa`. Oracle PR #15 `a561d25bb12d735901325f83c2b282ac1b0b3810`.
- SSOT ACK VERIFIED. Read and applied tracked SOP-EAX-20270101-01, Quant-Pro §0A, Karpathy, AGENTS, DECISIONS, GitHub START-HERE, MDR, ACTIVE-DESIGN and HANDOFF-CURRENT. MDR-20270101-01 bounded delegation. [Owner scope](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8305643983), [AG handoff authority](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8307428651), [QA mandate](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8308415471), [F-01–06](20270102-codex-eax-ar02-b3-b4-01.md).
- Risk-critical offline QA. Acceptance requires pinned bytes, matching outputs, chronology, discriminating controls, ownership replay and explicit limits. Changes confined to this entry, [audit.py](../../reports/ar02-20270102/native-synth-qa/audit.py) and [results.json](../../reports/ar02-20270102/native-synth-qa/results.json). No native launch, compilation, staging, rule changes, market payload, trading, production or oracle edit.

## Evidence and reproduction

From the PR worktree with both Git objects available, Python 3.14.11. Each command below exited 0. The QA script checks the ZIP against Git and the external pin, restricts names, size and file types, verifies raw bytes before exclusive creation in a fresh temporary directory and invokes the last three commands there. Omit `--local` for repository-only replay. A zero exit means the recorded findings reproduced, including the defective parser behavior.

```text
git status --short --branch
git rev-parse HEAD origin/main origin/proof/eax-ar02-immutable-ex5-20270102 origin/docs/eax-ar02-xauusd-data-01-20270102
git diff --stat a5b2150 48e520b -- reports/ar02-20270102/logic/AR02Logic.mqh
git grep -n TestSeamDeliver 48e520b -- '*.mq5' '*.mqh'
python -B -I reports/ar02-20270102/native-synth-qa/audit.py --local
python -B -I audit_offline.py
python -B -I oracle/verify_oracle.py
python -B -I subject/verify_subject.py --oracle-dir oracle
```

- [Original AG ZIP at subject commit](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/48e520b3e6f6bcd0aa8cbc6ad6d4f50ea3890599/reports/ar02-20270102/native-synth-subject/eax-ar02-native-synth-subject-audit-20270102.zip) 140359 bytes, SHA-256 `371d2ff3153c43551bf9ef33c54046029099880d9e4f20796c464ae4905851e5`. 54 entries including SHA256SUMS. 53/53 exact raw matches, 5 fixture + 32 subject + 12 oracle + 1 journal Git blob matches. The remaining three are bundle README, provenance and runner. Both manifests matched.
- Recomputed seal payload `471171ca799a67d50e3796b44d737dbc45892df9909675c0f1e1e050b1d56264`, comparator `23a1dc8f743c3f147ccf749f3478ac9ac0c3f152aeaa603fd08725834f19584c`, rows `d07c0a3f29cd653a44b9b9a4880eb3be222ca60cfb96c16c6e16e210795280e5`. NSR1 and NSR2 each match all 90 ordered decimal records including u64 bits. Exact same comparison on each full subject run. Both verification JSON objects equal archived outputs, wrapper fields agree. Original negatives 10 oracle and 10 subject.
- SHA-256 for QA script `c3e10cb08c1d4cb0381a28acab81faa8f184118c29f5b8389f36d7b3a70192c9`, results LF `85ed1e962b8659e8e2d7793f3f3b7521848f5c71a9095f728df1db43b7d1bc60`. Results contain stdout hashes including normalized LF, all failed IDs, times, first violations, mutations and local readback hashes.
- 46/46 local hash matches. Eight service sources, eight raw compile logs, eight built EX5 and two includes in the task temp build directory. Three terminal copies, nine A/B/J files under exact digest directories, two reference EX5 and six raw logs from NSR1, NSR2 and final NSS0. Eight archived compiler results show 0 errors and 0 warnings, recorded compiler process exits 1. Only normalized runtime logs verified for RED, initial GREEN and mutants. Current file matches cannot attest historical loaded bytes, live WFP enforcement, cleanup or dispatch telemetry. Those remain AG operator statements.

| Native stream on Jan 2, recorded clock | Checks | Failures | Exact rows |
|---|---:|---:|---:|
| RED 20:14:30.076–20:14:38.197 | 26 | 5 | 90 |
| GREEN 20:27:45.682–20:27:53.700 | 26 | 0 | 90 |
| Baseline / reconfirm / auth / readiness / commit / owner 20:29:01.982–20:34:11.953 | 25 each | 3 / 1 / 1 / 5 / 5 / 11 | capture off |
| Restored GREEN 20:35:33.008–20:35:41.096 | 26 | 0 | 90 |

All six mutants triggered their recorded failure sets. RED failures cover pre, equal, fresh instance, unready reconfirm and ledger capacity. Local RED and GREEN EX5 mtimes 20:12:19 and 20:26:48 WIB corroborate ordering. Recomputed unified diff matches `554c89d173670d446f0280766920e5be15f4b845e89b38d1b63610627ee817c9`. RED source `fb3233bf781721fcc02a0d1a9a22a1d30e96ff6343cfa829e2a14faa9c46d118`, GREEN kernel `cc1aff5115a38b6d825f31a7662e6fa1f73d42d6f30944e0e5d94e3353498572`.

## Disposition and minimum corrections

**P1 · F-06 FAILED for semantic rejection.** On copies only, call `parse_service_stream(svc, tag, msgs.copy(), True)` with one changed field at a time. GREEN message numbers are one-based after splitting. At #16 change RELEASE handle 10 to 99999, or at #8 change COMMIT h0 from 10 to 99999. Both return exactly the original parsed result. Six more cases change owner count, KEEP TF, ABORT generation, phase, retirement generation and provider. Eight accepted by the parser, eight rejected for the intended reason by separate replay. Fixed external hashes still detect file edits. This finding concerns semantic validation after integrity checks. No archive was rewritten.

For each service replay candidate claims in TF order, keep active claims across run labels and phase changes, pair commit with all three candidates, then retire prior claims. Match reason, slot, TF, generation, provider, handle lifetime, alias counts and ack. An abort logs retained generation g while candidates use g+1. Injected init can fail before acquisition. Same-config failure can abort without candidates. F03 probes have separate lifetimes. Count new numeric lifetimes only after retirement. Reject incomplete state at END.

- RED/GREEN/restored each 91 claims, 15 aliases, 67 numeric reuses, 18 commits, 15 KEEP, 76 last-owner RELEASE, 76 acknowledgements, zero outstanding. ABORT 19/20/20. No unexplained transition in those streams or the first four mutants.
- MUT_COMMIT retires handle 13 at slot 1, M1, gen 3 instead of old handle 10 after committing gen 4. MUT_OWNER releases handle 10 with two owners remaining during reinit and records nine rejected acknowledgements later. Subsequent mismatch counts are cascades against expected logical claims. A missing candidate prefix alone is ambiguous. No physical reclaim inference.
- Minimal follow-up under verifier edit authority only. Add this bounded transition check to the existing parser and retain the eight counterexamples plus invalid event order and unfinished claims per family. Require explicit expected violations for the two destructive mutants. Reuse archived logs. No native rerun for F-06. Current records identify provider and TF, full per-event typed identity and unlogged pre-registration failure paths remain NOT VERIFIED.

**P1 · RED attribution PARTIALLY VERIFIED.** Both native variants first appear in the same commit. Chronology supports a real earlier RED run. [Accepted logic L132](../../reports/ar02-20270102/logic/AR02Logic.mqh#L132) initializes baseline on every commit. [Native RED L503](../../reports/ar02-20270102/native-synth-subject/AR02SubjectRed.mq5#L503) adds a generation-positive condition. The three F-01 failures demonstrate a constructed startup regression. Withdraw the claim of verbatim B1/B2 reproduction. Public Deliver exposure, same-key fast path and uncapped resize are visible in the earlier logic at L150, L113 and L156. Preserve accepted B1/B2 and original evidence.

**P1 · F-01 PARTIALLY VERIFIED.** [Kernel L605–616](../../reports/ar02-20270102/native-synth-subject/AR02SubjectKernel.mqh#L605) exposes a public bypass of Entry's baseline. Only F-05 fixture calls at L902, L909 and twice at L916 reach it in GREEN and mutant builds. M5 at cutoff 1500 after the equal-cut rebind deliberately succeeds once through that seam. RED has the analogous test sites. Limit the claim to ordinary fixture calls through Entry. Before any sole-public-path claim, compile the seam and dependent assertions only in a dedicated ledger test build and check the ordinary build cannot call it. No production change.

L791–805 creates another object with shared handles 10–12 in the same service. Separate restored GREEN sessions do not link the previous consumed key to a new process. **Actual restart NOT VERIFIED.** Smallest later authorized test uses the same pinned manufactured fixture and logical key. Process A consumes a valid M1 key at cut 1485 after baseline 1470, records key, PID and start time, then exits. Confirm termination. Fresh process B starts at cut 1485 with a new process identity, trusted reprobe and empty ledger. Reject pre and equal keys without consumption, accept cut 1500 exactly once. A baseline-disabled control on the same unused equal key must admit it. Record both logs and identity hashes. No persistence or runtime authorized here.

**F-02–05 limits.** Reconfirm and authorization controls discriminate, including denial before fresh unused-key delivery and later recovery. F-04 detects retained partial publication on abort, transient publish then restoration inside a call remains unobserved. F-05 capacity 2 and reset to 4 exercise exhaustion and recovery. Default 64 sufficiency beyond the fixture remains NOT VERIFIED. F-03 missing iCustom 4802, invalid built-in MACD 4002 and CopyBuffer errors −1/4806 are recorded. Custom OnInit rejection and positive short copy remain NOT VERIFIED. J M15 initial BarsCalculated −1 with logged 4806 is a sample. L762 asserts valid handle only. L742 compares a deliberately selected adjacent timestamp, without sending it through Entry. L752 feeds B to A's marker validator. Classify these two as controlled mismatches, separate from spontaneous provider faults and the injected 5×3 matrix.

## Owner relay and continuation

Send the **unchanged** AG ZIP and this disposition via the owner. Claude can run without GitHub. Independent decision pending.

> Claude, independently audit EAX-AR02-NATIVE-SYNTH-SUBJECT-01 at the subject and oracle SHAs above. Confirm the ZIP pin and safe paths, check the 53 raw digests, inspect the scripts and execute the three packaged commands above offline. Compare JSON, rows, RED provenance and six failure sets. Reproduce the two one-field mutations on copies, replay lifecycle and assess F-01, F-03 and F-06. Return commands, hashes, exceptions and bounded disposition. Mark unavailable Git objects, host evidence and actual restart NOT VERIFIED. Do not edit originals, dispatch MT5 or assume Codex or AG approval.

Resume PR #14 from the QA commit linked in its comment. Compare HEAD and new comments before edits. Pending Claude and Architecture Desk review, keep F-06 changes and any restart run separately gated. FD-01 B Afterprime and tester B3/B4 BLOCKED. D01 unchanged, owner merge only. Design FROZEN, AR03/AR04 and PRD/development HOLD, WP01 PARTIALLY VERIFIED, WP02/G0 BLOCKED, G7 SEALED, NOT READY / DISARMED. Downloader and deferred OPS untouched.
