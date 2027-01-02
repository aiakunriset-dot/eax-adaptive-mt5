# EAX-FD-AFTERPRIME-METADATA-01 — Afterprime XAUUSD Metadata, Rights, G7 Split Proposal & Manifest Blueprint

| Field | Value |
| --- | --- |
| `ENTRY_ID` | `EAX-FD-AFTERPRIME-METADATA-01` |
| `TIMESTAMP_WIB` | `2027-01-02 15:30 WIB` (`UTC+07:00`) |
| `AGENT` | `Antigravity` (`D01` designated production writer; Dukascopy downloader owner; strictly read-only metadata & data-engineering specification scope here) |
| `SOP_ACK` | `SOP-EAX-20270101-01` (`Quant-Pro`) — read and applied canonical `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md` (`SHA-256: 08f1532ad5f0b7d27b2a61ffea592ec99e405bb7b00e5a1f5e97acf08821bdd0`), `docs/DECISIONS.md`, `docs/spec/ACTIVE-DESIGN.md`, `docs/spec/HANDOFF-CURRENT.md`, `docs/notion-migration/START-HERE.md`, `master-decision-register.md` (`RC-06/07`, `DLCA-08.1`, `FIA-03.5`), original Claude audit on `aac2856` (`docs/journal/20270102-claude-D05C-AR02-AR03-review.md`, blob `8cc2531d...`), Codex PR #14 journal (`a402f95`), prior PR #15 journal (`e8f499e`), decision packet [`PR #14#issuecomment-8302622874`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/14#issuecomment-8302622874), and owner decision relay [`PR #15#issuecomment-8302664697`](https://github.com/aiakunriset-dot/eax-adaptive-mt5/pull/15#issuecomment-8302664697). **ACK confirms procedure only, never native execution, export, or cutoff authorization.** |
| `CANONICAL_MAIN` | `aac2856e5a58d298e43b1045c10fdd3bcccfe8aa` (verified via `git fetch origin`; adds `docs/journal/20270102-claude-D05C-AR02-AR03-review.md` over `153fc09`; local root `main` untouched at `153fc09`) |
| `PR_14_REF` | `proof/eax-ar02-immutable-ex5-20270102` @ `a402f95fd1f90a20b5ada382d1fc9636451155c9` (Codex scope; read-only, untouched) |
| `PR_15_BRANCH / BASE` | `docs/eax-ar02-xauusd-data-01-20270102` (continuing open Draft PR #15 on top of `e8f499e3ce2f832d560cf2e1f66fef9ef3fc6149`, no history rewrite; owner merge only) |
| `OWNER_DECISIONS` | **`FD-01 B`** (Afterprime `XAUUSD` demo non-G7 immutable historical snapshot for AR02 only; supersedes earlier Option A Dukascopy proxy proposal; **no proxy fallback**); **`FD-02 A`** (metadata-only outcome-independent chronological split proposal); **`FD-03 A`** (independent direct-provider reference methodology for binding parity only); **`FD-04 A`** (AR03/F4 measurement design only; exclusive `upper < T`; no invented thresholds). `B1/B2 A+A` preserved. |
| `OWNER_STATUS` | `LOGICAL DESIGN FROZEN` (`MDR-20261231-29`, `MDR-20270101-01/02`) · `PRD HOLD` · `DEVELOPMENT HOLD` · `G7 SEALED` · `NOT READY / DISARMED` |
| `VERDICT` | **PARTIALLY VERIFIED (metadata & design specification) · `TPV-05`, Snapshot Export, G7 Seal & AR02 Native Execution: BLOCKED** |

> **Supersession & Safety Notice:** Per owner decision **`FD-01 B`**, the Option A Dukascopy proxy candidate in prior PR #15 journal [`20270102-antigravity-eax-ar02-xauusd-data-01.md`](20270102-antigravity-eax-ar02-xauusd-data-01.md) (`e8f499e`, preserved unchanged as historical record) is **superseded** for AR02. **No proxy fallback is permitted.** Zero native terminal tools, zero market payload reads, zero snapshot exports, zero Drive quota probes, zero G7 inspection, zero invented dates/hashes/thresholds, and zero edits to Codex's PR #14 or the Dukascopy downloader/worktree occurred in this session.

---

## 1. Afterprime `XAUUSD` Snapshot Metadata & Provenance (Authorized Records Only)

### 1.1 Historical Authorized Repo Evidence (Non-Current — Requires Fresh `TPV-05` Preflight)

| Source Record | Date Observed | Verified Historical Facts (Account IDs Redacted) | Explicit Limit |
| --- | --- | --- | --- |
| `reports/000-smoke.md` | `2026-12-27` | `server="Afterprime-Ltd"`, `type="demo"`, `margin_mode="hedging"`, `currency="USD"`, `terminal build=6410`, `mcp_trade_allowed=false`, `experts_trade_allowed=true`. Market Watch listed `XAUUSD, XAGUSD, XTIUSD, NAS100, JPN225, USDJPY` (candidate alias `XAUUSD`, no suffix observed). | Historical smoke observation only. Tester line `EURUSD: history data begins from 2024.12.18 00:00` applies strictly to `EURUSD`, **NOT** `XAUUSD`. |
| `docs/journal/20270102-antigravity-eax-wf-lean-02.md` §5.1 | `2027-01-02` | Loopback read-only account check confirmed `server="Afterprime-Ltd"`, `type="demo"`, `margin_mode="hedging"`, `connection.state="synchronized"`, `mcp_trade_allowed=false`, `terminal build=6410`; noted `experts_trade_allowed=true`, `experts_dll_allowed=true` (unchanged). | Account/connection metadata only; zero `XAUUSD` symbol specs or history headers queried. |

### 1.2 Official Afterprime Public Specifications & Help Center (Cross-Check Only — NEVER Equated to Terminal)

Public broker pages (`afterprime.com/metals`, `afterprime.com/metals/xauusd`, `help.afterprime.com`) publish the following non-authoritative reference metadata (treated strictly as external data, not verified terminal truth):

- **Symbol / Asset:** `XAUUSD` ("Gold vs US Dollar"), Asset Class `Metals`, Expiry `Perpetual`.
- **Published Contract & Pricing Parameters:** Contract size `100 troy oz`, minimum/step volume `0.01 lot`, pricing decimals `2`, pip value `$1.00/lot`, margin currency `XAU`, profit currency `USD`, zero commission (raw ECN spreads).
- **Published Server Timezone & DST Rule:** MT4/MT5 servers follow **New York Close** (`00:00 Server Time = 17:00 America/New_York`): **`GMT+2`** during US Standard Time (winter) and **`GMT+3`** during US Daylight Saving Time (summer).
- **Published Session & Rollover Convention:** 24/5 metals schedule; weekly open Sunday `18:00 NY` (`01:00 Server`), weekly close Friday `17:00 NY` (`00:00 Server`), typical daily active window `~01:05–23:58 Server` (brief daily maintenance/rollover break `~00:00–01:05 Server`), triple swap Wednesday at `00:00 Server`. Afterprime Help Center explicitly directs users to verify live contract parameters and daily sessions inside MT5 (`Market Watch -> XAUUSD -> Specification`).

### 1.3 Actual `XAUUSD` Coverage Metadata & Missing Current Terminal Verification Fields (`TPV-05`)

- **Actual Afterprime `XAUUSD` Historical Coverage (`SERIES_FIRSTDATE`, `SERIES_SERVER_FIRSTDATE`, `SERIES_LASTBAR_DATE`, bar/tick counts):** **`DATA NOT AVAILABLE / NOT VERIFIED`** in all existing authorized records.
- **Missing Current Terminal Verification Fields (Blocked Until Separate Read-Only `TPV-05` Authorization):**
  1. **Private Demo Account & Posture Check (Redacted in GitHub):** `ACCOUNT_TRADE_MODE == DEMO`, `ACCOUNT_SERVER == "Afterprime-Ltd"`, `ACCOUNT_MARGIN_MODE == HEDGING`, `ACCOUNT_CURRENCY`, live `TERMINAL_BUILD`, `mcp_trade_allowed == false`, and explicit AutoTrading/DLL fixture-isolation posture.
  2. **Exact Live Alias & Symbol Identity:** Verified `XAUUSD` exact string (confirming absence/presence of broker suffix), `SYMBOL_PATH`, `SYMBOL_DESCRIPTION`, `SYMBOL_CURRENCY_BASE`, `SYMBOL_CURRENCY_PROFIT`, `SYMBOL_CURRENCY_MARGIN`.
  3. **Live Precision, Volume & Protection Constraints:** `SYMBOL_DIGITS`, `SYMBOL_POINT`, `SYMBOL_TRADE_TICK_SIZE`, `SYMBOL_TRADE_TICK_VALUE_PROFIT`, `SYMBOL_TRADE_TICK_VALUE_LOSS`, `SYMBOL_TRADE_CONTRACT_SIZE`, `SYMBOL_VOLUME_MIN`, `SYMBOL_VOLUME_MAX`, `SYMBOL_VOLUME_STEP`, `SYMBOL_VOLUME_LIMIT`, `SYMBOL_TRADE_CALC_MODE`, `SYMBOL_TRADE_MODE`, `SYMBOL_FILLING_MODE`, `SYMBOL_EXPIRATION_MODE`, `SYMBOL_TRADE_STOPS_LEVEL`, `SYMBOL_TRADE_FREEZE_LEVEL`.
  4. **Live Server Clock, Session & Coverage Headers (Metadata Only — Zero Price Payload):** Observed `TimeTradeServer` vs `TimeGMT` offset (verifying `GMT+2`/`GMT+3` alignment on capture date), exact per-weekday `SYMBOL_SESSION_QUOTE` and `SYMBOL_SESSION_TRADE` intervals (Sun–Sat), documented holiday/early-close calendar for the candidate span, and metadata-only `SERIES_SERVER_FIRSTDATE` / `SERIES_FIRSTDATE` / `SERIES_LASTBAR_DATE` / bar-count headers for `XAUUSD` `M1`, `M5`, and `M15` (plus tick-history availability flag).

---

## 2. Applicable Historical Data Export & Usage Rights (Afterprime)

| Asset / Source | Verified Public Legal / Policy Facts | Verdict & Specific Blocker |
| --- | --- | --- |
| **Afterprime Client Services Agreement / Legal & Website Terms** (`afterprime.com`) | Afterprime governs client trading via its **Client Services Agreement** (PDF on official Legal Documents portal) plus website terms and MetaTrader third-party software acknowledgments. Public legal summaries confirm: (1) Afterprime / its licensors retain exclusive IP and copyright over content, platforms, screens, data, market prices, liquidity feeds, execution details, and reports; (2) clients receive **no ownership rights** in market data/feeds; (3) unauthorized reproduction, modification, commercial use, or redistribution to third parties without prior express written approval is prohibited; (4) platform/feed abuse (latency/technical glitches) is prohibited. | **`PARTIALLY VERIFIED / BLOCKER (OWNER VERIFICATION REQUIRED)`** — Public pages confirm IP ownership and strict no-redistribution, but do **NOT** expose the verbatim text of the owner's signed Client Services Agreement PDF clauses governing local offline export of historical price bars for private non-trading automated technical proofs. **Action required:** Owner must inspect the applicable Client Services Agreement PDF from the client portal (and obtain broker confirmation if restricted) and sign a private non-commercial local-only, zero-redistribution attestation in the manifest before any history export. |
| **MetaTrader 5 Platform Data Handling** | Afterprime Help Center documents standard client self-service history viewing/reporting within the client's MT5 terminal; exported/isolated broker price data remains strictly private to the owner's local environment (never committed to GitHub or shared externally). | Private local storage only; only redacted metadata + hashes may appear in GitHub journals. |
| **Indicator `J` (`JackJill(bar)_MTF.ex5`, SHA-256 `66237ffc...`)** | Owner-approved private use for isolated AR02 fixture ONLY (`PR #13#8300715868`, `PR #14#8301510010`); upstream third-party license remains unresolved. | Private local use only; zero redistribution; no drag-board replacement. |

---

## 3. Outcome-Independent Chronological Development / G7 Boundary Proposal (`FD-02 A`)

> **No Invented Dates:** Because Afterprime `XAUUSD` coverage headers (`T_min_ap`, `T_max_ap`) are currently `DATA NOT AVAILABLE` and no numeric G7 date exists in GitHub SSOT (`config.yaml:10` `holdout_start: ""` is NOT isolation), **zero calendar dates are invented here**. This section provides the exact outcome-independent conditional split specification and sealing procedure for owner approval prior to inspecting any market payload.

### 3.1 MDR Research Policy Basis & Outcome-Independence Rules

Grounded in `MDR-20261230-48` (`RC-07.1`, `RC-07.2`, `RC-07.5`), `MDR-20261231-10` (`DLCA-08.1`), `MDR-20261231-20` (`FIA-03.5`), `docs/spec/ACTIVE-DESIGN.md` §FDC-02.G, and `docs/notion-migration/d05-latest-review.md` (WP02 Edge Dossier):

1. **Strict Outcome-Independence:** `g7_holdout_start_utc` and `dev_end_utc_exclusive` MUST be selected strictly from calendar policy and metadata-only coverage extents (`T_min`, `T_max`) **before** reading any price bars, return distributions, volatility regimes, or indicator signals. Post-hoc boundary adjustment after viewing outputs is forbidden (`RC-07.1`, `DLCA-08.1.1`).
2. **Half-Open Chronological Non-Overlap (Canonical UTC):**
   - **Development Envelope:** `[dev_start_utc, dev_end_utc_exclusive)`
   - **Mandatory Separation / Purge Buffer:** `[dev_end_utc_exclusive, g7_holdout_start_utc)` with `dev_end_utc_exclusive <= g7_holdout_start_utc` (enforcing `L_buf >= 0`, recommended `>= 1` full trading week or `>=` preregistered research episode finality span `H - T` per `RC-07.2` / `FIA-03.5.1` so no open trade, indicator window, or episode crosses into G7).
   - **Sealed G7 Holdout Partition:** `[g7_holdout_start_utc, +inf)` — **SEALED**, single-use only for one final frozen configuration under separate explicit owner authorization (`RC-07.5`). Zero access, query, export, or inspection during AR02, AR03, AR04, or G0–G6.
3. **Project-Wide Consistency vs Afterprime History-Depth Constraint (Fail-Closed):**
   - EAX maintains two separate historical tracks: (a) **Afterprime demo `XAUUSD`** (`FD-01 B`, AR02 fixture only), and (b) **Dukascopy multi-year backfill** (offline research pipeline, separate from AR02).
   - The sealed G7 boundary `g7_holdout_start_utc` MUST be consistent across both tracks so no AR02 technical proof ever touches the calendar period reserved for G7!
   - **Hard Availability Gate (Fail-Closed):** Historical `000-smoke.md` showed Afterprime demo `EURUSD` history started only on `2024-12-18` (~2 years deep). If authorized metadata-only `TPV-05` reveals that Afterprime demo `XAUUSD` `T_min_ap` leaves insufficient clean contiguous non-G7 history before `dev_end_utc_exclusive` to fit `[preload_start_utc, test_end_utc_exclusive)` — i.e., if `T_min_ap + min_required_ar02_span > dev_end_utc_exclusive` — **STOP / BLOCK immediately** and return to the owner. Do **NOT** weaken G7 sealing and do **NOT** fall back to Dukascopy proxy (`FD-01 B`).

### 3.2 Conditional Split Algorithm (Executed Only After Owner Approves Inputs)

1. **Owner-Provided / Metadata-Only Inputs (Zero Price Payload):**
   - `T_min_ap`: Verified Afterprime demo `XAUUSD` earliest available closed bar timestamp (`M1`/`M5`/`M15`, UTC) from separately authorized metadata-only `TPV-05` header check (or owner-provided metadata).
   - `T_anchor_utc`: Owner-declared calendar freeze reference date (e.g., an outcome-independent UTC month boundary such as the first day of the current month/year prior to any inspection).
   - `L_g7`: Owner-chosen fixed calendar length reserved for Sealed G7 Holdout ending at `T_anchor_utc` (chosen strictly by OOS evaluation horizon policy — e.g., `6` or `12` full calendar months — **not** by inspecting market outcomes).
   - `L_buf`: Owner-chosen purge/separation buffer (`>= 1` full calendar week, or `>= H - T` episode finality horizon).
2. **Deterministic Boundary Computation:**
   - `g7_holdout_start_utc = floor_to_utc_month_or_weekend_close(T_anchor_utc - L_g7)`.
   - `dev_end_utc_exclusive = floor_to_weekend_close_utc(g7_holdout_start_utc - L_buf)` (snapped to a Saturday UTC market-closed instant so no trading session or bar is bisected).
   - `dev_start_utc = ceil_to_weekend_open_utc(T_min_ap)`.
3. **AR02 Minimal Adequate Eligibility Envelope Check (Fail-Closed):**
   - Require `dev_start_utc <= preload_start_utc < cutoff_first_utc < cutoff_last_utc < test_end_utc_exclusive <= dev_end_utc_exclusive <= g7_holdout_start_utc`.
   - Select the **minimal adequate contiguous active-session span** `[preload_start_utc, test_end_utc_exclusive)` strictly inside `[dev_start_utc, dev_end_utc_exclusive)`, avoiding US DST transition weeks and major metals holiday closures, containing:
     - Verified closed-bar pre-roll covering harness minimum + independently reviewed stabilization requirement (§4.2 below),
     - All AR02 `M1`/`M5`/`M15` closed-bar cutoffs,
     - Required post-cutoff verification span (e.g., `cutoff + >= 20 min` / full B1+B2 rebind & late-bar checks) strictly `< test_end_utc_exclusive`.

### 3.3 Owner / Custodian Sealing Procedure

1. **Formal Seal Record:** Owner signs an append-only seal entry (GitHub PR comment relayed to `docs/journal/`) locking exact `g7_holdout_start_utc`, `dev_end_utc_exclusive`, `seal_id`, `scope` (`AR02` + project-wide G7 reservation), and `effective_date_wib`.
2. **Fail-Closed Export Guard:** Any future authorized snapshot export script MUST require `--dev-end-utc` and `--g7-seal-utc`, assert `export_end_utc <= dev_end_utc_exclusive <= g7_holdout_start_utc` before issuing any read, and abort immediately if either argument is empty, malformed, or violated.
3. **Redacted Exclusion Receipt:** On completion of an authorized non-G7 export, the exporter emits a metadata-only receipt (zero price rows, zero account login/IDs, zero G7 timestamps) attesting `observed_first_ts_utc`, `observed_last_ts_utc`, `observed_last_ts_utc < dev_end_utc_exclusive <= g7_holdout_start_utc`, row counts, and raw SHA-256.
4. **Immutability:** Any subsequent change to `g7_holdout_start_utc` requires a new explicit owner MDR decision and invalidates prior sealing records.

---

## 4. Afterprime Snapshot Manifest, Warmup, Session/Calendar & Isolation Specification (Aligned with Codex PR #14 `a402f95`)

### 4.1 Proposed Metadata-Only Manifest Blueprint (Field-for-Field Alignment with Codex AD-03 Table)

| Manifest Field Group (Codex `a402f95`) | Proposed Value / Contract (`FD-01 B`) | Current Gate Status |
| --- | --- | --- |
| `manifest_id`, `schema_rev`, `owner_approval_ref`, `executor`, `data_metadata_owner`, `independent_reviewer`, `scope`, `manifest_sha256`, `revision_policy` | `AR02-XAUUSD-AFTERPRIME-V1`; `schema_rev: "1.0"`; `executor: "Codex"`; `data_metadata_owner: "Antigravity"`; `independent_reviewer: "Claude (owner attachment) + ChatGPT Architecture Desk"`; `scope: "AR02 bounded non-trading immutable EX5 + B1/B2 proof only"`; immutable once signed (any edit requires renewed owner approval). | `OWNER_APPROVAL_PENDING` (`manifest_sha256: PENDING`) |
| `feed`, `broker_server`, `exact_alias`, `symbol_fingerprint`, `snapshot_source`, `usage_rights` | `feed: "Afterprime-Ltd demo hedging"` (`FD-01 B`, **no Dukascopy proxy fallback**); `exact_alias: "XAUUSD"` (historical candidate — verify suffix live); `build: 6410` (historical — re-verify live); `symbol_fingerprint`: exact `TPV-05` fields (§1.3); `usage_rights`: private non-commercial local-only, zero redistribution per owner-verified Client Services Agreement (§2); private account login/name **redacted** from GitHub. | `BLOCKED` (`TPV-05` + owner rights attestation pending) |
| `files[]` (relative identity, immutable version, bytes, SHA-256, format, price sides, timestamp unit, row count, observed first/last UTC time, export lineage) | Immutable raw Afterprime M1 bar export (`MqlRates`: `time`, `open`, `high`, `low`, `close`, `tick_volume`, `spread`, `real_volume` — BID-based OHLC per MT5 native standard; plus optional tick export if Every-Tick mode is chosen) AND derived isolated MT5 history container if cloned. Record exact export script path, Git commit SHA, CLI args, timestamp unit (`epoch_seconds` UTC/server-mapped), bytes, row counts, and SHA-256. **No generic market file or system cache.** | `PENDING_SEPARATE_EXPORT_AUTHORIZATION` (all hashes **`PENDING`**, never manufactured) |
| `dev_start_utc`, `dev_end_utc_exclusive`, `sealed_exclusion_ref`, `utc_server_conversion`, `timezone_dst_rev`, `session_calendar_table` | Owner-sealed half-open `[dev_start_utc, dev_end_utc_exclusive)` strictly `<= g7_holdout_start_utc` per §3; `sealed_exclusion_ref` pointing to owner G7 Seal Record; Afterprime NY Close conversion (`GMT+2` US Standard / `GMT+3` US DST, IANA `tzdata` version pinned) verified against live `TimeTradeServer - TimeGMT`; exact `SYMBOL_SESSION_QUOTE`/`SYMBOL_SESSION_TRADE` table + holiday/early-close calendar for the approved span. | `BLOCKED` (owner G7 seal + live `TPV-05` pending) |
| `preload_start_utc`, `test_end_utc_exclusive`, `warmup_and_stabilization`, `cutoffs[]` | Exact `[preload_start_utc, test_end_utc_exclusive) ⊆ [dev_start_utc, dev_end_utc_exclusive)`. Per cutoff record UTC & server time, phase, and exact expected `M1`/`M5`/`M15` closed source bar `open`, `close`, `shift`. See §4.2 for strict harness-minimum vs stabilization distinction. | `BLOCKED` (depends on G7 seal + `TPV-05` + independent pre-roll review) |
| `isolation`, `allowed_roots`, `snapshot_import_identity`, `approved_loaded_extent`, `no_hidden_fetch_check` | Disposable non-trading MT5 data root + isolated local tester agent root; exact isolation mode & fail-closed no-hidden-backfill checks defined in §4.3 below. | `BLOCKED` (owner disposition on Isolation Mode I-1 vs I-2 required) |
| `oracle_spec_hash`, `frozen_outputs_comparator_refs`, `cases_controls`, `run_id_hash_evidence` | Per **`FD-03 A`**: independent A/B marker derivation + isolated direct-provider J read on identical approved Afterprime snapshot & inputs; reviewer freezes & hashes oracle/comparator BEFORE subject output; original RED before patch, B1/B2 A+A controls, 3 discriminating mutations, zero orders/deals/trades. | `PENDING_FD03_SEPARATE_AUTHORIZATION` |

### 4.2 Warmup & Session/Calendar Contract (Strict Separation of Harness Minimum vs Stabilization)

Addressing Architecture Desk's explicit precision check (`PR #14#issuecomment-8302622874`):

1. **Harness Minimum Bar Count (Verified Fact — `D05CDeltaProof.mq5:163,398`):**
   - `J` (`JackJill(bar)_MTF.ex5` v1.02): `WarmEnough(bars, shift, rms + 1)` requires **`82` closed bars** (`>= 83` total bars at `shift = 1`) per active TF (`M1`, `M5`, `M15`) when `rms = 81`.
   - `iMACD(12, 26, 9)` (if used as peer/regression): requires **`35` closed bars** per active TF.
   - `A` / `B` (`TPV_PinProviderA/B`): minimal (`>= 1` closed bar + integer input `5`/`7`, subject to independent FD-03 derivation on `XAUUSD` `M1/M5/M15`).
2. **Measured Indicator Stabilization (Explicitly `NOT VALIDATED`):**
   - **Elapsed calendar hours/days NEVER equal bar counts** (metals have a daily `~1 h` rollover/maintenance break, weekend closures, and holiday early closes).
   - **Prior `5–10` trading days or `1` calendar month heuristic is retracted as non-validated:** Neither establishes complete coverage nor proves recursive/RMS initialization convergence for `JackJill(bar)_MTF` on `XAUUSD`.
   - **Required Rule:** Count **actual closed `M1`/`M5`/`M15` bars** in the approved Afterprime snapshot, exclude session breaks, reject any missing interior bars in the cutoff grid, and require independent reviewer sign-off on the exact pre-roll bar count and stabilization margin before freezing the AR02 manifest.
3. **Session & Cutoff Placement Rules:**
   - Every AR02 cutoff (`M1`/`M5`/`M15`) MUST fall strictly inside a verified continuous active trading session — outside the daily `~00:00–01:05 Server` metals maintenance break, outside weekend close/reopen, outside US DST transition weeks, and outside metals holiday early closes — with explicit server-to-UTC timestamp parity recorded per cutoff.

### 4.3 Export Method, Lineage & No-Hidden-Backfill Isolation Checks (Grounded in MetaQuotes MT5 Architecture)

**Verified Platform Risk (`reports/000-smoke.md:37` & MetaQuotes MT5 Strategy Tester docs):** On a standard broker symbol (`XAUUSD`) attached to a connected demo terminal, Strategy Tester automatically runs `"preliminary downloading of M1 history"` from the trade server — which can silently backfill history outside `[preload_start_utc, test_end_utc_exclusive)` or across `g7_holdout_start_utc`.

**Proposed Export & Lineage Method (For Future Separate Authorization Only — NOT Executed Now):**
1. Run a pinned, Git-tracked read-only export script (commit SHA logged in manifest) strictly after `TPV-05`, owner rights attestation, and owner G7 seal.
2. Query `CopyRates` (M1) — and `CopyTicksRange` if Every-Tick mode is required — for verified `XAUUSD` strictly over `[preload_start_utc, test_end_utc_exclusive)` with hard fail-closed clamp `< dev_end_utc_exclusive <= g7_holdout_start_utc`.
3. Write immutable raw CSV/Parquet (or raw binary struct dump) to a private local owner-controlled directory (outside Git), record exact `bytes`, `rows`, `first_ts_utc`, `last_ts_utc`, `sha256`, `export_tool_commit`, `terminal_build`, and emit a redacted metadata receipt.

**Two Candidate MT5 Isolation Modes for Owner + Codex Disposition (Before Any Staging/Run):**
- **Isolation Mode I-1 (Recommended — Offline / Network-Disconnected Disposable MT5 Portable Instance Using Exact Broker Symbol `XAUUSD`):**
  - Populate ONLY the disposable portable MT5 data root's history store for `Afterprime-Ltd / XAUUSD` from the hashed non-G7 snapshot, and run the isolated chart/local tester **strictly offline (zero server connectivity / disabled auto-sync)** so `_Symbol == "XAUUSD"` matches the real broker alias verbatim while preventing any server `"preliminary downloading"` backfill.
  - *Check required before approval:* Confirm whether MT5 build `6410` Strategy Tester permits local offline execution on a pre-seeded broker symbol without forcing server login/backfill.
- **Isolation Mode I-2 (Fallback — Afterprime-Cloned Offline Custom Symbol via `CustomSymbolCreate` + `CustomRatesReplace`):**
  - Per MetaQuotes official MQL5 docs, `CustomSymbolCreate(custom_name, path, "XAUUSD")` clones Afterprime's exact `TPV-05` symbol properties locally and `CustomRatesReplace` loads ONLY the hashed non-G7 M1 snapshot; because custom symbols do not exist on the trade server, Strategy Tester never runs server `"preliminary downloading"` against them.
  - *Caveat:* `_Symbol` becomes a custom symbol name (e.g., `XAUUSD_AP_AR02`) rather than literal `"XAUUSD"`, which must be explicitly approved by owner & Codex under `FD-01 B` if Mode I-1 is unsupported offline on build `6410`.

**Mandatory Fail-Closed No-Hidden-Backfill Checks (Required Under Either Mode):**
1. **Pre/Post History Hash Binding:** Record SHA-256 of the frozen snapshot file AND all history database files inside the disposable terminal root and local tester agent copy (`Tester/Agent-*/bases/...`) before and after every run, bound to `run_id`.
2. **Journal Fetch Prohibition:** Parse terminal and tester journals for **zero** occurrences of `"preliminary downloading"`, `"history synchronized from server"`, or any broker network fetch during the AR02 run.
3. **Runtime Extent Assertions (Inside Harness / Preflight):** Log and assert `SeriesInfoInteger(_Symbol, tf, SERIES_FIRSTDATE)` matches `preload_start_utc` (server-mapped), `SeriesInfoInteger(_Symbol, tf, SERIES_LASTBAR_DATE) < test_end_utc_exclusive`, and exact `M1`/`M5`/`M15` bar counts match the signed manifest.
4. **Fail-Closed Verdict:** Any unapproved fetch, out-of-envelope bar, missing expected closed bar, or post-run history hash drift **invalidates the run immediately**.

---

## 5. Coordination Matrix with Codex (`PR #14 @ a402f95`) & Ordered Owner Gate Sequence

### 5.1 Clear Writer / Reviewer Boundaries (Zero Overlap, Zero Edits to PR #14)

| Role | Scope Under `FD-01 B` / `FD-02 A` / `FD-03 A` / `FD-04 A` |
| --- | --- |
| **Antigravity** (`D01`, PR #15) | Data engineering metadata & provenance; Afterprime rights/spec/calendar metadata blueprint; outcome-independent chronological development/G7 split proposal; export/lineage/isolation requirements; Dukascopy downloader & dirty worktree (`9bf6342`) preservation. Zero edits to PR #14. |
| **Codex** (PR #14) | Bounded AR02/AR03 proof plan & harness (`EAX-FD-AR02-AR03-PREFLIGHT-01`): exact future preflight/capture/isolation execution sequence, B1/B2 A+A RED-first & 3 discriminating mutations, B3/B4 gates (`A/B/J` digests, local tester copies, path lengths), FD-03 independent oracle protocol, FD-04 AR03 measurement design (`D-S`, `D-E`, `S-R`, optional `D-Q`, exclusive `upper < T`). Zero edits to PR #15. |
| **Claude** (Owner Attachment) | Independent offline auditor of completed AR02/AR03 evidence packages (post-execution, not premature rerun). |
| **ChatGPT** (Architecture Desk) | Architecture & gate review of PR #14/#15 dossiers and owner decision relays. |
| **Owner** | Final decision authority, Afterprime rights confirmation, G7 sealing, per-gate authorizations, and all merges to `main`. |

### 5.2 Exact Ordered Next Owner Approvals (Specific Blockers — Not Generic Prep)

To unblock AR02 execution under `FD-01 B` without violating any safety gate, owner decisions are needed in this exact sequence:

1. **Owner Gate G-1 — Afterprime Usage Rights Attestation:** Review the applicable Afterprime **Client Services Agreement** PDF and confirm private, non-commercial, local-only, zero-redistribution offline history export is permitted for isolated AR02 technical proof (or pause/escalate if restricted).
2. **Owner Gate G-2 — Authorize Metadata-Only `TPV-05` Header Preflight (Zero Price Payload):** Authorize a single bounded read-only terminal metadata query on the Afterprime demo account (redacted account/build/posture check + live `XAUUSD` alias & `TPV-05` spec + `TimeTradeServer/TimeGMT` + `SYMBOL_SESSION_*` + metadata-only `SERIES_SERVER_FIRSTDATE`/`SERIES_FIRSTDATE`/`SERIES_LASTBAR_DATE` headers; **zero** OHLC/tick payload export).
3. **Owner Gate G-3 — Seal G7 Boundary & Approve Exact AR02 Envelope + Isolation Mode:** Using Gate G-2's metadata-only coverage bounds and §3.2's outcome-independent split formula (`T_anchor_utc`, `L_g7`, `L_buf`), owner seals immutable `g7_holdout_start_utc` and `dev_end_utc_exclusive`, verifies Afterprime `XAUUSD` depth is sufficient below `dev_end_utc_exclusive`, approves exact `[preload_start_utc, test_end_utc_exclusive)` + `M1/M5/M15` cutoffs, and selects Isolation Mode **I-1** (offline real symbol `XAUUSD`) vs **I-2** (Afterprime-cloned local custom symbol).
4. **Owner Gate G-4 — Authorize Bounded Non-G7 Export, Final Manifest Hash & FD-03 Oracle Freeze:** Authorize bounded snapshot export strictly `< dev_end_utc_exclusive`, approve the resulting hashed manifest digest, and authorize independent FD-03 oracle freeze prior to Codex's B3/B4 staging and original RED → B1/B2 GREEN execution.
5. **Separate Track — Owner Gate G-5 (AR03/F4 Measurement Collection):** Separately approve private Afterprime demo account/alias/session/reference observer/calibration for `FD-04 A` measurement collection, followed later by separate approval of measured thresholds and final AR03 run rule.

---

## 6. Verification Commands, Non-Interference & Preserved Tasks

### 6.1 Read-Only Verification Commands Executed in This Session
1. `git fetch origin`, `git rev-parse HEAD`, `git rev-parse origin/main`, `git log --oneline 153fc09..origin/main`, `git diff --name-status 153fc09..origin/main` → confirmed `origin/main == aac2856e5a58d298e43b1045c10fdd3bcccfe8aa` (adding only `docs/journal/20270102-claude-D05C-AR02-AR03-review.md`).
2. `gh.cmd api repos/aiakunriset-dot/eax-adaptive-mt5/issues/comments/8302664697` and `gh.cmd pr view 14` / `15` → verified owner decision relay (`FD-01 B / FD-02 A / FD-03 A / FD-04 A`), decision packet `8302622874`, PR #14 (`a402f95`), and PR #15 (`e8f499e`).
3. `git show aac2856:docs/journal/20270102-claude-D05C-AR02-AR03-review.md` and `git show a402f95:docs/journal/20270102-codex-eax-ar02-prerequisite-closure.md` → read verbatim without touching root `main` or PR #14.
4. Read canonical `docs/notion-migration/master-decision-register.md` (`RC-06/07` L407–417, `DLCA-08.1`, `FIA-03.5`), `AGENTS.md`, `.agents/skills/quant-pro/SKILL.md`, `reports/000-smoke.md`, and `docs/journal/20270102-antigravity-eax-wf-lean-02.md`.
5. Public primary-source web searches (`search_web`, data only): Afterprime Client Services Agreement / IP & legal terms, Afterprime `XAUUSD` product specifications, Afterprime Help Center rollover/server time (`GMT+2`/`GMT+3` NY Close), and MetaQuotes MQL5 docs on `CustomSymbolCreate` / `CustomRatesReplace` / Strategy Tester `"preliminary downloading"` isolation.
6. **Zero native MT5/MetaEditor calls, zero market payload reads, zero snapshot exports, zero Google Drive probes, zero G7 access, zero Dukascopy edits, zero PR #14 edits.**

### 6.2 Preserved Existing Tasks & Safety Gates
- `D01` (Antigravity production writer; Codex bounded proof writer; Claude independent auditor; ChatGPT Architecture Desk), one writer per scope, owner merge only, `Quant-Pro` `SOP-EAX-20270101-01`.
- `AR01/AR05` scoped offline PASS (no rerun); `WP01 PARTIALLY VERIFIED` (bounded F3, open F4, partial offline F5); scoped `D05-B` regression reference; `B1/B2 A+A`; `B3/B4 BLOCKED`; `AR03/F4` collection/run `BLOCKED`; `AR04 HOLD`.
- `WP02/G0 BLOCKED` (`36` unresolved `EMPTY_UNEXPLAINED`, `JP225` benchmark, `WTIUSD` rollover/basis); active Dukascopy Colab backfill (`9bf6342`, `max_parallel_symbols=2`) and dirty local worktree (`max_parallel_symbols=1`, `config.yaml` SHA-256 `59874679...`, `CHECKPOINT.md` SHA-256 `08568e75...`) preserved untouched; downloader optimization `HOLD`.
- Deferred `OPS-LOCAL-01/02` (PR #8/#9) and `OPS-ICM-01` preserved (not canceled).
- `LOGICAL DESIGN FROZEN`, `PRD HOLD`, `DEVELOPMENT HOLD`, `G7 SEALED`, `NOT READY / DISARMED`.

---

## 7. Complete Continuation Prompt

```text
Resume EAX Afterprime XAUUSD data readiness on open Draft PR #15 (branch docs/eax-ar02-xauusd-data-01-20270102) aligned with canonical main aac2856e5a58d298e43b1045c10fdd3bcccfe8aa, Codex PR #14 (a402f95fd1f90a20b5ada382d1fc9636451155c9), and owner decision relay PR #15 comment 8302664697 (FD-01 B, FD-02 A, FD-03 A, FD-04 A).
Read AGENTS.md, .agents/skills/quant-pro/SKILL.md (SOP-EAX-20270101-01), docs/DECISIONS.md, docs/notion-migration/START-HERE.md, PR #14/#15 journals, and this journal (docs/journal/20270102-antigravity-eax-fd-afterprime-metadata-01.md); record a fresh SOP ACK.

Verified status (2027-01-02):
- FD-01 B locks Afterprime XAUUSD demo non-G7 immutable historical snapshot for AR02 only (supersedes prior Dukascopy proxy proposal; no proxy fallback).
- Afterprime public docs confirm NY Close GMT+2/GMT+3 convention, 100 oz / 2-decimal XAUUSD spec, and broker IP ownership / no-redistribution, but do NOT establish verbatim Client Services Agreement export permission or live TPV-05 terminal specs/coverage.
- Actual Afterprime XAUUSD coverage headers (SERIES_FIRSTDATE/SERIES_LASTBAR_DATE), live TPV-05 spec, and numeric g7_holdout_start_utc remain DATA NOT AVAILABLE / BLOCKED.
- Outcome-independent chronological split algorithm, owner G7 sealing procedure, field-aligned manifest blueprint, warmup contract (distinguishing J's 82-bar harness minimum from unvalidated stabilization), and MT5 no-hidden-backfill isolation modes (I-1 offline real symbol vs I-2 Afterprime-cloned custom symbol) are prepared for owner decision.

Required ordered owner gates before any native call or export:
1. G-1: Confirm Afterprime Client Services Agreement allows private non-commercial local-only offline history export (no redistribution) and sign rights attestation.
2. G-2: Authorize metadata-only TPV-05 header preflight on Afterprime demo (redacted account/build, live XAUUSD alias/spec, sessions, TimeTradeServer/TimeGMT, SERIES_FIRSTDATE/LASTBAR_DATE only; zero payload).
3. G-3: Apply outcome-independent split formula to seal g7_holdout_start_utc and dev_end_utc_exclusive; confirm Afterprime XAUUSD depth fits below dev_end_utc_exclusive; approve [preload_start_utc, test_end_utc_exclusive), M1/M5/M15 cutoffs, and Isolation Mode I-1 vs I-2.
4. G-4: Authorize bounded non-G7 export strictly < dev_end_utc_exclusive, approve hashed manifest digest, and authorize FD-03 oracle freeze prior to Codex B3/B4 staging and original RED -> B1/B2 GREEN.
5. G-5 (separate): Authorize FD-04 A Afterprime demo measurement collection, then final measured thresholds/run rule.

Preserve D01, one writer per scope, owner merge only, Quant-Pro SOP-EAX-20270101-01, B1/B2 A+A, AR01/AR05 scoped PASS, WP01/D05-B limits, AR04 HOLD, WP02/G0 BLOCKED (36 unresolved, JP225, WTIUSD), active Dukascopy Colab & dirty local worktree 9bf6342, downloader optimization HOLD, deferred OPS-LOCAL-01/02 & OPS-ICM-01, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.
```
