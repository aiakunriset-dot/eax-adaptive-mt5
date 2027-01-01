# EAX-D05C-REVIEW-01 — Architecture and evidence review

- Agent: ChatGPT, Architecture & Research Lead (not the author of the fixture; not a Claude ACK).
- SOP: SOP-EAX-20270101-01. ACK: read AGENTS, quant-pro, decision pointer, SSOT, active design, handoff and applicable MDR/D05-B review at pinned refs.
- Date: 2027-01-01 WIB (precise time not independently recorded).
- Canonical main: be7ea81a2bfc28b6970582f71837235d1764bc73. Review target PR #5: bdfabaffb0de39ec4a1121a6ae6c4224b896255c. Resource source: 6ea9a765b7ae285cbaa8fea395914d8dff9edb9c. Isolated documentation branch: docs/d05c-architecture-review-20270101.
- Authority: owner requests continued professional workflow within existing scope; MDR-20270101-01/02, TS-03, C1-C4. Risk-critical reviewed fixture; documentation-only action. No change to production, parameters, MDR, PRD, tests or live settings.

## Verdict

PARTIALLY VERIFIED. Independent readback/recalculation of archived evidence supports the bounded compatibility results. D05-C full closure and integration BLOCKED; no statistical claim. Preserve the working fixture and evidence. This is a scoped architecture review, not a native rerun or replacement for Claude's independent approval.

## Evidence actually inspected and recalculated

Read D05CProof.mq5 (374 lines), PLAN.md, verify.py, runner excerpts, vendor source buffer declarations, prior C1-C4, final compile and tester report, vendor and final host hash records, and nine native journal JSON files from the pinned PR head using GitHub fetch_file. Recomputed CHECK counts and unique identifiers, exact failed checks, END ownership balances, sample-key alignment and max absolute numeric delta using an independent JavaScript parser, not Codex verify.py.

| Archived journal | Checks | Failed |
|---|---:|---:|
| D05CProof chart | 42 | 0 |
| D05CProof tester | 38 | 0 |
| D05CRed chart | 36 | 8 |
| D05CStatic | 41 | 3 |
| D05CFresh | 39 | 2 |
| D05CGeneration | 41 | 2 |
| D05CDuplicate | 41 | 1 |
| D05CAlign | 41 | 1 |
| D05CShared | 41 | 3 |

All nine record counts match and truncated=false. RED and mutants detect the expected guard violations. Final hosts both end stage=4, created=released=16, kept=7, ack=9, rejected=0. 15 matched chart/tester sample rows; max delta 1.5720758028692217e-13, no mismatch in open/close/cutoff/direction. All three tester right-extension samples unchanged, same first history date with advanced time and shift. Run 7725844369162200495: EURUSD, 634 generated bars, 2510 ticks, zero trades/deals. Final chart/vendor compile records state zero errors/warnings. Vendor blob 9e7c88bd02bdbdcf2fd66c8364230f45bb27bf95 and recorded EX5 fingerprint 66237ffced3d1746c56ec108fc026b7ff4682f9bbd3737ca31fc03225c839ea6 agree with source identity and both host hash records. Did not independently hash all proof files or execute full Python verifier/MT5.

## Findings and acceptance matrix

| ID | Severity / scope | Evidence and required disposition |
|---|---|---|
| AR01 | Major before general provider promotion | D05CProof.mq5 L114-126 Accept checks finite a/b and identity but not direction domain or consistency; Deliver rejects only direction==0. Read L156-159 constructs consistent direction. Counterexample by static trace: copy a valid nonzero sample before first delivery, replace direction with 2 or opposite sign, keep other fields and fresh=true; Accept and Deliver admit it. Not observed in native execution because Read constructs direction. Add RED cases for invalid direction and valid-domain mismatch; reject at acceptance boundary, test both MACD and JACK; distinguish valid NONE from invalid. No new parameter. |
| AR02 | Major before C3 closure | L5-6,85-88 pin JACK_ID at compile time; identical path/key fast path cannot detect changed EX5 at same name within running binding. Report explicitly leaves this open. Require verified artifact identity at admission and same-name replacement control with old generation rejected, or approved immutable-path policy that blocks replacement until revalidation; do not assume hot replacement works. Metadata checks only first five supplied inputs; tail pinned by artifact defaults, not runtime full tuple proof. |
| AR03 | Major before F4/integration | L24-29 and L122-126 accept caller boolean/quote timestamp/epoch; operational native positive not exercised, no full evidence binding to provider generation/symbol, no broker clock proof. Retain fail-closed; attest actual decision context and reject stale/reused attestation on disconnect/rebind/frozen/delayed/backlogged feed. No invented threshold. |
| AR04 | Coverage limit before causal provider promotion | L9,138-140 fixed cutoff with intraday grid, L156-157 direction mapping. Vendor L479-487 confirms buffers 2/3 calculations; vendor L609 only time explicitly nonseries in OnCalculate. Direct TF closed-bar proof does not establish independently truncated history or arbitrary feed/TF/session behavior. Right extension only one cutoff, same first history. Preserve bounded result; add targeted history-start, array orientation, missing bars/calendar tests where relevant, not a blanket repaint claim. |
| AR05 | Evidence hardening before closure | verify.py inspect accepts failed set via ok=0; does not explicitly enforce binary token for every check, zero release rejection for final hosts, or exact counts. Strengthen to reject malformed/missing checks and unexpected final rejection, reconcile full hash manifest and artifact binding. Current independent readback found no malformed checks or final rejections. |

C1 static invalid preservation: bounded evidence supported. C2 decision quote comparator: fixture supported, operational F4 open. C3 identity: partial. C4 missing and failed init: chart evidence only; final tester excludes true native load failures. No production promotion, no G7 access. License upstream remains open. Physical memory reclamation not measured.

## Next action / handoff

Codex (when available) reviews AR01/AR05 as surgical delta to existing proof with RED/GREEN/negative controls; AR02/AR03/AR04 are scoped blockers before applicable promotion, not an excuse to repeat complete WP01. Confirm scope and AC with owner before new risk-critical runs beyond approved proof. Claude obtains authorized GitHub read access or a sanitized exact-ref evidence snapshot, reviews findings independently. Owner controls merge. WP02 remains preparation only: obtain development-only data manifest and G0 authorization, exclude G7. Do not run experiments or author production code.

Status: PARTIALLY VERIFIED. Logical design FROZEN · PRD/DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.
