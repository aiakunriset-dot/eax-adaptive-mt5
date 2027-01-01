# Notion source snapshot — technical-specification.md

Owner authorized documentation migration 2027-01-01. Original source markup retained for provenance; references to attachments are not the attachment bytes. Historical assertions remain reported evidence. No new decision or test authorization.

## EAX — Technical Specification v1.0 · Implementation Contract · Review Candidate

Source: https://app.notion.com/p/448fe767ef7a813484dadb0bca0ec8d6

Last edited (connector): 2027-01-01T07:19:01.730Z

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a813484dadb0bca0ec8d6 as of 2027-01-01T07:19:01.730Z:
<page url="https://app.notion.com/p/448fe767ef7a813484dadb0bca0ec8d6">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a811b8295ea3cd575bd5f" title="03 · Keputusan pemilik dan riwayat desain"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"EAX — Technical Specification v1.0 · Implementation Contract · Review Candidate"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Technical Specification v1.0 · REVIEW CANDIDATE · 1 Januari 2027 WIB</b><br />Source: <mention url="https://app.notion.com/p/448fe767ef7a81aca31ada99b84e9cbf">EAX — Product Requirements Document v1.0 · MDR-20270101-01 · Review Candidate</mention>, <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>, <mention url="https://app.notion.com/p/447fe767ef7a8178939ee8bb4d3f5424">EAX — Final Design Consolidation · FDC-01–06 · MDR-20261231-29 · HOLD</mention>. Repo inspected main ff8d082411ed03a327cbfb6ba46007e49f541c31; 16 blobs, no production EA. Owner continuation authorizes specification work, not production code. PRD review candidate, logical design frozen, development HOLD. This document specifies internal contracts, not an approved physical ABI. Proposed internal record names below are descriptive, not MQL5 API or frozen public names.

## TS-01 — Ownership and module interfaces

| Contract | Inputs | Outputs | Invariant / failure | AC |
| --- | --- | --- | --- | --- |
| MarketSnapshot | server time, quote, closed bars, symbol/account metadata | immutable logical snapshot, per-field validity and timestamp | unknown not zero; stale required input blocks affected additions | 02–06,15,17,36 |
| Profile | candidate version, global/cluster/symbol/PIN settings | validated effective profile or reject reasons | atomic reject, preserve previous obligations, block new risk; no silent migration | 01,33,34 |
| PinObservation | effective binding, provider handle, cutoff | direction/permission/event, source bars, generation, status | exact read count, all active TF aligned, no stale or mixed payload | 01–05 |
| Opportunity | verified observations, consumed episode history | eligible identity, plan eligibility, expiry | unique episode, no revival, no lookahead | 03–09,12 |
| Decision | snapshot, opportunity, authorization, current obligations | per-action binary verdict and reasons | CLOSE obligations independent of entry veto | 05–12,33–36 |
| RiskPlan | opportunity, profile, actual/reserved exposure, prices/costs | legal volume and SL/TP, fixed caps and absolute expiry or reject | one evaluator, conservative valuation, cap inclusive, stress strictly above floors | 13–22,29 |
| ExecutionIntent | approved plan or verified protection mandate | request correlation, server response, unresolved/final state | no blind resend; revalidate before submit; no external trading authority | 11,18–22,25 |
| BrokerTruth | orders/deals/positions/history and unresolved intents | reconciled actual state, reservations and obligations | server authoritative on facts; preserve ownership and scope | 18–27,33–35 |
| Protection | actual reconciled exposure, R, cycle and guard state | CLOSE/REDUCE/MODIFY or no action per target | hard stops, monotonic SL, floor rules, latch until final | 21–35 |
| UI/Journal | read-only projections and manual intent | dashboard, verified command intent, audit record | no separate sizing, no direct order API from UI | 34–37 |

Single native EA owns decisions and requests. PIN provider cannot trade. Python and all agents/tools offline only. Logical records may be grouped in native structures; no forced microservices, files or classes per row.

## TS-02 — Runtime dispatch and reconciliation

Candidate dispatch pattern: initialization validates account, profile, ownership, restores evidence and reconciles before entry permission; quote/timer/chart/trade events feed one bounded evaluation path. Trade callback records facts/marks affected state dirty and returns promptly; arrival order not finality. OnTick alone cannot guarantee all-symbol updates. Timer is a candidate for multi-symbol polling, not a guarantee of tick coverage; actual cadence must be measured, no numeric timer default invented. UI changes enqueue validated manual intents, not order requests. No blocking Sleep or busy-loop in product handlers. No order dispatch while reconcile evidence required for that action is missing. Already established safety obligations survive.<br />Per evaluation: reconcile facts and pending responses; refresh relevant snapshot/profile; evaluate applicable guard/basket/individual/manual/exit obligations in MDR priority; coalesce same target CLOSE; REDUCE/MODIFY only when applicable and not conflicting; evaluate new opportunity and risk gates; revalidate at action boundary; persist intent evidence and submit only through execution authority when authorized; reconcile server confirmation; publish one read-only UI projection. No stale snapshot is reused to justify a second action after material changes. Multi-symbol ordering and dirty state are implementation details to verify, not new trading parameters. All action verdicts binary; UNKNOWN/AMBIGUOUS are diagnostic states, not permission.

## TS-03 — PIN physical contract proof

S5.2: fixed E1–E3/X1/R1 slots, one provider per active slot/symbol; 1–3 active TF. Required observation fields: binding identity, supported version, input signature, generation, source closed bar time per active TF, cutoff, direction or no direction, permission, event presence, health, exact payload completeness. IDs and timestamps must survive encoding exactly. Do not assume 7/25/27 buffers, sentinel semantics, provider host, file path, or arbitrary EX5 compatibility.<br />Candidate native calls iCustom or IndicatorCreate with exact input types; BarsCalculated and CopyBuffer with explicit closed bar mapping and exact counts; release resources where supported. IndicatorRelease tester limitation must be handled through logical invalidation. On effective PIN change invalidate old rights/cache and cancel affected pending under MDR, release old handle where supported, load/validate new generation, fail closed on any gap. Do not clear unaffected positions or obligations. A→B→A gives three generations.<br />Physical proof remains BLOCKED on actual legal provider D05 and new-provider tester dependency. Existing fixture A/B/A, C→D and single-cutoff parity are evidence only for that fixture. Missing registered dependency abort must be treated as invalid research run; preflight proof required. Verify actual provider input signatures and buffer contract from source/documentation or legal diagnostic observation; no decompile or guessing. Validate 1/2/3 TF, exact cutoff, missing data, mixed generation, duplicate, prefix/repaint and actual tick/bar processing. No universal ABI frozen here.

