# EAX Adaptive MT5 — Master Directive V2 Execution & Reconciliation (`EAX-MASTER-DIR-V2-01`)

| Field | Value |
| --- | --- |
| `ENTRY_ID` | `EAX-MASTER-DIR-V2-01` |
| `TIMESTAMP_WIB` | `2027-01-02 12:26 WIB` |
| `AGENT` | `Antigravity` (Engineering Hub; `D01` designated production writer when authorized) |
| `SOP_ACK` | `SOP-EAX-20270101-01` (`Quant-Pro`) read and applied (`AGENTS.md`, `.agents/skills/quant-pro/SKILL.md`, `docs/DECISIONS.md`, `docs/spec/ACTIVE-DESIGN.md`, `docs/spec/HANDOFF-CURRENT.md`, `docs/notion-migration/START-HERE.md`, MDR). ACK confirms SOP reading, not authorization. |
| `BASE_BRANCH` | `docs/eax-wf-lean-02-20270102` (Draft PR #12) |
| `BASE_HEAD` | `2d88726357e353f23f8c63837417c1452abdd5ae` (superseding `e6e9d3a` with `EAX-CURATED-TOOLING-01`) |
| `CANONICAL_MAIN` | `be7ea81a2bfc28b6970582f71837235d1764bc73` |
| `PR_13_HEAD` | `871d6f5002cbb0ab509a54e2b2eba644299690da` (`docs/eax-core-proof-plan-20270102`, Codex) |
| `OWNER_STATUS` | `HOLD` (`PRD/DEVELOPMENT HOLD`), `LOGICAL DESIGN FROZEN`, `G7 SEALED`, `NOT READY / DISARMED` |

---

## 1. Current Task, Evidence & Non-Interference Reconciliation

- **Status Summary (`VERIFIED`):**
  - Root `main` untouched at `be7ea81a2bfc28b6970582f71837235d1764bc73`.
  - Active Codex processes untouched: `codex-x86_64-pc-windows-msvc` (`PID 7408`), `codex-code-mode-host` (`PID 8448`).
  - Codex Draft PR #13 (`871d6f5002cbb0ab509a54e2b2eba644299690da`, `docs/journal/20270102-codex-eax-core-technical-proof-plan.md`) untouched and preserved.
  - Dirty Dukascopy worktree (`reports/dukascopy-20270101/checkout` @ `9bf63424452956b533fb532859a64ad878339629`, `max_parallel_symbols: 1`) untouched.
  - Active Colab Dukascopy downloader untouched.
  - Moli (`v1.1.39`) uninstalled and closed; not reopened.
  - Controlled Swarm used in this session: **2 read-only `research` subagents** (`9fd6d736-2812-4c40-a96e-876e2b01825f` Data Provenance Reviewer; `8d309e90-6066-41d7-9d1e-aec9322f7a17` Downloader Reliability Reviewer), zero privileged GitHub tokens exposed, zero file mutations by subagents.
- **Preserved 14-Item Single `Quant-Pro` Queue:**
  1. SSOT and SOP synchronization (`VERIFIED` on docs branch; awaiting owner merge).
  2. PR #5 (`bdfabaf`), PR #6 (`9e4ee21`), PR #7 (`03878e6`) review and provenance (`OPEN / Draft`).
  3. PR #11 (`cdd87f1`) and PR #12 (`2d88726` + this entry) owner closure (`OPEN / Draft`).
  4. PR #13 (`871d6f5`) core technical proof plan (`OPEN / Draft`).
  5. D05-C AR01/AR05 (`PR #10`, `4fea851`) and Claude independent audit (`PENDING`).
  6. WP01 F3/F4/F5 unresolved provenance (`OPEN`).
  7. D05-B scoped baseline (`VERIFIED` scoped).
  8. AR02 immutable EX5 identity (`PENDING` owner approval in PR #13).
  9. AR03/F4 operational freshness (`PENDING` owner approval in PR #13).
  10. AR04 historical causality (`PENDING` owner approval in PR #13).
  11. Dukascopy backfill (running) and `Opt-4/2/5/1/3` optimization (`PROPOSED`).
  12. WP02 / G0 data readiness (`BLOCKED` pending backfill + boundary + QA).
  13. `OPS-LOCAL-01/02` (PR #8/`c5be317`, PR #9/`3b69e9f`) (`DEFERRED`, not canceled).
  14. `OPS-ICM-01` (PR #8 comment `8292517925`) (`DEFERRED`, not canceled).

---

## 2. Selective `google-gemini/demolab` Evaluation & Verdict

- **Pinned Upstream (`VERIFIED`):** `google-gemini/demolab`, commit `19edd061dae1c4d792928177b7b8a16f0de8e7b6`, `v1.3.0`, license `Apache-2.0`.
- **Installed Footprint Check:** Currently present at `C:\Users\Administrator\.gemini\config\plugins\demolab` (from prior explicit user install command); `0` `hooks.json`, `0` `mcp_config.json`, `0` always-on `rules/`, `0` automatic session activation. `Quant-Pro` remains the sole SOP.

| Component | Inspected Evidence | EAX Risks / Dependencies | Adoption Verdict |
| --- | --- | --- | --- |
| `deep-research` (`v1.0.0`) | `skills/deep-research/SKILL.md` (21 lines). Uses native `research`/`browser` subagents; zero external scripts, zero credentials, zero network endpoints in skill. | Upstream 90% preference claim is non-quantitative; must not override `Quant-Pro` (`SOP-EAX-20270101-01`). | **`CONDITIONAL ADOPTION` (methodology on-demand only)** — adopt primary-source-first, parallel angle triangulation, contradiction reconciliation, and facts-vs-hypotheses separation; ignore upstream preference scores. |
| `research-visuals` (`v1.0.0`) | `skills/research-visuals/SKILL.md` (30 lines), `scripts/nb3.py` (161 lines), `references/nano-banana-3.md`. HTML/SVG + Chrome headless 2x PNG path uses zero API keys; `nb3.py` calls `generativelanguage.googleapis.com/v1beta/interactions` requiring billed `GEMINI_API_KEY`. | `nb3.py` requires external paid API key; synthetic/illustrative charts risk misrepresenting empirical EAX results. | **`CONDITIONAL CODE-ONLY ADOPTION`** (`HTML/SVG` + verified numerical data only for coverage, missing-data, latency, drawdown, WF, robustness, architecture). **`REJECT` `nb3.py` / Nano Banana 3 API.** |
| `gemini-frontend-design` (`v1.0.0`) | `skills/gemini-frontend-design/SKILL.md` (245 lines). | UI/web design only; EAX dashboard UI development is under `PRD/DEVELOPMENT HOLD`. | **`DEFERRED`** until dashboard UI design is authorized. |
| `nano-banana-parallax` (`v1.0.0`) & full auto-activation | `skills/nano-banana-parallax/SKILL.md` (459 lines) + Node/sharp/Playwright/Nano Banana 3 pipeline. | Heavy dependencies, 4K scroll storytelling irrelevant to EAX, API billing requirement. | **`REJECTED`** for EAX scope. Do not auto-activate DemoLab on every session. |

---

## 3. Current Dukascopy Downloader Metadata (`VERIFIED`)

Throttled read-only `gdrive` retrieval of `EAX_DATA` `progress.json` (`last_update_utc: 2027-01-02T05:21:57.930004+00:00` = `12:21:57 WIB`), zero raw price payloads accessed:

| Metric | Value (`12:21:57 WIB`) | Notes / Lineage |
| --- | --- | --- |
| `stage` | `"backfill"` | Active Colab Gate 4 sequential loop |
| `done` | `2,449` | +27 jobs since `09:02:34 WIB` (`2,422`) |
| `failed` | `36` | Unchanged (`36` `EMPTY_UNEXPLAINED` entries) |
| `remaining` | `836` | Total universe `3,321` jobs |
| `gb` | `4.5352` | Reported storage units (`gb` field in `progress.json`) |
| `eta_sec` | `6,330.5` (~`1.76 h`) | **Underestimated:** mixes skipped cache hits, `17.1 s` M1, and `434.7 s` tick jobs |
| `commit_hash` | `9bf63424452956b533fb532859a64ad878339629` | Active Colab `max_parallel_symbols=2` (unused in Gate 4); dirty local `max_parallel_symbols=1` |

*Prior empirical baseline (`manifest.parquet` @ `09:02 WIB`): M1 median `17.1 s/job`, Tick median `434.7 s/job` (`~378 s/month` client-side HTTP pacing floor). Not guaranteed future throughput.*

---

## 4. Exact Optimization Implementation Proposal (Approval-Ready Order)

All changes target an isolated branch layered on `reports/dukascopy-20270101/checkout` (`9bf6342`) **only after explicit owner approval**:

1. **Step A — `Opt-4` (Single-Writer Manifest, Unique Temps & Crash Recovery):**
   - Add `JobStatus.PUBLISHING = "PUBLISHING"` (`manifest.py:14-19`), excluded from `is_skippable` (`manifest.py:99-105`).
   - In `_execute_single_job` (`runner.py:359-434`): hash/verify `staged_gz_path` locally -> `manifest.upsert(..., status=PUBLISHING, sha256=expected_sha)` -> `atomic_copy_and_verify` (`atomic_io.py:69`) -> `manifest.upsert(..., status=VERIFIED)`. On resume (`runner.py:359-361`), if `dst.exists()` and `manifest.get(key)?.status == PUBLISHING`, verify gzip + SHA-256 match and promote to `VERIFIED`; otherwise raise `IntegrityError` (preserving orphan protection).
   - Replace static `.tmp` (`atomic_io.py:56`, `manifest.py:147`, `runner.py:86,93,160`) with `f".{name}.{pid}.{tid}.{uuid4().hex[:8]}.tmp"` and `try/finally` cleanup; add `threading.Lock` to `StageProgress` (`runner.py:101-128`) and `ManifestStore`.
2. **Step B — `Opt-2` (Local-First Curation, Single-Pass Readback & Atomic Publication):**
   - Add `_hash_and_verify_stream` (`atomic_io.py:30-70`) computing SHA-256 + `zlib` gzip verification in 1 read pass on `src` and 1 readback pass on `tmp_dst` (and `pl.read_parquet_schema` / row check for `.parquet`), eliminating redundant FUSE reads.
   - Curate locally before unlinking `staged_gz_path` (`runner.py:432-433`); route `run_smoke_test` (`runner.py:580,601,613`) through `publish_parquet`.
   - Enforce 3-tier equality: (1) compressed-byte SHA-256, (2) decompressed-content stream/CRC equality, (3) logical Parquet `schema + df.equals()`. Account for Google Drive FUSE non-POSIX-atomic sync behavior (ignore `EINVAL` on `os.fsync`, never leave `.tmp` files behind).
3. **Step C — `Opt-5` (Job-Type-Aware ETA):**
   - Track rolling active median/EWMA separately for `m1` vs `tick` excluding skipped cache-hit jobs (`runner.py:54-62, 751-760`), emitting `eta_sec`, `eta_m1_sec`, `eta_tick_sec`, `skipped_count`, and uncertainty bounds.
4. **Step D — `Opt-1` (Bounded `W=2` Concurrency & Shared 429 Backoff):**
   - Add `SharedRateLimitBackoff` (`threading.Lock` + `_blocked_until`) in `downloader.py:171-241` triggered on HTTP 429 / rate-limit errors.
   - Enable `ThreadPoolExecutor(max_workers=min(2, max_parallel_symbols))` (`runner.py:631-633, 781-797`) only after Steps A–C pass; preserve conservative `-bs 4 -bp 1500 --request-interval 150` initially.
5. **Step E — `Opt-3` (Bounded Download/Curation Separation & Resource Caps):**
   - Only if justified after `W=2` measurement: `W=2` downloaders -> bounded `queue.Queue(maxsize=2)` -> `1` curation/publish/manifest writer, paired with `curate_ticks_to_parquet` batched RAM cap (`curate_ticks.py:23-61`), lazy yearly M1 sink (`runner.py:805-815`), and `enforce_staging_budget` disk check.

---

## 5. Acceptance Criteria & RED → GREEN Test Plan

- **Preserved 8 `test_gate_safety.py` Invariants:** `test_verified_raw_damage_blocks_without_redownload_or_manifest_rewrite` (`L34-48`), `test_orphan_raw_blocks_without_overwrite` (`L51-58`), `test_skip_verified_checks_payload_and_updates_progress` (`L61-69`), `test_earliest_dates_requires_every_symbol_and_stream` (`L72-81`), `test_partial_month_has_immutable_date_bounded_identity` (`L84-87`), `test_projection_checks_unrounded_value` (`L90-92`), `test_probe_failure_must_not_mean_no_history` (`L95-100`), `validate_gate2` & `test_backfill_rejects_missing_stream_instead_of_silent_skip` (`L103-152`).
- **New RED → GREEN Synthetic Tests (on approval):**
  - `Opt-4`: `test_publish_crash_between_copy_and_manifest_commit_recovers`; `test_unique_tmp_cleanup_on_failure`; `test_unclassified_orphan_still_blocks`.
  - `Opt-2`: `test_single_pass_readback_detects_corrupt_gz_and_sha_mismatch`; `test_local_first_curation_matches_drive_curation_logically`; `test_publish_parquet_rejects_corrupt_parquet_readback`.
  - `Opt-5`: `test_eta_excludes_skipped_and_separates_m1_tick` (fake monotonic clock).
  - `Opt-1`: `test_shared_429_backoff_pauses_peer_worker`; `test_w2_concurrent_jobs_preserve_manifest_and_progress`.
  - `Opt-3`: `test_curate_ticks_bounded_batches_preserve_invariants_and_m1`; `test_staging_disk_cap_raises_when_insufficient_space`.
- **Gate:** Real-data pilot requires an explicit non-G7 allowlist, `500 GiB` unrounded projection check, and separate owner approval for any active migration.

---

## 6. WP02 / G0 Prerequisites & Data Boundary Proposal (`BLOCKED`)

- **Job Universe & Separation:** `JobKey(symbol, side, timeframe, period)` (`manifest.py:22-27`); `smoke_recent_*` / `smoke_normal_*`, `pilot_YYYY-MM`, and backfill `YYYY-MM` / `YYYY-MM_YYYY-MM-DD_YYYY-MM-DD` remain separated.
- **36 `EMPTY_UNEXPLAINED` Entries:** Preserved (`10` partial `2027-01` + `26` historical `2011–2013` in `progress.json`). Excluded from `is_skippable`; never silently imputed or retried indiscriminately.
- **Instrument Mapping (`config.yaml:30-50`):**
  - `XAUUSD` (`xauusd`), `XAGUSD` (`xagusd`), `NAS100` (`usatechidxusd`): **candidate** (pending terminal spec parity).
  - `JP225` (`jpnidxjpy` vs Afterprime `JPN225`): **`BLOCKED`** pending benchmark equivalence.
  - `WTIUSD` (`lightcmdusd` vs `XTIUSD`): **pending** rollover & pricing basis validation.
- **Identified G0 Code Readiness Gaps (`Data Provenance Reviewer`):**
  1. `resample_m1` (`resample.py:17-73`) supports `M3` (`"3m"`) on `ts_utc` but **does not check for missing interior M1 bars** inside `[t, t+3m)` (partial buckets emit as complete M3 bars if `t + 3m <= end_of_data`).
  2. `resample_m1` expects `curate_m1.py` schema (`ts_utc`), incompatible with `build_m1_from_ticks` (`ts_open_utc`, `spread_min/mean/max`).
  3. `curate_ticks.py`, `curate_m1.py`, and `resample.py` hardcode `"America/New_York"` instead of reading `config.yaml:11`; broker server offset conversion is deferred (`qa.py:171`).
- **Development-Only Allowlist & G7 Boundary Proposal:**
  - Empty `holdout_start: ""` (`config.yaml:9-10`) is **NOT** proof of G7 isolation.
  - Proposed policy: explicit owner-approved `dev_allowlist` (candidate symbols only, `JP225` excluded, `WTIUSD` gated on basis sign-off) with a hard immutable `g7_holdout_start_utc` cutoff enforced before any raw payload QA or backtest. **G0 remains `BLOCKED`.**

---

## 7. Claude Independent Audit Handoff (`NOT VERIFIED / PENDING`)

- **D05-C Offline Audit Package (`VERIFIED` intact):**
  - `reports/eax-d05c-offline-audit-20270102.zip` (`SHA-256: 8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1`)
  - Companion `.verification.json` (`SHA-256: 52ae45b0790109eedcda9b0d9a09d8b8b27fc60821a64e07ce2eb72fa3aaad42`)
  - PR #10 commits: evidence `9cf39f050e4f1c03b07e5c953a4627594ca3287f`, continuation `4fea851f088b9634569af50ef426f4af5b850350`.
- **Relay Status:** Direct Claude Free Sonnet GitHub/Google Drive access is **`NOT VERIFIED`**. Preserve **manual owner-mediated upload** of the sanitized ZIP (no public sharing, no Python execution assumed, distinguish static audit from independently executed verification).

---

## 8. Blockers & Owner Decisions

1. **Owner Review / Merge:** Draft PR #11 (`cdd87f1`), Draft PR #12 (`2d88726` + this entry), Draft PR #13 (`871d6f5`).
2. **PR #10 Claude Audit:** Verify Claude Free Sonnet authorized GitHub/Drive access or upload `eax-d05c-offline-audit-20270102.zip` manually.
3. **AR02–AR04 / F4 Execution:** Per-run owner approval under PR #13 plan.
4. **Dukascopy `Opt-4/2/5/1/3` & G0:** Approval for isolated branch implementation + non-G7 pilot, `JP225` / `WTIUSD` resolution, `resample_m1` interior-gap fix, and explicit `g7_holdout_start_utc` cutoff.
5. **Hardened Readonly `agy-fast`:** Optional owner approval to place `.agents/plugins/agy-fast/` (proposed in `EAX-CURATED-TOOLING-01`).

---

## 9. Complete Executable Continuation Prompt

```text
Resume EAX Adaptive MT5 from canonical main be7ea81a2bfc28b6970582f71837235d1764bc73 and Draft PR #12 (docs/eax-wf-lean-02-20270102, EAX-MASTER-DIR-V2-01).
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), docs/DECISIONS.md, and docs/notion-migration/START-HERE.md.
Governance: D01, one writer per scope, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED. Infrastructure expansion STOPPED; Moli removed and closed.

Current verified state:
- Colab Dukascopy backfill active at commit 9bf6342 (2027-01-02T05:21:57Z): done=2,449, failed=36 (EMPTY_UNEXPLAINED), remaining=836, 4.5352 GB. Do not interrupt.
- DemoLab selective verdict: deep-research (methodology on-demand) & research-visuals (HTML/SVG verified-data code-only; nb3.py rejected); gemini-frontend-design deferred; nano-banana-parallax rejected.
- D05-C offline audit ZIP verified intact (8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1) for PR #10 Claude Free Sonnet review.
- Draft PR #13 (871d6f5, Codex) open for AR02-AR04/F4 owner approval.

Execute next only upon applicable owner approval:
1. Close/merge Draft PR #11, #12, #13 and complete owner-mediated Claude Free Sonnet audit of PR #10.
2. Implement Dukascopy Opt-4 -> Opt-2 -> Opt-5 -> Opt-1 (W=2) -> Opt-3 on an isolated branch preserving all 8 test_gate_safety.py invariants + RED->GREEN tests.
3. Resolve WP02/G0 gaps (36 EMPTY_UNEXPLAINED, JP225 benchmark, WTIUSD basis, resample_m1 M3 interior-bar check, explicit dev allowlist and G7 holdout_start cutoff) after backfill completes.
```
