# EAX-AR02-XAUUSD-DATA-01 — XAUUSD Fixture Data Readiness & Metadata Audit

| Field | Value |
| --- | --- |
| `ENTRY_ID` | `EAX-AR02-XAUUSD-DATA-01` |
| `TIMESTAMP_WIB` | `2027-01-02 14:43 WIB` (`UTC+07:00`) |
| `AGENT` | `Antigravity` (`D01` designated production writer; Dukascopy downloader owner; read-only metadata coordination scope only here) |
| `SOP_ACK` | `SOP-EAX-20270101-01` (`Quant-Pro`) — read and applied canonical `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md` (`SHA-256: 08f1532ad5f0b7d27b2a61ffea592ec99e405bb7b00e5a1f5e97acf08821bdd0`), `docs/DECISIONS.md`, `docs/spec/ACTIVE-DESIGN.md`, `docs/spec/HANDOFF-CURRENT.md`, `docs/notion-migration/START-HERE.md`, `master-decision-register.md`, PR #14 journals (`8bbc8e8`), and Architecture Desk review [`PR #14#issuecomment-8301800621`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8301800621). **ACK confirms procedure only, never execution or cutoff authorization.** |
| `CANONICAL_MAIN` | `153fc09291270c9939369d7176b014cd53f67d06` (verified equal to `origin/main` via `git fetch origin`) |
| `PR_14_REF` | `proof/eax-ar02-immutable-ex5-20270102` @ `8bbc8e8b28d7a915cb4d8a101739e2fca6bfbeef` (Codex-owned scope; read-only, untouched) |
| `BRANCH / WORKTREE` | `docs/eax-ar02-xauusd-data-01-20270102` at `reports/eax-ar02-xauusd-data-01` (isolated append-only documentation branch; owner merge only) |
| `OWNER_STATUS` | `LOGICAL DESIGN FROZEN` (`MDR-20261231-29`, `MDR-20270101-01/02`) · `PRD HOLD` · `DEVELOPMENT HOLD` · `G7 SEALED` · `NOT READY / DISARMED` |
| `VERDICT` | **PARTIALLY VERIFIED (metadata inspection) · AR02 XAUUSD FIXTURE DATA: BLOCKED** |

> **Scope & Safety Attestation:** Strictly read-only metadata inspection and documentation handoff to Codex and Architecture Desk. **Zero** protected market payloads read, **zero** native MT5 tools or history queries executed, **zero** G7 inspection, **zero** downloader or dirty-worktree modifications, **zero** new infrastructure/tools, and **zero** edits to `main` or PR #14.

---

## 1. Available Data Sources & Provenance (Facts)

### 1.1 Source A — Dukascopy Historical Data Feed (Active Off-Terminal Research Pipeline)

- **Downloader Tool:** `dukascopy-node@1.52.0` (`release_date_utc: "2026-12-02"`, `volume_units: "millions"`, `-utc 0`, `-f csv`, `-bs 4 -bp 1500 --request-interval 150 --rate-limit-retries 5 -r 3 -rp 1000 --waf-mode auto -s`) per `reports/dukascopy-20270101/checkout/research/dukascopy_pipeline/config.yaml:13-28` and `src/downloader.py:55-98`.
- **Active Colab Downloader Provenance (Untouched):**
  - Pinned code commit: `9bf63424452956b533fb532859a64ad878339629` (`config.yaml` SHA-256 `ce67da7a5ed9a4490a29340faba2699440d585dddb149fb3e8f5a8cd87de128c`, `max_parallel_symbols: 2`).
  - Remote storage root: `/content/drive/MyDrive/EAX_DATA` with layout `raw/<SYMBOL>/<side>/<YYYY>/<SYMBOL>_<side>_<period>.csv.gz`, `curated/m1`, `curated/ticks`, `curated/m1_from_ticks`, `manifest/manifest.parquet`, `manifest/earliest_dates.json`, `reports/progress.json` (`src/runner.py:186-203`).
  - Manifest schema (`src/manifest.py:50-64`, strictly metadata, no prices): `symbol`, `side`, `timeframe`, `period`, `status`, `rows`, `first_ts`, `last_ts`, `sha256`, `tool_version`, `downloaded_at_utc`, `error`, `code_commit`.