## TS-04 — Profile and parameter schema contract

Each field has canonical semantic ID, supported schema version, type, unit, domain, scope/override permission, required condition, approved default or required explicit value, source MDR/AC. Distinguish absent from zero and OFF. Reject unknown/deprecated/conflicting/invalid fields atomically, collect reasons. No silent conversions or inherited overrides outside approved scope. Preserve hard protection and authority on invalid profile. Physical format, names and serializer pending prototype; internal record names not user inputs.

## FDC-03 · Master Parameter Dictionary (logical)

Nama di bawah adalah label fungsi, bukan nama input MQL5 yang telah dibekukan. Scope G=global, C=cluster, S=symbol, P=per PIN, A=account; G→C→S hanya yang disahkan. “Belum dikunci” berarti tidak boleh diberi angka/default rekaan. Semua input numerik wajib finit, satuan sah dan memenuhi domain fungsi; invalid profil reject atomik. Tipe/validasi berikut merupakan turunan fungsi, bukan penambahan sakelar. Mode historis tidak otomatis diaktifkan.

| Parameter / fungsi | Tipe / unit / domain | Scope | Default terbukti / status | Ref |
| --- | --- | --- | --- | --- |
| Symbols & broker mapping | daftar simbol/alias terverifikasi | G/S | instrumen prioritas proyek, nama fisik belum tersedia | Q2, RC-10 |
| PIN provider identity/version/source/params | identitas + payload schema provider sah | G→S/P | daftar fisik belum ada | Q4b,Q17–18 |
| E role | Directional/Permission/OFF | P | Directional | Q12–15 |
| X1, R1 enable | boolean | P | OFF | Q15,RC-11 |
| PIN TF1–3 active/timeframe | 1–3 aktif, TF MT5 sah | P | tidak wajib 3; angka TF belum dikunci | MDR-03 |
| SignalMode, MaxAgeBars | STATE/CROSS/EVENT; integer, STATE≥0 EVENT>0, CROSS n/a | P | nilai belum dikunci | S2 |
| Exit mode / ExitVeto | OPPOSITE saat aktif / boolean | G→S/P | X1 OFF; veto ON | RC-11 |
| Re-entry policy | NEW SIGNAL / RECONFIRM terbatas STATE | G→C→S | NEW SIGNAL | OD-Q10 |
| Reversal | konfigurasi approved; konfirmasi baru, expiry internal | sesuai profil | default detail belum dibuktikan | OD-04.2,Q10 |
| Auto Entry | boolean + otorisasi operasional terpisah | profil | proyek DISARMED, bukan default runtime | RC-05 |
| ManagementScope | EAX\_ONLY / ALL / BY\_MAGIC + selector sah | G | EAX\_ONLY | RC-05 |
| Management type non-EAX | Full / Basket Only sesuai sumber | sesuai AD-03 | manual Full, EA lain Basket Only | AD-03 |
| Startup policy | AUTO\_RESUME / PROTECTION | G | AUTO\_RESUME, dibatasi otorisasi | Q44,OD-02 |
| EntryModel | SINGLE/LAYERING/PYRAMIDING | G→C→S | SINGLE | MDR-30/27 |
| EntryMode | tujuh mode matriks C | G→C→S | MARKET | MDR-30/27 |
| MaxPosPerSymbol | integer slot sah ≥1 | G→C→S | 1 | Q24 |
| Sizing mode | RISK\_PERCENT / FIXED\_LOT | G→C→S | RISK\_PERCENT | Q27,F05 |
| RiskPercent / FixedLot | persentase → fraksi / volume broker legal | G→C→S | angka belum dikunci | RC-16 |
| Trade/Symbol/Cluster/Portfolio caps | unit risiko sesuai profil, MONEY/PERCENT bila berlaku | sesuai cakupan cap | angka/unit default belum dikunci | Q31,RC-16 |
| Cluster Guard / mapping | toggle, static single cluster default operasional | G/C/S | status ON/OFF default belum dibuktikan | Q31–33 |
| Priority | FIRST + custom rank tie-break | G→C→S | FIRST | S4,TC-02 |
| ATR timeframe/period/multiplier | TF sah, periode integer positif, multiplier positif | G→C→S | angka belum dikunci | Q34,RC-10 |
| SL distance limits & policy | MinSL/MaxSL satuan konsisten; min≤max; policy sesuai mandat | G→C→S | REJECT kedua batas | Q35 |
| TP risk/reward | RR harga positif, ATR\_RR awal | G→C→S | ATR\_RR; angka belum dikunci | RC-10 |
| BE activation/enable | boolean; ambang R sah | G→C→S | enable/nilai belum dikunci | Q50–52,MDR-29 |
| Trail activation, initial lock, distance | R: A>L≥0, D>0 | G→C→S | angka belum dikunci; EAX trail wajib ON | MDR-29 |
| Protection retry | N integer nonnegatif; 1+N upaya per insiden | G→C→S | angka belum dikunci | Q52,MDR-29 |
| Pending mode | VIRTUAL/BROKER (capability gate) | G→C→S | VIRTUAL | Q54,MDR-28 |
| Entry offset, pending expiry | jarak satuan harga sah, durasi positif | G→C→S | angka belum dikunci | Q54,MDR-25 |
| Execution retry/slippage/gap | existing retry; jarak/toleransi sah; tidak menjamin fill | G→C→S | angka/unit rinci belum dikunci | Q53–55,RC-15 |
| Adverse stress assumption s | jarak harga nonnegatif yang terbukti; bukan deviation guarantee | profil existing | kalibrasi belum tersedia; bukan field baru otomatis | MDR-28 |
| Spread threshold/basis | jarak harga/ATR konsisten | G→C→S | ATR basis; nilai belum dikunci | Q43 |
| Basket SL/TP | nominal positif atau persen basis siklus; status sesuai mandat | G/basket | nilai/default unit belum dikunci; SL mengikat tidak OFF saat siklus aktif | Q38,48–49,MDR-23 |
| Profit Lock enable, FirstLock, Trail | bool; unit sama; FirstLock≥0, Trail>0 | G/basket | CONTINUOUS saja; angka belum dikunci | OD-Q8,S6 |
| AllowEntryOnLock | boolean | G/basket | ON, gate stress tetap | OD-01.2 |
| LockRiskBuffer | finit nonnegatif, mata uang akun setelah konversi | G/basket | 0 | TC-01 |
| Loss streak threshold/cooldown | count integer sah, durasi sesuai profil | G/basket | angka belum dikunci | OD-Q11,F03 |
| Account guard limits | daily/max PERCENT atau MONEY; domain profil sah | A/G | angka/unit belum dikunci | Q39–42,MDR-26 |
| Guard reset schedule & external mandate | waktu/zona/rumus verifiable per profil | A | tidak mengasumsikan provider/jam universal | MDR-26 |
| Session filter/days/windows/end action | bool, hari dan 3 window, MANAGE ONLY/CLOSE ALL | G→C→S | OFF; Senin–Jumat; 3 window disabled; MANAGE ONLY | S1,FPC-06 |
| News filter/impact/window | aktif sesuai konfigurasi, menit, mapping event/symbol | G→C→S sesuai mandat | HIGH ±30; enable default belum dikunci | Q56–57 |
| Rollover / weekend | independent filter, window & end action | G→C→S sesuai mandat | ±90 menit, MANAGE ONLY / CLOSE ALL | FPC-06 |
| Dashboard layout/theme | FULL/COMPACT/MINIMAL/HIDDEN, tema | G/UI | FULL, Institutional Dark | Q45–46 |
| Analytics filters/period | symbol/cluster, D/W/M/all | UI only | tidak mengubah risk | K38,RC-20 |

