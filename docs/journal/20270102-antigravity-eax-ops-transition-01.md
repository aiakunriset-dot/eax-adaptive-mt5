# EAX-OPS-TRANSITION-01 — Engineering Hub Operational Transition

- **Task ID:** `EAX-OPS-TRANSITION-01`
- **Architecture Desk Directive:** [PR #12 comment 8296294186](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12#issuecomment-8296294186) (`2027-01-02T02:00:00Z`)
- **Executor:** Antigravity (`D01` designated production code writer; documentation/read-only metadata & planning scope only here).
- **SOP:** `SOP-EAX-20270101-01` (tracked `.agents/skills/quant-pro/SKILL.md`, SHA-256 `08f1532ad5f0b7d27b2a61ffea592ec99e405bb7b00e5a1f5e97acf08821bdd0`).
- **Timestamp WIB:** `2027-01-02 09:10 WIB` (`UTC+07:00`).
- **Canonical `main`:** `be7ea81a2bfc28b6970582f71837235d1764bc73` (verified unchanged).
- **Branch / PR:** `docs/eax-wf-lean-02-20270102` ([Draft PR #12](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12)) — previous HEAD `4cdb579d4e87043577274013cba52b3788ee379a` (Codex QA publication).
- **Governance State:** `D01` · Owner merge · `LOGICAL DESIGN FROZEN` (`MDR-20261231-29` / `MDR-20270101-01`) · `PRD HOLD` · `DEVELOPMENT HOLD` · `G7 SEALED` · `NOT READY / DISARMED`.
- **Operational Transition Status:** **Conditional GO for existing supervised native workflow** (infrastructure expansion **STOPPED**). Setup remains `PARTIALLY VERIFIED`.

> No additional native MT5 tests, G0 promotion, data payload research, production development, G7 access, or trading is authorized under this entry.

---

## 1. SOP-EAX-20270101-01 ACK & Codex QA Publication Verification

- **Antigravity SOP ACK:** `SOP-EAX-20270101-01` — `2027-01-02 09:10 WIB` — read canonical `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md`, `docs/notion-migration/START-HERE.md`, and Architecture Desk directive [PR #12 comment 8296294186](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12#issuecomment-8296294186). ACK confirms reading/applying the SOP, not authorization.
- **Codex QA Publication Confirmed:** Codex independently published `docs/journal/20270102-codex-eax-wf-lean-02-qa.md` on `docs/eax-wf-lean-02-20270102` at commit **`4cdb579d4e87043577274013cba52b3788ee379a`** (`2027-01-02T02:06:01Z` / `09:06:01 WIB`). Verified cleanly via `gh pr view 12` (3 added journal files, 0 deletions) and local clean `git status`.
- **Non-interference preserved:** Codex processes PID `7408`/`10724` untouched; all existing worktrees and ownership unchanged; zero edits to the 3 prior journals on PR #12.

### Reconciliation of Codex Findings `QA-01..QA-05`

| Finding | Disposition under Directive `8296294186` |
| --- | --- |
| `QA-01` (Major: workspace-scoped Lean Profile unavailable) | Retained as **`BLOCKED / deferred`**. Zero global plugin/skill toggles executed; no further infrastructure pilot required now. |
| `QA-02` (Major: credential privilege & Drive boundary) | **`gh.cmd` OAuth token (`gist, read:org, repo, workflow`) is explicitly documented as a *privileged* credential** (NOT a read-only credential). Kept strictly out of subagent worker processes; prefer least-privilege read access where available. Antigravity's `gdrive readonly` metadata verification is explicitly distinguished from independent Codex verification (Codex has no Drive connector). |
| `QA-03` (Minor: inventory limits) | Selected 18-file protected manifest is not a recursive preservation baseline; 2 `.pytest_cache/` directories remain unreadable to Git; 9th worktree (`reports/eax-wf-lean-02`) is tracked via `git worktree list` and PR #12. |
| `QA-04` (Minor: `ls-remote` & ref wording) | `git ls-remote` validates reading refs only (not push). Worktree base is `be7ea81a2bfc28b6970582f71837235d1764bc73`; prior audited Antigravity commit was `878b449`, followed by `21d5811`, Codex QA `4cdb579`, and this entry. |
| `QA-05` (Minor: no paired productivity proof) | **Zero productivity gain claimed.** Synthetic `13/13` fail-closed checks are bounded fixture evidence, **NOT** proof of actual cross-provider enforcement. |

---

## 2. Dukascopy Live Metadata & Actual Throughput Bottlenecks (Read-Only)

Active Colab downloader (`max_parallel_symbols=2`, `config.yaml` SHA-256 `ce67da7a...`) was **NOT** stopped, restarted, or modified. Local uncommitted candidate (`max_parallel_symbols=1`, `config.yaml` SHA-256 `59874679...`) remains preserved separately.

### 2.1 Throttled Read-Only Progress Snapshot

- **Source:** `progress.json` (`gdrive readonly download`, `ELAPSED_MS=1,971 ms`, `last_update_utc: 2027-01-02T02:02:34.300276+00:00` = **`09:02:34 WIB`**)
- `stage`: `backfill`
- `done`: **`2,422`** (progression: `2,410` @ `07:36` → `2,413` @ `07:58` → `2,414` @ `08:05` → `2,420` @ `08:48` → `2,422` @ `09:02 WIB`)
- `failed`: **`36`** (unresolved `EMPTY_UNEXPLAINED` dispositions in `manifest.parquet`)
- `remaining`: **`863`**
- `gb`: **`3.745 GB`** (`progress.json` reported storage; distinct from Gate 3 `138.257 GB` projected raw storage)
- `eta_sec`: `2,345.0` (~39 min — **materially underestimated**, see Bottleneck #4 below)
- `commit_hash`: `9bf63424452956b533fb532859a64ad878339629`

### 2.2 Measured Tick Throughput & 4 Verified Bottlenecks (From Cached `manifest.parquet` & `eax_dukascopy_code.zip`)

- **Live observed rate (`07:36` → `09:02 WIB`):** `+12` tick months completed in `86.0 min` = **`~430 s` (`~7.16 min`) per tick month**.
- **Corroborated from `manifest.parquet` (`2019-04`..`2020-02` `XAUUSD` tick intervals):** `400.3 s` to `444.4 s` per month (median **`~420 s`** / ~7.0 min per month).
- **Verified code-level bottlenecks (no changes applied to running downloader):**
  1. **Sequential Gate 4 execution:** `run_full_backfill()` executes strictly **1 job at a time**; `ThreadPoolExecutor(max_workers=max_parallel_symbols)` is only used in `run_smoke_test()`. Thus `max_parallel_symbols=2` vs `1` provides **zero concurrency** during Gate 4 backfill.
  2. **Conservative `dukascopy-node@1.52.0` request throttling:** `batch_size=4`, `batch_pause_ms=1500`, `request_interval_ms=150` across ~720 hourly `.bi5` requests per month establishes a multi-minute network/rate-limit floor per tick month (intended to avoid WAF/429 blocks).
  3. **Per-job synchronous post-processing on 2-vCPU Colab:** Single-threaded Python `gzip.open(..., compresslevel=6)` + inline `curate_ticks_from_raw` + SHA-256 + Google Drive FUSE write/flush + atomic `manifest.parquet` rewrite after every single job.
  4. **Misleading ETA calculation:** `eta_sec=2,345.0` (~39 min) underestimates remaining duration because it mixes fast M1 jobs with ~7-min tick jobs. Remaining `863` tick jobs imply **multi-session resumable runtime** (order of magnitude tens of hours depending on symbol tick density).

---

## 3. Post-Backfill G0 Preparation Kit (G0 Remains `BLOCKED`)

No raw payload access, no re-download, no imputation, and no backtest before explicit owner approval.

### 3.1 Post-Backfill Manifest Reconciliation Checklist
1. Reconcile `progress.json` final counts against `manifest.parquet` (`done`, `failed`, `remaining=0`).
2. Verify uniqueness of `JobKey(symbol, side, timeframe, period)` and completeness against expected symbol × timeframe × side × month universe.
3. Separate `smoke_*`, pilot (`2026-11`), and full backfill records; verify zero duplicate counting.
4. Reconcile reported `gb` (`progress.json`) vs `GB` vs `GiB` and distinguish raw `.csv.gz` vs curated `.parquet` storage scope.
5. Verify non-zero file sizes and checksum lineage for completed files on Drive metadata before any approved payload audit.

### 3.2 36 `EMPTY_UNEXPLAINED` Unresolved Dispositions
- Breakdown observed in `manifest.parquet` (`SHA-256: 1bd869dd...`): **10** current partial-month `2027-01` entries (5 symbols × bid/ask) + **26** historical `2011–2013` entries (`JP225` 12, `NAS100` 10, `WTIUSD` 4 — **not necessarily 26 distinct calendar months**).
- Rule: Keep status `UNRESOLVED` until verified against upstream availability/holiday calendar; **do NOT infer cause** and **do NOT silently impute missing prices**.

### 3.3 Symbol Mapping Verification (`JP225` & `WTIUSD`)
- **`JP225` (`jpnidxjpy` vs Afterprime `JPN225`):** Remains **`BLOCKED`**. Dukascopy catalog labels `jpnidxjpy` as "Japan 200+ Index" while Afterprime describes Nikkei 225. Require primary index specifications + matched overlap quote comparison before equivalence.
- **`WTIUSD` (`lightcmdusd` vs Afterprime `XTIUSD`):** Pending rollover & pricing basis validation. Afterprime documents weighted futures CFD pricing (`XTIUSD`). Audit contract rollover windows and basis before combining series.
- **`XAUUSD`, `XAGUSD`, `NAS100`:** Candidate mappings pending pinned Afterprime demo terminal spec (`TPV-05`) and approved overlap verification.

### 3.4 Explicit Development-Only Data Boundary Proposal (G7 Isolation)
- **Critical rule:** An empty `holdout_start: ""` is **NOT** proof of G7 isolation.
- **Proposed immutable boundary manifest (for owner approval BEFORE any payload QA/backtest):**
  ```yaml
  # PROPOSED — NOT ACTIVE UNTIL OWNER APPROVES
  boundary_status: PROPOSED_PENDING_OWNER_APPROVAL
  dev_interval_rule: half_open "[dev_start_utc, dev_end_utc)"
  g7_holdout_rule: sealed "[g7_holdout_start_utc, +inf)" # NEVER accessed during dev/QA
  dev_allowlist:
    - symbol: XAUUSD   # timeframes: [m1, tick]; dev_start_utc / dev_end_utc: OWNER_TBD
    - symbol: XAGUSD   # timeframes: [m1, tick]; dev_start_utc / dev_end_utc: OWNER_TBD
    - symbol: NAS100   # timeframes: [m1, tick]; dev_start_utc / dev_end_utc: OWNER_TBD
    - symbol: JP225    # BLOCKED pending benchmark equivalence
    - symbol: WTIUSD   # PENDING rollover/basis validation
  g7_holdout_start_utc: OWNER_TBD
  ```
- **Hard gate:** Zero raw payload reading, feature inspection, or backtesting until owner signs off exact `dev_end_utc` and `g7_holdout_start_utc`.

---

## 4. D05-C Sanitized Audit ZIP & Owner-Mediated Claude Free Review

- **Local-only file:** `C:\EAX\eax-adaptive-mt5\reports\eax-d05c-offline-audit-20270102.zip` (`75,912 B`)
- **Verified SHA-256:** `8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1` (companion `.verification.json`: `52ae45b0790109eedcda9b0d9a09d8b8b27fc60821a64e07ce2eb72fa3aaad42`).
- **PR #10 refs:** proof `9cf39f050e4f1c03b07e5c953a4627594ca3287f`, continuation `4fea851f088b9634569af50ef426f4af5b850350`.
- **Relay mode:** Owner-mediated private transfer to Claude Free (Sonnet when available). If Python execution is unavailable in Claude Free, **static audit is acceptable** — explicitly mark script execution `NOT VERIFIED` and distinguish static findings from executed verification.
- **No rerun:** Do not repeat verified native AR01/AR05 proofs. Full copy-paste Claude prompt remains in `docs/journal/20270102-antigravity-eax-wf-lean-02.md` §8.

---

## 5. AR02–AR04 / F4 Execution Prerequisites (Owner Approval Checklist)

Reference plan: [AR02-AR04-PLAN.md](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/4fea851f088b9634569af50ef426f4af5b850350/reports/d05c-20270101/delta-01/AR02-AR04-PLAN.md)

| Scope | Required Owner Decision / Input Before Isolated Native Proof | Current Status |
| --- | --- | --- |
| **`AR02` Immutable EX5 Identity** | (1) Approved list of digest-qualified immutable EX5 staging paths (distinct path per artifact/version); (2) expected SHA-256 per artifact (`A`, `B`); (3) approval for isolated non-trading native proof branch & owner-controlled staging dir. | `NOT VERIFIED` (owner approval pending) |
| **`AR03 / F4` Operational Freshness** | (1) Approved Afterprime demo host/build & symbol feed; (2) approved reference timing or controlled fault-interruption method; (3) owner-approved fail-closed freshness decision rule (no invented timeout/threshold). | `NOT VERIFIED` (owner approval pending) |
| **`AR04` Independent Historical Causality** | (1) Approved development-only history snapshots + SHA-256 + server timezone/session schedule (excluding G7); (2) warmup contract & active M1/M5/M15 cutoffs; (3) approval for separate left-truncated & future-suffix native contexts. | `NOT VERIFIED` (owner approval pending) |

---

## 6. Single Quant-Pro Unified Queue (14 Items — Preserved, No Duplicate System)

| # | Task ID | Status | Next Gate / Action |
| --- | --- | --- | --- |
| 1 | `SSOT-QUANT-PRO-SYNC` | `VERIFIED` | Maintain GitHub SSOT; Notion historical only |
| 2 | `EAX-WF-LEAN-01` (PR #11) | `PARTIALLY VERIFIED` | Owner review/merge PR #11 |
| 3 | `EAX-WF-LEAN-02` + `EAX-HUB-SWARM-01` + `EAX-OPS-TRANSITION-01` (PR #12) | `PARTIALLY VERIFIED` (Codex QA `4cdb579` published; infra expansion stopped) | Owner review/merge PR #12 |
| 4 | `ACTIVE-CODEX-TASK` (PID `7408`) | `IDLE / CHECKPOINTED` | Preserve non-interference |
| 5 | `D05-C-DELTA-01` (`AR01`/`AR05`, PR #10) | `PARTIALLY VERIFIED` | Preserved; **do NOT rerun** |
| 6 | `CLAUDE-AUDIT-PR10` | `PENDING / BLOCKED` | Owner privately relays ZIP (`8a9e0a9b...`); static audit if Python unavailable |
| 7 | `WP01-CLOSURE-LIMITS` (`e93606b`) | `PARTIALLY VERIFIED` | Carry F3/F4/F5 & provenance limits |
| 8 | `D05-B-BASELINE` (`bdfabaf`) | `VERIFIED (scoped)` | Regression reference only |
| 9 | `AR02-EX5-IDENTITY` | `NOT VERIFIED` | Owner approval of §5 checklist |
| 10 | `AR03-F4-FRESHNESS` | `NOT VERIFIED` | Owner approval of §5 checklist |
| 11 | `AR04-CAUSALITY` | `NOT VERIFIED` | Owner approval of §5 checklist + #12 dev manifest |
| 12 | `WP02-G0-DUKASCOPY` | `IN PROGRESS / G0 BLOCKED` | Monitor throttled metadata; run §3 after backfill ends |
| 13 | `OPS-LOCAL-01/02` (PR #8/#9) | `DEFERRED (not canceled)` | Keep deferred |
| 14 | `OPS-ICM-01` (PR #8 comment `8292517925`) | `DEFERRED (not canceled)` | Conditional pilot gates preserved; do not run now |

---

## 7. Complete Continuation Prompt

```text
Resume EAX Adaptive MT5 from canonical main be7ea81a2bfc28b6970582f71837235d1764bc73 and Draft PR #12 (docs/eax-wf-lean-02-20270102, 4 append-only journals including Codex QA 4cdb579 and this operational transition).
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), docs/notion-migration/START-HERE.md, and PR #12 comment 8296294186 before work.
Infrastructure expansion is STOPPED; supervised native workflow has conditional GO. Keep D01, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, and NOT READY / DISARMED.

Verified state (2027-01-02 09:10 WIB):
- Codex QA journal published on PR #12 at 4cdb579; QA-01..05 reconciled (QA-01 workspace isolation BLOCKED/deferred; QA-02 gh token documented as privileged, kept out of workers, AG Drive check distinct from Codex; QA-03/04/05 noted accurately).
- Dukascopy live backfill untouched (max_parallel_symbols=2; local candidate=1 preserved): done=2422, failed=36 (unresolved dispositions), remaining=863, 3.745 GB as of 09:02:34 WIB. Measured tick rate ~420-430s/month (run_full_backfill is sequential 1 job/time; eta_sec underestimates remaining time).
- D05-C offline ZIP preserved (SHA-256 8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1); AR01/AR05 not rerun.
- AR02-AR04/F4 owner prerequisites and explicit dev-only G7 boundary proposal prepared.

Next authorized core actions (owner-gated):
1. Owner reviews/merges PR #11 and PR #12.
2. Owner privately relays D05-C ZIP to Claude Free for PR #10 review (static audit acceptable if Python unavailable).
3. Owner approves explicit dev-only allowlist + sealed g7_holdout_start_utc, JP225/WTIUSD decisions, and AR02-AR04/F4 prerequisites.
4. Continue throttled read-only monitoring of Dukascopy progress.json until remaining=0, then run post-backfill manifest reconciliation before G0.
```