- **Local Dirty Worktree Provenance (Untouched):**
  - `reports/dukascopy-20270101/checkout` on branch `t/dukascopy-m1-pipeline` @ `9bf63424452956b533fb532859a64ad878339629`.
  - Verified byte-unchanged in this session: `config.yaml` (`max_parallel_symbols: 1`, `SHA-256: 5987467904629627981730edccaac117b8844f9a69137524abd0cc45be8b5ddd`) and `CHECKPOINT.md` (`SHA-256: 08568e7587cde1246dbdbe9454d0db065f312c36e1e2536cd821c1385ee95591`).
- **Latest Verified Drive Metadata Snapshot (Historical, Same-Day `EAX-MASTER-DIR-V2-01` @ `2027-01-02 12:21:57 WIB`):**
  - `progress.json` (`last_update_utc: 2027-01-02T05:21:57.930004+00:00`): `stage="backfill"`, `done=2,449`, `failed=36`, `remaining=836`, `gb=4.5352`, `commit_hash=9bf63424452956b533fb532859a64ad878339629`.
  - Earlier `manifest.parquet` metadata snapshot (`EAX-WF-LEAN-02` / `EAX-DUKASCOPY-PERF-01`): `SHA-256: 1bd869dd2022044c05a14f69f64e5ba0dc8a85988197e1f7ee8e33592d7acb03` (2,511 rows).
- **Live Drive Metadata Probe in This Session (`2027-01-02 ~14:35–14:40 WIB`):**
  - **BLOCKED (External API Quota):** Two spaced read-only `gdrive readonly search --name-exact "EAX_DATA" --json` probes returned `HTTP 403 RATE_LIMIT_EXCEEDED` on `drive.googleapis.com/default` (`defaultPerMinutePerProject=12000`, `consumer: projects/282635748054`). Per protocol, probing stopped immediately. Fresh post-`12:21 WIB` per-file XAUUSD manifest rows, exact `earliest_dates.json` values, and current file SHA-256s are **`DATA NOT AVAILABLE`** in this session.

### 1.2 Source B — Afterprime-Ltd MT5 Demo Terminal History (Not Accessed)

- **Historical Setup Evidence:** `reports/000-smoke.md` (2026-12-27) and `EAX-WF-LEAN-02` §5.1 (2027-01-02 loopback probe) record `server="Afterprime-Ltd"`, `type="demo"`, `margin_mode="hedging"`, `currency="USD"`, `terminal build=6410`, `mcp_trade_allowed=false`.
- **Native History Status:** **NOT ACCESSED** (prohibited by task constraints and AD-03). Actual live XAUUSD terminal history start date, bar counts, tick availability, and hashes are **`DATA NOT AVAILABLE / NOT VERIFIED`**.

### 1.3 Strict Non-Equivalence Constraint

- **Dukascopy (`xauusd`) and Afterprime (`XAUUSD`) are NOT equivalent feeds.** Liquidity providers, tick density, spreads, tick/LP volume units, server timezone alignment, and daily/holiday session breaks differ (`src/qa.py:169`; `20270102-codex-eax-wf-lean-01.md` §Afterprime candidate mapping).
- **Rule:** Never presume Dukascopy equals Afterprime, never treat Dukascopy-based fixture outputs as Afterprime broker parity, and never inherit archived EURUSD cutoffs, marker tolerances, or parity claims onto XAUUSD (`PR #14#8301510010`, `PR #14#8301800621` AD-03).

---

## 2. Afterprime Symbol Mapping

| Field | Status | Exact Evidence |
| --- | --- | --- |
| Canonical EAX symbol | `VERIFIED` (design baseline) | `XAUUSD` (Spot Gold vs USD; `config.yaml:31-34`) |
| Dukascopy CLI ID | `VERIFIED` (pipeline config) | `xauusd` (`quote_currency: "USD"`, note `"spot gold"`) |
| Afterprime candidate alias | **PARTIALLY VERIFIED (historical only)** | `XAUUSD` (no suffix observed in `reports/000-smoke.md:31` Market Watch list on 2026-12-27: `XAUUSD, XAGUSD, XTIUSD, NAS100, JPN225, USDJPY`) |
| Afterprime public website reference | **CROSS-CHECK ONLY (non-authoritative)** | `docs/spec/HANDOFF-CURRENT.md:76` (`afterprime.com/metals/xauusd`): `contract size = 100`, `min/step = 0.01 lot`; ECN/STP spot metals CFD |
| Live Afterprime demo terminal spec (`TPV-05`) | **`NOT VERIFIED / DATA NOT AVAILABLE`** | Live `SYMBOL_DIGITS`, `SYMBOL_POINT`, `SYMBOL_TRADE_TICK_SIZE`, `SYMBOL_TRADE_TICK_VALUE_*`, `SYMBOL_TRADE_CONTRACT_SIZE`, `SYMBOL_VOLUME_MIN/MAX/STEP`, `SYMBOL_TRADE_STOPS_LEVEL`, `SYMBOL_TRADE_FREEZE_LEVEL`, `SYMBOL_EXPIRATION_MODE`, exact suffix/alias confirmation, and per-day session tables have **NOT** been read |