System-managed (bukan user input): InitialR, CycleRiskBase, Activation basket=FirstLock+Trail, actual equity/HWM/daily anchor/floor, opportunity/episode/leg identity dan generation, expiry absolut, status reservation/finality, activation latch, current net/peak, streak/cooldown deadline, hak otorisasi dan kewajiban close. Informasi broker seperti tick size, Point, contract, min/max/step volume, stops/freeze, margin, expiration mode, currency tidak boleh dijadikan konstanta universal. Nilai broker real: DATA TIDAK TERSEDIA. Parameter fisik, range numerik yang belum disahkan, default BE, opsi legacy SLPolicy/Q49/Q51 tidak ditebak. Riset parameter memakai ruang praregistrasi, bukan parameter EA baru.

## TS-05 — Numerical and broker contract

Use native symbol/account metadata, validated Bid/Ask, tick grid, volume grid, contract/currency, stop/freeze, margin and execution flags. Price tick is not Point; volume rounding down for risk sizing, never force minimum above cap. SL/TP rounding and legal volume follow RC-10/RC-16. RiskCapital=min(balance,equity); B once per opportunity. Preserve approved cap allocation and exact breakpoint search for heterogeneous layering. Independently evaluate cap, NetStress, EquityStress and margin; no addition of headrooms. OrderCalcProfit account-currency valuation, no double conversion; calculate actual candidate volume and SL distance, not rounded minimum probe scaling. OrderCalcMargin isolated estimate only; account/hedged margin and all reservations, OrderCheck and revalidation. Initial stop on every fill mandatory, protection verified server. Missing or nonconservative risk estimate → BLOCK. Native XAGUSD \$50 delta 1 probe is historical evidence, not a sizing constant. Stress and fee assumptions must be calibrated and versioned; not silently zero.<br />Exact formula reference PRD FDC-02 D–F; no duplicate formula engine. AC13–32.

## TS-06 — Intent, reservation and persistence contract

Logical records: AccountIdentity (server/account/instance), ProviderBinding, Episode/Opportunity, Plan/Leg, Intent, BrokerCorrelation, Reservation, PositionProtection, BasketCycle, AccountGuard, Cooldown, Authorization. Identity links must survive ticket changes (position identifier vs current ticket); ownership independent. Server order/deal facts reconciled idempotently, duplicate deal not booked twice, partial moves filled part once, unconfirmed cancel retains remainder. Ambiguous submit does not permit replacement. After crash reconstruct from durable intent and broker state before assuming finality. No claim of atomic transaction across local disk and broker. If proof insufficient enter protection-only behavior per MDR, preserve proven mandates, block additions; no replay of historical opportunities.<br />Persist minimally the facts not safely reconstructible: consumed rights, valid original R/SL, activation latch, basket base/peak/floor, guard anchor/HWM/breach, correction/streak/cooldown, scope/authorization, unresolved intent/reservation. Native versioned checkpoint plus recoverable intent record is a candidate; exact storage and durability protocol must be validated with crash injection. No terminal global variables as trading bridge. Reject corrupt/foreign checkpoint; reconcile rather than invent history. No auto-arm. AC18–35.

## TS-07 — Research protocol and data contract

Immutable source data manifest, development/holdout separation, symbol/TF/bar cutoff, timezone/session, cost and missing data policies, data lineage, trial registry, source opportunity ID, episode finality T/H per MDR-20. Never inspect G7. G0 data/PIN causal audit; G1 cost/sample and comparable benchmarks; G2 parameter plateau if optimized; G3 chronological WF with overlap purge/embargo and MDR current state continuity (not old reset-per-fold); G4 anti-overfit trial registry and prescribed statistics; G5 block-bootstrap and execution/parameter stress; G6 multi-market robustness. Exact acceptance thresholds and protocol must be sourced/reconciled and preregistered before relevant run, not guessed from historical drafts. G7 sealed until existing gates/owner permission. Diagnostic controls only research, Full System only candidate. Denominator: all valid source episodes born in the sample before exclusive T, not only final episodes. Final no-fill without cost is zero; missing/incomplete is not zero. Any required outcome incomplete at exclusive H makes the affected comparison INCONCLUSIVE, with count and reason; no subset winner or post-result extension. No opportunity = NA. No performance claims. AC38–40. Literature services not gates.

