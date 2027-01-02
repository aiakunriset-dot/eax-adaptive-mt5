# EAX Configuration Decision — Final Workflow Baseline (`EAX-WF-FINAL-BASELINE-01`)

| Field | Value |
| --- | --- |
| `ENTRY_ID` | `EAX-WF-FINAL-BASELINE-01` |
| `TIMESTAMP_WIB` | `2027-01-02 10:34 WIB` |
| `AGENT` | `Antigravity` |
| `PROJECT` | `EAX Adaptive MT5` |
| `SOP` | `SOP-EAX-20270101-01` (`Quant-Pro`) |
| `BASE_BRANCH` | `docs/eax-wf-lean-02-20270102` (Draft PR #12) |
| `BASE_HEAD` | `fa098312c605f9c7a5cf70bbe93dc8d03a7d1b1d` |
| `CANONICAL_MAIN` | `be7ea81a2bfc28b6970582f71837235d1764bc73` |
| `OWNER_STATUS` | `HOLD` (`PRD/DEVELOPMENT HOLD`), `LOGICAL DESIGN FROZEN`, `G7 SEALED`, `NOT READY / DISARMED` |
| `DECISION_TYPE` | Append-only workflow configuration decision (no new infrastructure project) |

---

## 1. Moli Removal & Supersession

- **Outcome:** Moli (`lexmount/moli` `v1.1.39`) failed compatibility requirements (headless-only, no interactive GUI login window, `NotSigned` Windows binary) and has been **completely uninstalled** and **removed from active tooling requirements, configuration references, and pending adoption tasks**.
- **Uninstall Verification Evidence (2027-01-02):**
  - `MOLI_PROCS_BEFORE=0`, `VERIFY_MOLI_PROCS=0`
  - Removed `C:\Users\Administrator\AppData\Local\Moli` (`VERIFY_MOLI_DIR_EXISTS=False`, `VERIFY_GET_COMMAND_MOLI=False`)
  - Removed 1 User `PATH` entry (`VERIFY_IN_USER_PATH=False`, `VERIFY_IN_MACHINE_PATH=False`)
  - Removed global skills: `moli-cdp-server`, `moli-webfetch`, `moli-websearch` (all `EXISTS=False`, `VERIFY_SKILLS_MOLI_REMAINING=`)
  - Removed scratch artifacts: `moli-repo`, `moli-extract`, `moli-x86_64-pc-windows-msvc.zip`, `moli_eval_results.json`, `moli_functional_validation.json` (`VERIFY_SCRATCH_MOLI_REMAINING=`)
  - `VERIFY_USER_MOLI_DOT_EXISTS=False`, `VERIFY_APPDATA_MOLI_EXISTS=False`
- **Historical Records Preserved (Unmodified):**
  - `docs/journal/20270102-antigravity-eax-moli-eval-01.md` (`1897c33`) — retained as historical evaluation record only; **superseded** by this decision.
  - `docs/journal/20270102-antigravity-eax-moli-integration-01.md` (`fa09831`) — retained as historical evaluation record only; **superseded** by this decision.
- **No Replacement Search:** Do **not** search for, evaluate, or install alternative browser engines, Claude wrappers, or unofficial authentication bridges.

---

## 2. Restored & Retained Final Workflow Baseline

**Native Hybrid Controlled Swarm** is the final active workflow baseline:

- **Antigravity:** Native orchestration, local Engineering Hub, Google Drive read-only access, and designated production code writer under `D01` when authorized.
- **Codex CLI:** Independent bounded technical proof, QA, and research tooling in isolated worktrees.
- **GitHub:** Canonical SSOT (`aiakunriset-dot/eax-adaptive-mt5`), source, decisions, task queue, journals, and evidence.
- **Google Drive:** Read-only historical Dukascopy data inspection and approved evidence relay.
- **Quant-Pro (`SOP-EAX-20270101-01`):** Single SOP, single task queue, and single checkpoint mechanism.
- **Infrastructure Expansion:** **STOPPED.** No additional orchestrator, database, custom bridge, memory engine, browser wrapper, or MCP rollout.

---

## 3. Claude Free Sonnet Independent Reviewer Protocol

- **Role:** External independent auditor (architecture criticism, critical logic review, evidence audit, statistical validity).
- **Access Rule:** Use authorized **GitHub** or **Google Drive** access when available; **verify actual access before assigning audit work**.
- **Fallback:** Preserve **manual owner-mediated handoff** where automatic access is unavailable. Do not use unofficial authentication bridges, cookie/credential extraction, or consumer web automation.
- **D05-C Audit Package Verification (2027-01-02):**
  - Local file: `reports/eax-d05c-offline-audit-20270102.zip`
  - Verified `SHA-256`: `8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1` (match)
  - Pinned evidence/continuation references: PR #10 (`9cf39f050e4f1c03b07e5c953a4627594ca3287f` / `4fea851f088b9634569af50ef426f4af5b850350`)
  - Claude independent verdict: `PENDING` (NOT VERIFIED).

---

## 4. Non-Interference Check (2027-01-02)

- **Root Repo:** `C:\EAX\eax-adaptive-mt5` at `be7ea81a2bfc28b6970582f71837235d1764bc73` (untouched).
- **Docs Worktree:** `C:\EAX\eax-adaptive-mt5\reports\eax-wf-lean-02` on `docs/eax-wf-lean-02-20270102` at `fa098312c605f9c7a5cf70bbe93dc8d03a7d1b1d` (clean prior to this entry).
- **Active Codex Processes (Untouched):** `codex-x86_64-pc-windows-msvc:7408`, `codex-code-mode-host:8448`.
- **Active Colab Dukascopy Downloader:** Untouched; not stopped, restarted, or modified.

---

## 5. Preserved Single Quant-Pro Task Queue

All ongoing and unfinished core EAX tasks are preserved (Moli adoption removed):

1. **PR #11 / PR #12 closure** — owner review and merge decision; SSOT synchronization.
2. **D05-C independent audit (PR #10)** — AR01/AR05 verified proof preserved (do not rerun); awaiting Claude Free Sonnet independent audit via verified access or manual owner-mediated ZIP relay (`8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1`).
3. **WP01 and D05-B** — unresolved provenance and F3/F4/F5 limitations.
4. **AR02–AR04 / F4** — immutable custom EX5 identity (AR02), operational freshness (AR03/F4), independent historical causality (AR04); prerequisites awaiting owner approval.
5. **Dukascopy downloader & optimization assessment** — active Colab backfill continues uninterrupted; `Opt-1..Opt-5` proposal recorded in `docs/journal/20270102-antigravity-eax-dukascopy-perf-01.md` awaiting owner approval.
6. **WP02 / G0** — post-backfill manifest reconciliation, 36 unresolved `EMPTY_UNEXPLAINED` entries, `JP225` benchmark equivalence (`BLOCKED`), `WTIUSD` rollover/pricing basis validation, explicit development-only allowlist and G7 isolation cutoff.
7. **OPS-LOCAL-01/02** — deferred, not canceled.
8. **OPS-ICM-01** — deferred, not canceled (PR #8 comment `8292517925` conditional pilot criteria preserved).

---

## 6. Governance & Next Action

- **Unchanged Authorities:** One writer per scope, `Quant-Pro` (`SOP-EAX-20270101-01`), `D01` (Antigravity code writer, Codex bounded proof/QA), owner merge authority, `LOGICAL DESIGN FROZEN`, `PRD/DEVELOPMENT HOLD`, `G7 SEALED`, `NOT READY / DISARMED`.
- **Skipped / Not Verified:** No new native MT5 tests, backtests, raw/G7 data reads, or production code edits executed. No alternative browser/wrapper tested.
- **Next Core EAX Action:** Owner review/merge of Draft PR #11/#12 and handoff of the verified D05-C audit package (`8a9e0a9b...`) to Claude Free Sonnet (after verifying authorized GitHub/Drive access or via manual owner-mediated upload) to close PR #10 independent review; in parallel, await Dukascopy backfill completion before authorized G0 reconciliation.