---

## 3. Existing XAUUSD Snapshot Availability

| Location / Artifact | Availability | Exact Evidence & Limits |
| --- | --- | --- |
| Local Git repo & all local worktrees (`C:\EAX\eax-adaptive-mt5`) | **NONE** | Zero XAUUSD raw/curated price files and zero frozen MT5 XAUUSD custom-symbol/history snapshots exist locally. |
| Google Drive `/MyDrive/EAX_DATA` — Dukascopy `XAUUSD` M1 (`bid`/`ask`) | **REMOTE METADATA INDICATES PRIOR COMPLETION (fresh per-file SHA-256 `DATA NOT AVAILABLE`)** | Gate 4 downloads all M1 BID+ASK before ticks (`PLAN.md:16`); `EAX-DUKASCOPY-PERF-01` §1 measured `2,196` M1 intervals across all 5 symbols from `manifest.parquet` (`1bd869dd...`). Of the `36` `EMPTY_UNEXPLAINED` entries (`EAX-OPS-TRANSITION-01` §3.2), `10` are partial `2027-01` (5 symbols × bid/ask) and `26` historical `2011–2013` entries belong to `JP225` (12), `NAS100` (10), and `WTIUSD` (4) — **0 historical `2011–2013` unexplained empties reported for `XAUUSD`**. Exact per-month M1 SHA-256/bounds could not be re-read due to Drive HTTP `403`. |
| Google Drive `/MyDrive/EAX_DATA` — Dukascopy `XAUUSD` Tick (`tick`) | **REMOTE METADATA INDICATES `2003–2020`+ PROGRESS (fresh per-file SHA-256 `DATA NOT AVAILABLE`)** | `EAX-DUKASCOPY-PERF-01` §1 recorded `197` verified `XAUUSD` tick months (`2003–2009`: 77, `2010–2015`: 71, `2016–2020`: 49); `EAX-OPS-TRANSITION-01` §2.2 corroborated `2019-04..2020-02`. Smoke (`2026-12-07..11`) and pilot (`2026-11`) windows are also configured in `config.yaml:57-58` and `eax_dukascopy_pipeline.ipynb:131`. Exact `2020–2026` tick completion & SHA-256s are `DATA NOT AVAILABLE` until Drive metadata access recovers. |
| MT5 Native Custom-Symbol / History Snapshot for AR02 | **DOES NOT EXIST** | Dukascopy outputs are offline `.csv.gz` / `.parquet` files, not an imported, hashed MT5 history snapshot. No Afterprime demo XAUUSD export has been authorized or created. |

---

## 4. Source Usage Rights

| Component / Source | Verified Rights / License | Restrictions & Open Prerequisite |
| --- | --- | --- |
| `dukascopy-node@1.52.0` CLI (`Leo4815162342/dukascopy-node`) | **MIT License** (open-source software) | Governs the downloader CLI tool only — does **not** grant rights over Dukascopy market data. |
| Dukascopy Historical Data Feed (Dukascopy Bank SA / Dukascopy Europe Terms of Use & Disclaimer) | **Personal, non-commercial use only** (private offline research/testing) | **Strictly prohibits** redistribution, resale, commercial offering, public repository publishing, or constructing a shared/third-party database without prior written consent. Provided "as is"; live historical feed may differ from demo/real-time feeds. Already codified in `src/qa.py:172`. **Open:** Owner must record private non-commercial usage attestation in the fixture manifest and keep raw/curated/MT5 snapshots strictly private. |
| Afterprime Demo MT5 History (if selected as alternative) | **`NOT VERIFIED / DATA NOT AVAILABLE`** | Export/offline fixture rights against Afterprime Terms of Business have not been audited in repo docs; requires owner verification prior to any export. |
| Indicator `J` (`JackJill(bar)_MTF.ex5`, SHA-256 `66237ffc...`) | **Owner-approved private use for isolated AR02 fixture only** (`PR #13#8300715868`, `PR #14#8301510010`) | Upstream third-party license remains **UNRESOLVED**; private use only, zero redistribution, no drag-board substitution. |

---

## 5. Historical Coverage, Warmup, Timezone & Session Metadata