## TS-08 — Test implementation matrix and acceptance

| Test group | AC | Required negative control / evidence |
| --- | --- | --- |
| PIN + lifecycle | 01–09 | missing/short/mixed reads, stale old generation, duplicate episode, boundary age/cutoff, veto and RECONFIRM; native logs plus real provider proof |
| Entry model | 10–12 | exhaustive 21 pairs; reject unsupported; partial/ambiguous market-first; same-episode pyramid |
| Sizing/valuation | 13–17 | exhaustive volume reference; invalid cost/FX, min lot too large, cap equality and strict floor, tick rounding |
| Execution | 18–22 | duplicate/reordered events, late fill, unconfirmed cancel, expiry equality, gap boundary, no authorized REDUCE target |
| Individual | 23–25 | mirrored BUY/SELL, partial R persistence, invalid BE, restore rejection and retry exhaustion, ambiguous modify |
| Basket/guard | 26–32 | first-fill chronology, late correction, pure cash flow, monotonic floor, old TP before apply, daily/max reset distinction |
| Recovery/operations | 33–36 | crash before/after send, lost checkpoint, scope narrowing, stale manual intent, duplicate click, calendar invalid |
| Dashboard | 37 | hidden/filter view does not change evaluator; missing coverage NA |
| Research/authorization | 38–40 | T/H equality and incomplete, equal opportunity denominator, holdout access blocked, unauthorized action denied |

All 40 AC mapped; groups are not proof execution. Test-first and negative controls; mutation only in isolated copies, compare to independent reference when useful. Record exact command, actual output, commit/build, data/hash, result and limitations. No arbitrary coverage or latency target. Compile clean and native runtime required for applicable AC; synthetic checks cannot substitute. Review code by independent agent once authorized.

## TS-09 — Next execution package (existing non-trading mandate only)

Codex: inspect isolated local checkout at current main, inventory actual lawful PIN source/binaries/contracts, report D05 if missing; run real-tick/nontrading fixture with positive tick/bar evidence and startup quote readiness, compare closed-bar trace with chart at same cutoff; validate missing registered dependency preflight and actual provider onboarding if available; produce proposed physical mapping/schema and source/log hashes. Recover existing CX-0221 original artefacts if present, no repeat of proven tests. No production EA, order, position modification, PRD changes, G7 or main changes. Claude: review actual proof after Codex report, only material gaps. ChatGPT: reconcile and update TS candidate. AG remains production writer D01; no change. No actual agents dispatched in this session.<br />Blockers: D05 legal production PIN, physical ABI/schema, full data/cost protocol and actual runtime proof, PRD approval and separate development authorization. Repo PRD template and AGENTS status still HOLD; this Notion draft is not GitHub synchronization. No new trading parameters or owner decisions. LOGICAL DESIGN FROZEN · PRD REVIEW · TECH SPEC REVIEW · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.

## WP01-20270101-CODEX — physical proof update and schema proposal

Baseline MDR-20270101-01; isolated proof checkout ff8d082411ed03a327cbfb6ba46007e49f541c31. Overall PARTIALLY VERIFIED; D05 production provider/ABI remains BLOCKED. No frozen algorithm, main, MDR, production source or trading parameter changed.

Native fixture variants with 1/2/3 active handles each process 32 OnTick events and 5 bars under generated-every-tick; 6/12/18 closed-bar observations, A/B/A generations 1/2/3, six chart/tester rows identical for M3/M5/M15 at two cutoffs. Generation mutant produces three old-generation failures; missing registered dependency preflight blocks before native dispatch and an isolated bypass mutant is detected. Deterministic fixture coverage only. Actual broker real-tick attempt stopped with no history data, before fixture execution.

Startup root cause supported on this local build/date/model: original unchanged timer fixture has four failed quote reads / one metadata snapshot; a copy with only CopyRates M1(2 bars) before SymbolInfoTick has 5/5 exact history reads, zero quote failures and five snapshots. Quote availability is not ongoing freshness: secondary-symbol timestamps do not advance in the short run. Preserve fail-closed treatment of missing required freshness; do not derive a new numeric threshold.

TS-03 fixture mapping and source/hash evidence are in the existing report. A/B/C two-buffer fixture convention is not a universal or approved production ABI; permission/event/health completeness and arbitrary mixed-payload atomicity are unverified. No buffer or strategy selected for production.

TS-04 proposal, not approval: versioned UTF-8 JSON envelope with schema\_id/schema\_version/profile\_id/source\_baseline, provider\_registry deployment metadata, bindings and typed values. Candidate field metadata includes semantic ID, supported schema version, type, unit/domain, approved scope/override rule, required condition, evidenced default or UNRESOLVED, MDR and AC references. Forty-four dictionary rows mapped without inventing numeric defaults/ranges/override rights. IDs/hashes remain strings; runtime generation/authority/risk bases are not user inputs. Reject unknown/deprecated/duplicate/conflicting/invalid candidate atomically, preserve obligations; no serializer implementation or production profile approval claimed.

<mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention>

Review by Claude per TS-09 remains pending; no independent review claimed. Missing CX-0221 original A/B compile logs and TPV-03/04/06 unittest source/log artifacts remain unresolved. Next action: obtain owner-designated lawful production PIN with version/input/buffer/dependency documentation and usable historical broker tick data. LOGICAL DESIGN FROZEN / DEVELOPMENT HOLD / G7 SEALED / NOT READY / DISARMED.

## WP01 reconciliation and WP02 research preparation · 1 Januari 2027 WIB

ChatGPT reviewed the <mention url="https://app.notion.com/p/448fe767ef7a812084e5de01626b73a2">20270101 · Codex · WP01 Physical Contract Validation · D05 BLOCKED · PARTIAL</mention>, TS addendum and detailed native source/log excerpt in <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention>. Verdict PARTIALLY VERIFIED, D05 BLOCKED. Evidence reported by Codex: 150 files inventoried (74 MQ5 / 76 EX5), five clean builds, seven completed tester reports with zero trade/deal, three generated-tick MTF variants with 32 OnTick and five bars each, 6/12/18 observations, six chart/tester rows matching, two specific mutation controls detected. Real tick attempt stopped before INIT (no history data); do not count as success. Startup availability controlled comparison (4 failed reads → 0, 1→5 snapshots) supports history readiness on that build/date only; secondary quote timestamps did not advance. Recovered CX v3 integrity does not fill original A/B compile and TPV-03/04/06 source/log gaps. No MT5 rerun or independent raw binary hash verification by ChatGPT.

