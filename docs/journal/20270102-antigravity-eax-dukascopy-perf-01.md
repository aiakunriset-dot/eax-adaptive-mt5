# EAX-DUKASCOPY-PERF-01 — Dukascopy Pipeline Performance Engineering Proposal

- **Task ID:** `EAX-DUKASCOPY-PERF-01`
- **Status:** **`PROPOSED / DESIGN ONLY`** (NOT implemented, NOT benchmarked, active Colab downloader NOT modified).
- **SOP ACK:** `SOP-EAX-20270101-01` — `2027-01-02 09:20 WIB` (`UTC+07:00`) — Antigravity (`D01` designated production code writer; read-only code audit & design proposal scope only). Read canonical `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md`, `docs/notion-migration/START-HERE.md`, `EAX-OPS-TRANSITION-01` (`782cb4d`), and both Dukascopy codebases (active Colab snapshot `9bf6342` in scratch + dirty local `reports/dukascopy-20270101/checkout`).
- **Canonical `main`:** `be7ea81a2bfc28b6970582f71837235d1764bc73`
- **Branch / PR:** `docs/eax-wf-lean-02-20270102` ([Draft PR #12](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/12)) — previous HEAD `782cb4d24e5f5dcbc3fb0db362e5b94057475b53`.
- **Active Colab Code Ref:** `9bf63424452956b533fb532859a64ad878339629` (`config.yaml` SHA-256 `ce67da7a5ed9a4490a29340faba2699440d585dddb149fb3e8f5a8cd87de128c`, `max_parallel_symbols: 2`).
- **Dirty Local Worktree Ref:** `reports/dukascopy-20270101/checkout` (`t/dukascopy-m1-pipeline` @ `9bf6342`, `config.yaml` SHA-256 `5987467904629627981730edccaac117b8844f9a69137524abd0cc45be8b5ddd`, `max_parallel_symbols: 1`, untouched).
- **Governance State:** `D01` · Owner merge · `LOGICAL DESIGN FROZEN` · `PRD HOLD` · `DEVELOPMENT HOLD` · `G7 SEALED` · `NOT READY / DISARMED`. Infrastructure expansion remains **STOPPED**.

> Any implementation, execution benchmark, or active downloader migration requires explicit owner approval. Zero raw price payloads or sealed G7 partitions were accessed.

---

## 1. Empirical Throughput Evidence (Metadata Only — `manifest.parquet`)

Measured from `manifest.parquet` (`SHA-256: 1bd869dd...`, `downloaded_at_utc` inter-completion intervals across non-pilot historical periods):

| Stream | Intervals (`n`) | `p10` | **Median** | Mean | `p90` | Max |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `m1` (bid/ask monthly) | 2,196 | `16.0 s` | **`17.1 s`** | `17.7 s` | `19.8 s` | `96.4 s` |
| `tick` (monthly) | 197 | `402.4 s` | **`434.7 s`** | `440.5 s` | `486.3 s` | `517.3 s` |

### `XAUUSD` Tick Era Breakdown (Proving Client-Side Pacing Dominates Over Row Count)

| Era | Intervals (`n`) | Median Rows / Month | Median Wall Time / Month |
| --- | ---: | ---: | ---: |
| `2003–2009` | 77 | `413,358` | **`466.0 s`** |
| `2010–2015` | 71 | `1,805,569` | **`421.6 s`** |
| `2016–2020` | 49 | **`3,595,878`** (8.7×) | **`424.2 s`** |

**Key factual finding:** Despite an **8.7× increase in rows/month** from 2003–2009 to 2016–2020, median completion time did **not** grow — it remained flat at ~`422–466 s/month`. This directly points to **fixed hourly HTTP pacing** as the primary wall-time floor:

- `~720 hourly .bi5 files / batch_size(4)` = `180 batches × 1.5 s (batch_pause_ms)` = **`270 s`**
- `+ 720 requests × 0.15 s (request_interval_ms)` = **`108 s`**
- **Client-side sleep floor alone ≈ `378 s/month`** (~**87%** of the `434.7 s` median tick job duration).

---

## 2. Verified 8-Bottleneck Code Audit (`9bf6342` Active Colab Snapshot)

Independent read-only audit performed by parallel Antigravity `research` subagents (`5f900eae-23ee-4c2a-9fec-b2ffba5927b9` & `3755a207-d1cf-408e-9b3e-e892c377bff8`):

| # | Bottleneck | Exact Source Reference (`9bf6342`) | Observed Fact & Impact |
| --- | --- | --- | --- |
| 1 | Sequential `run_full_backfill` | `runner.py:678-760` (`queue` L694-706; loop L712-760 → `_run_single_job` L714-728) | Executes strictly 1 job synchronously; `run_pilot` (`runner.py:610-635`) is also sequential. |
| 2 | `max_parallel_symbols` unused in Gate 4 | `config.yaml:8` (`2`); used ONLY in `run_smoke_test` (`runner.py:514-519`) | Unused in `run_full_backfill`, `run_pilot`, and `probe_symbol_earliest_dates` (`runner.py:182-235`). Active `2` vs local `1` has zero effect on Gate 4 concurrency. |
| 3 | Request throttling & per-job `npx` spawn | `config.yaml:18-28`; `downloader.py:34-90` (`-bs 4`, `-bp 1500`, `--request-interval 150`, `--rate-limit-retries 5`, `-r 3`, `-rp 1000`, `--waf-mode auto`), L53-55, L199-241 | ~`378 s/month` fixed sleep floor plus fresh `npx --yes dukascopy-node@1.52.0` subprocess startup every job. Outer retry backoff `min(60, 5*2^a) + jitter`. |
| 4 | Pure-Python single-threaded `gzip` + extra CSV scan | `downloader.py:136-153,214,227-229` (`_inspect_csv_bounds`, `gzip.open(..., compresslevel=6)`) | Full CSV bounds scan + single-threaded level-6 compression before unlinking CSV. Secondary vs the `378 s` HTTP pacing floor. |
| 5 | Inline tick Parquet curation blocks next download | `runner.py:735-748`; `curate_ticks.py:24-143` | `curate_ticks_from_raw` + `zstd` write + `build_m1_from_ticks` + `zstd` write run synchronously per tick job before next download starts. M1 curation (`runner.py:762-780`) runs post-loop. |
| 6 | Drive FUSE triple-read & non-atomic curated writes | `atomic_io.py:47-70`; `runner.py:283-284,741,743,748,780` | `atomic_copy_and_verify` hashes & gzip-checks locally, copies to Drive FUSE, **decompresses entire file over FUSE**, **re-hashes over FUSE** (2nd read), then `runner.py:284` deletes local staged file forcing `curate_ticks_from_raw` (`runner.py:741`) to **read from FUSE a 3rd time**. Curated Parquets write directly to FUSE without atomic rename. |
| 7 | Per-job O(N²) `manifest.parquet` rewrite & thread-safety gaps | `runner.py:322`; `manifest.py:96-149`; `runner.py:67-69,708-750` | Every job rebuilds, sorts, and `zstd`-writes full `manifest.parquet` to FUSE (`os.replace`). Unlocked reads (`is_verified`, `is_skippable`, `get`, `to_polars`), shared `progress.json.tmp` without lock, unlocked counters, no cross-process lock. |
| 8 | Distorted `eta_sec` | `runner.py:54-55,62,751-760` | `rate = done / elapsed_sec` mixes skipped cache hits + `17 s` M1 jobs + `435 s` tick jobs, severely underestimating remaining tick runtime (`~39 min` reported vs tens of hours actual). |

### Dirty Local Worktree Couplings (`reports/dukascopy-20270101/checkout`)

Status per `CHECKPOINT.md`: `INCOMPLETE / NOT VERIFIED` (must not run on real data). Preserves **8 critical safety invariants** in `tests/dukascopy_pipeline/test_gate_safety.py` (12 tests / 16 parametrized cases) that ANY future optimization MUST retain:

1. Missing/corrupt `VERIFIED` raw blocks without re-download or manifest rewrite.
2. Existing orphan raw on disk blocks without overwrite.
3. Skip `VERIFIED` re-verifies SHA-256 + gzip, preserves original `code_commit`, and updates `progress.json`.
4. Missing/null symbol or stream raises `ValueError` (no silent skip).
5. Partial months use immutable date-bounded keys (`YYYY-MM_start_end`), distinct from full `YYYY-MM`.
6. `project_backfill_gb` enforces unrounded `> 500 GiB` limit (`ProjectionLimitError`).
7. Transient probe `FAILED` (e.g., HTTP 429) raises `RuntimeError` instead of returning empty history.
8. `validate_gate2` blocks missing smoke windows, zero `matched_bars`, and non-zero `bars_with_price_diff`.

**4 sequential-only couplings in dirty `runner.py` to resolve BEFORE enabling concurrency > 1:**
1. Single shared staging path `staging_root/_curated/part.parquet` in `publish_parquet`.
2. Unlocked `StageProgress` counters/issues and fixed `.tmp` names in `atomic_json` / `progress.json`.
3. Single-writer assumption in `ManifestStore.upsert`.
4. Pilot `os._exit(75)` mid-flight trigger unsafe if sibling workers are active (must barrier/drain or run pilot interrupt check sequentially).

---

## 3. Simplest Sufficient Optimization Design (`Opt-1` .. `Opt-5`)

Zero new external infrastructure, zero custom databases, zero daemons.

1. **`Opt-1` — Bounded Job Concurrency + Shared Rate-Limit Backoff + Pre-installed CLI:**
   - Wire `max_parallel_symbols` (bounded default `W=2`, hard cap `<=3`) into `run_full_backfill` over **separate symbols** (or job-level queue with at most 1 job per symbol at a time when `W=2`).
   - Add a single shared `threading.Event` / cooldown timestamp for HTTP 429 / WAF signals so workers back off cooperatively instead of storming upstream.
   - Install `dukascopy-node@1.52.0` once locally per Colab session (calling local binary instead of `npx --yes` every job).
   - *Optional owner-gated sub-experiment:* A/B test gentler pacing (e.g., `batch_size=8, batch_pause_ms=750, request_interval_ms=75`) **only** on a 1-month non-G7 pilot after measuring `W=2` with existing conservative pacing.
2. **`Opt-2` — Local-First Curation & Single-Pass Drive Readback + Atomic Parquet Publish:**
   - Keep local staged `.csv.gz` until `curate_ticks_from_raw` + `build_m1_from_ticks` complete locally, **eliminating the 3rd Drive FUSE full read** (`runner.py:284` unlink moves after curation).
   - Replace the two separate FUSE reads (`verify_gzip_readable` + `compute_sha256` at `atomic_io.py:59-62`) with **one streaming pass** that computes SHA-256 while decompressing gzip over Drive FUSE (zero loss of verification integrity).
   - Write curated Parquets to per-job unique local staging (`staging_root/_curated/<job_id>.parquet`), verify non-empty/schema, then atomically copy & `os.replace` via unique `.tmp.<pid>.<tid>` on Drive FUSE.
   - Keep `gzip compresslevel=6` initially (row-count invariance shows compression is secondary vs HTTP pacing).
3. **`Opt-3` — Bounded Download / Curation Separation:**
   - Use `W=2` download workers feeding a bounded `queue.Queue(maxsize=2)` consumed by **`1` single-threaded curation + Drive publish + manifest writer** worker.
   - Caps peak RAM on the 12 GiB Colab VM and `/content` staging disk while completely eliminating concurrent Parquet/manifest/progress writes.
4. **`Opt-4` — Thread-Safe Single-Writer `ManifestStore` & Batched Flush:**
   - Wrap all `_records` reads (`is_verified`, `is_skippable`, `get`, `to_polars`) under `self._lock`; use unique temp filename `<path>.<pid>.<tid>.tmp` for `os.replace`.
   - Flush every `K=1` job for slow tick jobs (durability cost negligible vs ~420s download), batch every `K=5` jobs or `15 s` for fast M1 jobs, and always flush in `finally:` on shutdown/error.
   - Preserve 100% of `test_gate_safety.py` invariants (`VERIFIED` integrity re-check, orphan block, date-bounded partial keys, unrounded `500 GiB` stop).
5. **`Opt-5` — Job-Type-Aware `eta_sec`:**
   - Track separate rolling median/EWMA rates for `m1` vs `tick` **excluding skipped cache-hit jobs**.
   - Emit `eta_sec`, `eta_m1_sec`, `eta_tick_sec`, `skipped_count`, `completed_active_count`, and `eta_basis` in `progress.json`.

---

## 4. Alternatives & Trade-Offs (Evidence-Based, Zero Assumed Speedups)

| Option | Decision | Evidence / Trade-Off |
| --- | --- | --- |
| Stop active Colab run now for mid-flight cutover | **REJECT** | Loses active momentum and risks partial/orphan state; wait for safe checkpoint or owner decision. |
| `Opt-1..5` bounded (`W=2`, single writer queue, pre-installed CLI, single-pass FUSE verify) | **RECOMMEND (design)** | Addresses verified pacing/sequential/FUSE/ETA bottlenecks with minimal complexity and preserves every safety invariant. Actual speedup **NOT VERIFIED** until pilot benchmark runs. |
| Aggressive concurrency (`W>=4`) | **REJECT** | Elevated HTTP 429 / WAF block risk on Dukascopy, plus higher RAM pressure on 2-vCPU / 12 GiB Colab VM. |
| Skip Drive FUSE readback SHA-256 / gzip verification | **REJECT** | Weakens raw data integrity guarantees; unacceptable. Single-pass streaming retains full check at half the FUSE I/O. |
| Custom Python `.bi5` scraper replacing `dukascopy-node@1.52.0` | **DEFER** | Breaks pinned tool provenance and duplicates upstream parsing/WAF logic; high maintenance cost. |
| Lower `gzip` level `6 → 1` | **DEFER** | Empirical era stats (`466s` vs `424s` across 8.7× rows) show CPU compression is NOT the dominant bottleneck, and lower compression increases Drive storage toward the 500 GiB limit. |

---

## 5. Measurable Acceptance Criteria & Validation Plan (Pending Owner Approval)

Any future implementation runs on an isolated branch layered on top of committed/reconciled `test_gate_safety.py` invariants (`RED → GREEN` + negative controls):

| Dimension | Measurable Acceptance Criterion | Verification Method |
| --- | --- | --- |
| **Throughput** | Measure actual paired `median sec/month` on 3 approved non-G7 tick months (`W=1` baseline vs `Opt-1..5` `W=2`). Report measured delta honestly — no pre-claimed %. | Controlled paired pilot log (`wall_clock`, `download_sec`, `curate_sec`, `fuse_sec`). |
| **Data Integrity** | 100% row-count, timestamp, OHLC, bid/ask, spread, and curated Parquet content equality vs baseline; 100% raw `.csv.gz` SHA-256 match after Drive publish. | Side-by-side SHA-256 / Polars frame diff on approved non-G7 fixture. |
| **Duplicate Prevention** | `0` duplicate `JobKey(symbol, side, timeframe, period)` in `manifest.parquet`; `0` duplicate `ts_utc` in curated M1. | `test_gate_safety.py` + uniqueness assertions + negative control injecting duplicate row. |
| **Retry / WAF 429 Behavior** | Injected HTTP 429 triggers shared cooperative backoff across workers without crashing sibling jobs; `0` unrecovered failures under transient fault injection. | Mocked subprocess unit test (RED before circuit breaker, GREEN after). |
| **Deterministic Resume** | Barriered `os._exit(75)` pilot interrupt + resume skips 100% of previously `VERIFIED` jobs (SHA-256+gzip re-checked), leaves `0` corrupt/orphan finals, and recovers remaining jobs identically. | Subprocess interrupt/resume test (extending `test_gate_safety.py`). |
| **Memory & Storage** | Peak RSS `< 6 GiB` (of 12 GiB Colab VM); `/content` local staging `< 10 GiB`; unrounded Drive projection `<= 500 GiB` (hard stop). | Sampled `psutil`/RSS & disk check during pilot. |
| **Thread Safety** | `0` `.tmp` collisions, `0` `manifest.parquet` corruption, `0` lost `progress.json` updates under concurrent unit test stress. | Multi-threaded stress test against fake staging + fake Drive dir. |
| **ETA Accuracy** | On mixed skipped + M1 + tick fixture, `eta_sec` uses active per-type rates only (skipped jobs excluded); error within declared tolerance once >=3 active tick samples exist. | Deterministic unit test with fake monotonic clock. |

---

## 6. Preserved Open Requirements (Unchanged)

- **36 `EMPTY_UNEXPLAINED` unresolved dispositions:** 10 current partial `2027-01` + 26 historical `2011–2013` entries (not necessarily 26 distinct months); do not infer cause or silently impute.
- **`JP225` (`jpnidxjpy` vs Afterprime `JPN225`):** Remains **`BLOCKED`** pending benchmark equivalence.
- **`WTIUSD` (`lightcmdusd` vs `XTIUSD`):** Pending rollover & pricing basis validation.
- **Explicit G7 boundary:** Empty `holdout_start: ""` is **NOT** proof of G7 isolation; explicit owner-approved `dev_allowlist` + sealed `g7_holdout_start_utc` required before any raw payload QA or backtest.
- **All 14 unified Quant-Pro tasks preserved** (including `PR #10` D05-C ZIP `8a9e0a9bc01f464be9fd9579f22479c1a27e1dd7a7c8234c48c1b0f950557ea1`, `AR02–AR04/F4`, `WP01`, `D05-B`, `OPS-LOCAL-01/02`, `OPS-ICM-01`).

---

## 7. Rollback Plan

Because this entry is design-only, **zero runtime rollback is required today**. For any future approved implementation:
1. Keep active Colab code bundle (`cd2b7c53...` / commit `9bf6342`) and `manifest.parquet` snapshot backed up immutably before switching.
2. Run optimization on a new isolated branch/worktree (never overwriting `reports/dukascopy-20270101/checkout`).
3. If any acceptance criterion fails (HTTP 429 storm, RSS > 6 GiB, mismatching Parquet hash, resume defect), revert immediately to the pinned `9bf6342` bundle and `max_parallel_symbols: 1` sequential mode.

---

## 8. Complete Continuation Prompt

```text
Resume EAX Adaptive MT5 from Draft PR #12 (docs/eax-wf-lean-02-20270102) including EAX-DUKASCOPY-PERF-01 proposal (docs/journal/20270102-antigravity-eax-dukascopy-perf-01.md) and canonical main be7ea81a2bfc28b6970582f71837235d1764bc73.
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), and docs/notion-migration/START-HERE.md before work.
Keep D01, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, and NOT READY / DISARMED. Infrastructure expansion remains STOPPED.

Verified Dukascopy performance findings (2027-01-02):
- Empirical metadata timing: M1 median 17.1s/month vs tick median 434.7s/month. XAUUSD tick duration flat across eras (2003-2009: 466s @ 413k rows vs 2016-2020: 424s @ 3.60M rows) proving client-side HTTP pacing (~378s/month sleep floor) dominates.
- Verified 8 bottlenecks in 9bf6342 (sequential run_full_backfill, unused max_parallel_symbols in Gate 4, dukascopy-node throttling + npx spawn, gzip lvl 6 + bounds scan, inline tick curation, Drive FUSE 3x read + non-atomic Parquet writes, O(N^2) manifest rewrite + thread-safety gaps, distorted eta_sec).
- Active Colab downloader untouched; dirty local worktree (reports/dukascopy-20270101/checkout) and its 8 test_gate_safety.py invariants untouched.
- Simplest proposed design: Opt-1 (bounded W=2 + shared 429 backoff + pre-installed CLI), Opt-2 (local-first curate + single-pass FUSE SHA256/gzip verify + atomic Parquet publish), Opt-3 (queue maxsize=2 -> 1 writer worker), Opt-4 (locked unique-tmp ManifestStore + batched M1 flush), Opt-5 (job-type-aware ETA).

Next owner-gated decisions:
1. Approve or defer implementing Opt-1..Opt-5 on an isolated branch (only after reconciling dirty local test_gate_safety.py invariants and finishing/checkpointing active Colab run).
2. Complete PR #11/#12 review/merge, private Claude Free relay for PR #10 D05-C ZIP (8a9e0a9b...), AR02-AR04/F4 prerequisites, JP225/WTIUSD decisions, and explicit dev-only/G7 boundary approval.
```