### 5.1 Historical Coverage
- **Dukascopy `XAUUSD` (`xauusd`):** Observed in `EAX-DUKASCOPY-PERF-01` §1 starting in **`2003`** (verified tick intervals `2003–2020`, M1 backfill through `2026-12` minus partial `2027-01`). Exact `earliest_dates.json` ISO start dates (`m1_bid`, `m1_ask`, `tick`) and exact `first_ts`/`last_ts` per month are **`DATA NOT AVAILABLE`** in this session (Drive HTTP `403`).
- **Afterprime Demo `XAUUSD`:** **`DATA NOT AVAILABLE / NOT VERIFIED`** (not read; historical `000-smoke.md:38` recorded `EURUSD` history start `2024.12.18 00:00` only, which does NOT establish `XAUUSD` history depth).

### 5.2 Warmup Requirements (Verified from Pinned Proof Harnesses)
- **Provider `J` (`JackJill(bar)_MTF.ex5` v1.02):** `reports/eax-d05c-delta-01/reports/d05c-20270101/delta-01/D05CDeltaProof.mq5:163,354-356,398` enforces:
  - `warmup = rms + 1` with `WarmEnough(bars, shift, warmup) => shift >= 1 && bars - shift >= warmup`.
  - Under pinned archived inputs (`period = 20.0` / `20.5`, `rms = 81`), bare minimum is **`82` closed bars** (`>= 83` total bars at `shift = 1`) on every active TF (`M1`, `M5`, `M15`).
  - **Binding timeframe (`M15`):** `82 × 15 min = 1,230` active trading minutes = **`20.5` active trading hours** minimum prior to cutoff (excluding daily metals break and weekend/holiday closures). To ensure mature recursive/RMS stabilization and `SERIES_FIRSTDATE` clearance across weekends/holidays, an explicit pre-roll margin (e.g., **>= 5–10 full trading days**, or a full prior calendar month when selecting a monthly snapshot) is required.
- **Native Reference `iMACD(12, 26, 9)` (if retained as peer/regression):** `D05CDeltaProof.mq5:163` enforces `warmup = 35` closed bars (`8.75` active trading hours on `M15`, dominated by `J`).
- **Providers `A` & `B` (`TPV_PinProviderA.ex5` v1.00 / `TPV_PinProviderB.ex5` v2.00):** `reports/eax-ssot-20270101/reports/wp01-20270101/closure/proof/R3Fixed.mq5:149-162` reads closed bars at `shift >= 1` (`source + PeriodSeconds(tf) <= cutoff`) with minimal bar requirement (dominated by `J`). Note: archived R3 used `M3/M5/M15` on `EURUSD`, whereas AR02 specifies `M1/M5/M15` on `XAUUSD`; per AD-04, A/B marker derivation (`1001.05` / `2002.050025`) must be verified/frozen independently on the approved XAUUSD snapshot before execution.

### 5.3 Timezone & Session Metadata
- **Dukascopy Pipeline (`config.yaml:11`, `src/calendar_utils.py:9`, `src/curate_m1.py:39,99`, `src/curate_ticks.py:37,44`, `src/qa.py:171`):**
  - Raw feed timestamps: UTC epoch milliseconds (`-utc 0`), normalized to `ts_utc` (`UTC`).
  - Curated session column: `ts_new_york` hardcoded to IANA `America/New_York` (EST `UTC-5` / EDT `UTC-4` US DST).
  - Explicit documented limitation (`src/qa.py:171`): **broker server offset conversion is NOT implemented** (deferred until verified).
  - Known pipeline resampling gaps (`EAX-MASTER-DIR-V2-01` §6): `resample_m1` (`src/resample.py:17-73`) does not reject missing interior M1 bars inside `[t, t+D)`, and expects `ts_utc` (`curate_m1.py`) rather than `ts_open_utc` (`build_m1_from_ticks`).
- **Afterprime Public Convention (Public Docs Only — Terminal Verification Pending):**
  - New York Close server time: **`GMT+2`** during US Standard Time (winter) and **`GMT+3`** during US Daylight Saving Time (summer), so `00:00 Server Time = 17:00 America/New_York` (daily rollover).
  - Publicly described `XAUUSD` schedule: Weekly open Sunday `18:00 NY` (`01:00 Server`), weekly close Friday `17:00 NY` (`00:00 Server`), daily break roughly `00:00–01:05 Server` (active trading `~01:05–23:58 Server`), Wednesday triple swap, plus US/metals holiday early closes.
  - **`NOT VERIFIED` on Target Terminal:** Exact `SYMBOL_SESSION_QUOTE` / `SYMBOL_SESSION_TRADE` windows, exact server UTC offset on the fixture dates, DST transition timestamps, and holiday early-close schedule on Afterprime build `6410`.