Source-review caution: ReadFrame calls Accept with the reader's current generation, not a generation carried by a captured observation; synthetic old-generation controls therefore do not establish mixed/asynchronous production payload integrity. Bind may return early after a partial multi-handle creation failure with previous provider state and some new handles; its fast path checks only handles\[0\]. This is a fixture limitation, not a proven EA defect. Before adopting code, require atomic binding commit across all active TF, invalidate on partial failure, release successful temporary handles, test A→B(fails at later TF)→A and verify no mixed observations or stale eligibility. Do not add features or change S5.2. Claude to independently inspect source and schema, only material gaps. No need to rerun adequate fixture tests.

TS-04 JSON envelope remains a proposed serialization format; 44 logical rows are mapped per report. No physical serializer or field-level executable validation yet. Do not infer defaults or expand overrides. Physical ABI, missing registered dependency actual deployment, real provider permission/event/health, exact identity, replay and cross-symbol freshness remain unresolved.

## WP02 — Research specification and preregistration preparation

Status: PREPARED FOR REVIEW; NOT PREREGISTERED / NOT RUN. Source MDR RC-06/07, MDR-20 and PRD AC38–40. No new gate, numerical threshold, strategy or authorization. Complete blanks with evidence and approved criteria before optimization; exact ranges and thresholds remain DATA TIDAK TERSEDIA where not established.

| Registration item | Required evidence / rule | Current status |
| --- | --- | --- |
| Source PIN and hypotheses | Legal designated provider, version/hash, input order/type, documented buffer mapping, role, STATE/CROSS/EVENT, causal prefix/repaint/MTF evidence | D05 BLOCKED |
| Dataset | Development-only manifest, source/license, symbol mapping, timestamp/timezone/DST, bid/ask and gaps, raw hash, coverage; no G7 read or listing of holdout content | Actual broker ticks unavailable in attempted run; existing Dukascopy branch inventory needed |
| Universe | NAS100/XAUUSD/XAGUSD/JPN225/XTIUSD as priority; evaluate supported TF including M3, no universal optimum | Candidate universe; verified coverage and exact trial set pending |
| Cost | Spread, commission, swap, delay, slippage, gap, fill assumptions; matched to source, date, broker and currency, no silent zero | Actual cost model incomplete |
| Trial design | Diagnostic PIN+hard SL/TP; Baseline BE/trail; Full System; ablation research only; MARKET/LIMIT/STOP independent; combined operational layering separate | Logical contract established; actual trials pending |
| Comparison | Identify source episodes from valid PIN consensus before method/portfolio branches. Continuing STATE, retry, RECONFIRM, partial and multiple orders in one plan do not multiply episodes. Same source opportunity population; differing signal universes compared on equivalent time and capital; matched random-entry and buy-and-hold controls as required. Separate external manual/EA PnL; all trials including failures | Benchmark method/thresholds pending evidence |
| Split / finality | Chronological development folds; causal warmup, purge by result availability, overlap-based embargo; carry state across folds. T before H, both exclusive, fixed before results and shared across compared methods. RECONFIRM belongs to original episode even after T; active right waiting for required bar delays finality, mere continuing STATE does not. Evidence at H excluded. Episode INCOMPLETE → affected comparison INCONCLUSIVE; report counts/reasons, no zero imputation, deletion, subset selection or H extension. Cutoffs never force operational action | Dates pending, G7 sealed |
| Metrics | Net PnL per all source episodes born in sample before T, not only final episodes; zero only for proven final no-fill/no-cost; incomplete required outcome → affected comparison INCONCLUSIVE; no opportunity → NA. Also net PnL per filled transaction, fill rate, slippage, rejection, expiry, cancel, partial, PF, Sharpe, Sortino, DD, expectancy, average win/loss, frequency, exposure, recovery, costs, OOS consistency and WF stability; account equity separately | Units, annualization, sample and criteria preregistered; no universal weighted score |
| Statistical selection | Freeze protocol, data, symbols, TFs, parameter space, execution model, costs, benchmarks, fold schedule, metrics, thresholds and selection rule before optimization. Fit only training; freeze candidate before each test. Test used for tuning becomes development data. Paired comparisons, block bootstrap, Holm on valid p-values, plateau, WF, DSR/PBO/SPA as applicable. Separate calendar PnL/equity from episode PnL without double counting | Exact tests/thresholds need source reconciliation and pre-run freeze |
| Robustness | Stress spread/slippage/delay/gap/fill/skip, parameter neighborhoods, sequence/block resampling, multi-market and cost uncertainty | Scenarios and bounds pending calibration |
| Release | Only Full System candidate; G0–G6 criteria must pass. G7 one frozen final configuration once with separate owner permission; failure rejects demo, no rescue tuning/reselection on same holdout; later evidence requires new independent data | HOLD, no actual runs |

G0 causal data/indicator audit is the next evidence stage after lawful PIN/data availability. Do not use generated tester ticks or M1 OHLC as actual broker tick evidence; independent data source can support preliminary development research only with provenance, basis/price/cost limitations and separate broker parity. Do not overwrite existing Dukascopy branch. The existing non-trading Codex mandate permits read-only data/provider inventory and isolated technical proof, not production implementation or opening G7. No numerical threshold inferred from historical drafts. PRD and TS remain review candidates, logical design frozen. Next: independent Claude review of WP01; Codex inventory only of existing development data and actual provider candidates, propose source-backed data coverage manifest. Owner designation of actual candidate PIN and lawful contract, and later explicit applicable research/production authorization remain prerequisites. No new strategy, parameter, repo edit, order or live action.

## Independent Review Claude · WP01 Closure & WP02 Research Readiness · 1 Januari 2027

<b>Verdict</b>

