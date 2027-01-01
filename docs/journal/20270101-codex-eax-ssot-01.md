# EAX-SSOT-01 · Codex cutover ACK and task reconciliation

- Agent and role: Codex, Technical Proof & QA Engineer.
- SOP: SOP-EAX-20270101-01.
- Timestamp WIB: 2027-01-01 20:24:17 (synchronization checkpoint).
- Repository: `aiakunriset-dot/eax-adaptive-mt5`.
- Branch and HEAD: `proof/eax-ssot-d05c-20270101`, initialized clean at `be7ea81a2bfc28b6970582f71837235d1764bc73`. The original local `main` checkout remains at `e93606b4246f9cb6187226ef2091c39830563a7b` with the owner's local changes intact. Remote-tracking `origin/main` was fetched and matched to the cutover.
- MDR/requirement reference: MDR-20270101-01, MDR-20270101-02, TS-03, [GitHub cutover](../notion-migration/START-HERE.md), [D05-B independent review and custom proof criteria](../notion-migration/d05-latest-review.md).
- Owner authorization: The 1 January Master Agent Synchronization & Execution Directive authorizes GitHub synchronization, historical evidence recovery and the isolated non-trading JackJill v1.02 compatibility proof. Owner confirmed that the candidate file will be attached. D01 and owner merge apply.
- Task ID: EAX-SSOT-01. Dependent task: EAX-D05-C.
- Scope: Synchronize Codex to GitHub, index current handoff, and recover original WP01/D05 artifacts. D05-C intake and scope reconciliation. Migration risk class: Standard. D05-C risk class: Risk-critical.
- Changes: Established the isolated worktree. Updated live entry and handoff pointers. Recovered original archives, native source, diffs, reports and logs plus existing offline verifiers and the native runner dependency. Git attributes preserve the evidence bytes.
- Acceptance criteria: Compare the exact canonical main ref, preserve existing worktrees, check each historical attachment against its original or verified members, record SHA-256 and source provenance, and verify the GitHub branch readback. D05-C proof requires provenance and license before compilation.
- Verification commands: `git fetch origin main`; `git status --short --branch`; `git rev-parse HEAD origin/main`; `git worktree list`; Python SHA-256 and ZIP member checks; `python -B correction_verify.py`, `python -B d05/verify_d05.py`, `python -B d05b/verify.py`, and `python -B d05b-delta/verify.py` under the recovered proof directory.
- Actual results: All 10 distinct Notion file references in the GitHub migration snapshots resolved and matched the historical publication or original local ZIPs byte-for-byte. Verified 56 E0 and 47 R2 archived members. Copied and hashed 133 original files. Four offline verifiers exited 0. D05-B delta parity remained 13 rows, 10 unique samples, one cutoff. This recovery used archived native logs.
- Evidence paths and hashes: [Recovery manifest](../../reports/wp01-20270101/recovery-manifest.json), SHA-256 `663844dd4a81e53e755d478670c6135ee650e67d336732bb9abf510ddec70afe`. [D05-B delta proof](../../reports/wp01-20270101/closure/proof/d05b-delta/REPORT.md). The manifest lists every original file and hash.
- Findings/blockers: See the reconciliation below. The GitHub Markdown snapshots capture historical claims, while the recovered artifacts provide directly checked evidence.
- Next action: Record the GitHub readback. Upon receipt of JackJill, verify original bytes, rights, inputs and dependencies before running the bounded D05-C proof.
- Status: PARTIALLY VERIFIED.
- SSOT ACK: Codex read and applied the GitHub cutover entrypoint, AGENTS.md, tracked Quant-Pro SOP, decision register, active design, handoff and relevant PRD/TS, review and archive entries at the exact cutover ref. GitHub main is the active authority. Notion access was read-only for historical lookup and recovery.

## Active work reconciliation

| Scope | Status | Evidence or dependency |
| --- | --- | --- |
| WP01 | PARTIALLY VERIFIED | E0/R2 archives and C1–C3 evidence recovered. The C1/C2 verifier passed on the archived logs. Existing WP01 limitations in TS-03/04 and gaps in original CX-0221 provenance still apply. |
| D05-B | VERIFIED | Native compatibility in the bounded fixture documented by Claude. Recovered the native MACD, RSI and ADX baseline and targeted delta. Preserve C1–C4 from the independent review as D05-C requirements. |
| D05-C | BLOCKED | The repository, MT5 indicator folders, workspace and historical Notion index did not yield the named v1.02 artifact. The owner will attach it. Actual source, license, hashes, RED/GREEN runs and chart/tester parity are pending. |
| F4 | NOT VERIFIED | Operational broker freshness remains open. Integration evidence uses controlled attestations. |
| WP02/G0 and Dukascopy | BLOCKED | WP02 remains preparation only. The separate Dukascopy worktree at `9bf63424452956b533fb532859a64ad878339629` contains uncommitted work. Pre-registration, legally accessible development data and owner gate are outstanding. |

### D05-C completion checks

1. Pin the original JackJill v1.02 source and its license. Record file and EX5 hashes, dependencies, typed input order, provider version, buffer roles and readiness, and source-bar timestamps. Document which files may be republished.
2. Run targeted RED then GREEN on the existing native proof path. Verify C1 preserves the current binding for rejected static input, C2 rejects a stale attestation when the decision quote changes, C3 invalidates generation on actual identity changes, and C4 blocks missing and failed-initialization providers. Test rollback and shared-resource isolation with the peer still reading.
3. Verify native → custom → native with unchanged MACD/RSI/ADX regression expectations, duplicate rejection, invalid/stale buffers, post-rebind reads, exact TF identity and closed-bar alignment. Compare chart and tester on the common prefix and source timestamps. Exercise negative controls for the observed failure modes. Use zero trading activity and actual native logs as acceptance evidence.
4. Publish reproducible artifacts on the isolated branch and hand off to Claude for independent review before owner merge.

Logical design FROZEN · PRD and production development HOLD · G7 SEALED · NOT READY / DISARMED.

### Readback checkpoint · 2027-01-01 20:30:41 WIB

**VERIFIED.** The private GitHub branch was pushed and fetched into a fresh bare repository. `FETCH_HEAD` matched `07b1aa54953cb40c42cc89e1bded30a55f72a46f`. `git archive FETCH_HEAD` supplied the remote bytes for the ACK, recovery manifest and all 133 original files. All 133 lengths and SHA-256 values matched the manifest. The four offline verifiers had already passed on the recovered files.

Submitted in [draft PR #5](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/5) for owner merge. D05-C remains BLOCKED pending the owner's source and license.