---

## 6. Existing Authorized G7 Boundary (Verified Result: NONE DOCUMENTED)

- **Audit Scope:** Searched canonical `AGENTS.md`, `docs/DECISIONS.md`, `docs/spec/ACTIVE-DESIGN.md`, `docs/spec/HANDOFF-CURRENT.md`, `docs/notion-migration/master-decision-register.md`, `technical-specification.md`, `prd-review-candidate.md`, `d05-latest-review.md`, `archive-audit-p1-q58.md`, all `docs/journal/*.md`, and `reports/dukascopy-20270101/checkout/research/dukascopy_pipeline/config.yaml`.
- **Exact Finding:** **No authorized numeric G7 boundary (`g7_holdout_start_utc`, calendar date, or split rule) is documented anywhere in GitHub SSOT.**
  - Governance rule (`MDR-20261230-48` RC-07.5, `ACTIVE-DESIGN.md:103`, `technical-specification.md:118`): G7 is `SEALED` for a single final frozen configuration with separate owner authorization; never inspect G7.
  - Pipeline config (`config.yaml:9-10`): `# Leave empty until research phase; ask owner before setting.` → `holdout_start: ""`.
  - Prior journals (`EAX-OPS-TRANSITION-01` §3.4, `EAX-MASTER-DIR-V2-01` §6) and Architecture Desk (`PR #14#8301800621` AD-03) confirm: **empty `holdout_start: ""` is NOT proof of G7 isolation.**
- **Fail-Closed Consequence:** Until the owner explicitly declares and seals `g7_holdout_start_utc`, **no XAUUSD market payload or native history window is eligible for inspection or staging** (per AD-03 / B4 / AR04).

---

## 7. Missing Development-Only Manifest Fields (Mapped to AD-03, B4 & AR04)

| # | Required Manifest Field | Status | Exact Missing Evidence / Owner Prerequisite |
| --- | --- | --- | --- |
| 1 | `owner_authorization_ref` | **MISSING** | Explicit owner authorization selecting the XAUUSD fixture source, non-G7 window, and proof scope. |
| 2 | `g7_sealed_boundary_utc` | **MISSING (CRITICAL BLOCKER)** | Owner must declare immutable `g7_holdout_start_utc` (fail-closed while empty/unknown). |
| 3 | `dev_allowlist_interval_utc` | **MISSING** | Explicit half-open `[dev_start_utc, dev_end_utc)` strictly `< g7_sealed_boundary_utc`, covering full preload + cutoff + post-cutoff check window (`cutoff + 20m` or B1/B2 test span). |
| 4 | `source_feed_choice` & `non_equivalence_clause` | **MISSING** | Owner decision between Option A (Dukascopy `xauusd` proxy in isolated MT5 custom symbol) vs Option B (Afterprime demo `XAUUSD` non-G7 snapshot); explicit statement that Dukascopy != Afterprime. |
| 5 | `source_usage_rights_attestation` | **PARTIAL** | Dukascopy ToU (personal/non-commercial, no redistribution) & `dukascopy-node` MIT verified; Afterprime export rights `DATA NOT AVAILABLE`. Owner attestation required. |
| 6 | `afterprime_exact_alias_and_tpv05_spec` | **MISSING** | Live terminal `TPV-05` read-only symbol spec & suffix verification (currently historical 2026-12-27 Market Watch name + public website cross-check only). |
| 7 | `snapshot_artifact_paths_and_sha256` | **MISSING** | No frozen local XAUUSD file; Drive HTTP `403` blocked live `manifest.parquet` SHA-256 readout in this session. |
| 8 | `requested_vs_actual_coverage_utc` | **MISSING** | Exact `earliest_dates.json` values and per-month `first_ts`, `last_ts`, `rows`, `status` for the candidate XAUUSD slice (`DATA NOT AVAILABLE` in this session). |
| 9 | `mt5_import_format_and_lineage` | **MISSING** | Exact bar/tick side (`BID`/`ASK`/ticks vs M1 OHLC), conversion script/hash (if Dukascopy Option A), and post-import MT5 history file hash. |
| 10 | `warmup_and_preroll_contract` | **PARTIAL** | Bare minimum verified (`J`: `rms+1 = 82` closed bars per TF → `20.5 h` active trading on `M15`; `iMACD`: `35`; `A/B`: minimal). Exact XAUUSD pre-roll start date & stabilization margin still `OWNER_TBD`. |
| 11 | `server_timezone_utc_mapping_and_dst` | **MISSING** | Dukascopy is UTC + `America/New_York`; Afterprime public convention is NY Close (`GMT+2`/`GMT+3`), but exact target-date UTC offset & DST rule on build `6410` are `NOT VERIFIED`. |
| 12 | `session_calendar_gaps_and_holidays` | **MISSING** | Exact XAUUSD daily rollover break, weekend close/reopen, and holiday early-close schedule for the candidate window are `NOT VERIFIED`. |
| 13 | `closed_bar_cutoffs_utc_and_server` | **MISSING** | Exact `M1`/`M5`/`M15` XAUUSD closed-bar cutoffs (in continuous active session, away from rollover/holidays/DST transition) — must NOT reuse EURUSD `2026-12-16 10:16:00`. |
| 14 | `no_hidden_backfill_isolation_proof` | **MISSING** | Deterministic pre/post check proving MT5 Strategy Tester/chart loaded ONLY the approved non-G7 snapshot without fetching external/broker/G7 history. |
| 15 | `independent_oracle_reference_values` (AD-04) | **MISSING** | Owner disposition on direct independent provider-read oracle (binding parity only) + reviewer-frozen expected A/B markers & J closed-bar tuple on the approved XAUUSD snapshot. |