- WP01: <b>PARTIALLY VERIFIED</b>, D05 <b>BLOCKED</b>. Layak ditutup hanya sebagai bukti fixture terbatas, bukan penutupan kontrak fisik.
- WP02: <b>BELUM SIAP dipraregistrasi</b>. Perlu koreksi teks W1–W4. Run riset tetap BLOCKED (D05, data).
- Metode: review teks Notion dan pembacaan statis source WP01Probe yang dilampirkan di Evidence Report; MDR dibaca untuk RC-06/07, MDR-20261231-20, DLCA-08.1 dan freshness. Tidak ada run MT5. Artefak lokal (evaluation.json, parameter-dictionary-proposal.json, raw journal WP01) tidak diakses; hash tidak diverifikasi ulang; PRD tidak diperiksa.

### Kelas bukti

- <b>Fixture/sintetis:</b> kontrol <code>Controls()</code>, dependency guard dengan stub, mutant.
- <b>Generated ticks:</b> 32 OnTick, 5 bar, varian 1/2/3 TF, A/B/A.
- <b>Chart:</b> pembacaan bar historis berbasis timer; bukan real tick.
- <b>Real ticks:</b> tidak ada; run berhenti <code>no history data</code>.
- <b>Production:</b> tidak ada.

### F1 · Binding MTF tidak atomik · TINGGI · cacat source fixture (analisis statis)

- Jika A→B gagal membuat handle TF ke-2 atau ke-3: <code>provider</code> tetap A, <code>handles[0]</code> sudah milik B, handle gagal INVALID, sisanya campuran B baru atau A lama.
- <code>Bind(A)</code> berikutnya melewati fast path (hanya memeriksa <code>handles[0]</code>) dan mengembalikan <b>true</b> tanpa rebuild. Generation gagal menjadi generation aktif A.
- Pembacaan set lengkap masih gagal karena ada slot INVALID, tetapi TF pertama dapat terbaca dari B berlabel A, dan A tidak pulih sendiri.
- <b>Solusi minimum:</b> saat binding efektif berubah, naikkan generation, tandai invalid, release semua handle lama; buat semua handle TF aktif ke variabel sementara; bila satu gagal, release yang sementara dan tetap invalid; commit hanya bila semua berhasil. Fast path wajib memeriksa flag valid dan identitas efektif (provider/version/hash, input, set TF). Handle berhasil belum berarti data siap.
- <b>Uji terima:</b> A→B (gagal di TF2, lalu TF3)→A pada salinan terisolasi; tidak ada observasi selama invalid; A benar-benar dibuat ulang.

### F2 · Integritas generation observasi belum terbukti · TINGGI

- <code>ReadFrame</code> memanggil <code>Accept(generation, ...)</code>, sehingga stamp selalu sama dengan generation saat itu.
- Tiga kegagalan mutant berasal dari <code>Controls()</code> pada tiga Bind. Ini membuktikan predikat saja, bukan jalur baca native.
- <b>Solusi minimum:</b> observasi menyimpan generation saat dibaca dan diperiksa saat dikonsumsi. Uji: baca pada g1, rebind, konsumsi observasi g1 harus ditolak; mutant tanpa guard harus gagal pada uji ini.

### F3 · Closed-bar, prefix, parity · batas klaim

- Closed-bar: <b>VERIFIED</b> hanya untuk dua cutoff historis. Batas bar yang baru tertutup secara live <b>NOT VERIFIED</b>.
- Prefix/repaint: <b>NOT VERIFIED</b>. Fixture <code>close[i]-close[i+period]</code> pada bar historis tidak memberi kasus repaint, dan tidak ada kontrol negatif WP01.
- Parity 6/6: provider A saja (chart run tidak bind B), terminal dan sumber history sama.
- <b>Solusi minimum (pada PIN aktual):</b> simpan nilai saat pertama tersedia setelah bar close, bandingkan dengan pembacaan kemudian dan dengan history yang berakhir di cutoff; tiap provider yang dipakai diuji parity. Uji detektor dengan satu varian repaint dari fixture yang ada.

### F4 · Quote startup bukan freshness · MATERIAL

- <b>VERIFIED terbatas:</b> warm-up <code>CopyRates</code> menghilangkan 4 kegagalan quote pada build/tanggal/model tersebut.
- <code>ready</code> di probe tidak memeriksa umur quote; timestamp simbol sekunder tidak maju. Freshness berjalan <b>NOT VERIFIED</b>.
- TS mewajibkan stale → block, tetapi definisi operasional umur quote tidak ditemukan di TS, laporan WP01, maupun pencarian teks MDR.
- <b>Solusi minimum:</b> startup-ready tidak boleh menjadi entry-ready; risiko baru tetap BLOCK sampai aturan freshness disahkan. Usulan tanpa parameter, <b>perlu persetujuan owner</b>: <code>time_msc</code> quote tidak lebih awal dari waktu tutup bar sumber sinyal, terminal connected dan simbol synchronized. Ini hanya menjamin urutan kausal, bukan membuktikan feed masih hidup. CLOSE/proteksi tidak ikut diveto.

### F5 · Schema dan 44 baris dictionary · MATERIAL

- Jumlah 44 baris di TS: <b>VERIFIED</b>. Itu bukan 44 field: beberapa baris gabungan (X1/R1; SignalMode/MaxAgeBars; ATR TF/period/multiplier; Trail A/L/D; RiskPercent/FixedLot; Profit Lock).
- Proposal memakai satu <code>semantic_id</code> dan satu <code>value</code> per record, sedangkan mapping disebut mempertahankan baris asli. Tipe/domain baris gabungan tidak dapat divalidasi. Temuan ini gugur bila JSON lokal ternyata sudah atomik.
- <b>Solusi minimum:</b> satu <code>semantic_id</code> per field atomik yang sudah tertulis, dengan <code>row_ref</code> ke 44 baris; tanpa parameter/default baru. Tandai baris UI (Dashboard, Analytics) sebagai non-trading, dan Adverse stress <code>s</code> bukan input sampai ada field profil yang sah.
- Proposal menyebut datetime sebagai UTC, padahal konversi server→UTC belum diverifikasi. Pakai basis <code>SERVER</code> sampai terbukti.
- Belum ditunjukkan cara parse JSON secara strict (termasuk duplicate key) di MQL5 tanpa framework baru. Format tetap kandidat.

