# EAX-D05C-DELTA-01

- Agent and role: Codex, Technical Proof & QA Engineer.
- SOP: SOP-EAX-20270101-01.
- Timestamp WIB: 2027-01-02 05:55:34.
- Repository: `aiakunriset-dot/eax-adaptive-mt5`.
- Branch and HEAD: `proof/eax-d05c-delta-01`. Initial HEAD `bdfabaffb0de39ec4a1121a6ae6c4224b896255c`. This entry is in the evidence commit. Observed `origin/main` `be7ea81a2bfc28b6970582f71837235d1764bc73`.
- MDR/requirement reference: MDR-20270101-01/02, TS-03, D05-B C1–C4, AR01 and AR05 from the architecture review at `8fa692e992979d298167befa48cf15809558fdc1`.
- Owner authorization: EAX-D05C-DELTA-01 targeted remediation and publication for independent review.
- Task ID: EAX-D05C-DELTA-01.
- Scope: Isolated non-trading MT5 proof and evidence verifier. Risk-critical proof logic.
- Changes: Added provider-specific RED/GREEN direction cases and a shared direction predicate at `Accept` and `Read`. Added strict evidence verification and disposable defective fixtures.
- Acceptance criteria: [Targeted plan](../../reports/d05c-20270101/delta-01/PLAN.md) and [actual results](../../reports/d05c-20270101/delta-01/REPORT.md).
- Verification commands: Ran `run_delta.py red chart`, `run_delta.py green chart`, `run_delta.py green tester`, `red_verifier.py`, and `verify.py --seal` from the delta directory in the native environment. The [reproduction commands](../../reports/d05c-20270101/delta-01/REPORT.md#reproduction) use the same runner and fixed manifest.
- Actual results: RED reproduced 14 violations. GREEN passed 68 chart and 64 tester assertions. Both builds compiled with zero errors and zero warnings. Nine defective evidence fixtures rejected for their intended reasons. Chart/tester maximum delta `1.5720758028692217e-13`. Three sampled closed bars unchanged in the tester extension. Tester had zero deals and zero trades. All 79 historical artifacts matched.
- Evidence paths and hashes: [Manifest](../../reports/d05c-20270101/delta-01/manifest.json) SHA-256 `c50c2ab3a0ccf74701711bae878c634d54a98f45a2e8fe9ea74f962065133f07`. [Verification JSON](../../reports/d05c-20270101/delta-01/verification.json) SHA-256 `93ac7b4691c69d4cc1f87d4a8616823bd95bdce9e9aee906007031effda84cd7`. [GREEN source](../../reports/d05c-20270101/delta-01/D05CDeltaProof.mq5) SHA-256 `aca9a57950daee4ebad5ccff841d306ba9692ec2771f1fd86593b3c8d22fd940`.
- Findings/blockers: AR02, AR03 and AR04 remain separate promotion blockers. Native loader and parameter metadata evidence is chart-scoped. Independent review is pending.
- Next action: ChatGPT Architecture Desk reviews the bounded change; Claude Independent Audit reproduces and records the verdict in GitHub. Owner controls merge.
- Status: PARTIALLY VERIFIED, with technical AR01 and AR05 criteria VERIFIED and independent review pending.
- SSOT ACK: SOP-EAX-20270101-01 read and applied from GitHub. Canonical main synchronized to the observed commit above. Evidence and handoff use GitHub.

Logical design FROZEN. PRD and production development HOLD. G7 SEALED. NOT READY / DISARMED.