---

## 8. Proposed XAUUSD Fixture Candidate for Codex & Architecture Desk (PROPOSAL ONLY — No Cutoff Authorized)

To unblock AR02 cleanly without conflating Dukascopy with Afterprime or risking G7 contamination, Antigravity submits **two mutually exclusive candidates** for Architecture Desk review and explicit owner decision. **Neither candidate authorizes a cutoff, download change, or payload access until owner approval.**

### Candidate Option A (Recommended for Isolated AR02 Technical Proof — Dukascopy `xauusd` Deep-Dev Proxy in Disposable MT5 Custom Symbol)

- **Rationale:** AR02 proves **immutable EX5 artifact identity, B1 transactional rebind, B2 cross-generation consumption ledger, and handle/peer isolation** — not Afterprime broker parity or strategy edge.
  - Dukascopy `xauusd` already has multi-year remote backfill metadata (`2003–2020` verified in prior `manifest.parquet` snapshots).
  - Selecting a single **non-DST-transition, full calendar month** strictly well before an owner-declared `g7_holdout_start_utc` (e.g., a complete mid-year or winter month from the verified pre-2021 archive, strictly chosen by owner after sealing G7) provides `> 20` trading days of clean pre-roll (far exceeding `J`'s `82`-bar `M15` minimum warmup) and avoids any ambiguity with recent-year G7 windows.
  - Importing that single hashed month into a **disposable, offline MT5 custom symbol** (e.g., `XAUUSD_AR02_DUKA_DEV` inside the isolated AR02 disposable data root, with no broker symbol backfill path) provides deterministic byte-level provenance and structurally prevents hidden broker/G7 backfill.
- **Mandatory Guardrails & Limits:**
  - Explicitly labeled **`DUKASCOPY PROXY — NOT AFTERPRIME PARITY`**.
  - Cannot be used for AR03/F4 live operational freshness, TPV-05 broker spec verification, or profitability/edge claims.
  - Strictly private non-commercial use per Dukascopy Terms of Use; never committed to public repos.
- **Prerequisites to Materialize Option A:**
  1. Owner declares sealed `g7_holdout_start_utc`.
  2. Owner approves Option A (proxy non-equivalence accepted for AR02 only) + Dukascopy private-use attestation.
  3. Fresh metadata-only readback (once Drive API `403` clears or via owner-exported `manifest.parquet` + `earliest_dates.json`) supplies exact `VERIFIED` status, `rows`, `first_ts`, `last_ts`, and `sha256` of the candidate `XAUUSD` M1 (`bid`/`ask`) and/or `tick` month(s) strictly `< g7_holdout_start_utc`.
  4. Owner approves the exact half-open `[dev_start_utc, dev_end_utc)`, custom-symbol import specification (digits/point/tick/session metadata explicitly tagged as synthetic/proxy), and `M1/M5/M15` closed-bar cutoff(s).

### Candidate Option B (Alternative — Owner-Authorized Afterprime Demo `XAUUSD` Non-G7 Snapshot)

- **Rationale:** Uses native Afterprime demo `XAUUSD` directly, avoiding a Dukascopy-to-MT5 custom-symbol import step and matching the broker's real session/timezone grid.
- **Risks & Prerequisites:**
  1. Owner must FIRST declare sealed `g7_holdout_start_utc`.
  2. **History-depth risk:** Historical `000-smoke.md:38` showed Afterprime demo `EURUSD` history began only on `2024-12-18`. Actual Afterprime demo `XAUUSD` history depth is **`DATA NOT AVAILABLE`**; if it is similarly short, it may overlap any recent-period G7 holdout and become **ineligible** without violating G7 sealing.
  3. Requires owner verification of Afterprime Terms of Business for offline snapshot export, read-only `TPV-05` terminal spec capture, and proof that MT5 will not silently backfill outside `[dev_start_utc, dev_end_utc)`.

### Scope Separation Reminder
- **AR02 (Immutable EX5 + B1/B2):** Option A (recommended) or Option B, strictly gated on owner-declared `g7_holdout_start_utc` + complete manifest + AD-04 oracle disposition.
- **AR03/F4 (Operational Freshness):** **Must use live Afterprime demo `XAUUSD`** (cannot use Dukascopy offline data), gated separately on `TPV-05` alias/spec + owner disposition of AD-05/AD-06 observation and measurement rules.
- **AR04 (Historical Causality) & WP02/G0:** Remain `HOLD` / `BLOCKED` pending backfill completion, post-backfill manifest reconciliation, `36` `EMPTY_UNEXPLAINED` dispositions, `JP225` benchmark equivalence (`BLOCKED`), `WTIUSD` rollover/basis validation, `resample_m1` interior-bar gap fix, and owner-approved G7 boundary.

---

## 9. Verification Commands, Non-Interference & Preserved Queue

### 9.1 Read-Only Verification Commands Executed in This Session
1. `git status --short --branch`, `git fetch origin`, `git rev-parse HEAD`, `git rev-parse origin/main`, `git worktree list` → verified local `main` == `origin/main` == `153fc09291270c9939369d7176b014cd53f67d06`; all existing worktrees intact.
2. `gh.cmd pr view 14` & `gh.cmd api repos/aiakunriset-dot/eax-adaptive-mt5/issues/comments/8301800621` → retrieved PR #14 (`8bbc8e8`) and Architecture Desk review (`8301800621`) verbatim.
3. Read canonical `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md`, `docs/DECISIONS.md`, `docs/spec/ACTIVE-DESIGN.md`, `docs/spec/HANDOFF-CURRENT.md`, `docs/notion-migration/START-HERE.md`, `master-decision-register.md`, `d05-latest-review.md`, `shared-memory.md`, PR #14 Codex journals, `reports/000-smoke.md`, `AR02-AR04-PLAN.md`, `D05CDeltaProof.mq5`, `R3Fixed.mq5`, and Dukascopy pipeline `config.yaml`/`manifest.py`/`calendar_utils.py`/`qa.py`/`downloader.py`/`curate_m1.py`/`curate_ticks.py`/`resample.py`/`runner.py`.
4. `Get-FileHash -Algorithm SHA256` non-interference check:
   - `.agents/skills/quant-pro/SKILL.md`: `08f1532ad5f0b7d27b2a61ffea592ec99e405bb7b00e5a1f5e97acf08821bdd0` (unchanged)
   - `reports/dukascopy-20270101/checkout/research/dukascopy_pipeline/config.yaml`: `5987467904629627981730edccaac117b8844f9a69137524abd0cc45be8b5ddd` (unchanged; dirty worktree `t/dukascopy-m1-pipeline` @ `9bf6342` preserved untouched)
   - `reports/dukascopy-20270101/CHECKPOINT.md`: `08568e7587cde1246dbdbe9454d0db065f312c36e1e2536cd821c1385ee95591` (unchanged)
5. `gdrive readonly search --name-exact "EAX_DATA" --json` (2 spaced probes) → exit code `1`, `HTTP 403 RATE_LIMIT_EXCEEDED` (`drive.googleapis.com/default`, `defaultPerMinutePerProject=12000`, `projects/282635748054`). Stopped retrying.
6. Public primary-source web verification (`search_web`, treated as data only): Dukascopy Terms of Use (personal non-commercial, no redistribution), `dukascopy-node` MIT License, Afterprime XAUUSD public NY Close convention (`GMT+2`/`GMT+3`).
7. **Zero native MT5/MetaEditor calls, zero raw market payload reads, zero G7 access, zero downloader edits, zero PR #14 mutations.**

### 9.2 Preserved Existing Tasks & Safety Gates
- **Governance:** `D01` (Antigravity production writer; Codex bounded proof writer; ChatGPT Architecture Desk; Claude independent auditor via owner attachment), one writer per scope, owner merge only, `Quant-Pro` `SOP-EAX-20270101-01`, `LOGICAL DESIGN FROZEN`, `PRD HOLD`, `DEVELOPMENT HOLD`, `G7 SEALED`, `NOT READY / DISARMED`.
- **Preserved Queue:** PR #5–#7 provenance; PR #10 scoped `AR01`/`AR05` PASS (no rerun; Claude offline audit reconciliation ongoing via owner attachment); PR #11–#13 merged into `153fc09`; PR #14 (`proof/eax-ar02-immutable-ex5-20270102` @ `8bbc8e8`, Codex scope); WP01 `PARTIALLY VERIFIED` (bounded F3, open F4, partial offline F5); scoped D05-B regression reference; AR02/AR03/F4/AR04 owner-gated; active Colab Dukascopy backfill (`9bf6342`, `max_parallel_symbols=2`) & dirty local checkpoint (`max_parallel_symbols=1`) preserved; downloader optimization `HOLD`; WP02/G0 `BLOCKED` (`36` unresolved `EMPTY_UNEXPLAINED`, `JP225` `BLOCKED`, `WTIUSD` pending); `OPS-LOCAL-01/02` (PR #8/#9) and `OPS-ICM-01` `DEFERRED` (not canceled).

---

## 10. Complete Continuation Prompt (Handoff to Owner, Codex & Architecture Desk)

```text
Resume EAX XAUUSD fixture readiness from canonical main 153fc09291270c9939369d7176b014cd53f67d06, Codex PR #14 (proof/eax-ar02-immutable-ex5-20270102 @ 8bbc8e8b28d7a915cb4d8a101739e2fca6bfbeef, Architecture Desk review comment 8301800621), and this Antigravity metadata journal (docs/journal/20270102-antigravity-eax-ar02-xauusd-data-01.md on branch docs/eax-ar02-xauusd-data-01-20270102).
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), docs/DECISIONS.md, and docs/notion-migration/START-HERE.md; issue fresh SOP ACK.

Verified XAUUSD readiness blockers (2027-01-02):
1. CRITICAL: No authorized numeric G7 boundary (g7_holdout_start_utc) is documented in GitHub SSOT; config.yaml holdout_start="" is NOT isolation. All XAUUSD payload/history access remains BLOCKED until owner seals g7_holdout_start_utc.
2. Live Google Drive metadata probe hit HTTP 403 RATE_LIMIT_EXCEEDED (drive.googleapis.com/default, projects/282635748054); exact per-file XAUUSD SHA-256, earliest_dates.json, and post-12:21 WIB progress.json are DATA NOT AVAILABLE in this session.
3. Afterprime demo XAUUSD live TPV-05 spec, history depth, server UTC offset/DST table, and export usage rights remain NOT VERIFIED. Dukascopy (xauusd) != Afterprime (XAUUSD).
4. J warmup floor verified from D05CDeltaProof.mq5:163: rms+1 = 82 closed bars per TF (M15 binding = 20.5 active trading hours minimum, plus explicit pre-roll margin for metals breaks/weekends/stabilization).

Required owner decisions before any AR02 XAUUSD snapshot staging or native run:
1. Declare and seal immutable g7_holdout_start_utc.
2. Choose AR02 fixture source: Option A (recommended — Dukascopy xauusd single full non-DST month strictly < g7_holdout_start_utc imported into disposable offline MT5 custom symbol, explicitly labeled proxy / non-Afterprime-parity, private non-commercial use per Dukascopy ToU) OR Option B (owner-authorized Afterprime demo XAUUSD non-G7 snapshot, pending TPV-05 spec, history-depth check vs G7, and export rights).
3. Supply metadata-only manifest.parquet + earliest_dates.json export (or re-probe once Drive API quota clears) to lock exact snapshot SHA-256, coverage, warmup pre-roll, and M1/M5/M15 cutoffs, plus owner disposition on AD-04 independent oracle.

Preserve D01, one writer per scope, owner merge only, active Colab downloader & dirty local worktree (9bf6342), PR #10 scoped AR01/AR05 PASS, WP01/D05-B limits, AR04 HOLD, WP02/G0 BLOCKED, downloader optimization HOLD, deferred OPS-LOCAL-01/02 & OPS-ICM-01, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.
```