### F6 · Spesifikasi riset WP02 belum cukup · TINGGI

<b>W1 · Penyebut (ganti baris Metrics dan frasa TS-07 "All final opportunities denominator").</b> "Net profit per eligible final source episode" membuang episode belum final dari penyebut, bertentangan dengan MDR-20 03.5.3. Teks minimum: "Penyebut = seluruh episode sumber dalam sampel yang lahir sebelum T. Nol hanya untuk peluang teramati tanpa fill dan tanpa biaya. Bila hasil wajib belum final pada H, perbandingan terkait INCONCLUSIVE; laporkan jumlah dan alasan; jangan isi nol, hapus sampel, pilih pemenang dari subset, atau geser H. Tanpa peluang = NA."

<b>W2 · Finalitas (MDR-20, DLCA-08.1).</b> Tambahkan: T sebelum H, eksklusif, ditetapkan sebelum hasil dilihat dan sama untuk semua metode; bukti tepat pada H di luar periode; RECONFIRM tetap milik episode asal walau setelah T; hak RECONFIRM yang menunggu bar menahan finalitas, STATE berlanjut tanpa hak aktif tidak; bedakan episode INCOMPLETE dari perbandingan INCONCLUSIVE; cutoff riset tidak mengubah operasi.

<b>W3 · RC-06.</b> Tambahkan: episode diidentifikasi dari konsensus PIN sebelum percabangan metode/kondisi portofolio; STATE berlanjut, retry, RECONFIRM, partial dan multi-order tidak menggandakan peluang; metrik per peluang dan per transaksi terisi, fill rate, slippage, rejection, expiry, cancel, partial; konsistensi OOS dan stabilitas walk-forward; tanpa skor berbobot universal; semesta sinyal berbeda dibandingkan pada waktu dan modal sebanding; PnL manual/EA lain dipisah.

<b>W4 · RC-07.</b> Tambahkan item registrasi: ruang parameter, model eksekusi, jadwal fold, aturan seleksi; fit hanya pada data latih; kandidat dibekukan sebelum tiap uji; data uji yang dipakai tuning menjadi data pengembangan; atribusi PnL periode/episode tanpa hitung ganda; G7 sekali saja, dan bukti lanjutan butuh data independen baru.

### Urutan berikut

1. Koreksi W1–W4 (dokumen saja).
2. Jadikan F1/F2 syarat terima sebelum pola source fixture dipakai ulang; tidak perlu mengulang uji fixture lain yang sudah memadai.
3. Owner: tetapkan PIN produksi (D05) dan putuskan definisi freshness (F4).
4. Inventory data pengembangan dapat berjalan; G0 menunggu PIN sah dan data berprovenance.

Tidak ada perubahan MDR, kode produksi, order, atau akses G7. LOGICAL DESIGN FROZEN · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.

## ChatGPT × Claude — WP01/WP02 reconciliation · 1 Januari 2027 WIB

F1/F2 confirmed by static source review; targeted acceptance before any reuse: A→B fails at TF2 or TF3→A, atomic invalidation/cleanup and rebuild; old observation captured at g1 consumed after rebind must BLOCK, with negative mutation control on actual consume path. No production code changed. F3 bounded parity A only and historical cutoff, production repaint NOT VERIFIED. F4 startup-ready is not entry-ready; causal quote timestamp, connection and synchronization are necessary checks, not sufficient evidence of ongoing freshness. Operational maximum age / data readiness rule remains unresolved; no numeric default or new parameter approved. Existing fail-closed entry and independent valid protection obligations remain.

F5: 44 dictionary rows confirmed by Claude, not 44 atomic fields. Review actual local JSON before concluding defect. Require one semantic ID per existing atomic field, row reference, typed value, explicit approved scope, duplicate key rejection and verified time basis; use server-time basis until conversion proven. No schema format approved. No new user inputs for internal risk state or derived stress assumption.

F6 W1–W4: targeted wording corrected in this TS and PRD to reflect MDR RC-06/07, MDR-20, DLCA-08.1; denominator includes all source episodes before T, required incomplete outcomes make comparison INCONCLUSIVE, T/H and RECONFIRM finality preserved, complete preregistration and independent holdout rules explicit. No amendment to MDR or gate thresholds. FDC wording corrected on same basis; repository snapshot needs later authorized documentation sync. WP02 remains NOT PREREGISTERED / NOT RUN, D05 and historical data BLOCKED.

Next bounded Codex task: F1/F2 proof and F5 actual JSON inspection, inventory legally available candidate PIN and development-only data without G7 access. Do not rerun unrelated tests. Owner must designate actual PIN and approve any material freshness contract not already supported by MDR. No actual agent execution dispatched here; no raw artifact rehash or MT5 rerun by ChatGPT/Claude. PRD/TS REVIEW · LOGICAL DESIGN FROZEN · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.

### WP01 targeted remediation status · 2027-01-01 WIB

Result appendix: <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention>.

F1/F2: isolated fixture proof now VERIFIED. TF2 and TF3 partial binding failures leave provider invalid (-1), owned handles zero, temporary handles released; A restoration succeeds. Actual stale-observation consumption at generation 7 rejects an observation captured at generation 5; removing the generation guard from the real Consume path accepts it (mutation killed). Native chart acknowledged 18/18 IndicatorRelease calls; physical calculation-block reclamation NOT MEASURED.

F5: source-linked candidate catalog has 103 atomic descriptors across unchanged 44 grouped rows. Strict offline candidate entrypoint rejects duplicate JSON keys and invalid contracts. 30/30 scoped tests pass, including canonical G/C scope controls and cross-field model/mode and ProfitLock units; duplicate-key mutation killed. This does not close the physical MQL5 parser/schema contract. 20 domains and 8 scopes remain unresolved; no defaults added, SERVER basis retained. The original local dictionary scope text has encoding corruption; source snapshot uses canonical TS text without modifying the original.

Read-only data inventory: configured instruments/timeframes/provenance are documented, but local Drive/Colab payload unavailable; coverage, gaps, actual quality and measured timezone conversion DATA NOT AVAILABLE. No pipeline execution or G7 access. Candidate PIN inventory remains fixtures/raw examples only; no designated production PIN, so D05 BLOCKED.

Verdict: F1/F2 fixture scope VERIFIED; F5 offline candidate PARTIAL; overall PARTIALLY VERIFIED. Independent review pending. No production, MDR, main, strategy, order, dependency, readiness or hold change. LOGICAL DESIGN FROZEN / DEVELOPMENT HOLD / G7 SEALED / NOT READY / DISARMED.

## WP01 targeted remediation readback — ChatGPT · 1 Januari 2027 WIB

Reviewed <mention url="https://app.notion.com/p/448fe767ef7a8132a494c17132cd31d5">20270101 · Codex · WP01 Targeted Remediation F1/F2/F5 · PARTIAL · HOLD</mention> and <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention>. F1/F2 acceptance evidence reported matches targeted cases: RED 18 violations; GREEN TF2 and TF3 failure invalidate all logical ownership, cleanup and A restoration; stale g5 observation rejected at g7; actual Consume guard mutation accepts stale and is detected (two violations). Chart release API acknowledged 18/18, not memory reclamation proof. Accept F1/F2 scoped remediation as reported; no need to repeat prior tests. ChatGPT checked consistency of report and run identifiers, not actual local logs, binary hashes or repaired source; independent source/artefact review remains pending. F3 real provider/repaint and F4 ongoing freshness unchanged.

F5: 103 descriptors are a candidate catalog including non-input and UI records, not 103 trading parameters. 30/30 scoped offline tests reported and duplicate-key mutation detected; 20 domains, 8 scopes unresolved, possible overlaps not counted as 28 distinct fields. Do not freeze format or schema, implement all descriptors indiscriminately or assume full inherited effective-profile validation from same-scope tests. Resolve only existing semantics needed for first valid profile against MDR; native parser and cross-scope validation remain unverified.

WP02 dependency inventory: Dukascopy branch config declares five priority instruments, raw tick and M1 BID/ASK, derivable M3/M5/M15/M30/H1/H4. No data payload opened, actual coverage, gaps, timestamp conversion and quality DATA NOT AVAILABLE. No G0 execution or edge finding. Stop repeated inventory/fixture audit without new input. Next actionable dependencies: (1) owner designates a lawful first research PIN and its documented contract, or explicitly authorizes preparation of a native built-in indicator as an independent reference PIN (e.g. RSI or MACD available as raw source; neither selected or asserted profitable); (2) provide accessible development-only manifest/path from Drive/Colab with explicit G7 exclusion; inventory only within existing authorization. (3) Operational quote freshness criterion remains unresolved; no arbitrary timeout or additional parameter approved. Keep entry BLOCK when required freshness cannot be established, preserve legitimate protection obligations. Review corrected artifacts when available, not another full design audit. PRD/TS REVIEW · WP01 PARTIALLY VERIFIED · WP02 preparation only · G0 BLOCKED · LOGICAL DESIGN FROZEN · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED. No MDR, GitHub, production, strategy or trading changes.

## WP01 targeted closure reconciliation — ChatGPT × Claude

Source: <mention url="https://app.notion.com/p/448fe767ef7a81979a15c0ac88db2599">20270101 · Claude · WP01 Independent Targeted Closure Review · PARTIAL · HOLD</mention>; <mention url="https://app.notion.com/p/448fe767ef7a8132a494c17132cd31d5">20270101 · Codex · WP01 Targeted Remediation F1/F2/F5 · PARTIAL · HOLD</mention>. Baseline MDR-20270101-01. Review of reports only; local source, runtime logs and manifest bytes not independently checked here. No MDR amendment or approval of physical schema.

- E0: provide existing repaired source, mutant, evaluator, catalog, logs and SHA256 manifest via authorized shared evidence location. Independently verify bytes; no need to repeat already adequate scoped tests.
- F1: targeted multi-binding test with identical provider/inputs/TF across E1 and X1; failed E1 rebind must not invalidate X1. Do not introduce handle sharing/refcount layer unless actual evidence requires it.
- F2: change only effective typed input or TF; generation must change and old observation BLOCK. Identical effective binding preserves generation; failed binding remains ineligible. Test actual consumer, not a disconnected oracle.
- F5: resolve authorized inheritance first, then validate all cross-field invariants of the effective profile. Test inherited Trail A/L, MinSL/MaxSL, EntryModel/EntryMode, Sizing. Reject atomically; preserve prior obligations. Keep UI configuration in its authorized scope, reject derived/runtime state as user trading inputs. Resolve only active fields needed for first profile; 103 descriptors are not 103 trading inputs. Native parser/schema remain unverified.
- F4 PROPOSED: no mandatory wait for one new tick per opportunity. Require connected/synchronized state, valid causal quote and demonstrably fresh data at entry decision; invalidate pre-reconnect/reinit observations and require fresh evidence for current connection/generation. Test frozen feed, delayed/backlogged stream, disconnect/reinit and valid quote. Establish technical freshness criterion via observed broker clock/feed evidence, not invented default; unresolved means BLOCK additions. Valid protection obligations remain independent. Owner approval required for any material new freshness contract.
- D05 PROPOSED: native iMACD reference PIN, closed-bar sign(main minus signal), equality NONE, only as technical reference and research candidate; no edge claim or production selection. Exact inputs and warmup registered; verify matching history initialization, chart/tester parity and prefix invariance. Requires owner authorization for wrapper. D05 remains BLOCKED pending actual evidence and selection.
- Data: <mention url="https://app.notion.com/p/448fe767ef7a81108c79dfa0bb481272">20270101 · Codex · Autonomous Colab control — CLI found, Google authentication required</mention> identifies local CLI route, authentication absent. Owner completes authorization locally only; no tokens in chat/Notion. Obtain accessible development-only manifest with G7 excluded; no data coverage or download success claimed.

Next: one bounded Codex package E0/F1/F2/F5, then review artifacts; no additional full design audit. Parallel preparation of accessible development data within authorized scope. F4 and D05 proposed, not approved. WP01 PARTIALLY VERIFIED · WP02 preparation only · G0 BLOCKED · LOGICAL DESIGN FROZEN · PRD/TS REVIEW · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.
</content>
</page>
