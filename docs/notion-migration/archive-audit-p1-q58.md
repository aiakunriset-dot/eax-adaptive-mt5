# Historical audit archive — P1 and Q58

Raw Notion source snapshots; no new decisions. Attachment references are not payloads.

## q58_architecture_simplification_audit.md

Source: https://app.notion.com/p/445fe767ef7a817588b7c769cfa3051e

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a817588b7c769cfa3051e as of 2026-12-29T05:33:55.171Z:
<page url="https://app.notion.com/p/445fe767ef7a817588b7c769cfa3051e">
<ancestor-path></ancestor-path>
<properties>
{"title":"q58\\_architecture\\_simplification\\_[audit.md](http://audit.md)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Referensi historis · HOLD

```txt
# Full Architecture Simplification Audit (Q1–Q57 & Q58 Consolidation)

**Tanggal:** 29 Desember 2026 · **Status:** `PRE-PRD SIMPLIFICATION AUDIT` · `SPEC FREEZE ON HOLD` · `NOT READY / DISARMED`  
**Basis Repo:** `main` @ `b9b732e` ([AGENTS.md](file:///c:/EAX/eax-adaptive-mt5/AGENTS.md), [DECISIONS.md](file:///c:/EAX/eax-adaptive-mt5/docs/DECISIONS.md), [PRD.md](file:///c:/EAX/eax-adaptive-mt5/docs/PRD.md), [HANDOFF-v1.3.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/HANDOFF-v1.3.md), [SPEC-v2.1.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/SPEC-v2.1.md)) — **0 file repo diubah, 0 kode produksi, 0 klaim runtime MT5.**

---

## 1. Ringkasan Penyederhanaan Terukur (Simplification Scorecard)

Audit independen Antigravity atas substansi `Q1–Q57`, laporan eksternal `Q58`, serta review [p1_design_review_update.md](file:///C:/Users/Administrator/.gemini/antigravity/brain/389b4fb3-5533-4402-9755-14d81188f9b4/p1_design_review_update.md) menghasilkan pemangkasan struktural berikut tanpa mengurangi fleksibilitas strategi maupun kekuatan proteksi:

| Metrik Arsitektur | Sebelum Penyederhanaan (Akumulasi v1.3 + Q1–Q57) | Sesudah Penyederhanaan Final | Penghematan & Dampak |
|---|---|---|---|
| **Mesin Logika Inti** | 12 evaluator terpisah (Level-1 MTF, Level-2 PIN, Lock Basket 3/5-step, Trail Posisi, Sesi, News, Rollover, Weekend, Market Order, Pending Order, Reversal, Manual Close) | **5 mesin murni terpadu** (lihat §2) | Hapus duplikasi rumus, satu sumber kebenaran untuk MQL5 & referensi Python |
| **Slot & Peran PIN** | 4–5 slot dengan opsi `PinRole` (`DIRECTIONAL`/`PERMISSION`) bercampur di `E1–E3` (`343` status dengan potensi bug `0/3` arah) | **5 slot peran tetap**: `E1–E3` (Directional), `R1` (Regime Permission), `X1` (Exit + Veto) | Hapus parameter `PinRole`, mustahil terjadi konfigurasi `0` arah pada `E1–E3`, Level-1 & Level-2 memakai fungsi AND identik |
| **Kontrak Buffer PIN** | 27 buffer (`composite_origin_hash_lo/hi` ganda terhadap origin slot — koreksi atas hitungan 26 sebelumnya) | **25 buffer numerik** (`2` seqlock + `4` header + `4` agregat + `3×5` slot) | Hapus 2 buffer hash redundan; EA menyusun tuple origin langsung dari `slot_event_origin_time[1..3]` |
| **Parameter Profit Lock** | 11 parameter tangga (`A1..A5`, `P1..P5`, `BasketCostBuffer`) + toggle freeze kaku | **4 parameter tunggal** (`LockMode`, `Activation A`, `InitialLock P`, `StepSize S / TrailDist D`) + `AllowEntryOnLock` | Hapus 7 parameter, dukung tangga tak terbatas (`STEP`), `FIXED`, dan `CONTINUOUS` pada posisi maupun basket |
| **Parameter User vs Internal** | ~75+ opsi bercampur antara strategi dan mekanisme teknis | **~18 parameter usang dihapus**, **12 mekanisme dijadikan invarian internal** (lihat §4) | UI dan file `.set`/profil jauh lebih bersih; pengguna tidak bisa mematikan pengaman internal |

---

## 2. Lima Mesin Inti Terpadu & Grafik Dependensi Asiklik

Seluruh 12 modul disederhanakan menjadi aliran satu arah (DAG) tanpa siklus dependensi dan hanya bertumpu pada **5 fungsi inti**:

1. **`EvaluateStrict3WayAnd(s1, s2, s3)`**: Satu fungsi tabel kebenaran 3-input yang dipakai identik oleh **Level-1** (`TF1..TF3` di dalam tiap PIN) dan **Level-2** (`E1..E3` di Dashboard). Verifikasi Python: dari `343` kombinasi (`OFF`, `INVALID`, `STALE`, `NOT_READY`, `NONE`, `BUY`, `SELL`), tepat `7 BUY`, `7 SELL`, `1 CONFIG_INVALID`, `127 INVALID`, `91 STALE`, `61 NOT_READY`, `49 NONE`.
2. **`CalcLockFloor(mode, H, A, P, param)`**: Satu rumus monotonik untuk **Global Basket Lock** (satuan uang akun) dan **Individual Position Trail/Lock** (satuan `R / ATR / POINTS`):
   - `H < A` atau `OFF` → belum aktif (`None`). Syarat validasi profil: `A > 0`, `0 <= P < A`, `param > 0`.
   - `FIXED` → `P`.
   - `STEP` (`param = StepSize S`) → `P + floor((H - A) / S) * S`.
   - `CONTINUOUS` (`param = TrailDistance D`) → `max(prev_floor, P, H - D)`. *(Catatan temuan audit: wajib `D > 0`; defaultkan `D = A - P` bila tidak diisi agar `InitialLock P` tidak terlewati saat aktivasi).*
3. **`MergeHalfOpenIntervals(windows)`**: Satu mesin penggabung interval `[start, end)` berbasis `TimeTradeServer` (dengan aturan DST historis terversi) yang melayani **Union Sesi (`Sydney/Tokyo/London/NY`)**, **Penggabungan Blokir News `HIGH ±30m`**, **Rollover `±90m`**, dan **Weekend/Market-Break**.
4. **`AuthoritativeBrokerSnapshot`**: Satu pembaca state broker per siklus loop milidetik (`SymbolInfoTick.time_msc` per simbol + posisi via `POSITION_IDENTIFIER` + working orders + deduplikasi deal unik berdasarkan `DEAL_TICKET`) yang memasok angka tunggal ke Risk, Basket `CYCLE_NET`, Account Guard `PROP/PORTFOLIO`, Recovery, dan UI.
5. **`SinglePriorityCommandQueue`**: Satu antrean eksekusi berprioritas 8-tingkat dengan ledger `Opportunity → Intent → Attempt` tunggal untuk seluruh aksi proteksi, manual, `X1`, penutupan sinyal lawan, reversal, dan pending/market entry.

~~~mermaid
flowchart TD
    CFG["1. Profile Resolver (Global -> Cluster -> Symbol)"] --> MKT["2. Market & Multi-Symbol Tick Scanner (FastLoopMs)"]
    CFG --> CAL["3. Unified Interval Calendar (Session, News, Rollover, Weekend)"]
    MKT --> PINS["4. Five Standalone PIN Slots (E1, E2, E3, R1, X1 x 3 Async TFs)"]
    PINS --> SIG["5. Generic 25-Buffer Seqlock Reader & Signal Opportunity Ledger"]
    BRK["MT5 Broker Truth (Deals, Orders, Positions, Account)"] --> SNAP["6. Authoritative Broker Snapshot & Reconciliation"]
    SNAP --> GUARD["7. Protection Evaluators (Account PROP/PORTFOLIO, Basket, Individual)"]
    SIG --> ARB["8. 8-Tier Conflict Arbitrator & Reversal/Pending Coordinator"]
    CAL --> ARB
    GUARD --> ARB
    UI_IN["Thin UI Commands (Bound to Snapshot & Scope)"] --> ARB
    ARB --> RISK["9. Unified Risk, Margin, Stress & Serial Reservation Gate"]
    SNAP --> RISK
    RISK --> QUEUE["10. Single Priority Command Queue & Intent State Machine"]
    GUARD --> QUEUE
    QUEUE --> EXEC["11. Sync Order Dispatcher (Broker API)"]
    EXEC --> BRK
    SNAP --> PERS["12. Dual-Slot A/B CRC Checkpoint, Audit Journal & Read-Only UI"]
~~~

---

## 3. Audit Konflik & Penyederhanaan Lintas 12 Domain

| # | Domain | Konflik / Cacat Logika yang Ditemukan (`v1.3` vs `Q1–Q57` vs `Q58`) | Putusan Penyederhanaan & Aturan Tunggal |
|---|---|---|---|
| **1** | **Dashboard & PIN Architecture** | (a) Mencampur peran `PERMISSION` di `E1–E3` menciptakan konfigurasi invalid `0` arah; (b) `INIT_FAILED` saat 1 PIN rusak melepas EA dari chart ketika posisi terbuka butuh proteksi (`30 K`); (c) Hitungan buffer sebelumnya 27 (bukan 26) karena `hash_lo/hi`. | Kunci **5 slot peran tetap** (`E1–E3` Directional, `R1` Regime Permission default `OFF`, `X1` Exit default `OFF`). Hapus `hash_lo/hi` → **25 buffer**. `OnInit` hanya gagal (`INIT_FAILED`) bila akun bukan hedging; kerusakan PIN/profil lokal masuk `INIT_SUCCEEDED` + latch `HALT`/`SYMBOL_BLOCKED` agar proteksi & UI tetap hidup. |
| **2** | **Signal Lifecycle & Async MTF** | (a) `max_age_bar = 0` ambigu di `v1.3` (1 bar vs tak terbatas); (b) `OnTick` chart tunggal melewatkan tick 4 simbol lain (`29 K`); (c) Menunggu bar baru sesi Senin pada `D1/H4` akan memblokir trading seharian. | Tiga mode per slot TF: `PERSISTENT_STATE` (tanpa expiry usia), `MAX_AGE_BARS(N)` (`0 <= age < N` bar sumber), `CROSS_ONLY` (cross + `N=1`). Pemindaian kuotasi multi-simbol wajib via timer milidetik + `tick.time_msc`. Freshness lintas sesi memakai **kalender sesi simbol broker** (bar tutup sesi terakhir sah selama belum ada jadwal bar baru yang terlewat & feed live aktif). |
| **3** | **Entry, Exit & Reversal** | (a) `OppositeSignalAction != IGNORE` bentrok dengan `AllowOppositeOnSymbol=true`; (b) Opsi `PROTECTED` multi-posisi berpotensi melanggar larangan *averaging down*; (c) `X1` vs Reversal bersamaan bisa memicu reverse liar. | Tolak `AllowOppositeOnSymbol=true` saat `OppositeSignalAction != IGNORE`. Definisikan **`PROTECTED` scale-in**: tambah posisi searah (`MaxPosPerSymbol > 1`) **hanya bila** seluruh posisi lama di simbol itu sudah memiliki SL server `>= COST` (Break-Even) + sinyal baru (mustahil *averaging* posisi rugi). Arbitrase: `Guard > Basket > Individual > Manual > X1 > Opposite Close > Reverse Open > Normal Entry`. |
| **4** | **Position Sizing & Portfolio Risk** | (a) Pembulatan lot ke `min_lot` melanggar cap risiko pada akun kecil (`15 K`); (b) Serialisasi penuh pending broker melumpuhkan simbol lain, sedangkan lepas reservasi memicu *oversubscription* (`10 K`). | `RiskBase = min(balance, equity)`, mode `RISK_PERCENT` (default) / `FIXED` (tetap tunduk cap). Bulatkan harga SL ke tick size dahulu → `OrderCalcProfit` → bulatkan lot **ke bawah** (`STRICT`: tolak bila `< min_lot`, tampilkan *Capital Feasibility*). Reservasi anggaran menghitung: `posisi terbuka + working broker order + intent in-flight` tepat satu kali. |
| **5** | **Individual & Basket Protection** | (a) `Initial R` mengecil bila dihitung ulang dari SL yang sedang trailing (`16 M`); (b) `TP EXTEND/DYNAMIC` atau `ATR CURRENT` dapat melonggarkan SL (`17 K`); (c) Entry saat Basket Lock aktif dapat langsung menghabiskan jarak ke floor (`20 K`). | Bekukan `Initial_R` dari harga fill & SL awal terverifikasi. SL hanya boleh bergerak satu arah memperketat risiko; TP wajib tetap terpasang di server. `AllowEntryOnLock` diizinkan hanya bila `net_sekarang - tambahan_stress_semua_SL > max(-BasketSL, active_basket_floor)`. |
| **6** | **Account Guard (`PROP` & `PORTFOLIO`)** | (a) Aturan prop-firm eksternal (cap pada modal awal) berbeda dari trailing internal tanpa cap (`25 K`); (b) Withdrawal/deposit bisa menggeser floor secara salah; (c) Stop-out broker bisa uang atau persen (`C09`). | Simpan `external_prop_floor` (terversi sesuai kontrak) dan `internal_portfolio_floor` (tanpa cap) secara paralel; patuhi batas paling ketat `max(external, internal)` → `Headroom = equity - active_floor`. Pisahkan penyesuaian arus kas eksternal dari PnL strategi. Cek `ACCOUNT_MARGIN_SO_MODE` sebelum membandingkan margin level. |
| **7** | **Execution & Pending Order** | (a) `MinFillRatio` lama menutup paksa partial fill (`14 K`), bertentangan dengan `ACCEPT`; (b) Pending `BROKER` dapat terisi saat terminal mati/news/PAUSED (`11 K`); (c) `Fallback = MARKET` setelah cancel karena veto membuka risiko terlarang (`12 K`). | Hapus `MinFillRatio` → gunakan `ACCEPT` (ikat kepemilikan sejak fill pertama `PROTECTION_PENDING`, pasang SL/TP pada volume terisi, batalkan/rekonsiliasi sisa). Jadikan **`VIRTUAL` pending sebagai default utama** (melewati seluruh gate tepat saat harga Ask/Bid tersentuh dan mengirim `MARKET` sinkron). `Fallback = CANCEL` default (`MARKET` fallback hanya untuk expiry waktu alami, 0 fill, terminal terkonfirmasi, sinyal masih valid, 0 veto). |
| **8** | **News, Session, Rollover & Weekend** | (a) Filter News berbasis *profit currency* gagal untuk indeks/komoditas seperti `NAS100` (`USD`), `JP225` (`JPY` + `USD`), `XAUUSD` (`27 K`); (b) Jeda harian (market break) salah memicu Weekend Close (`26 M`); (c) `PROFIT_ONLY` ambigu (`28 M`). | Peta mata uang News per simbol (eksplisit/terverifikasi), gabungkan jendela `HIGH ±30m` yang beririsan; kalender kosong saat filter ON = `BLOCK` (tanpa bypass klik/ACK). Pisahkan *daily trade break* dari *Weekend Closure* (`MinClosureHours`). `PROFIT_ONLY` dievaluasi satu kali saat keluar union sesi per posisi managed yang net-positif setelah estimasi biaya. |
| **9** | **Recovery & Persistence** | (a) Konflik antara `A2` kemarin (`DISARMED` selalu saat restart) vs `Q44/Q58-B` (`PROTECTION` & `AUTO_RESUME`); (b) Crash pada state `PERSISTED` belum tentu belum terkirim (`09 K`); (c) Dua slot korup tidak bisa membuktikan peak/pemilik (`24 K`). | Semua intent non-terminal saat startup wajib masuk `RECONCILING` (tanpa re-submit). Dua slot A/B rusak → karantina posisi meragukan + blokir entry global (`HALT`). Untuk mode startup (`FORCE_DISARMED` vs `AUTO_RESUME` terbatas), dikunci lewat keputusan final **Q-F3** di §6; dalam semua opsi, startup **dilarang keras menaikkan wewenang** di atas state sebelum restart. |
| **10** | **Dashboard Analytics** | (a) Filter simbol/periode di UI dapat menyembunyikan drawdown akun nyata (`32 M`); (b) Partial close dihitung sebagai banyak trade kemenangan kecil; (c) Mockup lama masih memuat label `Lock x/3` dan tombol `Entire Account`. | Pisahkan **Kurva Akun Mentah** (Balance, Equity, Active Floor, Headroom, tanda Deposit/Withdraw) dari **Statistik Strategi Terfilter**. Agregasi trade berbasis `POSITION_IDENTIFIER` induk (partial close bukan trade baru). Hapus label `x/3` dan keluarkan `Close Entire Account` dari kontrol normal V1. |
| **11** | **Research & Optimization Pipeline** | (a) Mengaktifkan Trailing wajib (`Q50`) di `B0` tanpa kontrol diagnostik dapat menyamarkan PIN tanpa edge; (b) Memilih `LIMIT` dari MAE trade `MARKET` pemenang membiaskan seleksi (`33 M`); (c) Membuka `G7` di Fase 1 mencemari holdout (`34 K`). | Rekam **seluruh populasi peluang sinyal** (termasuk pending yang tidak terisi) dan bandingkan expectancy **per peluang**, bukan per fill saja. Jalankan `B0_diag` (SL/TP murni) berdampingan dengan `B0/B1` (dengan trailing `Q50`) di data dev (`G0–G6`). Uji *prefix-invariance* wajib. Buka **`G7` satu kali saja** pada konfigurasi final beku pasca-ablation. |
| **12** | **Hierarki Konfigurasi** |Lima sumber override bersaing pada batas akun/basket menyebabkan aturan longgar menimpa batas induk. | Kunci **2 kategori scope**: (1) **Account/Global-Only** (Mode, Guard `PROP/PORTFOLIO`, Basket global, `MaxPosTotal`, News global); (2) **Inheritable `Global → Cluster → Symbol`** (Lot/Risk%, ATR/SL/TP/Trail, Pending mode, Sesi simbol) dengan aturan keras `effective_cap = min(parent_cap, child_cap)` dan kosong = warisi (`0` / `OFF` eksplisit). |

---

## 4. Pemisahan Parameter Strategi vs Mekanisme Internal vs Dihapus

### 4A. Dihapus Permanen (18 Parameter Usang / Redundan)
- **Basket Ladder Lama (12):** `Lock_A1..A5`, `Lock_P1..P5`, `BasketCostBuffer`, `FreezeAfterStep1` (diganti 4 parameter `CalcLockFloor` + `AllowEntryOnLock`).
- **PIN & Eksekusi Lama (4):** `PinRole` pada `E1..E3` (diganti 5 slot tetap), `MinFillRatio` (diganti `ACCEPT` + proteksi langsung), `AcknowledgeNoCalendar` sebagai pembuka blokir (kini murni pembungkam alarm UI), ketergantungan path file PIN unggahan manual pada fase desain.
- **Sesi Lama (2):** `CustomWindow` terpisah dan `SessionCombination` (`AND/OR` antar-sesi — diganti union otomatis atas sesi `Sydney/Tokyo/London/NY` yang diaktifkan, masing-masing bisa `AUTO` atau `CUSTOM`).

### 4B. Dijadikan Invarian Mekanisme Internal (12 Aturan — Tanpa Toggle User)
Pengguna tidak diberi sakelar untuk melemahkan mekanisme keselamatan berikut:
1. `StrictAndCombinator` (Level-1 MTF & Level-2 `E1–E3` selalu `AND` ketat; tanpa degradasi mask otomatis).
2. `SeqlockFiniteRead` (baca `seq_begin == seq_end` genap, tolak `NaN`/`Inf`/warmup).
3. `CausalClosedBarOnly` (`shift >= 1` terikat waktu seri `<= T`; grace terbatas tanpa kompromi proteksi).
4. `SerialAmbiguousDispatch` (tahan submit entry baru selama ada request `PERSISTED/SUBMITTED/UNKNOWN/RECONCILING` yang belum mencapai `WORKING` atau terminal).
5. `ImmediateFillOwnership` (`POSITION_IDENTIFIER` dicatat pada `PROTECTION_PENDING` sejak fill pertama sebelum `ACTIVE`).
6. `PartialFillAcceptAndProtect` (lindungi volume terisi, batalkan/rekonsiliasi sisa sesuai izin, jangan kejar selisih lot).
7. `MonotonicSLOnly` (SL individual tidak pernah bergeser memperbesar risiko; `Initial_R` dibekukan saat fill).
8. `StrictFloorVolumeRounding` (pembulatan lot selalu `floor` ke `volume_step`, tidak pernah dinaikkan ke `min_lot` jika melanggar cap).
9. `IntervalUnionNormalization` (interval sesi dan blokir news yang beririsan/bersentuhan selalu digabung `[start, end)`).
10. `DealTicketDeduplication` (`CYCLE_NET` dan guard hanya membukukan tiap `DEAL_TICKET` satu kali).
11. `BoundedStartupAuthority` (restart tidak pernah menaikkan mode wewenang di atas state tersimpan).
12. `HedgingDemoLockV1` (tolak akun netting di `OnInit`; `AllowLive = false` dikunci untuk seluruh cakupan V1 sesuai `D04`).

### 4C. Katalog Parameter Strategi Final yang Dipertahankan (Bersih & Terstruktur)
- **Account-Only (Global, tidak diwariskan):** `StartupPolicy`, `GuardProfile` (`PORTFOLIO | PROP`), `DailyLossLimit`, `WeeklyLossLimit`, `MaxDrawdownLimit`, `PropCapAtInitialBalance`, `MinMarginBuffer`, `MaxPosTotal`, `BasketSL` (wajib), `BasketTPMode/Value`, `BasketLockMode` (`OFF | FIXED | STEP | CONTINUOUS`), `BasketLock_A / P / StepOrDist`, `AllowEntryOnLock`, `ProfitCooldownMin`, `LossCooldownMode/Min`, `LossStreakGuard`, `FastLoopMs` (kalibrasi teknis), `DashboardLayout`.
- **Per-PIN Slot (`E1, E2, E3, R1, X1`):** `Enabled`, `ProviderPath/ID`, shared `IndicatorParams`, `ExitVeto` (khusus `X1`), serta untuk `k = 1..3`: `TF[k]`, `ValidityMode[k]` (`PERSISTENT | MAX_AGE | CROSS_ONLY`), `MaxAgeBars[k]`.
- **Inheritable (`Global → Cluster → Symbol`):** `SymbolEnabled`, `ClusterGroup`, `MaxPosPerCluster`, `MaxPosPerSymbol`, `ScaleInPolicy` (`PROTECTED` default, disembunyikan bila `MaxPosPerSymbol == 1`), `DirectionMode`, `OppositeSignalAction` (`IGNORE | CLOSE_ONLY | CLOSE_AND_REVERSE`), `OrderType` (`MARKET | LIMIT | STOP`), `PendingMode` (`VIRTUAL | BROKER`), `PendingOffset`, `PendingExpiryType/Value`, `PendingExpiryFallback` (`CANCEL` default), `GapAction` (`REJECT` default), `SizingMode` (`RISK_PERCENT | FIXED`), `RiskValue`, `SLStressMult`, `MaxOpenSLRiskPct`, `MaxSpreadATR`, `ATR_TF`, `ATR_Period`, `SL_ATR_Mult`, `TP_ATR_Mult`, `TP_MgmtMode` (`FIXED | EXTEND | DYNAMIC`), `BE_Anchor/Trigger/Offset`, `TrailEvalMode` (`HYBRID | BAR | TICK`), `TrailMode` (`STEP | CONTINUOUS | FIXED`), `Trail_A / P / StepOrDist`, `ScheduleMode` (`ALL | SESSION`), `Sessions` (`Sydney/Tokyo/London/NY` auto/custom), `SessionEndAction` (`MANAGE | CLOSE | PROFIT_ONLY`), `NewsFilterHigh` (`ON/OFF`, `±30m`, `CurrencyTags`), `RolloverAction` (`±90m`), `WeekendAction` (`±90m`).

---

## 5. Penyederhanaan State Machine Terpadu

### 5A. Unified Intent State Machine (Menyatukan Market, Virtual/Broker Pending, Close & Reversal)
Daripada memelihara tiga state machine terpisah untuk Market Order, Pending Order, dan Reversal, ketiganya disatukan ke dalam satu siklus `Intent` dengan dua tahap pemicu awal (`VIRTUAL_WAITING` untuk pending virtual, `BROKER_WORKING` untuk pending broker) dan ikatan `parent_reversal_id` opsional:

~~~mermaid
stateDiagram-v2
    [*] --> CREATED : Opportunity Eligible & Budget Reserved
    CREATED --> VIRTUAL_WAITING : Pending VIRTUAL (No Broker Request Yet)
    CREATED --> PERSISTED : Market / Close / Modify / Broker Pending

    VIRTUAL_WAITING --> PERSISTED : Ask/Bid Touched & All Gates Re-Verified PASS
    VIRTUAL_WAITING --> CANCELLED : Expired / Signal Lost / Veto / Guard / Reload

    PERSISTED --> SUBMITTED : Sync OrderSend Dispatched
    PERSISTED --> RECONCILING : Startup Recovery Found Unfinished Intent

    SUBMITTED --> BROKER_WORKING : Broker Pending Confirmed Accepted
    SUBMITTED --> PROTECTION_PENDING : Market Fill / Partial Fill Confirmed (Bind Ownership)
    SUBMITTED --> REJECTED : Definite Zero-Effect Broker Reject
    SUBMITTED --> RECONCILING : Timeout / Disconnect / Ambiguous Retcode

    BROKER_WORKING --> PROTECTION_PENDING : First Fill / Partial Fill Arrives
    BROKER_WORKING --> CANCEL_PENDING : Expiry / Veto / News / Basket CLOSING
    CANCEL_PENDING --> RECONCILING : Verify Cancel vs Late Fill Race

    RECONCILING --> PROTECTION_PENDING : Fill Found on Broker
    RECONCILING --> BROKER_WORKING : Working Order Found on Broker
    RECONCILING --> CANCELLED : Confirmed Zero Order & Zero Deal After Window
    RECONCILING --> FAILED_HALT : Unresolved After N Attempts -> HALT

    PROTECTION_PENDING --> ACTIVE : Server SL/TP Verified & Residual Handled
    PROTECTION_PENDING --> EMERGENCY_CLOSING : Server SL/TP Placement Failed
    EMERGENCY_CLOSING --> CLOSED : Forced Risk-Reduction Confirmed
    EMERGENCY_CLOSING --> FAILED_HALT : Forced Close Failed -> HALT

    ACTIVE --> CLOSING_TARGET : Guard / Basket / SL-TP / Manual / X1 / Opposite
    CLOSING_TARGET --> CLOSED : Position Volume Reconciled 0 & Deals Logged

    REJECTED --> [*] : Release Reservation (Optional 1x Definite Retry Attempt)
    CANCELLED --> [*] : Release Reservation (1x Market Fallback ONLY on Pure Time Expiry)
    CLOSED --> [*] : If Close-Leg of Reversal & Valid -> Spawn ReverseOpen Intent
~~~

### 5B. Unified Global Basket Cycle State Machine

~~~mermaid
stateDiagram-v2
    [*] --> IDLE_READY
    IDLE_READY --> ACTIVE_CYCLE : First Managed Fill Confirmed (Freeze Cycle Balance Anchor)

    ACTIVE_CYCLE --> ACTIVE_LOCKED : Peak H >= Activation A (Floor Monotonic Up)
    ACTIVE_CYCLE --> CLOSING_LATCHED : Basket SL / Basket TP / Guard / Weekend Close
    ACTIVE_CYCLE --> DRAINING_FLAT : Natural Last Position Closed (SL/TP/X1/Opposite)

    ACTIVE_LOCKED --> ACTIVE_LOCKED : Higher Peak Raises Floor (AllowEntryOnLock Stress-Checked)
    ACTIVE_LOCKED --> CLOSING_LATCHED : CYCLE_NET <= Active Floor / Basket TP / Guard
    ACTIVE_LOCKED --> DRAINING_FLAT : Natural Last Position Closed

    CLOSING_LATCHED --> DRAINING_FLAT : Cancel All Managed Pendings & Close All Managed Pos
    DRAINING_FLAT --> COOLDOWN_GATE : Positions==0 & WorkingOrders==0 & Intents==0 & Deals Final

    COOLDOWN_GATE --> IDLE_READY : Max(ProfitCooldown, LossCooldown, NextDay) Elapsed
~~~

---

## 6. Lima Keputusan Final Pemilik untuk Menutup P1 → Masuk Finalisasi PRD (`Q-F1..Q-F5`)

Kelima keputusan ini menggabungkan dan menutup seluruh sisa pertanyaan dari [p1_design_review_update.md](file:///C:/Users/Administrator/.gemini/antigravity/brain/389b4fb3-5533-4402-9755-14d81188f9b4/p1_design_review_update.md) (`Q-U1..Q-U5`) sekaligus 4 keputusan batas `Q58` (`A, B, C, D`):

1. **`Q-F1` (5 Slot PIN Peran Tetap & Kontrak 25 Buffer):** Setujui penguncian **5 slot peran tetap** (`E1–E3` selalu Directional AND, `R1` Regime Permission default `OFF`, `X1` Exit + `ExitVeto` default `OFF` — menghapus parameter `PinRole` di `E1–E3`) dan pemangkasan kontrak buffer dari 27 menjadi **25 buffer** (menghapus `composite_origin_hash_lo/hi` yang redundan)? *(Rekomendasi: **YA**).*
2. **`Q-F2` (Kebijakan Pending Order `VIRTUAL` vs `BROKER` & Fallback — Keputusan A):** Setujui `VIRTUAL` pending sebagai default utama (evaluasi seluruh gate tepat saat trigger), batasi `BROKER` pending hanya bagi profil yang secara eksplisit menerima risiko *late-fill* saat blokir (dengan auto-cancel pra-jadwal + proteksi instan bila *late-fill* terjadi), dan kunci `PendingExpiryFallback = CANCEL` sebagai default (`MARKET` fallback hanya diizinkan 1x pada expiry waktu alami 0-fill tanpa veto)? *(Rekomendasi: **YA**).*
3. **`Q-F3` (Kewenangan Startup Pasca-Restart — Rekonsiliasi `A2` vs `Q44/Q58-B`):** Pilih satu kebijakan startup normatif untuk PRD:
   - **Opsi 1 (Rekomendasi `Q58-B`, fleksibel & aman):** `StartupPolicy` bertingkat (`FORCE_DISARMED` sebagai default rilis; opsi `PROTECT_ONLY` dan `AUTO_RESUME` bertindak ketat sebagai **batas atas** yang hanya memulihkan wewenang demo sebelumnya pada `account + server + instance_id + profile_hash` yang sama sesudah rekonsiliasi bersih, tidak pernah menaikkan mode).
   - **Opsi 2 (Keputusan `A2` sebelumnya, paling ketat):** Tanpa mode `PROTECTION` dan tanpa `AUTO_RESUME` — setiap restart selalu memaksa `DISARMED` (0 order) + alarm, dan operator mengaktifkan `ARMED + PAUSED` secara manual.
4. **`Q-F4` (Unifikasi Rumus Proteksi `STEP/CONTINUOUS`, Scope Global & Close/Reversal Ambigu — Rekonsiliasi `Q-U1/Q-U2` & `Q58-C/D`):** Setujui (a) penggantian tangga kaku 3/5-step dengan rumus tunggal `LockMode ∈ {OFF, FIXED, STEP, CONTINUOUS}` (`floor = P + floor((H-A)/S)*S`, satu basket global, satu guard akun `PROP/PORTFOLIO`, warisan `Global → Cluster → Symbol` yang tidak pernah melonggarkan cap induk); (b) pada penutupan ambigu, aturan paling ketat menang (realized net negatif tetap dihitung *loss policy/streak* walau pemicu awal profit lock, dan pemicu Basket SL tetap menjalankan *loss policy* walau net akhir positif); serta (c) pada `CLOSE_AND_REVERSE` ketika entry terblokir (`LOCK_ACTIVE`/spread/news), tetap eksekusi **close-leg** lalu batalkan hanya reverse open? *(Rekomendasi: **YA**).*
5. **`Q-F5` (Baseline Riset `B0/B1`, Freshness Sesi Simbol & `G7` — Rekonsiliasi `Q-U3..Q-U5`):** Setujui (a) di riset Python Fase 1, `B0/B1` operasional menyertakan trailing wajib `Q50` **didampingi** kontrol diagnostik sinyal murni (`B0_diag` SL/TP tanpa trailing) serta denominator peluang penuh untuk perbandingan `LIMIT/STOP` vs `MARKET`, sebelum ablation dan **1x pembukaan `G7`** pada konfigurasi final; dan (b) freshness lintas sesi/Senin memakai **kalender sesi broker simbol** (bar penutupan sesi terakhir sebelum break tetap sah untuk HTF seperti `M30/H4/D1` selama belum ada jadwal penutupan bar baru yang terlewat dan kuotasi live aktif)? *(Rekomendasi: **YA**).*
```
</content>
</page>
---

## EAX — Audit Penyederhanaan Q1–Q57.md

Source: https://app.notion.com/p/445fe767ef7a81c692d1d80ffb5b11b6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81c692d1d80ffb5b11b6 as of 2026-12-29T05:33:55.176Z:
<page url="https://app.notion.com/p/445fe767ef7a81c692d1d80ffb5b11b6">
<ancestor-path></ancestor-path>
<properties>
{"title":"EAX — Audit Penyederhanaan Q1–[Q57.md](http://Q57.md)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Referensi historis · HOLD

```txt
# EAX — Audit Penyederhanaan Q1–Q57

Audit kedua atas Q58 · 29 Desember 2026 · **NOT READY / DISARMED**. PRD, repo, dan spec tidak diubah. Semua isi adalah usulan.

## 1. Putusan

**Q58 benar dalam arah, tetapi belum menyederhanakan.** Ia merapikan dan memperketat aturan, namun yang dipangkas hampir hanya hal yang sudah digantikan. Penyederhanaan nyata datang dari **mempersempit lingkup V1**. Spesifikasi produksi belum layak dibekukan.

## 2. Yang saya verifikasi

| Butir | Status |
| --- | --- |
| Handoff v1.3 dan Spec v2.1 yang dikutip sama byte demi byte dengan ekspor saya (hash blob `946f66bc`, `7b00cc26`) | VERIFIED |
| Skrip oracle di lampiran dijalankan ulang: 36 PASS | VERIFIED |
| 14 dari 36 tes itu hanya menghitung konstanta, tidak memanggil aturan apa pun. Sisanya menguji fungsi yang ditulis di skrip itu sendiri, bukan kode produk | VERIFIED |
| HTML dan Markdown sama isinya, selain beberapa kata | VERIFIED |
| File repo lain dan penomoran baris di luar dua spec itu (repo tidak dapat saya akses) | NOT VERIFIED |
| Perilaku PIN, eksekusi, dan recovery | NOT VERIFIED |

## 3. Arsitektur final yang diusulkan

~~~text
PROVIDER PIN      indikator -> arah, status, waktu, identitas
      |
READER + KEPUTUSAN  konsensus E1-E3, veto X1 dan regime
      |
GERBANG RISIKO    boleh tambah risiko? berapa lot?
      |
EKSEKUTOR + PROTEKSI  satu antrean, satu ledger, konfirmasi broker

Dashboard dan jurnal hanya membaca state.
~~~

Dua aturan yang menggantikan banyak state:

~~~text
BOLEH_TAMBAH  = mode == ARMED dan BLOKIR kosong dan risiko lolos
BOLEH_KURANGI = mode di {PROTECT, ARMED} dan kepemilikan terbukti
~~~

| State | Nilai |
| --- | --- |
| Mode | DISARMED, SHADOW, PROTECT, ARMED |
| BLOKIR | kumpulan alasan: stale, sesi, weekend, guard, cooldown, pause, halt. `halt` menetap sampai dibuka manual |
| Siklus basket | FLAT, OPEN, CLOSING |
| Intent | NEW, RECONCILING, DONE |

PAUSED dan HALT tidak lagi menjadi state terpisah. Keduanya adalah alasan blokir.

## 4. Lingkup V1

| Area | Masuk V1 | Ditunda | Efek pada temuan Q58 |
| --- | --- | --- | --- |
| Order | MARKET | LIMIT, STOP, virtual, broker, expiry, fallback | 11, 12, 13, 33 dan Keputusan A tidak berlaku; 10 mengecil |
| Posisi per simbol | Maksimum 1 | Posisi tambahan, PROTECTED | Definisi PROTECTED tidak lagi memblokir V1 |
| Exit sinyal | X1 menutup | Buka posisi balik otomatis | 08 mengecil |
| TP individual | Tetap, wajib | EXTEND, DYNAMIC | 17 mengecil |
| Trail individual | STEP, evaluasi HYBRID | CONTINUOUS, TICK, BAR | 18 mengecil |
| Basket | SL wajib, lock STEP atau OFF | TP, FIXED, CONTINUOUS | Kombinasi TP dan lock hilang |
| Filter | Sesi, weekend, rollover, spread | News, PROFIT\_ONLY | 27 dan 28 tidak berlaku |
| Dashboard | MAIN, PINS, RISK, SYSTEM; FULL dan HIDDEN | STATS, mode tampilan dan tema lain | 32 mengecil |
| Account Guard | PERSONAL, PROP, PORTFOLIO dengan satu mesin, beda parameter | Mandat khusus PORTFOLIO | Tanpa cabang kode |

Ditunda bukan dihapus. Tiap modul masuk kembali lewat tiket sendiri, setelah inti lulus.

## 5. Parameter

**Dilihat pengguna:**

- Per slot: file, TF1–TF3 dan on/off, window, parameter indikator.
- Ukuran: persen risiko atau lot tetap, maksimum posisi total.
- Proteksi: SL (ATR), TP (R), trail A, P, S (R), basket SL, basket lock A, P, S atau OFF.
- Akun: profil, batas harian, batas DD, tipe DD, reference, waktu reset.
- Jadwal: sesi, weekend, rollover, batas spread.

**Internal, tanpa sakelar:** serialisasi submit, AND ketat, reservasi risiko, retry, dedup, penanganan partial fill, validasi angka, penggabungan interval sesi.

Aturan warisan cukup Global lalu Simbol. Level cluster ditambahkan hanya jika ada kebutuhan terukur.

## 6. Konflik dan cacat yang perlu ditutup

### 6.1 Restart

Handoff v1.3 menetapkan restart **selalu DISARMED**, sedangkan AUTO\_RESUME muncul di keputusan yang lebih baru. Ada cacat di keduanya: SL dan TP tersimpan di server, tetapi **basket SL dan trail tidak**. Jika DISARMED, keduanya mati sampai Anda ARM.

Usul: hapus AUTO\_RESUME. Setelah restart masuk **PROTECT** bila akun, instance, dan state terbukti; jika tidak, DISARMED dengan alarm. ARMED selalu manual. Ini mengubah v1.3.

### 6.2 Kontrak buffer

Q58 menghitung 27 buffer. Usul: keputusan hanya membaca sekitar 7, yaitu DIRECTION, STATUS, ORIGIN\_TIME, CUTOFF\_TIME, PROVIDER\_ID, VERSION, CONFIG\_HASH. Detail per TF menjadi diagnostik opsional yang tidak dipakai keputusan. Agregasi MTF tetap di dalam PIN.

### 6.3 Risiko PIN yang belum terjawab

- Target custom pada One-PIN bisa tidak terkirim ke tester agent (temuan 07). Ini risiko terbesar.
- Parameter yang bergeser urutan bisa lolos tanpa error. Tambahkan tes: geser satu parameter dengan sengaja, CONFIG\_HASH harus menolaknya.
- ExitVeto dan regime harus diuji dalam keadaan OFF tanpa file.

### 6.4 Register keputusan

Penomoran Q ganda dan register Q1–Q45 tidak lengkap. Jangan memakai nomor Q sebagai identitas. Pakai nama stabil seperti `PIN.Validity`, `Basket.Lock`, `Startup.Mode`, dengan satu baris keputusan berlaku per nama.

## 7. Keputusan Anda

| ID | Usulan | Jika ditolak |
| --- | --- | --- |
| K1 | Lingkup V1 seperti bagian 4 | Semua temuan terkait pending, news, dan opsi lanjutan harus selesai sebelum freeze |
| K2 | Restart masuk PROTECT, tanpa AUTO\_RESUME | Tetap DISARMED: basket SL mati sampai ARM manual |
| K3 | Kontrak sekitar 7 buffer | Perlu aturan baca konsisten untuk 27 buffer |
| K4 | Terima Keputusan C dan D dari Q58 | Scope basket dan klasifikasi rugi tetap ambigu |

Keputusan A pada Q58 hanya perlu dijawab jika pending order masuk V1.

## 8. Urutan bukti

| Langkah | Isi | Lulus bila |
| --- | --- | --- |
| 1 | Register keputusan dengan nama stabil | Satu nilai berlaku per nama |
| 2 | Prototipe slot PIN, tanpa order | Ganti PIN tanpa recompile, jalan di tester, parameter geser tertolak |
| 3 | MTF tiga TF, tanpa order | Tidak ada data masa depan atau entry susulan |
| 4 | Uji edge satu simbol, satu PIN | Ada expectancy positif setelah biaya |
| 5 | Risiko, proteksi, recovery di simulator | Tidak ada order ganda atau eksposur tak terhitung |
| 6 | Tester lalu demo, dengan izin terpisah | Semua gate lulus |

PRD difinalkan setelah K1–K4 dijawab dan langkah 2 lulus.
```
</content>
</page>
---

## p1_design_review_update.md

Source: https://app.notion.com/p/445fe767ef7a81e89dc4f208f443ad08

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81e89dc4f208f443ad08 as of 2026-12-29T05:33:55.181Z:
<page url="https://app.notion.com/p/445fe767ef7a81e89dc4f208f443ad08">
<ancestor-path></ancestor-path>
<properties>
{"title":"p1\\_design\\_review\\_[update.md](http://update.md)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Referensi historis · HOLD

```txt
# P1 Critical Design Review — Independent Signal Lifecycle, Async MTF Alignment & Automatic Reversal

**Tanggal:** 28 Desember 2026 · **Status:** `SPEC FREEZE ON HOLD` · `DEVELOPMENT HOLD` · `NOT READY / DISARMED`  
**Basis Repo:** `main` @ `b9b732e` ([HANDOFF-v1.3.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/HANDOFF-v1.3.md), [SPEC-v2.1.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/SPEC-v2.1.md), [DECISIONS.md](file:///c:/EAX/eax-adaptive-mt5/docs/DECISIONS.md)) — **belum ada perubahan file repo, belum ada kode produksi, belum ada eksekusi Ticket 002, belum ada klaim runtime VERIFIED.**

> [!WARNING]
> **Kontradiksi Kritis Terdeteksi (Section 7 vs Handoff v1.3 & A3):** Permintaan pembaruan ini mencantumkan **`Global Basket Profit Lock tepat 3 step`**, sedangkan [HANDOFF-v1.3.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/HANDOFF-v1.3.md#L172-L175) dan jawaban `A3` sebelumnya memakai **5 step (`A1..A5`, `P1..P5`)**. Seluruh rancangan di bawah memodelkan aturan 3-step (`A1 < A2 < A3`, `0 <= P1 <= P2 <= P3`, `Fi = Pi < Ai`, default `OFF` sampai lolos ablation) dan menandainya sebagai **Keputusan Owner Q-U1** untuk konfirmasi eksplisit sebelum *spec freeze*.

---

## 1. Revised Architecture

Arsitektur memisahkan secara tegas enam tahap sinyal (**Calculation → Interpretation → Validity → Freshness → Consumption → Health**), memisahkan Level-1 MTF AND (di dalam PIN) dari Level-2 Multi-PIN AND (di dalam Dashboard EA), dan menempatkan seluruh eksekusi, arbitrase konflik, serta koordinasi dua-intent reversal di bawah otoritas tunggal Dashboard EA.

~~~mermaid
flowchart TD
    subgraph PINS["Standalone MQL5 PIN Providers (M1 Transport Candidate)"]
        direction TB
        E1["PIN E1 ENTRY - Shared Params, 3 Independent TF Slots"]
        E2["PIN E2 ENTRY - Shared Params, 3 Independent TF Slots"]
        E3["PIN E3 ENTRY - Shared Params, 3 Independent TF Slots"]
        X1["PIN X1 EXIT Optional - Default OFF, 3 TF Slots"]
    end

    subgraph PIN_INTERNALS["Inside Each PIN Provider (Pure, Stateless)"]
        direction LR
        S1["1. Indicator Calc"] --> S2["2. Raw Interpretation"]
        S2 --> S3["3. Per-Slot Validity: PERSISTENT / MAX_AGE / CROSS_ONLY"]
        S3 --> S4["4. Per-Slot Causal Freshness and Health"]
        S4 --> S5["Level-1 AND Across Enabled TF Slots"]
    end

    subgraph EA["Dashboard EA (Single-Threaded Native MQL5)"]
        R["Generic PIN Reader with Seqlock Read"]
        V["6. Contract, Fingerprint and Health Validator"]
        L2["Level-2 ENTRY AND Evaluator (E1-E3 Profile Mask)"]
        XE["EXIT Evaluator (X1 Optional)"]
        LED["5. Durable Signal Ledger (Consumption and Generation)"]
        ARB["Conflict Arbitrator (Strict Priority Stack)"]
        REV["Reversal Coordinator (2-Intent: Close then ReverseOpen)"]
        RISK["Risk, Budget and In-Flight Global Lock"]
        Q["Single Idempotent Command Queue"]
        EXEC["Sync Execution Engine (FOK/IOC Only in V1)"]
        PROT["Protection and Guards (Account, Basket 3-Step Lock, SL/TP)"]
        REC["Broker Reconciliation (Source of Truth)"]
        PERS["A/B CRC Persistence (State, Intents, Ledger, Reversal)"]
        UI["Thin Dashboard Cockpit (Read Snapshot + Queue Cmd)"]
    end

    PINS --> R
    R --> V
    V --> L2
    V --> XE
    L2 --> LED
    XE --> ARB
    LED --> ARB
    PROT --> ARB
    UI --> ARB
    ARB --> REV
    ARB --> RISK
    REV --> RISK
    REV --> Q
    RISK --> Q
    Q --> EXEC
    EXEC --> MT5["MT5 Broker (Positions, Orders, Deals)"]
    MT5 --> REC
    REC --> PROT
    REC --> REV
    REC --> PERS
    REC --> UI
~~~

### Pemisahan 6 Lapisan Sinyal & Batas Tanggung Jawab

| Lapisan | Pemilik | Tanggung Jawab Eksplisit | Larangan Keras |
|---|---|---|---|
| **1. Indicator Calculation** | PIN Provider | Menghitung buffer numerik indikator pada bar tertutup (`shift >= 1`) tiap `TF_k` menggunakan parameter bersama PIN | Dilarang membaca bar berjalan (`shift = 0`) untuk sinyal |
| **2. Signal Interpretation** | PIN Provider | Memetakan nilai mentah bar tertutup `b` ke `raw_dir(b) ∈ {BUY, SELL, NONE}` (aturan interpretasi bersama di dalam satu PIN) | Dilarang mengonversi error/`NaN`/`Inf` menjadi `NONE` |
| **3. Signal Validity** | PIN Provider (per TF slot) | Menerapkan `SignalValidityMode` per slot (`PERSISTENT_STATE`, `MAX_AGE_BARS(N)`, `CROSS_ONLY`) memakai indeks bar `TF_k` sendiri | `PERIOD_M1` transport dilarang dipakai menghitung umur sinyal |
| **4. Signal Freshness** | PIN Provider + EA Reader | Memverifikasi sinkronisasi bar `TF_k`, `BarsCalculated`, batas grace cutoff `T`, bebas gap sesi, dan heartbeat kuotasi | `PERSISTENT_STATE` tidak membebaskan data dari cek freshness |
| **5. Signal Consumption** | Dashboard EA (`Signal Ledger`) | Mencatat `composite_event_id` & `reversal_event_id` yang sudah dipakai (persisten di slot A/B), arming baseline, dan `generation_id` | PIN tidak boleh menyimpan state order/konsumsi EA |
| **6. Signal Health** | PIN Provider + EA Validator | Enum tertutup: `READY`, `NOT_READY`, `STALE`, `INVALID`, `DISABLED_BY_PROFILE`, `PAUSED_RUNTIME` | Kegagalan/pause PIN dilarang menyebabkan degradasi mask otomatis |

### Evaluasi Revisi Q-C (`SignalValidityMode` per TF Slot)
- **Putusan Teknis:** **LAYAK & DIREKOMENDASIKAN.** Mempertahankan sumber indikator, parameter kalkulasi, dan aturan interpretasi buffer yang **sama** di dalam satu PIN mencegah ledakan parameter (*overfitting surface*), sementara mengizinkan `{enabled, timeframe, validity_mode, max_age_bars}` berbeda per slot TF memungkinkan pola MTF asinkron (`M30 Persistent + M10 MaxAge 3 + M3 CrossOnly`) tanpa kompilasi ulang Dashboard EA.
- **Aturan Validasi Profil PIN:**
  1. Minimal 1 slot TF aktif bila PIN `profile_enabled = true`.
  2. Timeframe antar-slot aktif dalam 1 PIN harus unik (duplikat TF ditolak `CONFIG_INVALID`).
  3. `MAX_AGE_BARS` mensyaratkan `max_age_bars >= 1`; `CROSS_ONLY` mengunci `max_age_bars = 1`; `PERSISTENT_STATE` mengunci `max_age_bars = 0` (tanpa expiry usia).

---

## 2. Signal Lifecycle State Machine

Diagram berikut memisahkan **Slot/Composite Validity** dari **EA Consumption & Arming** sehingga `BUY -> NONE -> BUY`, `BUY -> INVALID -> BUY`, dan `SL/TP exit` saat sinyal persisten masih aktif ditangani secara deterministik tanpa *churning*.

~~~mermaid
stateDiagram-v2
    [*] --> UNINITIALIZED : Attach / Reload / Swap PIN
    UNINITIALIZED --> ARMED_BASELINE : All Required Slots READY
    UNINITIALIZED --> DEGRADED_BLOCKED : Any Slot NOT_READY / STALE / INVALID / PAUSED

    ARMED_BASELINE --> IDLE_NONE : Composite Output NONE
    ARMED_BASELINE --> ARMED_BASELINE : Pre-Existing Consensus Holds (No Entry)
    ARMED_BASELINE --> ACTIVE_ELIGIBLE : New Causal Event Origin After Arming
    ARMED_BASELINE --> DEGRADED_BLOCKED : Health Loss or Runtime Pause

    IDLE_NONE --> ACTIVE_ELIGIBLE : Valid Consensus Transition (New composite_event_id)
    IDLE_NONE --> DEGRADED_BLOCKED : Health Loss or Runtime Pause

    ACTIVE_ELIGIBLE --> ACTIVE_ELIGIBLE : Temp Pre-Submit Veto Within Slot Window
    ACTIVE_ELIGIBLE --> CONSUMED_ENTRY : OPEN Intent Reaches PERSISTED
    ACTIVE_ELIGIBLE --> CONSUMED_REVERSAL : Reversal Close Intent Reaches PERSISTED
    ACTIVE_ELIGIBLE --> EXPIRED_OR_BROKEN : Any Slot Expires / Flips / NONE
    ACTIVE_ELIGIBLE --> DEGRADED_BLOCKED : Health Loss / Reload / New Generation

    CONSUMED_ENTRY --> ACTIVE_ELIGIBLE : Newer Causal Origin Tuple (e.g. Fresh M3 Cross)
    CONSUMED_ENTRY --> IDLE_NONE : Consensus Breaks to Valid NONE
    CONSUMED_ENTRY --> ACTIVE_ELIGIBLE : Opposite Valid Consensus Formed
    CONSUMED_ENTRY --> DEGRADED_BLOCKED : Health Loss or Reload

    CONSUMED_REVERSAL --> IDLE_NONE : Consensus Breaks to Valid NONE
    CONSUMED_REVERSAL --> ACTIVE_ELIGIBLE : Newer Causal Origin Tuple or Flip
    CONSUMED_REVERSAL --> DEGRADED_BLOCKED : Health Loss or Reload

    EXPIRED_OR_BROKEN --> IDLE_NONE : Reset Eligible Candidate
    DEGRADED_BLOCKED --> ARMED_BASELINE : Recovery READY (Baseline Only, No Fire)
~~~

### Aturan Identitas Event Anti-Duplikasi & Anti-Churn
- **Identitas per Slot (`slot_event_origin_k`)**:
  - `PERSISTENT_STATE`: `bar_open_time` awal run kondisi saat ini (berubah hanya saat run sempat putus oleh bar valid `NONE` atau arah berlawanan).
  - `MAX_AGE_BARS(N)`: `bar_open_time` bar event pemicu (`raw_dir(b-1) != D && raw_dir(b) == D`, valid untuk `1 <= age_bars <= N`, bar event = bar ke-1; kondisi berulang tidak memperpanjang `N`; event berlawanan langsung menggantikan).
  - `CROSS_ONLY`: `bar_open_time` bar crossing terkonfirmasi (identik `MAX_AGE_BARS(1)`, berlaku tepat 1 periode bar sumber setelah konfirmasi).
- **Identitas Komposit (`composite_event_id`)**:
  `hash(profile_hash, symbol, direction, origin_tuple_all_active_pins_and_tfs)` — **TIDAK** memakai jam loop `observed_at`!
  - Membaca ulang saat konsensus sama bertahan menghasilkan `composite_event_id` identik → tetap `CONSUMED` (tidak ada duplikasi dan tidak ada re-entry sesudah SL/TP bila semua slot persisten belum berubah).
  - Munculnya `CROSS_ONLY` baru di `M3` pada `10:18` saat `M10` (`10:10`) dan `M30` (`09:30`) masih valid mengubah `origin_tuple` → melahirkan `composite_event_id` baru secara sah.
  - `BUY -> INVALID/STALE -> BUY` menaikkan `rearm_epoch` ke `ARMED_BASELINE`: pemulihan kesehatan hanya mengizinkan `composite_event_id` dengan minimal satu `slot_event_origin > recovery_cutoff_time`.

---

## 3. Independent MTF Timing Diagram (Asynchronous Alignment)

Skenario pemilik: **`TF1 = M30 PERSISTENT_STATE`**, **`TF2 = M10 MAX_AGE_BARS(3)`**, **`TF3 = M3 CROSS_ONLY`**. Host transport kandidat: **`PERIOD_M1`** (hanya grid waktu 1-menit kausal, **bukan** penentu umur sinyal).

~~~mermaid
sequenceDiagram
    participant M30 as TF1 M30 Persistent
    participant M10 as TF2 M10 MaxAge 3
    participant M3 as TF3 M3 CrossOnly
    participant PIN as PIN Level-1 AND
    participant EA as Dashboard EA Ledger

    Note over M30,EA: 10:00 — M30 bar [09:30,10:00) closes BUY
    M30->>PIN: Closed [09:30,10:00) BUY (Persistent, origin 09:30)
    M10-->>PIN: Closed [09:50,10:00) NONE
    M3-->>PIN: Closed [09:57,10:00) NONE
    PIN->>EA: 10:00 Snapshot: NONE (M10/M3 not BUY)

    Note over M30,EA: 10:10 — M10 bar [10:00,10:10) closes BUY event (Bar 1/3, valid until 10:40)
    M10->>PIN: Closed [10:00,10:10) BUY (age 1/3, origin 10:00)
    M30-->>PIN: Latest closed still [09:30,10:00) BUY (10:00-10:30 open, unread)
    M3-->>PIN: Latest closed [10:06,10:09) NONE
    PIN->>EA: 10:10 Snapshot: NONE (M3 not BUY)

    Note over M30,EA: 10:12 — M3 bar [10:09,10:12) closes BUY Cross (Bar 1/1, valid until 10:15)
    M3->>PIN: Closed [10:09,10:12) BUY Cross (age 1/1, origin 10:09)
    M10-->>PIN: Latest closed [10:00,10:10) BUY (age 1/3, 10:10-10:20 open)
    M30-->>PIN: Latest closed [09:30,10:00) BUY (Persistent, 10:00-10:30 open)
    PIN->>EA: 10:12 Atomic Snapshot: BUY! (Does NOT wait for 10:30)
    EA->>EA: Mint composite_event_id (09:30, 10:00, 10:09) -> Consume -> OPEN BUY

    Note over M30,EA: 10:13 & 10:14 — Dashboard re-reads while M3 bar [10:09,10:12) active
    PIN->>EA: Same origin tuple (09:30, 10:00, 10:09) -> Already CONSUMED (No re-entry)

    Note over M30,EA: 10:15 — M3 bar [10:12,10:15) closes without cross
    M3->>PIN: Closed [10:12,10:15) NONE (M3 CrossOnly expired)
    PIN->>EA: 10:15 Snapshot: NONE

    Note over M30,EA: 10:30 — Simultaneous close of M30, M10, and M3!
    M30->>PIN: Wait within grace until M30 [10:00,10:30) finalized
    M10->>PIN: Wait within grace until M10 [10:20,10:30) finalized (age 3/3)
    M3->>PIN: Wait within grace until M3 [10:27,10:30) finalized
    PIN->>EA: Single Atomic 10:30 Snapshot (No mixed pre/post-10:30 bars)

    Note over M30,EA: 10:40 — M10 bar [10:30,10:40) closes (age 4 > 3 -> EXPIRED)
    M10->>PIN: Closed [10:30,10:40) NONE (MaxAge 3 expired)
    PIN->>EA: 10:40 Snapshot: NONE (New M10 event required)
~~~

### Tabel Linimasa Kausal & Umur Bar (M30 / M10 / M3)

| Cutoff Server `T` | `M30` Closed Bar Dipakai | `M10` Closed Bar Dipakai (`MaxAge=3`) | `M3` Closed Bar Dipakai (`CrossOnly`) | Output Level-1 PIN | Aturan Kausalitas |
|---|---|---|---|---|---|
| `10:00` | `[09:30,10:00)` `BUY` | `[09:50,10:00)` `NONE` | `[09:57,10:00)` `NONE` | `NONE` | Semua TF tutup di `10:00` -> snapshot atomik |
| `10:10` | `[09:30,10:00)` `BUY` | `[10:00,10:10)` `BUY` (`1/3`) | `[10:06,10:09)` `NONE` | `NONE` | `M3` `[10:09,10:12)` masih berjalan -> tidak dibaca |
| `10:12` | `[09:30,10:00)` `BUY` | `[10:00,10:10)` `BUY` (`1/3`) | `[10:09,10:12)` `BUY` (`1/1`) | **`BUY` (NEW)** | Evaluasi asinkron valid di `10:12`; tidak tunggu `10:30` |
| `10:14` | `[09:30,10:00)` `BUY` | `[10:00,10:10)` `BUY` (`1/3`) | `[10:09,10:12)` `BUY` (`1/1`) | `BUY` (SAME) | Origin identik -> sudah `CONSUMED`, umur tidak diperpanjang |
| `10:15` | `[09:30,10:00)` `BUY` | `[10:00,10:10)` `BUY` (`1/3`) | `[10:12,10:15)` `NONE` | `NONE` | `M3 CrossOnly` habis tepat setelah 1 periode bar sumber |
| `10:20` | `[09:30,10:00)` `BUY` | `[10:10,10:20)` `BUY` (`2/3`) | `[10:15,10:18)` `NONE` | `NONE` | `M10` berlanjut ke Bar ke-2 dari 3 |
| `10:30` | `[10:00,10:30)` `BUY` | `[10:20,10:30)` `BUY` (`3/3`) | `[10:27,10:30)` `NONE` | `NONE` | 3 TF tutup bersamaan -> **wajib 1 snapshot konsisten** (grace) |
| `10:40` | `[10:00,10:30)` `BUY` | `[10:30,10:40)` `EXPIRED` (`4>3`) | `[10:36,10:39)` `BUY` (`1/1`) | `NONE` | `M10` kadaluwarsa -> butuh event `M10` baru |

---

## 4. Complete Truth Table

### 4A. Level-1 Alignment (3 TF Slots di Dalam Satu PIN)

Setiap slot `TF1..TF3` memiliki 7 status efektif: `{BUY, SELL, NONE_OR_EXPIRED, NOT_READY, STALE, INVALID, DISABLED_BY_PROFILE}`. Total kombinasi: `7^3 = 343`.

| Pola Slot Aktif (mengabaikan `DISABLED_BY_PROFILE`) | Jumlah Kombinasi (`343` total) | Output `pin_health` | Output `pin_direction` | Keterangan |
|---|---:|---|---|---|
| Semua 3 slot `DISABLED_BY_PROFILE` | 1 | `INVALID` (`CONFIG_INVALID`) | `NONE` | PIN aktif wajib punya ≥ 1 slot TF aktif |
| Ada ≥ 1 slot aktif `INVALID` | 127 | `INVALID` | `NONE` | Prioritas kegagalan tertinggi; memblokir entry |
| Tanpa `INVALID`, ada ≥ 1 slot aktif `STALE` | 91 | `STALE` | `NONE` | Data basi/gap/grace lewat; memblokir entry |
| Tanpa `INVALID`/`STALE`, ada ≥ 1 slot aktif `NOT_READY` | 61 | `NOT_READY` | `NONE` | Warmup/history belum siap; memblokir entry |
| Semua slot aktif `READY` dan **semuanya `BUY`** | **7** (1 untuk 3/3) | `READY` | **`BUY`** | Kandidat valid searah (tanpa degradasi mask) |
| Semua slot aktif `READY` dan **semuanya `SELL`** | **7** (1 untuk 3/3) | `READY` | **`SELL`** | Kandidat valid searah (tanpa degradasi mask) |
| Semua slot aktif `READY`, campuran `BUY`/`SELL` (konflik) | 12 | `READY` | `NONE` (`CONFLICT`) | Tidak memblokir posisi aktif; bukan entry/reversal |
| Semua slot aktif `READY`, minimal 1 `NONE_OR_EXPIRED` | 37 | `READY` | `NONE` | Tidak selaras; pertahankan posisi & proteksi |
| **Total** | **343** | — | — | Verifikasi analitik tertutup (penjumlahan = `343`) |

### 4B. Level-2 Alignment, X1 Exit & OppositeSignalAction (Per Simbol)

Asumsi tidak ada trigger prioritas lebih tinggi (`Emergency/Account Guard`, `Basket Protection`, `Individual Protection`, `Manual Close`).

| Status `E1..E3` (Mask Profil) | `X1` EXIT (bila ON) | Posisi Managed di Simbol `S` | `OppositeSignalAction` | Keputusan Final & Prioritas |
|---|---|---|---|---|
| Ada PIN wajib `INVALID`/`STALE`/`NOT_READY`/`PAUSED_RUNTIME` | `NONE` | `FLAT` | Any | **`BLOCK_ENTRY`** (reason sesuai health tertinggi; tanpa fallback) |
| Ada PIN wajib `INVALID`/`STALE`/`NOT_READY`/`PAUSED_RUNTIME` | `EXIT_BUY` | `BUY` | Any | **`X1_CLOSE_BUY`** (`X1` independen dari kesehatan `E1..E3`) |
| `ALL BUY` (new, unconsumed) | `NONE` | `FLAT` | Any | **`NORMAL_OPEN_BUY`** (lewat 14 gerbang entry + risk) |
| `ALL SELL` (new, unconsumed) | `NONE` | `FLAT` | Any | **`NORMAL_OPEN_SELL`** (lewat 14 gerbang entry + risk) |
| `ALL BUY` (same / consumed) | `NONE` | `FLAT` atau `BUY` | Any | **`NO_ACTION`** (`SIGNAL_CONSUMED`, cegah re-entry/churn) |
| `MIXED` atau `NONE` | `NONE` | `BUY` atau `SELL` | Any | **`HOLD`** (pertahankan posisi & SL/TP/Basket) |
| `ALL SELL` (new) | `NONE` | `BUY` | `IGNORE` | **`HOLD`** (abaikan sinyal berlawanan; keluar lewat SL/TP/Basket/X1) |
| `ALL SELL` (new) | `NONE` | `BUY` | `CLOSE_ONLY` | **`OPPOSITE_CLOSE_BUY`** (1 intent close saja, tanpa reverse) |
| `ALL SELL` (new) | `NONE` | `BUY` | `CLOSE_AND_REVERSE` | **`START_REVERSAL_BUY_TO_SELL`** (2 intent: Close → Reconcile → Revalidate → Open SELL) |
| `ALL BUY` (new) | `NONE` | `SELL` | `CLOSE_AND_REVERSE` | **`START_REVERSAL_SELL_TO_BUY`** (2 intent: Close → Reconcile → Revalidate → Open BUY) |
| `ALL SELL` (new) | **`EXIT_BUY`** (bersamaan!) | `BUY` | `CLOSE_AND_REVERSE` | **`X1_CLOSE_BUY` ONLY — NO REVERSE** (`X1 Exit > Opposite Close`; larangan auto-reverse) |
| `ALL BUY` (new) | **`EXIT_SELL`** (bersamaan!) | `SELL` | `CLOSE_AND_REVERSE` | **`X1_CLOSE_SELL` ONLY — NO REVERSE** (`X1 Exit > Opposite Close`; larangan auto-reverse) |
| Any | `EXIT_BUY` | `SELL` atau `FLAT` | Any | **`NO_ACTION`** (`X1` hanya menutup arah cocok, tidak membuka/membalik) |
| Any | `INVALID`/`STALE`/`UNKNOWN` | `BUY` atau `SELL` | Any | **`NO_X1_ACTION`** (SL/TP/Basket tetap melindungi; alarm UI) |

---

## 5. Reversal State Machine (Two-Intent Atomic Sequence)

`Intent_Close` dan `Intent_ReverseOpen` adalah **dua intent terpisah** yang diikat oleh satu `reversal_event_id` persisten. Reverse Entry **dilarang keras** dikirim sebelum seluruh posisi target terkonfirmasi tertutup di broker, direkonsiliasi, dan lolos revalidasi penuh.

~~~mermaid
stateDiagram-v2
    [*] --> REV_NONE
    REV_NONE --> REV_PENDING_CLOSE : Opposite Consensus Valid, No Higher Priority, Consume Event

    REV_PENDING_CLOSE --> REV_CLOSING : Persist Intent_Close (Seq per Target Pos)
    REV_PENDING_CLOSE --> REV_ABORTED_HIGHER_PRIO : Guard / Basket / X1 / Manual Preempts

    REV_CLOSING --> REV_RECONCILING_CLOSE : OrderSend Close Returned or Timeout
    REV_RECONCILING_CLOSE --> REV_REVALIDATING : All Target Pos Closed, Deals Recorded, No Halt
    REV_RECONCILING_CLOSE --> REV_ABORTED_CLOSE_FAIL : Close Failed / Partial / UNKNOWN / Disconnect -> HALT
    REV_RECONCILING_CLOSE --> REV_ABORTED_RESTART : Restart Detected -> DISARMED (Never Resume Open)

    REV_REVALIDATING --> REV_OPENING : Fresh Snapshot, Alignment Holds, All 14 Gates PASS
    REV_REVALIDATING --> REV_ABORTED_VETOED : Spread / News / Risk / Lock / CycleLimit / AlignLost / Guard

    REV_OPENING --> REV_RECONCILING_OPEN : Persist Intent_ReverseOpen then Sync OrderSend
    REV_RECONCILING_OPEN --> REV_COMPLETED : Fill Confirmed -> PROTECTION_PENDING -> Server SL/TP OK -> ACTIVE
    REV_RECONCILING_OPEN --> REV_ABORTED_OPEN_FAIL : Rejected / Timeout(RECONCILE) / ProtectionFailed(Close)

    REV_ABORTED_HIGHER_PRIO --> REV_NONE : Archive Reversal Record (Event Consumed)
    REV_ABORTED_CLOSE_FAIL --> REV_NONE : Stay HALT Until Operator Clears
    REV_ABORTED_RESTART --> REV_NONE : Stay DISARMED Until Operator Arms
    REV_ABORTED_VETOED --> REV_NONE : Archive Reason (No Blind Retry)
    REV_ABORTED_OPEN_FAIL --> REV_NONE : Reconcile / HALT as Needed (No Duplicate Reverse)
    REV_COMPLETED --> REV_NONE : Archive Reversal Record
~~~

### Aturan Kunci Arbitrase Prioritas
Urutan evaluasi deterministik pada setiap siklus loop cepat dan event:
1. **Emergency / Account Guard** (`DailyLoss`, `WeeklyLoss`, `Drawdown`, `MinMarginLevel`, `STATE_CORRUPT`)
2. **Basket Protection** (`Basket SL`, `Basket TP` bila ON, `Profit Lock 3-step Floor` bila ON)
3. **Individual Protection** (`PROTECTION_PENDING` SL/TP hilang/gagal verifikasi, SL manual dilonggarkan, `PARTIAL_FILL_ABORTED`)
4. **Manual Close** (`Close Symbol`, `Close Managed`, `Close Basket`)
5. **X1 Exit** (`PIN_EXIT`, hanya arah cocok, event baru setelah fill)
6. **Opposite Consensus Close** (`CLOSE_ONLY` atau close-leg dari `CLOSE_AND_REVERSE`)
7. **Reverse Entry** (`Intent_ReverseOpen` pasca-rekonsiliasi & revalidasi penuh)
8. **Normal Entry** (`Intent_Open` pada simbol flat / searah yang diizinkan)

> [!IMPORTANT]
> **Validasi Konfigurasi Saling Eksklusif:** Jika `OppositeSignalAction != IGNORE` dan `AllowOppositeOnSymbol == true`, inisialisasi EA wajib gagal *fail-closed* (`CONFIG_INVALID`), karena memegang posisi managed berlawanan arah secara bersamaan pada satu simbol bertentangan dengan semantik `CLOSE_ONLY` / `CLOSE_AND_REVERSE`.

---

## 6. Conflict and Failure Matrix (Audit 16 Skenario Kritis Section 6)

| # | Skenario Audit (Section 6) | Risiko Jika Tidak Ditutup | Kontrol Desain & Aturan Fail-Closed |
|---|---|---|---|
| **1** | **Persistent signal vs stale data** | Sinyal `PERSISTENT_STATE` tetap mengeluarkan `BUY` saat feed mati, bar hilang, atau sesi beku | Freshness & Health terpisah dari Validity; jika quote basi, `BarsCalculated` kurang, atau bar sesi hilang → `HEALTH_STALE` memblokir entry/reversal (lihat juga **Q-U3** untuk transisi antar-sesi/Senin pagi) |
| **2** | **Cross event vs valid state** | `CROSS_ONLY` dibaca berulang lalu dianggap segar selamanya, atau tidak terbaca saat `TF` lain belum tutup | `CROSS_ONLY` dikunci ke `event_bar_open_time` dengan `age_bars == 1` (habis tepat pada bar berikutnya); pembacaan ulang Dashboard tidak pernah memperpanjang umur |
| **3** | **`BUY -> NONE -> BUY`** | Salah menolak sinyal baru yang sah, atau salah memicu entry tanpa event baru | `NONE` yang **valid (`HEALTH_READY`)** memutus konsensus lama; transisi berikutnya ke `ALL BUY` mencetak `composite_event_id` baru dan boleh dieksekusi bila semua gate lulus |
| **4** | **`BUY -> INVALID -> BUY`** | Gangguan data singkat / reload PIN mengubah kondisi lama menjadi sinyal entry palsu | Setiap transisi ke `INVALID`/`STALE`/`NOT_READY`/`PAUSED_RUNTIME` mereset ke `ARMED_BASELINE` + menaikkan `rearm_epoch`; pemulihan tidak boleh memicu entry sampai ada `slot_event_origin > recovery_cutoff_time` |
| **5** | **Opposite consensus** | Reverse membuka posisi baru saat posisi lama belum tutup, menimbulkan double exposure | `OppositeSignalAction` memaksa 2 intent terpisah (`Intent_Close` → rekonsiliasi 0 posisi target → revalidasi penuh → `Intent_ReverseOpen`) |
| **6** | **Expiry antar-TF non-kelipatan** | `M10 MaxAge 3` dan `M3 CrossOnly` dihitung dengan durasi wall-clock atau `M1`, menyebabkan expiry meleset | Umur setiap slot dihitung memakai delta bar tertutup **timeframe sumbernya sendiri** (`TF_k`), dievaluasi kausal as-of cutoff `T` pada host `M1` |
| **7** | **Event consumption saat reversal** | Sinyal reversal yang sama memicu reversal ganda atau normal entry susulan setelah close selesai | `composite_event_id` ditandai `CONSUMED_REVERSAL` di slot A/B **sebelum** `Intent_Close` dikirim; baik sukses maupun abort, ID tersebut tidak pernah dipakai ulang |
| **8** | **Restart ketika reversal berlangsung** | EA crash sesudah close atau tengah-tengah close lalu auto-open reverse tanpa pengawasan saat restart | Restart selalu boot `DISARMED` (`A2`); rekonsiliasi menyelesaikan status `Intent_Close`; setiap reversal aktif saat restart **wajib di-abort** (`REV_ABORTED_RESTART`) — tidak pernah auto-buka reverse leg |
| **9** | **Reverse ketika basket terkunci (Lock Step ≥ 1)** | Reverse entry menembus aturan *entry freeze* Profit Lock dan membahayakan profit yang sudah dikunci | `Reverse Entry` **wajib diblokir** (`LOCK_ACTIVE`). Untuk close-leg saat Lock aktif, lihat keputusan owner **Q-U2** (rekomendasi: tetap tutup posisi berlawanan demi reduksi risiko, batalkan hanya reverse entry) |
| **10** | **Reverse saat spread / news memblokir entry** | Close tertahan oleh spread lebar (C08), atau reverse entry tetap masuk saat news/spread ekstrem | Close-leg tidak ditahan gerbang entry (C08); `REV_REVALIDATING` menjalankan 14 gerbang penuh → bila spread/news memblokir, `Reverse Entry` langsung `REV_ABORTED_VETOED` tanpa retry buta (lihat **Q-U2**) |
| **11** | **Race condition `X1` vs reversal vs basket close** | Kedua modul mengirim close ganda pada tiket sama, atau reversal membuka posisi baru tepat saat X1/Basket menutup | Satu antrean perintah berprioritas (`Guard > Basket > Individual > Manual > X1 > Opposite Close > Reverse Open > Normal Open`) + global in-flight lock. Jika `X1` atau `Basket` aktif pada simbol/siklus → `Reverse Open` dibatalkan keras |
| **12** | **Re-entry setelah SL/TP saat persistent signal masih searah** | Infinite churning loop setelah kena SL karena semua PIN `PERSISTENT_STATE` tetap `BUY` | `composite_event_id` dikunci pada tuple `slot_event_origin`; sesudah SL/TP, origin yang sama sudah `CONSUMED` → **0 re-entry** sampai ada event kausal baru (mis. cross baru di `M3`, atau transisi `BUY -> valid NONE -> BUY` bila semua slot persisten) |
| **13** | **Reversal menutup posisi terakhir dan mengakhiri satu basket cycle** | Arsip siklus membatalkan reverse leg yang sah, ATAU reverse melanggar `MaxCyclesPerDay` / `CooldownAfterBasketSL` | Setelah `Intent_Close` membuat posisi managed = 0: (1) periksa apakah deal penutupan memicu `Basket SL` atau `Account Guard` → jika ya, **ABORT reverse** & aktifkan cooldown/HALT; (2) arsipkan Cycle `#k` ke `IDLE`; (3) cek `MaxCyclesPerDay` sebelum `Intent_ReverseOpen` membuka Cycle `#k+1` |
| **14** | **Anti-churning & repeated execution** | Whipsaw M3 bolak-balik memakan spread/komisi secara beruntun | Gabungan: konsumsi persisten per `composite_event_id`, larangan retry broker `UNKNOWN`, `MaxCyclesPerDay`, plus parameter opsional baru `MinReversalCooldownSec` & `MaxReversalsPerSymbolPerDay` (nilai ditetapkan owner/riset, default `0=off`, tanpa angka karangan) |
| **15** | **Kesesuaian Strategy Tester, SHADOW & Demo** | Paritas meleset karena `OnTimer` tester, latensi fill demo antara close & reverse, atau M1 CPU overhead | `REV_REVALIDATING` selalu membaca snapshot broker & PIN segar pasca-close di ketiga lingkungan; `SHADOW` menjalankan reversal di ledger virtual terpisah; beban M1 (`20` handle) & paritas bar-by-bar diuji di Ticket `002` (`T1–T4`) |
| **16** | **Dampak ke Edge Dossier, Trial Registry, Ablation & G7** | Penambahan `ValidityMode` per TF dan `OppositeSignalAction` memicu p-hacking diam-diam & mencemari holdout | Setiap kombinasi `(TF, ValidityMode, MaxAge, OppositeSignalAction)` wajib pra-registrasi di SQLite `trial` dan dihitung dalam `DSR`/`PBO`; `G7` tetap tersegel 1x hanya untuk konfigurasi final pasca-ablation Fase 4 (lihat **Q-U5**) |

---

## 7. Data Contract Revision

### 7A. Profile → Standalone PIN Provider (Input Contract)
Parameter indikator tetap **satu set bersama** per PIN (`Q-C`), sementara slot konfigurasi TF bersifat per-slot:

| Kelompok | Field Minimum | Aturan Validasi |
|---|---|---|
| Identitas & Versi | `profile_hash_prefix`, `pin_slot_id` (`E1..E3\|X1`), `contract_ver`, `provider_expected_id`, `provider_expected_ver` | Ketidakcocokan saat `OnInit`/baca → `HEALTH_INVALID` |
| Indikator Bersama (Q-C) | `indicator_params_schema_ver`, parameter indikator bertipe, `price_mode`, `buffer_interp_mode` | Berlaku identik ke ketiga slot TF dalam PIN yang sama |
| Slot `TF_k` (`k = 1..3`) | `tf_enabled[k]`, `tf_enum[k]`, `validity_mode[k]` (`0=PERSISTENT`, `1=MAX_AGE`, `2=CROSS_ONLY`), `max_age_bars[k]` | ≥ 1 slot aktif; `tf_enum` unik; `max_age_bars >= 1` untuk `MAX_AGE`, `1` untuk `CROSS_ONLY` |
| Sinkronisasi & Grace | `grace_ms`, `max_bar_gap_bars`, `warmup_bars`, `cross_session_policy` | Ditetapkan lewat profil/uji teknis, tidak di-hardcode sembarangan |

### 7B. Standalone PIN Provider → Generic EA Reader (Numeric Buffer Contract — Revisi ADR-005)
Jumlah buffer final dibekukan setelah prototipe Ticket `002` (`T1–T3`), namun **semantik minimum & protokol baca atomik (seqlock)** dibekukan sekarang pada host transport kandidat `PERIOD_M1` (dibaca pada bar tertutup `shift = 1`):

| Grup Buffer | Field Semantik Wajib | Tipe / Enum Numerik | Aturan Verifikasi Reader |
|---|---|---|---|
| **Seqlock Guard** | `seq_begin`, `seq_end` | Integer monotonik genap (`> 0`) | Baca `seq_begin` → baca seluruh payload → baca `seq_end`. Tolak (`INVALID`) jika `seq_begin != seq_end` atau ganjil atau `NaN`/`Inf` |
| **Header Identitas** | `contract_ver`, `provider_id`, `provider_ver`, `config_fingerprint` | Kode integer/hash numerik presisi aman `double` (`≤ 53-bit` integer) | Cocokkan terhadap manifest profil; mismatch → `HEALTH_INVALID` |
| **Aggregat Level-1** | `pin_health`, `pin_direction`, `eval_cutoff_time`, `composite_origin_hash_lo/hi`, `pin_reason_code` | Enum tertutup (`HEALTH_*`, `DIR_*`), epoch UTC/server | `pin_direction` hanya berlaku bila `pin_health == HEALTH_READY`; `eval_cutoff_time` harus cocok cutoff evaluasi EA |
| **Diagnostik per Slot `k=1..3`** | `slot_health[k]`, `slot_dir[k]`, `slot_closed_bar_time[k]`, `slot_event_origin_time[k]`, `slot_age_bars[k]` | Enum tertutup, epoch detik, integer `>= 0` | Wajib tersedia untuk audit `Q-E`, komposit `origin_tuple`, dan uji anti-repaint/paritas CSV |

> [!NOTE]
> Total buffer logis di atas adalah `2 (seqlock) + 4 (header) + 5 (aggregat) + 15 (5 × 3 slot)` = **26 buffer numerik** (MT5 mendukung hingga 512 buffer per indikator — jauh di bawah batas platform). Kelayakan performa `CopyBuffer` 26 buffer × 4 PIN × N simbol pada host `M1` akan diukur langsung pada prototipe tanpa order Ticket `002`.

### 7C. Reversal & Persistence A/B Schema Additions
Tambahan wajib pada **Lampiran D** ([HANDOFF-v1.3.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/HANDOFF-v1.3.md#L383-L391)) dan **Lampiran B** (Reason Codes):
- **Persistence A/B (`reversal_state`)**: `reversal_event_id`, `symbol`, `from_dir`, `to_dir`, `source_composite_event_id`, `rev_state`, `target_pos_ids[]`, `close_intent_ids[]`, `open_intent_id`, `created_ts_server`, `generation_id`.
- **Execution Intent Linkage**: Tambah field `parent_reversal_id` (`0` untuk non-reversal), `intent_kind` (`OPEN | CLOSE_PROT | CLOSE_MANUAL | CLOSE_X1 | CLOSE_OPP | OPEN_REVERSE | MODIFY_PROT`).
- **Reason Code Baru (Lampiran B)**: `REV_STARTED`, `REV_CLOSE_ONLY_DONE`, `REV_ABORTED_HIGHER_PRIO`, `REV_ABORTED_CLOSE_FAIL`, `REV_ABORTED_RESTART`, `REV_ABORTED_VETOED`, `REV_ABORTED_OPEN_FAIL`, `REV_COMPLETED`, `REV_COOLDOWN_BLOCKED`, `REV_DAILY_LIMIT`, `OWNERSHIP_UNKNOWN`, `PEAK_UNKNOWN`, `LOCK_3STEP_TRIGGERED`.

---

## 8. Acceptance Test Vectors (Falsifiable)

Seluruh vektor di bawah wajib diimplementasikan sebagai uji referensi Python + skrip/skenario Strategy Tester (Ticket `002` dst.; belum dijalankan):

| ID | Kategori | Skenario Input | Ekspektasi Lulus (Dapat Gagal) |
|---|---|---|---|
| **TV-01** | `PERSISTENT_STATE` | `MACD > 0` terus menerus selama 50 bar, feed segar | Tetap `BUY` di bar ke-50 (`age` tidak kadaluwarsa); begitu feed stale/gap → langsung `HEALTH_STALE`, entry diblokir |
| **TV-02** | `MAX_AGE_BARS(3)` | `M10` event `BUY` di `[10:00,10:10)` (Bar 1), kondisi `BUY` berlanjut di `10:20`, `10:30`, `10:40` | Valid di `10:10` (`1/3`), `10:20` (`2/3`), `10:30` (`3/3`); **`EXPIRED/NONE` di `10:40` (`4>3`)** — kondisi berulang tidak memperpanjang umur |
| **TV-03** | `MAX_AGE_BARS(3)` flip | `M10` `BUY` di `10:10`, lalu event `SELL` di `10:20` | Di `10:20` langsung berganti menjadi `SELL` (`1/3`, origin `10:10`), menggantikan `BUY` |
| **TV-04** | `CROSS_ONLY` | `M3` cross `BUY` di `[10:09,10:12)`; Dashboard polling di `10:12`, `10:13`, `10:14`, `10:15` | Aktif di `10:12–10:14` dengan origin identik `10:09`; dikonsumsi maksimal 1x; **EXPIRED di `10:15`** |
| **TV-05** | Async MTF (`10:12`) | `TF1=M30 Persistent (BUY@09:30)`, `TF2=M10 MaxAge 3 (BUY@10:00)`, `TF3=M3 CrossOnly (BUY@10:09)` | Level-1 output **`BUY` tepat di `10:12`** (tidak menunggu `10:30`; bar berjalan `M30`/`M10` tidak dibaca) |
| **TV-06** | Atomic Multi-TF (`10:30`) | `M30`, `M10`, `M3` sama-sama menutup di `10:30`; `M30` terlambat 200ms (dalam grace) lalu berbalik `SELL` | Snapshot `10:30` menunggu `M30` dalam grace → hasil `CONFLICT/NONE`, **0 mixed snapshot** (`M3@10:30 + M30@10:00` dilarang) |
| **TV-07** | `BUY -> NONE -> BUY` vs `BUY -> INVALID -> BUY` | (a) `BUY` → `NONE` (`READY`) → `BUY`; (b) `BUY` → `INVALID` → `BUY` (origin lama) | (a) Mencetak `composite_event_id` baru → boleh entry; (b) Masuk `ARMED_BASELINE` → **0 entry** |
| **TV-08** | Re-entry pasca-SL/TP (Persistent) | Semua PIN `PERSISTENT_STATE = BUY`; BUY #1 dibuka lalu hit SL 2 menit kemudian; kondisi tetap `BUY` | Origin tuple identik sudah `CONSUMED` → **0 re-entry** (anti-churn lulus) |
| **TV-09** | Re-entry sah via fresh lower-TF cross | `M30 Persistent BUY`, `M10 MaxAge 3 BUY`, `M3 CrossOnly BUY` @ `10:12` → hit TP `10:16` → fresh `M3 CrossOnly BUY` @ `10:18` | Origin tuple berubah (`M3@10:15` vs `10:09`) → `composite_event_id` baru → boleh entry (jika gate & cooldown lulus) |
| **TV-10** | `CLOSE_AND_REVERSE` normal | Open managed `BUY` di `XAUUSD`; `E1..E3` jadi `ALL SELL` | 2 intent terpisah (`Intent_Close` lalu `Intent_ReverseOpen`) dengan `parent_reversal_id` sama; `Intent_ReverseOpen` baru dikirim sesudah posisi `BUY = 0` |
| **TV-11** | `CLOSE_AND_REVERSE` close gagal / timeout | `Intent_Close` timeout (`UNKNOWN`) atau partial sisa volume | Masuk `RECONCILING` → gagal → `HALT`; **`0` `Intent_ReverseOpen` dikirim** |
| **TV-12** | Restart di tengah reversal | Simulasi crash sesudah `Intent_Close` terkirim (sebelum `Intent_ReverseOpen`) | Startup `DISARMED` (`0` order); close direkonsiliasi; reversal di-abort (`REV_ABORTED_RESTART`), **`0` auto-reverse** |
| **TV-13** | Race `X1` + `ALL SELL` bersamaan | Open `BUY`; pada cutoff `T` sama, `X1=EXIT_BUY` dan `E1..E3=ALL SELL` | `X1` menang (`X1 Exit > Opposite Close`): tutup via `PIN_EXIT`, **`0` reverse dibuka** |
| **TV-14** | Reversal saat `Spread/News/Lock` blokir entry | Open `BUY`; `ALL SELL` muncul saat `SPREAD_TOO_HIGH` atau `LOCK_ACTIVE` | `Reverse Entry` **wajib diblokir** (`REV_ABORTED_VETOED`, 0 reverse order); perilaku close-leg mengikuti keputusan **Q-U2** |
| **TV-15** | Reversal mengakhiri posisi terakhir Cycle `#1` | 1 posisi `BUY` (satu-satunya di basket); `ALL SELL` close → (a) net normal, (b) net sentuh `-BasketSL`, (c) `MaxCyclesPerDay` penuh | (a) Cycle `#1` arsip → `SELL` buka Cycle `#2`; (b) Basket SL aktif + cooldown → **0 reverse**; (c) `CYCLE_LIMIT` → **0 reverse** |
| **TV-16** | Profit Lock 3-step (`C06`) | Lock ON: `A=(10,20,30)`, `P=(5,12,22)` vs invalid `P1=10 >= A1` atau `BasketTP=25 <= A3` | Valid lulus (`Fi = Pi`, step 0→2→3 monoton, tidak turun pasca-restart); invalid ditolak `CONFIG_INVALID` |

---

## 9. Dampak ke 31 Temuan Audit P1

Status semua 31 temuan tetap **`OPEN` (belum ditutup di repo)** hingga keputusan owner disahkan dan Ticket `001` (`t/001-p1-spec-freeze`) selesai diverifikasi + direview independen.

| ID Audit P1 | Status Dampak Pembaruan Ini | Perubahan Spesifikasi yang Diperlukan |
|---|---|---|
| **C01** (DISARMED vs recovery) | **Diperkuat** | Restart di tengah reversal wajib `DISARMED` (`0` order) + `REV_ABORTED_RESTART`; proteksi manual tetap via `ARMED + PAUSED` (`A2`) |
| **C02** (Reset siklus basket) | **Diperluas** | Bedakan akhir siklus karena `CLOSING` proteksi (blokir reverse + cooldown) vs close-leg reversal atas posisi terakhir (arsip lalu cek guard & `MaxCyclesPerDay`) |
| **C03** (Crash persist–submit) | **Diperluas** | Kedua intent reversal (`Intent_Close` & `Intent_ReverseOpen`) wajib dipersist terpisah; crash pada salah satunya wajib masuk `RECONCILING`, tanpa re-submit buta |
| **C04** (Reservasi risiko) | **Tetap + dipertegas** | Global in-flight lock memblokir seluruh `OPEN`/`OPEN_REVERSE` selama ada intent non-terminal (termasuk `REV_CLOSING` / `REV_RECONCILING_CLOSE`) |
| **C05** (Recovery & kepemilikan) | **Tetap** | Dual-slot korup → `HALT` + karantina (`OWNERSHIP_UNKNOWN`/`PEAK_UNKNOWN`), membatalkan seluruh reversal |
| **C06** (Profit Lock formula) | **BERUBAH (5-step → 3-step?)** | `Fi = Pi` (`A3`), namun jumlah step **berubah dari 5-step ke 3-step** per Section 7 → butuh konfirmasi **Q-U1** (`A1..A3`, `P1..P3`, `BasketTP > A3`) |
| **C07** (Kepemilikan sebelum ACTIVE) | **Diperluas** | Berlaku penuh pada `Intent_ReverseOpen`: ikat kepemilikan pada `PROTECTION_PENDING` tepat saat fill, `FOK`/`IOC` saja di V1 |
| **C08** (Gerbang entry vs close) | **Diperluas** | `Opposite Consensus Close` (close-leg) masuk jalur pengurangan risiko (tidak ditahan gerbang entry), sementara `Reverse Entry` wajib melewati 14 gerbang penuh |
| **C09** (Offline & stop-out unit) | **Tetap** | Cek `ACCOUNT_MARGIN_SO_MODE` tetap wajib sebelum `Normal Entry` maupun `Reverse Entry` |
| **C10** (Identitas sinyal) | **REVISI BESAR** | `composite_event_id` sekarang diikat pada tuple `slot_event_origin` per TF (mendukung `PERSISTENT_STATE`, `MAX_AGE_BARS`, `CROSS_ONLY`, dan konsumsi reversal) |
| **C11** (Sinkronisasi MTF) | **REVISI BESAR** | Alignment asinkron kausal lintas 3 TF non-kelipatan + snapshot atomik bila ≥ 2 TF tutup bersamaan; `PERIOD_M1` hanya kandidat transport, bukan penentu umur |
| **C12** (Sealed Holdout G7) | **Diperkuat** | Ruang kombinasi baru (`ValidityMode` per TF + `OppositeSignalAction`) wajib masuk trial registry & ablation dev sebelum 1x unseal `G7` |
| **M01** (Sinkronisasi dokumen) | **Diperluas** | Seluruh revisi Q-C, 3-step Lock, dan `OppositeSignalAction` harus dikunci di `DECISIONS.md` sebelum edit spec |
| **M02** (Kanal & peran PIN) | **Diperkuat** | Tegas: 3 ENTRY (`E1–E3`) + 1 EXIT (`X1`) + 8-tingkat arbitrase prioritas; `X1` tidak pernah memicu reverse |
| **M03** (Dependensi & swap PIN) | **Diperluas** | Kontrak buffer naik dari 11 ke ~26 buffer (diagnostik 3 TF + seqlock); swap `A→B→A` dan beban `M1` wajib diuji di Ticket `002` |
| **M04** (Status PIN vs izin) | **Dipertegas** | 6 status health tertutup per slot & per PIN; `PAUSED_RUNTIME` menahan entry/reversal tanpa fallback mask |
| **M05–M09** (Jadwal, timer, lock instans, akuntansi, sizing) | **Tetap** | Berlaku identik pada `Reverse Entry`; `REV_REVALIDATING` menguji ulang ATR/sizing/margin/jadwal dari snapshot segar pasca-close |
| **M10** (Skema state A/B) | **Diperluas** | Tambah record `reversal_state` dan `parent_reversal_id` di skema persistence A/B |
| **M11** (Validasi repaint) | **Diperluas** | Uji kesesuaian PIN wajib memverifikasi stabilitas ketiga `SignalValidityMode` dan perhitungan `age_bars` per TF |
| **M12–M14** (Trial, biaya, pemisahan platform vs strategi) | **Diperluas** | Setiap mode `OppositeSignalAction` & `ValidityMode` tercatat di SQLite `trial` dan `trial_return`; transaksi close+reverse menghitung biaya 2-leg secara penuh tanpa double-count |
| **M15** (Kontrol manual) | **Dipertegas** | `Manual Close` berada di prioritas #4 (mengalahkan `X1`, `Opposite Close`, dan membatalkan `Reverse Entry`) |
| **M16–M17** (QA/gitignore & prefix-invariance leakage) | **Diperluas** | Uji *prefix-invariance* wajib membuktikan tidak ada kebocoran bar berjalan (`M30`/`M10` open bar pada `10:12`) saat evaluasi asinkron MTF |
| **N01–N02** (Watchlist & smoke report) | **Tetap** | Tidak terdampak langsung; tetap masuk cakupan Ticket `001` |

---

## 10. Daftar Keputusan yang Masih Membutuhkan Owner (Sebelum Final Spec Freeze)

1. **Q-U1 (Konflik 3-Step vs 5-Step Profit Lock):** Section 7 menyebutkan **`Global Basket Profit Lock tepat 3 step`**, sedangkan [HANDOFF-v1.3.md](file:///c:/EAX/eax-adaptive-mt5/docs/spec/HANDOFF-v1.3.md#L172-L175) dan keputusan `A3` sebelumnya memakai **5 step**. Konfirmasi apakah **3 step (`A1 < A2 < A3`, `0 <= P1 <= P2 <= P3`, `Fi = Pi < Ai`, `BasketTP > A3` bila keduanya ON, default OFF)** resmi menggantikan 5 step.
2. **Q-U2 (Perilaku Close-Leg `CLOSE_AND_REVERSE` saat Entry sedang diblokir `LOCK_ACTIVE` / `SPREAD_TOO_HIGH` / `NEWS_BLOCKED`):**
   - **Opsi A (Rekomendasi):** Tetap jalankan `Opposite Consensus Close` (reduksi risiko karena seluruh ENTRY PIN sudah berbalik arah), lalu batalkan hanya `Reverse Entry` (`REV_ABORTED_VETOED`).
   - **Opsi B:** Batalkan keduanya (pertahankan posisi lama hingga SL/TP/Lock/X1) jika gerbang entry sudah diketahui terblokir sebelum close dikirim.
3. **Q-U3 (Freshness `PERSISTENT_STATE` Lintas Jeda Sesi / Pembukaan Senin):** Pada awal sesi baru (mis. Senin `00:03`), ketika `M3` sudah punya bar tertutup sesi baru namun `M30` bar tertutup terakhirnya masih dari penutupan Jumat:
   - **Opsi A (Rekomendasi, paling konservatif):** Wajib minimal 1 bar tertutup di sesi baru pada **semua** TF aktif sebelum `HEALTH_READY` (mencegah sinyal persisten pra-gap weekend langsung menembak saat sesi baru dibuka).
   - **Opsi B:** Izinkan memakai bar tertutup terakhir sesi sebelumnya untuk higher-TF selama kuotasi live aktif dan belum ada bar higher-TF yang terlewat di sesi baru.
4. **Q-U4 (Interaksi `MAX_AGE_BARS` dengan `TempGateRetry` `A4` & Panah Berulang):**
   - Konfirmasi bahwa (a) pada `MAX_AGE_BARS(N)`, sinyal/panah searah yang muncul lagi saat jendela masih aktif **tidak** memperpanjang `N`; (b) retry pra-submit `A4` (`SPREAD_TOO_HIGH`, `ROLLOVER_BLOCKED`, `NEWS_BLOCKED`) hanya berlaku untuk **Normal Entry** selama konsensus slot masih aktif (tidak pernah memperpanjang `CROSS_ONLY` atau `MAX_AGE_BARS`), dan **tidak** berlaku untuk `Reverse Entry` (reverse yang terveto langsung abort bersih tanpa retry).
5. **Q-U5 (Posisi `OppositeSignalAction` di Pipeline Riset & Parameter Anti-Churn):**
   - **Opsi A (Rekomendasi):** Baseline `B0/B1` memakai `OppositeSignalAction = IGNORE` (mengisolasi edge sinyal murni), lalu `CLOSE_ONLY` dan `CLOSE_AND_REVERSE` diuji sebagai tahap **ablation Fase 4** sebelum `G7`.
   - **Opsi B:** `CLOSE_AND_REVERSE` dikunci sebagai bagian dari hipotesis baseline `B0/B1` di Edge Dossier (dengan `IGNORE` dan `CLOSE_ONLY` tetap dicatat sebagai pembanding di trial registry).
   - Konfirmasi juga penambahan parameter opsional anti-churning `MinReversalCooldownSec` & `MaxReversalsPerSymbolPerDay` (default `0 = off`, nilai ditetapkan owner/riset).
```
</content>
</page>
---

## 20261229 · Migrasi Konteks C01–C17, Q1–Q57 & Konflik Spesifikasi (Phase H)

Source: https://app.notion.com/p/445fe767ef7a8131b86fc130a6cb1caa

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8131b86fc130a6cb1caa as of 2026-12-29T07:25:12.964Z:
<page url="https://app.notion.com/p/445fe767ef7a8131b86fc130a6cb1caa">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261229 · Migrasi Konteks C01–C17, Q1–Q57 & Konflik Spesifikasi (Phase H)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
> <b>Governance Notice:</b> Dokumen ini adalah ringkasan migrasi konteks terstruktur (Phase H) dari sumber sah lokal & riwayat audit <code>Q58-R2</code> (<code>HEAD b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>). Status pemilik tetap <b>HOLD / NOT READY / DISARMED</b>. Dokumen ini <b>bukan</b> spesifikasi normatif kedua dan <b>tidak</b> mengubah keputusan pemilik.

## 1. Penutupan Celah C13–C17 (Lengkap dengan Konteks C01–C12)

Ringkasan temuan kritis <code>C01–C17</code> dari review silang independen & self-critique Antigravity (<code>q58_r2_independent_reaudit.md</code> dan <code>q58_r2_ag_independent_reaudit.md</code>):

- <b>C01 (</b><b><code>PIN.EntryRole</code></b><b>) — VALID:</b> Penghapusan <code>PinRole</code> pada <code>E1–E3</code> bertentangan dengan keputusan pemilik. Solusi minimal: pertahankan <code>E1–E3</code> configurable (<code>DIRECTIONAL</code> / <code>PERMISSION</code>) dengan validasi minimal 1 <code>DIRECTIONAL</code> aktif; <code>R1</code> tetap gate independen.
- <b>C02 (Truth Table 343 & Kualitas Tes) — VALID:</b> Model configurable (<code>19 BUY / 19 SELL / 305 NONE</code>) dan fixed-role AG (<code>7 BUY / 7 SELL / 329 NONE</code>) memakai domain input berbeda sehingga jumlah 343 tidak membuktikan kesetaraan. 15/36 tes sintetis Q58 lama hanya menguji konstanta. Telah dibuat ulang 34 tes fungsi referensi murni (<code>22</code> Q58-R2 + <code>12</code> AG self-critique, seluruhnya PASS secara sintetis; runtime MT5 tetap <code>NOT VERIFIED</code>).
- <b>C03 (</b><b><code>Exit.Veto</code></b><b>) — VALID:</b> Pisahkan default <code>ExitPinEnabled = OFF</code>, <code>ExitMode = OPPOSITE</code>, <code>ExitVeto = ON</code>. Saat <code>X1 OFF</code>, veto tidak memengaruhi entry.
- <b>C04 (</b><b><code>Startup.Policy</code></b><b>) — VALID:</b> Pertahankan <code>Q44.2</code> (<code>AUTO_RESUME</code> default desain, opsi <code>PROTECTION</code> & <code>DISARMED</code>) dengan syarat verifikasi ketat (account, server, instance, profile hash, previous authority, ownership, broker reconciliation) dan larangan eskalasi kewenangan saat restart.
- <b>C05 (</b><b><code>Execution.PendingFallback</code></b><b>) — VALID:</b> Jalur <code>RECONCILING -> CANCELLED -> MARKET FALLBACK</code> berbahaya jika dipicu ketiadaan bukti/timeout. Koreksi: fallback MARKET maksimal 1x hanya setelah cancel/expiry definitif terkonfirmasi broker, <code>filled_volume == 0</code>, dan seluruh gate lolos ulang; hasil ambigu dilarang fallback.
- <b>C06 (</b><b><code>Risk.ProtectedScaleIn</code></b><b>) — VALID:</b> Rumus lama <code>SL >= BE_price</code> salah untuk <code>SELL</code>. Koreksi: <code>BUY: SL >= BE_price</code>, <code>SELL: SL <= BE_price</code> (memperhitungkan commission, swap, tick size, rounding; tidak menjamin bebas gap/slippage).
- <b>C07 (</b><b><code>Basket.ProfitLock</code></b><b>) — VALID:</b> Dengan contoh <code>Activation=150, InitialLock=30, Step/Trail=100</code>, <code>STEP</code> (<code>P + floor((H-A)/S)*S</code>) memberi floor <code>$30</code> hingga peak <code>$249</code> (max giveback <code>$219</code>), sedangkan <code>CONTINUOUS</code> (<code>max(prev, P, H-D)</code>) langsung naik ke <code>$50</code> pada peak <code>$150</code>. Penamaan <code>StepSize</code> vs <code>TrailDistance</code> wajib eksplisit; default tetap <code>STEP</code> unlimited sesuai <code>Q47</code>.
- <b>C08 (</b><b><code>News.Scope</code></b><b>) — VALID:</b> Selesaikan konflik Global-Only vs Inheritable dengan model hierarki <code>Global -> Cluster -> Symbol</code> yang memisahkan batas keselamatan wajib (tidak dapat dilonggarkan) dari parameter strategi.
- <b>C09 (</b><b><code>News.CalendarHealth</code></b><b>) — VALID:</b> Bedakan <code>VALID_EMPTY</code> (kalender sehat, tidak ada event relevan -> izinkan) dari <code>UNAVAILABLE / STALE / TIMEZONE_INVALID</code> (fail-safe -> blokir entry sesuai kebijakan).
- <b>C10 (</b><b><code>Execution.VirtualPendingRisk</code></b><b>) — VALID:</b> Pisahkan kesempatan virtual (<code>VIRTUAL_WAITING</code>) dari eksposur broker; gunakan evaluasi serial saat trigger agar tidak melumpuhkan simbol lain namun tetap mencegah oversubscription.
- <b>C11 (</b><b><code>Execution.PartialFill</code></b><b>) — VALID:</b> Rekonsiliasi <code>filled_volume</code> (posisi aktif) dan <code>residual_volume</code> (working order) secara independen dengan konservasi volume & risiko.
- <b>C12 (</b><b><code>Basket.Cooldown</code></b><b>) — VALID:</b> Rumus <code>Max(ProfitCooldown, LossCooldown, NextDay)</code> keliru jika mengaktifkan kebijakan yang tidak terpicu. Terapkan hanya cooldown dari pemicu aktual berdasarkan net hasil akhir.
- <b>C13 (</b><b><code>Protection.FixedLockVsTrailing</code></b><b>) — VALID:</b> Konfigurasi <code>FIXED</code> pada profit lock tidak boleh secara implisit mematikan individual trailing wajib. Pisahkan <code>Hard SL</code>, <code>Hard TP</code>, <code>Break Even</code>, <code>Initial Profit Lock</code>, <code>Trailing Stop</code>, dan <code>Basket Profit Lock</code>.
- <b>C14 (</b><b><code>Signal.AgeAndRetry</code></b><b> / </b><b><code>Q-U4</code></b><b>) — VALID:</b> <code>MAX_AGE_BARS(N)</code> dihitung dari bar closed timeframe sumber tanpa off-by-one; <code>CROSS_ONLY</code> berlaku 1 bar sumber dan sekali konsumsi; panah searah berulang atau retry tidak memperpanjang umur sinyal; reverse yang batal tidak boleh muncul ulang sebagai entry normal dari event yang sama.
- <b>C15 (</b><b><code>Reversal.AntiChurn</code></b><b> / </b><b><code>Q-U5</code></b><b>) — VALID:</b> Evaluasi kebutuhan <code>MinReversalCooldownSec</code> & <code>MaxReversalsPerSymbolPerDay</code> terpisah dari cooldown basket; pertahankan fresh consensus + consumption ledger; pisahkan reversal dari baseline <code>B0/B1</code> dan uji melalui ablation tanpa mencemari <code>G7</code>.
- <b>C16 (</b><b><code>Architecture.ModuleClaim</code></b><b>) — VALID:</b> Klaim penyederhanaan "12 modul menjadi 5 mesin" tidak didukung metrik cabang/state/parameter terukur dan menyamarkan feedback loop operasional (<code>Broker -> Snapshot -> Guard -> Queue -> Execution -> Broker</code>) sebagai DAG murni. Pisahkan static dependency graph dari runtime control loop.
- <b>C17 (</b><b><code>Execution.IntentStateMachine</code></b><b>) — VALID:</b> Satu state machine universal mencampur semantik entry, close, modify, dan emergency. Pilihan terbersih: <b>satu ledger & dispatcher bersama</b> dengan aturan transisi spesifik per jenis aksi (Opsi C).

## 2. Pemetaan Semantik Keputusan Pemilik (<code>Q1–Q57</code>) & Status Approval

> Catatan keterbatasan: Register verbatim <code>Q1–Q57</code> tidak seluruhnya tersimpan di repo Git (<code>b9b732e</code>); sebagian berasal dari percakapan pemilik sebelumnya. Item tanpa bukti dokumen repo ditandai secara eksplisit.

| Semantic ID | Referensi Q | Ringkasan Requirement | Status |
| --- | --- | --- | --- |
| <code>Core.NativeMQL5</code> | Q1–Q4 | Native MQL5 satu-satunya otoritas trading; no Python/DLL/AI execution; no Global Variables bus | <code>APPROVED</code> |
| <code>PIN.Standalone</code> | Q4b / Q-P1.2 | PIN indikator MQL5 mandiri (<code>E1–E3</code>, <code>X1</code>, <code>R1</code>); ganti PIN tanpa recompile Dashboard EA | <code>APPROVED</code> (mekanisme MQL5 <code>NOT VERIFIED</code> di Tester) |
| <code>PIN.EntryRole</code> | Q-C / Q1–Q57 | <code>E1–E3</code> default <code>DIRECTIONAL</code>, configurable <code>PERMISSION</code>; min 1 <code>DIRECTIONAL</code> aktif | <code>APPROVED</code> (usulan hapus di Q58 <code>REJECTED/HOLD</code>) |
| <code>PIN.MTFAsync</code> | P1 Update | 3 slot MTF independen per PIN (<code>TF1–TF3</code>); asinkron closed-bar; <code>PERSISTENT_STATE</code>, <code>MAX_AGE_BARS</code>, <code>CROSS_ONLY</code> | <code>APPROVED</code> |
| <code>Exit.Veto</code> | Q1–Q57 | <code>X1</code> default <code>OFF</code>, <code>ExitMode=OPPOSITE</code>, <code>ExitVeto=ON</code>; prioritas arbitrase eksplisit | <code>APPROVED</code> |
| <code>Reversal.Policy</code> | P1 Update | <code>OppositeSignalAction</code> (<code>IGNORE</code> / <code>CLOSE_ONLY</code> / <code>CLOSE_AND_REVERSE</code>); close-reconcile-revalidate-open | <code>APPROVED</code> |
| <code>Risk.SizingAndScaleIn</code> | Q1–Q57 | <code>RISK_PERCENT</code> & <code>FIXED LOT</code>, ATR SL/TP, individual trailing wajib, <code>Global -> Cluster -> Symbol</code>, scale-in <code>PROTECTED</code> | <code>APPROVED</code> (koreksi SELL C06 <code>PROPOSED</code>) |
| <code>Basket.ProfitLock</code> | Q47 | Global Basket SL/TP; <code>STEP</code> unlimited default Profit Lock (<code>FIXED</code> & <code>CONTINUOUS</code> opsi) | <code>APPROVED</code> (konflik 3-step vs unlimited perlu konfirmasi) |
| <code>Startup.Policy</code> | Q44.2 | <code>AUTO_RESUME</code> default desain (<code>PROTECTION</code> & <code>DISARMED</code> opsi) dengan verifikasi ketat, tanpa eskalasi | <code>APPROVED</code> (usulan override Q58 <code>HOLD</code>) |
| <code>Session.NewsFilter</code> | Q1–Q57 | News HIGH default ±30m, Rollover ±90m MANAGE ONLY, Weekend ±90m CLOSE ALL, 4 sesi custom | <code>APPROVED</code> |
| <code>Research.G7</code> | Q1–Q57 | Edge Dossier, trial registry, <code>B0/B1</code>, ablation, sealed holdout <code>G7</code> dibuka 1x | <code>APPROVED</code> |
| <code>Q58 / Q-F1..Q-F5 / K1..K4</code> | Q58 / Q58-R2 | Paket penyederhanaan, kontrak buffer (27 vs 25 vs core+diag), pending fallback, dll. | <code>PROPOSED / HOLD</code> |

## 3. Konflik Versi Spesifikasi & Dokumen Terbuka

1. <b>Repo (</b><b><code>SPEC-v2.1.md</code></b><b> & </b><b><code>HANDOFF-v1.3.md</code></b><b> @ </b><b><code>b9b732e</code></b><b>) vs Keputusan Terbaru Pemilik:</b>
   - Repo lama menyebut <code>DISARMED</code> bertentangan dengan recovery (<code>C01</code>), Profit Lock 5-step (<code>C06</code> P1) vs 3-step (P1 Update) vs <code>STEP</code> unlimited (<code>Q47</code>), dan belum mencerminkan <code>Q44.2</code> (<code>AUTO_RESUME</code>), <code>PIN</code> 5-slot (<code>E1–E3, X1, R1</code>), serta <code>OppositeSignalAction</code>.
2. <b>Aturan Resolusi:</b> Tidak mengubah <code>docs/SPEC-v2.1.md</code>, <code>docs/HANDOFF-v1.3.md</code>, <code>docs/DECISIONS.md</code>, maupun <code>docs/PRD.md</code> di Git selama <code>HOLD</code>. Seluruh konflik dicatat untuk rekonsiliasi formal sebelum Spec Freeze.
3. <b>Keterbatasan Bukti Runtime:</b> Pengujian <code>34/34</code> Python (<code>Q58-R2</code> & AG self-critique) bersifat <b>sintetis</b>; kontrak buffer PIN (<code>iCustom</code> slot tetap, <code>tester_indicator</code>, A->B->A swap) dan eksekusi MT5 Strategy Tester masih <b><code>NOT VERIFIED</code></b>.
</content>
</page>
---

## 20261229 · Antigravity · Independent Verification of Codex Q58-R2 (C01–C17 & OD-01..OD-05)

Source: https://app.notion.com/p/445fe767ef7a817f83ccf5994971dd20

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a817f83ccf5994971dd20 as of 2026-12-29T08:14:46.909Z:
<page url="https://app.notion.com/p/445fe767ef7a817f83ccf5994971dd20">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261229 · Antigravity · Independent Verification of Codex Q58-R2 (C01–C17 & OD-01..OD-05)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
> <b>Governance Notice:</b> <b>P1 HOLD / NOT READY / DISARMED / IMPLEMENTATION BLOCKED.</b> Ini adalah laporan verifikasi independen <b>Antigravity (AG)</b> terhadap hasil audit primer <b>Codex CLI</b>. Tidak mengubah repository Git (<code>c:\EAX\eax-adaptive-mt5</code>, <code>HEAD b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>), tidak mengubah halaman Codex, dan <b>tidak</b> mengubah keputusan pemilik.

## 1. Metadata Eksekusi Codex CLI (Primary Technical Auditor)

- <b>Audit Codex yang diverifikasi:</b> <mention url="https://app.notion.com/p/445fe767ef7a811a93aafd0f877892d8">20261229 · Codex · Q58-R2 · Rekonsiliasi C01–C17 dan OD-01–05 · HOLD</mention> (<code>ENTRY_ID: CODEX-20261229-Q58-R2-RECON-01</code>)
- <b>Handoff Codex di </b><b><code>04</code></b><b>:</b> <mention url="https://app.notion.com/p/445fe767ef7a8123bd62cfdbb0174b6e">20261229 · Handoff Codex Q58-R2 · OD-01–05 terbuka · HOLD</mention>
- <b>Executable / Versi:</b> <code>C:\Users\Administrator\AppData\Local\Microsoft\WinGet\Links\codex.exe</code> (<code>codex-cli 0.180.0</code>, <code>Logged in using ChatGPT</code>)
- <b>Model / Effort / Sandbox:</b> <code>gpt-6.3-astra</code> · <code>reasoning effort: high</code> · <code>sandbox: read-only</code>
- <b>Session ID:</b> <code>01a2c0ca-b5b8-72b0-9472-064400e49013</code> <i>(melengkapi nilai </i><i><code>UNKNOWN</code></i><i> di dalam catatan sesi Codex)</i>
- <b>Exit Code / Durasi / Token:</b> <code>0</code> · <code>17m16s</code> · <code>145,043 tokens</code>
- <b>Integritas Repo Pasca-Audit:</b> <code>git status --short --branch</code> = <code>## main...origin/main</code> (clean), <code>HEAD = b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>

## 2. Putusan Verifikasi Keseluruhan Antigravity

<b><code>VERIFIED WITH MINOR CORRECTIONS / GAPS NOTED</code></b><b> (Sintetis & Sumber; Runtime MT5 tetap </b><b><code>NOT VERIFIED</code></b><b>).</b>

Seluruh temuan inti Codex, <b>27/27 sitasi baris repository</b>, <b>6/6 hash SHA-256 sumber lokal</b>, serta <b>9/9 probe counterexample Python</b> berhasil direproduksi ulang secara independen oleh Antigravity.

## 3. Matriks Verifikasi Sumber & Hash (Read-Only)

| Sumber | Hash SHA-256 (12 hex) | Baris Kunci yang Diperiksa | Status |
| --- | --- | --- | --- |
| <code>docs/DECISIONS.md</code> (<code>b9b732e</code>) | — | <code>D01</code> agreed; <code>D02–D05</code> OPEN | <b>VERIFIED</b> |
| <code>docs/PRD.md</code> (<code>b9b732e</code>) | — | Kerangka kosong (7 baris) | <b>VERIFIED</b> |
| <code>docs/spec/HANDOFF-v1.3.md</code> (<code>b9b732e</code>) | — | <code>H31, H49, H53, H118, H121, H147, H157, H169, H171, H173, H174, H176, H182, H203, H209, H210, H220, H287, H311, H424</code> (20/20 cocok persis) | <b>VERIFIED</b> |
| <code>docs/spec/SPEC-v2.1.md</code> (<code>b9b732e</code>) | — | <code>S35, S43, S90, S95, S110, S155, S158</code> (7/7 cocok persis) | <b>VERIFIED</b> |
| <code>media_1798437257575_1831a0b9.md</code> (P1) | <code>ed1fd266e810</code> | <code>P1-C01..C12</code> asli | <b>VERIFIED</b> |
| <code>media_1798509998752_78a66283.md</code> (Q58) | <code>8645f849c0aa</code> | §10 36 tes, §1/§4/§7 (<code>Q46/Q47</code> sekunder) | <b>VERIFIED</b> |
| <code>q58_r2_independent_reaudit.md</code> (<code>R</code>) | <code>74c4b4fd9f47</code> | <code>R §04 L137</code> (<code>151/54</code>), <code>R §11A L414–429</code> (tabrakan buffer 25) | <b>VERIFIED</b> |
| <code>q58_r2_ag_independent_reaudit.md</code> (<code>G</code>) | <code>10b675b52e27</code> | Rujukan AG self-critique | <b>VERIFIED</b> |
| <code>scratch/q58_r2_reference_suite.py</code> (<code>R-Py</code>) | <code>cc3e14494de7</code> | <code>L73–76</code>, <code>L108</code>, <code>L514–560</code>, <code>L1110–1133</code> | <b>VERIFIED</b> |
| <code>scratch/q58_r2_ag_test_suite.py</code> (<code>G-Py</code>) | <code>2b2ce4bf42f6</code> | <code>L280–335</code>, <code>L430–500</code> | <b>VERIFIED</b> |
| Bukti primer bertanggal <code>Q47</code>, <code>Q44.2</code>, <code>Q50</code> di Git | — | <code>git grep</code> di <code>docs/</code>: 0 hasil | <b>NOT VERIFIED IN REPO</b> |

## 4. Verifikasi Namespace <code>C01–C17</code>

- <b>VERIFIED:</b> Codex benar memisahkan <b><code>P1-C01..C12</code></b> (audit P1 28 Des 2026) dari <b><code>R2-C01..C17</code></b> (review Q58 29 Des 2026). Tidak ada <code>P1-C13..C17</code> pada arsip asli.
- <b>Koreksi terhadap Migrasi Phase H (</b><b><code>445fe767ef7a8131b86fc130a6cb1caa</code></b><b>):</b> Codex tepat menandai bahwa Phase H terlalu dini melabeli <b><code>Basket.ProfitLock (Q47)</code></b> sebagai <code>APPROVED</code> dan menyederhanakan <code>R2-C04</code>/<code>R2-C15</code> menjadi <code>VALID</code> (padahal status reviewer adalah <code>PARTIALLY VALID</code> dan konflik <code>Q47</code> belum diputuskan pemilik).

## 5. Reproduksi Independen Counterexample Python (<code>OD-01..OD-05</code> & Temuan Lintas Modul)

Dijalankan terisolasi oleh AG menggunakan <code>python -I -B -</code> (tanpa mengubah file repo atau suite):

| ID | Klaim Codex | Hasil Reproduksi AG | Putusan |
| --- | --- | --- | --- |
| <b>OD-01</b> | Tabel 5 pasang <code>[(150,30),(220,60),(310,170),(470,260),(600,400)]</code> tidak ekuivalen dengan 3 pasang maupun <code>STEP(150,30,100)</code> pada kedua arah | <code>H=220->55</code>: Tabel-5 <b>close</b> (<code>55<=60</code>), STEP <b>hold</b> (<code>55>30</code>). <code>H=250->100</code>: Tabel-5 <b>hold</b> (<code>100>60</code>), STEP <b>close</b> (<code>100<=130</code>). <code>H173</code> (<code>A=10, P=9, B=2</code>): <code>floor=11 >= A=10</code> (instant breach). <code>CONT_RAW(150,30,100) @ H=150 = 50</code>. | <b>VERIFIED</b> |
| <b>OD-02</b> | <code>T21</code> termodifikasi di <code>R-Py</code> (<code>slot 12 ok H=249/F=30, slot 13 corrupt H=250/F=130, intent 901 PERSISTED</code>) meloloskan <code>ARMED</code> dengan overlay kosong | Output aktual: <code>('ARMED', 12, {901: 'RECONCILING'}, False, set())</code> karena <code>reconciled_ok=True</code> dipaku keras di <code>R-Py</code>. | <b>VERIFIED</b> |
| <b>OD-03</b> | <code>G-Py</code> menerima <code>SELL</code> dengan <code>SL=0</code> sebagai <code>PROT_VERIFIED</code> dan menolak deal terlambat <code>0.10</code> setelah <code>finalize_cancel_reconcile</code> | Output aktual: <code>SELL SL=0 -> 'PROT_VERIFIED'</code>; <code>finalize_cancel_reconcile(False)</code> menyetel <code>cancelled=0.60, rem=0.00, state=TERMINAL</code>; deal <code>0.10</code> berikutnya memicu <code>ValueError: VOLUME_CONSERVATION_VIOLATION</code>. | <b>VERIFIED</b> |
| <b>OD-04</b> | Kebijakan close-leg reversal saat veto sudah diketahui pra-close belum terverifikasi di repo; reverse-open tetap terlarang | Konsisten dengan <code>H</code>/<code>S</code>/<code>03</code>/<code>U</code> — tidak ada persetujuan primer yang mengizinkan reverse-open saat veto; kebijakan close-leg tetap pertanyaan pemilik terpisah. | <b>VERIFIED</b> |
| <b>OD-05</b> | <code>R.classify_basket_cooldown</code> memalsukan <code>streak=1</code> & <code>NEXT_DAY 900</code> untuk hasil nonnegatif (<code>net=0</code> / <code>net=+1</code>) saat <code>BASKET_SL</code> / <code>ACCOUNT_GUARD</code> | Output aktual (4/4 kombinasi): <code>('LOSS', 900, 1, 'FRESH')</code> akibat <code>max(consecutive_losses, 1)</code>. | <b>VERIFIED</b> |
| <b>R2-C02 (AST & #36)</b> | <code>15/36</code> tes <code>Q58 §10</code> tanpa referensi fungsi domain; tes #36 bug <code>dict</code> (<code>213</code> vs <code>206</code>) | Output aktual: <code>Total=36, No domain func ref=15, IDs=['04','05','06','07','11','13','14','15','17','19','23','24','25','27','28']</code>. Duplikat key <code>'fee'</code> = <code>213</code>; key unik <code>'d1','d2','d3'</code> = <code>206</code>. | <b>VERIFIED</b> |
| <b>R2-C02 (</b><b><code>14^3</code></b><b>)</b> | Enumerasi <code>14^3 = 2,744</code> memberi <code>169 incomplete / 36 conflict</code> (berbeda dari <code>R §04 L137</code> yang menulis <code>151/54</code>) | Output aktual: <code>CONFIG_INVALID=512, BLOCK=1953, BUY=37, SELL=37, NONE=205</code>, <b><code>DIR_INCOMPLETE=169, DIR_CONFLICT=36</code></b>. | <b>VERIFIED</b> |
| <b>R2-C03 (</b><b><code>X1 BAD</code></b><b>)</b> | <code>R-Py</code> meloloskan <code>BUY</code> saat <code>X1 = (HEALTH_READY, 'BAD')</code> | Output aktual: <code>('BUY', 'CONSENSUS_OK')</code> karena cabang <code>X1</code> hanya memeriksa whitelist <code>('SELL','EXIT_BUY','EXIT_BOTH')</code>. | <b>VERIFIED</b> |
| <b>R2-C07 (</b><b><code>AG-05</code></b><b>)</b> | <code>stress == -500</code> lolos dan <code>allow_entry_on_lock=True</code> melewati freeze | Output aktual: <code>stress=-500 -> (True, 1.00, 'RESERVED_AND_APPROVED')</code>; <code>lock_step=1 + allow_entry_on_lock=True -> (True, 1.00, 'RESERVED_AND_APPROVED')</code>; <code>allow_entry_on_lock=False -> (False, 0, 'LOCK_ENTRY_FROZEN')</code>. | <b>VERIFIED</b> |
| <b>Q-F1 (25 Buffer)</b> | <code>base = 9 + (k-1)*5</code> di <code>R §11A</code> bertabrakan di indeks <code>9</code> (<code>active_tf_mask</code>) dan jika digeser bertabrakan dengan <code>[24] seq_end</code> | Output aktual: <code>TF1=[9..13], TF2=[14..18], TF3=[19..23]</code> -> tabrakan indeks <code>9</code> terbukti. Tata letak 27-buffer <code>[0] seq, [1..9] core, [10..24] 3x5 TF, [25] checksum, [26] seq</code> bersih dari tabrakan. | <b>VERIFIED</b> |

## 6. Celah, Catatan Kritis & Hal yang Belum Diverifikasi Independen

1. <b>Catatan </b><b><code>SESSION_ID</code></b><b> Codex:</b> Di dalam entri jurnal Codex tertulis <code>SESSION_ID: UNKNOWN</code>; AG melengkapi dari log orkestrator: <code>01a2c0ca-b5b8-72b0-9472-064400e49013</code>.
2. <b>Skrip Probe Tambahan Tidak Disimpan:</b> Codex tidak melampirkan file skrip Python mandiri untuk probe tambahannya (hanya output inline). AG telah mereproduksi seluruh 9 probe utama di atas secara independen.
3. <b>Klaim Dokumentasi Eksternal MetaQuotes (</b><b><code>IndicatorCreate</code></b><b> 64 elemen incl. </b><b><code>IND_CUSTOM</code></b><b>, </b><b><code>OrderSend</code></b><b>, </b><b><code>OnTradeTransaction</code></b><b>, </b><b><code>OrderCalcMargin</code></b><b>, </b><b><code>Account Properties</code></b><b>, buku kalender MQL5):</b> <b>Tidak diverifikasi ulang terhadap web/dokumen MetaQuotes pada giliran ini</b> (<code>NOT INDEPENDENTLY VERIFIED THIS TURN — dikutip oleh Codex</code>).
4. <b>Keseimbangan </b><b><code>OD-02</code></b><b> (</b><b><code>DISARMED</code></b><b> vs </b><b><code>Q44.2</code></b><b>):</b> Repo <code>H53</code> memang menetapkan <i>"selalu DISARMED"</i>; menjaga <code>DISARMED</code> sebagai baseline keselamatan aktif selama <code>HOLD</code> adalah <b>benar</b>, sambil tetap mempertahankan opsi <code>PROTECTION</code> & <code>AUTO_RESUME</code> (<code>Q44.2</code>) di daftar keputusan pemilik (<code>OD-02</code>) tanpa menghapus fleksibilitasnya.
5. <b>Runtime MT5, Strategi Tester, Broker Live/Demo:</b> Tetap <b><code>NOT VERIFIED</code></b>.

## 7. Keputusan Pemilik yang Tetap <code>OPEN</code> (<code>HOLD</code>)

Lima keputusan terpisah tetap menunggu persetujuan eksplisit pemilik (tidak digabung menjadi satu paket):

1. <b>OD-01 (Prioritas):</b> Pertahankan tabel 5 pasang bebas (<code>H173</code> + freeze) vs ubah ke 3-step / <code>STEP</code> unlimited (<code>Q47</code>), plus kejelasan <code>BasketCostBuffer</code> vs <code>P</code> net.
2. <b>OD-02:</b> Otoritas restart (<code>DISARMED</code> vs <code>PROTECTION</code> terbatas vs <code>AUTO_RESUME</code> <code>Q44.2</code> dengan seluruh guard).
3. <b>OD-03:</b> Kebijakan late fill terlindungi saat hanya entry diblokir (<code>MANAGE_PROTECTED</code> vs <code>CLOSE_ALL</code>), dan konflik <code>MinFillRatio</code> (<code>H</code> vs <code>ACCEPT Q53</code>).
4. <b>OD-04:</b> Saat veto entry sudah diketahui pra-close, apakah close-leg reversal tetap jalan atau posisi lama ditahan (reverse-open tetap dilarang saat veto).
5. <b>OD-05:</b> Pisahkan cooldown protektif dari streak uang (tetap <code>streak</code> untuk <code>SL</code>/guard nonnegatif vs reset bila positif).

> <b>Status Akhir:</b> <code>P1 HOLD / NOT READY / DISARMED / IMPLEMENTATION BLOCKED</code>. Tidak ada perubahan repository Git.
</content>
</page>
---

## CA-01 · Audit silang PIN, MTF, siklus sinyal dan permission · HOLD

Source: https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5 as of 2026-12-29T09:43:46.633Z:
<page url="https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"CA-01 · Audit silang PIN, MTF, siklus sinyal dan permission · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 HOLD · NOT READY / DISARMED</b> · 29 Desember 2026 WIB · ChatGPT · CA01-20261229-CHATGPT-01<br />Dasar utama <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>, pembaruan <b>MDR-20261229-02</b> di dalam halaman berheader -01. Nomor mengikuti Q-P1.n dan ID topik. Label P = substansi eksplisit Ey, S = bukti sebagian, H = riwayat. Seluruh solusi di bawah <b>PROPOSED</b>. Tidak mengubah persetujuan, OD, default atau kewenangan.

## Hasil utama

<b>PARTIALLY VERIFIED.</b> Ada 13 temuan desain dan spesifikasi. Enam berprioritas P0 karena dapat menghasilkan arah palsu, entry ganda, izin keliru atau close yang salah. Enam P1 perlu diselaraskan sebelum spesifikasi dapat diuji konsisten. Satu P2 menyangkut pelaporan alasan. Prioritas ini penilaian auditor. Belum ada bukti cacat berjalan pada EA produksi.

- <b>Kasus paling berbahaya</b> · Pada 10.30, arah M3/M10/M30 berubah dari BUY/SELL/BUY ke SELL/BUY/BUY. Keduanya tidak selaras. Membaca M10 baru dan M3 lama sementara M30 BUY dapat menciptakan BUY palsu.
- <b>Konflik waktu</b> · Filter pulih pada 10.10.20. Satu bar M3 penuh baru selesai 10.15. CROSS M3 yang dikonfirmasi 10.12 sudah habis tepat 10.15 jika berlaku satu bar. Memperpanjang sinyal untuk memenuhi waktu konfirmasi melanggar umur asli.
- <b>Konflik izin</b> · Ketika izin memblokir entry, arah SELL dapat tetap perlu diketahui untuk mengelola BUY lama. Mereduksi keduanya menjadi NONE menghilangkan bukti pembalikan. Keputusan close tetap di OD-04.
- <b>Hasil hitung</b> · 28/28 kelompok pemeriksaan sintetis lulus. Dua formulasi kelayakan cocok pada 98.784 kombinasi lima slot dalam domain uji. Hasil ini menguji model audit tertulis di lampiran, tanpa menguji implementasi EA, agen tester atau broker.

## 1 · Batas modul dan kontrak PIN

### CA01-01 · P1 · Peran dan identitas slot

<b>Q4b, PIN.MTF, Q12, Q18 \[P\] · Q15, Q17 \[S\] · Q1–Q2 \[H\] · R2-C01.</b> Ey menyatakan “masing-masing bisa dikustomisasi menjadi Permission sesuai kebutuhan strategi.” Penyederhanaan ke tiga slot selalu Directional menghilangkan konfigurasi dua arah + satu izin ketika R1 punya fungsi tersendiri. Sebaliknya, tiga izin aktif tanpa Directional tidak dapat memilih BUY atau SELL. Kunci simbol × tujuan juga tidak cukup untuk membedakan E1 dan E2 dalam cache.<br /><b>Usulan dan uji</b> · Simpan identitas fisik slot, peran efektif dan konteks simbol terpisah. Dari 27 susunan OFF/D/P, 8 tanpa arah, 19 mempunyai sumber arah. Validasi per simbol setelah override. Uji D/D/P + R1 + X1, semua izin, semua OFF, penggantian peran, X1 ganda dan provider dengan kapabilitas salah. Slot wajib hilang atau di-pause harus terlihat gagal tanpa mengecilkan himpunan syarat. Pemetaan ulang slot fisik tetap terbuka.

### CA01-02 · P0 · Kontrak buffer tumpang tindih dan pembacaan campuran

<b>Q18 \[P\] · Q-E \[H\] · R §11A baris 414–429 · G butir 4–5.</b> Pada rancangan 25 buffer, tiga kelompok × lima mulai indeks 9 menimpa <code>active_tf_mask</code>. Mulai 10 berakhir di 24 dan menimpa <code>seq_end</code>. Angka versi, bilangan bertanda dan representasi 52/53 bit belum memiliki satu definisi lintas dokumen. READY agregat dapat menyembunyikan enum ilegal di TF aktif.<br /><b>Usulan dan uji</b> · Satu tabel field berindeks unik per versi untuk provider dan reader. Kandidat 0 awal, 1–9 inti, 10–24 detail, 25 checksum, 26 akhir lolos hitungan ruang saja. Versi ringkas tetap boleh bila dapat menunjukkan kesetaraan diagnostik. Periksa jumlah hasil baca, tipe, domain, nilai kosong, identitas, mask persis, waktu dan konsistensi seluruh TF. Dua nomor urut genap sama belum mengatasi penulis yang mereset nomor setelah reload. Uji payload terpotong, salah tipe, perubahan saat baca, sequence berulang, slot ilegal dengan agregat valid dan data dari generasi lama. Jangan mengunci jumlah buffer.

### CA01-03 · P0 · Pergantian PIN dan pemulihan dapat memutar ulang sinyal

<b>Q4b, Q44.2 \[P\] · Q17 \[S\] · R2-C04 · OD-02.</b> Pada A → B → A, ID provider dan parameter dapat kembali identik. Hash konfigurasi saja tidak membuktikan asal instance. Memasukkan generasi baru ke ID saja juga membuat BUY historis terlihat baru.<br /><b>Usulan dan uji</b> · Cocokkan profil efektif per simbol, provider, versi, kontrak, peran, mask, TF dan generasi yang ditunggu. Putuskan kaitan kandidat lama, bangun baseline dari pembacaan lengkap pertama, pertahankan jejak konsumsi dan tunggu perubahan sah. AUTO\_RESUME tidak menyegarkan sinyal. Uji restart, kegagalan sesaat, OFF → ON, A → B → A, cache lama, serta dua simbol dengan override berbeda. Hash EA harus tetap sama ketika provider diganti. Mekanisme fixed slot, dependensi bertingkat dan X1 OFF tanpa berkas masih perlu bukti tester.

## 2 · MTF dan validitas data

### CA01-04 · P0 · Konsensus palsu pada batas bar bersama

<b>PIN.MTF \[P\] · Q-A–Q-E \[H\] · P1-C11 · R2-C14.</b> Penutupan TF independen. Pada T 10.10 untuk M3/M10/M30 dalam sesi kontinu, penutupan yang diperlukan ialah 10.09 / 10.10 / 10.00. Clock M3 saja melewatkan 10.10. Pada 10.30, waktu M3 10.27 tetap ≤ T namun sudah salah. Contoh BUY palsu di atas berlaku pula untuk dua provider yang selesai bergantian.<br /><b>Usulan dan uji</b> · Evaluasi saat salah satu sumber relevan berubah. Bandingkan waktu tiap TF dengan bar terakhir yang seharusnya sudah tertutup pada T. Tunggu hanya sumber yang jatuh tempo, pertahankan nilai lain jika masih tepat. Terapkan satu batas waktu dan satu hasil akhir per simbol dan T. Jika gagal, blokir T tanpa order susulan. Bedakan bar pembawa M1 dari bar data sumber. Bandingkan shift 1 dengan metadata pembawa T0 untuk riwayat, tick terlambat dan M1 hilang. Keduanya belum terbukti. Harga bar berjalan dilarang dalam model closed-bar.

### CA01-05 · P1 · Kesehatan data, NONE, jeda pasar dan repaint

<b>Q5, Q-E \[H\] · Q20–21 \[S\] · R2-C14.</b> Panah kosong yang sah dapat membiarkan event lama hidup sampai batasnya. Nilai numerik yang hilang, indikator warming, nol valid, netral terkonfirmasi dan data basi memerlukan keluaran berbeda. STATE persisten tidak membenarkan cache usang. Tidak ada bukti bahwa semua indikator bawaan sama dengan berkas Examples.<br /><b>Usulan dan uji</b> · Sumber sehat, kehadiran data dan validitas arah dinilai terpisah. Heartbeat mengikuti bar wajib yang berhasil dihitung. Bedakan sesi broker tutup dan lubang data ketika pasar buka. Periksa seluruh lookback cross, termasuk bar sebelum pemicu. Bandingkan snapshot pertama yang valid dengan hitung ulang memakai riwayat identik. Pisahkan koreksi histori dari perubahan nilai indikator dan dari transisi NOT\_SYNCED → READY. Uji Jumat → Senin, libur broker, gap intrasesi, warmup nol, panah kosong dan inkonsistensi waktu. Rekonstruksi riwayat tidak boleh menghasilkan entry retrospektif.

### CA01-06 · P1 · Umur memiliki tiga definisi

<b>Q8, Q20 \[S\] · H91–99 · U89,133–139 · R2-C14.</b> H menghitung dari observasi EA. U memakai bar pemicu sebagai 1. R memakai indeks mulai 0. Dua indeks terakhir setara hanya bila dikonversi konsisten. Event asal indeks 3, pertama terbaca di indeks 5, N=2, sudah habis. Umur sejak observasi memberi nol dan berpotensi meloloskannya.<br /><b>Usulan dan uji</b> · Satu penghitung bar tertutup TF sumber. Padanan uji <code>0 ≤ age < N</code> dan tampilan <code>age+1 / N</code>. STATE persisten tetap perlu sumber sehat. CROSS N=1 aktif sampai penutupan TF sumber berikut dalam model ini. Pengulangan searah tidak menggeser asal. Arah lawan mengganti. Uji N−1/N, panah searah persis saat habis, deteksi lambat, tidak ada tick, dan arah tetap sesudah N. Aturan pemicu baru setelah habis masih perlu dipasangkan dengan definisi provider. Pisahkan jenis deteksi dari umur, hindari dua pengaturan umur yang memperpanjang satu sama lain.

## 3 · Siklus sinyal dan konsumsi

### CA01-07 · P0 · Perubahan izin atau waktu polling menerbitkan entry kedua

<b>Q7–Q9, Q21 \[S\] · Q24–25 \[P\] · U136–139 · R T17.</b> Menyertakan waktu polling, seluruh referensi bar terbaru, atau perubahan R1/X1 di ID mencetak identitas baru untuk BUY yang tetap. Setelah SL menutup posisi, batas satu posisi tidak mencegah entry ulang. Menggunakan arah saja juga membuang CROSS baru yang sah.<br /><b>Usulan dan uji</b> · Gunakan satu catatan kesempatan per simbol dan tujuan, terikat konfigurasi dan generasi. Identitas pemicu berasal dari episode arah dan asal kejadian Directional yang sah. Pisahkan waktu lahir dari waktu baca. Simpan perubahan izin sebagai alasan evaluasi. BUY → BLOCK → ALLOW setelah konsumsi tetap habis. BUY → NA → BUY setelah gangguan kesehatan membentuk baseline. BUY → NONE sah → BUY dapat menjadi episode baru bila predikat memang terpicu kembali. Bedakan NONE akibat konflik, putus data, expiry dan netral. Uji SL, polling berulang, origin Directional yang benar-benar baru, perubahan izin, serta pemulihan intent yang hasilnya ambigu. Jangan memberikan kesempatan kedua dari percobaan yang sama.

### CA01-08 · P1 · Jendela konfirmasi dan retry tidak selalu beririsan

<b>Q7, Q9–10 \[S\] · R T17, X04 · Q54–55 \[P\] · OD-03/04.</b> R T17 mengizinkan kesempatan belum dikonsumsi saat R1 kembali ALLOW. Q7 meminta satu bar penuh setelah filter selesai. Belum jelas apakah izin PIN, R1, spread dan jadwal memakai aturan persis sama, atau apakah TF izin ikut memilih clock ENTRY tercepat.<br /><b>Usulan dan uji</b> · Untuk kejadian lama, awal kelayakan mengikuti akhir konfirmasi terakhir yang disyaratkan. Batas akhirnya yang paling awal dari seluruh expiry yang berlaku. Jendela kosong menghasilkan nol kesempatan. Pada contoh 10.10.20, bar 10.09–10.12 hanya sebagian. Bar penuh pertama 10.12–10.15. CROSS 10.12 habis ketika bar penuh selesai. CROSS baru 10.15 dinilai dengan asalnya sendiri. Uji blokir kedua di tengah bar dan dua filter yang tumpang tindih. Batasi retry pra-submit ke kesempatan yang sama. Saat pending terpicu atau fallback, periksa ulang keterkaitan, kesehatan, umur dan izin. Jangan mengulang request ambigu. Nasib pending broker dan reverse tertunda tetap terbuka.

## 4 · Permission, exit dan prioritas

### CA01-09 · P0 · Izin satu arah dapat bocor ke arah sebaliknya

<b>Q12 \[P\] · Q13–16, Q21 \[S\] · R2-C01/C02.</b> Dalam varian izin per arah, ALLOW\_BUY dan ALLOW\_SELL sama-sama bernilai benar jika direduksi menjadi boolean. Keduanya tidak mengizinkan arah yang sama. Satu TF hilang juga berpotensi dibuang seperti OFF. Keduanya melonggarkan AND.<br /><b>Usulan dan uji</b> · Pertahankan arah konsensus terpisah dari kelayakan entry. Uji izin menggunakan irisan arah yang diperbolehkan untuk TF aktif, kemudian untuk seluruh Permission dan R1 aktif. Pada izin biner cukup kedua arah atau tidak ada. NA menahan entry dan tidak menutup posisi sendiri. Pertahankan reason asli. R1 tidak mengganti E3 Permission. Seluruh 512 kombinasi tiga TF izin dalam model menghasilkan 7 kedua arah, 19 hanya BUY, 19 hanya SELL, 466 tidak mengizinkan dan 1 tanpa TF. Varian izin per arah adalah domain uji historis, belum dibekukan.

### CA01-10 · P1 · Arah mentah hilang ketika gerbang ditutup

<b>Signal.Reversal \[P\] · Q10–11, Q13, Q16, Q22 \[S\] · OD-04.</b> BUY lama, semua Directional SELL, R1 BLOCK. Jika arah akhirnya menjadi NONE maka sistem tidak lagi dapat membedakan pembalikan dari netral. Jika BLOCK langsung disebut EXIT maka posisi berisiko ditutup tanpa sinyal keluar.<br /><b>Usulan dan uji</b> · Keluarkan arah, izin masuk, alasan dan usulan close secara terpisah. Pada veto, reverse-open dilarang. BLOCK/NA sendiri tidak memicu close. Pada pembalikan yang sah disertai veto, tutup atau tahan serta kemungkinan menunggu konfirmasi sesudah blokir tetap OD-04. Uji veto sebelum close, sesudah submit dan setelah fill parsial, termasuk perubahan sinyal selama proses. Proteksi dan kontrol manual tetap independen. Q11 tidak membenarkan penambahan filter choppy di EA.

### CA01-11 · P0 · X1 dapat menutup posisi dari sinyal yang mendahului fill

<b>Q19, Q23 \[P\] · Q3 \[H\] · S35–43 · R2-C03.</b> Waktu pertama terlihat, waktu buka bar asal dan waktu konfirmasi dapat berbeda. SELL terkonfirmasi 10.09, posisi BUY terisi 10.10, sinyal baru terbaca 10.12. Membandingkan waktu baca saja dapat menutup posisi baru. Sebaliknya CROSS pada bar M3 10.09–10.12 terkonfirmasi sesudah fill 10.10 tetapi waktu buka mendahului fill. Perbandingan waktu buka menolak kejadian ini. Masalah yang sama muncul saat re-arm.<br /><b>Usulan dan uji</b> · Catat asal bar, waktu bukti lengkap tersedia, waktu observasi dan waktu fill dengan satu basis waktu. Bandingkan per posisi managed. Model uji memakai konfirmasi sesudah fill secara ketat, termasuk uji seri waktu sama. Kelayakan event gabungan lintas TF dan aturan seri tetap terbuka. X1 OFF mengabaikan veto. Saat aktif, mode OPPOSITE dan ExitVeto ON adalah dua parameter terpisah. X1 READY/NONE tidak menutup. Payload ilegal atau data basi tidak boleh memicu close dan menahan entry ketika veto ON. Uji X1 aktif rusak dengan veto OFF secara terpisah. X1 tidak membuka order.

### CA01-12 · P1 · Kompetisi keputusan dan state lintas simbol

<b>Q2 \[H\] · Q17, Q22, Q26 \[S\] · Q24–25 \[P\] · R2-C10/C17.</b> Guard, basket, X1, manual close dan opposite dapat menunjuk posisi sama. Satu status “consumed” lintas semua posisi dapat melewatkan posisi kedua. Satu ID per siklus dapat menggandakan close saat polling berikutnya. Cache berbasis nama PIN saja berisiko mencampur dua simbol.<br /><b>Usulan dan uji</b> · Evaluasi prioritas sesuai rekonstruksi Q22. Catat semua sebab, satu tindakan efektif per target dan intent, rekonsiliasi sebelum membuka eksposur. CLOSING tidak boleh membuka risiko baru. Uji dua posisi managed dengan waktu fill berbeda, satu posisi eksternal, dua simbol dengan provider sama, X1 dan basket bersamaan, serta restart sebelum hasil broker. Penempatan konsumsi permanen pada lifecycle intent dan perilaku late fill tetap di audit eksekusi.

### CA01-13 · P2 · Angka total menyamarkan konflik reason code

<b>R2-C02 · R123–146 · verifikasi AG.</b> Dua alfabet 343 baris menghasilkan 19/19 dan 7/7 BUY/SELL. Dalam domain 14³, enam permutasi BUY/SELL/NONE memuat arah konflik sekaligus netral. NONE dahulu memberi 169 incomplete dan 36 conflict. Konflik dahulu memberi 163 dan 42. Keduanya menolak 205 dan mempertahankan 37/37. Perubahan prioritas dua alasan itu saja tidak menjelaskan klaim 151/54.<br /><b>Usulan dan uji</b> · Simpan sebab per slot. Tentukan satu alasan utama stabil untuk tampilan dan pertahankan sebab lain untuk audit. Uji hasil dan kode untuk seluruh permutasi. Jangan mengubah keputusan entry karena urutan kolom dashboard.

## 5 · Penyederhanaan yang mempertahankan fungsi

| Duplikasi atau konflik | Usulan batas tanggung jawab | Bukti penerimaan |
| --- | --- | --- |
| Logika indikator di EA dan PIN | PIN menghitung interpretasi serta MTF. EA memvalidasi kontrak dan menggabungkan hasil | Swap provider tanpa mengubah biner EA dan tanpa mewarisi sinyal |
| LEADER/TRIGGER lama, nomor slot, role, tujuan | Satu pemetaan profil efektif. Pisahkan tujuan channel dari alamat slot dan kemampuannya | Dua Directional + Permission + R1 + X1 tetap dapat dibedakan |
| TTL, timer M1 dan umur bar | Satu umur sumber. Batas konfirmasi, retry dan pending hanya membatasi tindakan masing-masing | N−1/N dan tidak ada perpanjangan lewat polling |
| OFF, NONE, NA dan BLOCK dijadikan satu angka | Satu validator untuk kesehatan dan payload. Tampilkan kode ringkas dengan rincian diagnosis | Perubahan tampilan tidak mengubah validitas |
| Hash snapshot dipakai menjadi ID sinyal | Pisahkan integritas pembacaan, asal kejadian dan konsumsi intent | Tidak ada entry ganda setelah SL, reload atau izin kembali |
| Tombol dan filter sebagai jalur keputusan lain | Satu urutan prioritas. UI hanya menampilkan alasan dan mengirim kontrol yang diizinkan | Veto tidak mematikan proteksi |

## 6 · Penelusuran dan batas bukti

- <b>MDR</b> · Cakupan inti Q1–6 termasuk Q4b, Q-A–E, PIN.MTF, Signal.Reversal, Q7–23. Antarmuka ke Q24–26, Q44.2, Q54–55 dan OD-02/03/04. P1-Cxx dan R2-Cxx merupakan register terpisah.
- <b>Git main b9b732e</b> · [H · HANDOFF v1.3 §5](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md#L70-L118) · [S · SPEC v2.1](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/SPEC-v2.1.md#L23-L43). Spesifikasi historis belum diselaraskan.
- <b>Bahan desain</b> · U = p1\_design\_review\_[update.md](http://update.md) baris 79–89, 131–145, 301–303. R = q58\_r2\_independent\_reaudit (1).md §04, §11A, T17, X04. G = q58\_r2\_ag\_independent\_[reaudit.md](http://reaudit.md) butir 4–5. Pembanding <mention url="https://app.notion.com/p/445fe767ef7a811a93aafd0f877892d8">20261229 · Codex · Q58-R2 · Rekonsiliasi C01–C17 dan OD-01–05 · HOLD</mention> dan <mention url="https://app.notion.com/p/445fe767ef7a817f83ccf5994971dd20">20261229 · Antigravity · Independent Verification of Codex Q58-R2 (C01–C17 & OD-01..OD-05)</mention>.
- <b>Rujukan API</b> · [iCustom](https://www.mql5.com/en/docs/indicators/icustom) dan [IndicatorCreate](https://www.mql5.com/en/docs/series/indicatorcreate) untuk dependensi dan urutan argumen. [CopyBuffer](https://www.mql5.com/en/docs/series/copybuffer), [BarsCalculated](https://www.mql5.com/en/docs/series/barscalculated), [iBarShift](https://www.mql5.com/en/docs/series/ibarshift) dan [OnCalculate](https://www.mql5.com/en/docs/event_handlers/oncalculate) untuk pembacaan parsial, waktu bar dan perubahan histori. Jumlah bar saja tidak membuktikan kesesuaian cutoff. [Strategy Tester](https://www.mql5.com/en/docs/runtime/testing) tetap memerlukan bukti build target.
- <b>Urutan audit berikut bila diizinkan</b> · Selesaikan definisi waktu dan sebab di tingkat desain lebih dahulu. Lalu cocokkan dengan recovery, prioritas close dan masa hidup pending. Tidak ada izin menjalankan prototipe, mengubah register, membekukan PRD atau membuka tiket. <b>OD-01–05 HOLD.</b>

<page url="https://app.notion.com/p/445fe767ef7a8120a667f4aad835334a">
CA-01 · Bukti uji sintetis dan reproduksi 28 pemeriksaan
</page>
</content>
</page>
---

## CA-02 · Entry, exit, reversal, pending dan siklus eksekusi · HOLD

Source: https://app.notion.com/p/445fe767ef7a81289fcbd28def9857a6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81289fcbd28def9857a6 as of 2026-12-29T09:59:27.837Z:
<page url="https://app.notion.com/p/445fe767ef7a81289fcbd28def9857a6">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"CA-02 · Entry, exit, reversal, pending dan siklus eksekusi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 HOLD · NOT READY / DISARMED</b> · 29 Desember 2026 WIB · CA02-20261229-CHATGPT-01<br />Dasar <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> MDR-20261229-02 dan <mention url="https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5">CA-01 · Audit silang PIN, MTF, siklus sinyal dan permission · HOLD</mention>. Review desain dan model sintetis. Seluruh mitigasi PROPOSED. Tidak ada persetujuan baru maupun perubahan Git.

## Kesimpulan

<b>PARTIALLY VERIFIED · 7 P0 dan 5 P1.</b> Prioritas merupakan penilaian auditor atas potensi dampak. Handoff lama belum cukup untuk order yang tetap bekerja setelah request selesai. Tiga informasi perlu dibedakan sepanjang siklus, yaitu hasil request, sisa order dan eksposur posisi aktual. Kegagalan memisahkannya dapat menciptakan entry ganda atau menunda proteksi.<br /><b>Contoh inti</b> · Order 1,00 terisi 0,40. Notifikasi cancel datang saat 0,60 tampak tersisa. Deal unik 0,10 baru terlihat sesudahnya. Jika data akhir broker membuktikan total fill 0,50 dan batal 0,50, rekonsiliasi harus memperbaiki angka sementara. Jika broker tetap melaporkan batal 0,60, status masih konflik. Jangan paksa angka agar seimbang. Jika 0,40 sudah ditutup, masih ada eksposur 0,10. Waktu terima notifikasi saja tidak membuktikan kapan broker mengeksekusi deal.

## Bukti yang direproduksi

| Eksperimen | Hasil | Arti |
| --- | --- | --- |
| 360 permutasi unik enam notifikasi, satu duplikat | 90 cancel mendahului semua laporan entry | Nol fill yang terlihat belum membuktikan tidak ada fill |
| Bekukan sisa batal pada saat notifikasi | 210 dari 360 melampaui volume awal | Dua kelompok dapat tumpang tindih. Jangan menjumlahkannya |
| Rekonstruksi dari seluruh tiket unik pada fixture yang sama | 360 dari 360 berakhir pada 50 unit terisi dan 30 terbuka sesudah exit 20 | Fixture ADD saja. Koreksi histori diuji terpisah |
| Fallback · 256 kombinasi boolean | Aturan tiga syarat menerima 32, delapan syarat menerima 1 | Analisis sensitivitas atas syarat usulan. Tidak mengukur kinerja |
| Reverse-open · 512 kombinasi | Syarat flat saja menerima 256, sembilan syarat menerima 1 | Flat tidak menghapus pending dan intent lama |
| <b>18/18 pemeriksaan sintetis lulus</b> sesuai ekspektasi, termasuk reproduksi kesalahan aturan longgar. Lampiran memuat definisi dan sumber yang dijalankan. Tidak semua permutasi dimaksudkan sebagai jejak broker yang mungkin. Tidak ada pengujian MT5 atau Strategy Tester. |  |  |

## A · Penerimaan sinyal sampai submit

### CA02-01 · P0 · Gerbang entry bisa memblokir close dan perbaikan

H108–125,207,213 vs S39–43, Q22, Q44 dan Q50. H207 menerapkan seluruh gerbang dan SL/TP awal pada tiap request. Ketika news aktif, posisi tanpa proteksi bisa tertahan oleh aturan yang semestinya menguji risiko baru.<br /><b>Usulan</b> · Bedakan otoritas tindakan dan kelayakan entry. Entry, penambahan, reverse-open dan fallback melewati seluruh gate. Close managed, pembatalan pending penambah risiko dan repair memeriksa kewenangan, kepemilikan, target, kelayakan broker dan risiko tindakan itu sendiri. DISARMED tidak mengirim request. PROTECTION tidak membuka eksposur. Uji news, rollover, pasar tutup, ticket hilang dan mode startup. Hak cancel spesifik saat recovery tetap OD-02.

### CA02-02 · P0 · Kesempatan sama dapat dikirim dua kali setelah crash

CA01-03/07, H125,209–212,220–224,343–356,385–388. Lampiran A hanya memberi PERSISTED → SUBMITTED. Crash setelah broker menerima request namun sebelum checkpoint berikutnya meninggalkan PERSISTED yang identik dengan crash sebelum kirim. Nomor unik lokal tidak menjamin deduplikasi oleh broker.<br /><b>Usulan</b> · Kaitkan kesempatan, reservasi, intent dan status fallback dalam satu revisi tahan restart. Bedakan reservasi dari konsumsi. Saat pemulihan, periksa PERSISTED, SUBMITTED dan UNKNOWN terhadap order, posisi serta histori. Jangan kirim ulang dari ketiadaan notifikasi atau timeout. Jika bukti tak cukup, tahan risiko baru dan beri alasan. Uji crash sebelum kirim, sesudah kirim, setelah fill, dua checkpoint rusak, pergantian profil dan ID lama yang muncul kembali. OD-02 tetap HOLD.

### CA02-03 · P1 · Tiga jenis retry memiliki anggaran berbeda

Q9–10 \[S\], Q52–53 \[P\], H161,209–210,348–350. Menumpuk retry filter, retry broker dan fallback dapat mengulang opportunity atau memperpanjang deviasi. Retry repair tidak boleh habis karena retry entry.<br /><b>Usulan</b> · Sebelum kirim, periksa kembali umur asli dan semua gate. Setelah kirim, hanya penolakan definitif tanpa efek yang sesuai kategori dapat dipertimbangkan untuk percobaan berikut pada intent yang sama. Catat nomor attempt dan batas deviasi. Untuk ambigu cukup rekonsiliasi. Untuk repair hitung ulang target dari posisi terkini. Uji penolakan lalu spread melebar, dua retcode berbeda, hasil ambigu serta sinyal kedaluwarsa. Jumlah percobaan configurable tetap belum dibekukan.

### CA02-04 · P0 · Perebutan kapasitas dan kebuntuan pending

Q24–26, Q29–33, R2-C10/C17. Dua kandidat berisiko 6 dapat sama-sama lolos jika memakai snapshot sisa 10 yang sama. Sebaliknya larangan global selama semua intent belum terminal bisa membekukan seluruh simbol sepanjang umur satu pending sehat.<br /><b>Usulan</b> · Urutkan FIRST, prioritas khusus bila seri, lalu ID stabil. Reservasi sebelum submit, mutakhirkan sesudah setiap hasil. Bedakan menunggu lokal, order working yang diketahui dan request belum pasti. Sisa working dan fill memakai porsi risiko berbeda tanpa hitung ganda. Jangan mempersempit cakupan blokir global atas ketidakpastian tanpa keputusan. Uji slot tunggal, dua simbol satu cluster, fill parsial, dua trigger pada tick sama dan proteksi yang harus tetap berjalan.

## B · Pending, expiry dan fill

### CA02-05 · P1 · MARKET, LIMIT dan tempat penyimpanan pending tercampur

Q53–55 \[P\], H214,249–252 dan riwayat P1-C07. MARKET default dan LIMIT tersedia. Aturan FOK/IOC untuk market tak dapat digeneralisasi ke semua pending broker. MetaQuotes menetapkan RETURN untuk pending ketika ditempatkan. Trigger virtual yang mengirim market juga tidak menjamin harga batas.<br /><b>Usulan</b> · Validasi jenis request, execution mode, filling, expiration, tick size, stops dan freeze menurut simbol serta jenis operasi. Jika batas harga tidak bisa dijamin, jelaskan semantik profil atau tolak kombinasi. Jangan diam-diam mengganti LIMIT dengan MARKET. Uji gap melewati limit, spread ATR abnormal, simbol tanpa mode yang diperlukan dan kedaluwarsa di luar sesi. Pilihan VIRTUAL/BROKER belum diputuskan.

### CA02-06 · P0 · Fallback setelah cancel membuka eksposur ganda

CA01-08, Q54–57, R2-C05/X04. Hilang dari daftar order aktif tidak membuktikan expiry waktu alami. Cancel manual, veto, penutupan sesi, timeout, SIGNAL expired dan fill parsial memerlukan alasan terpisah.<br /><b>Usulan bersyarat</b> · Jika fallback diaktifkan, periksa expiry waktu alami, final broker terbukti, nol fill kumulatif, event masih sah, gate bersih, sizing/risk baru, kesempatan fallback belum dipakai dan hasil bebas ambiguitas. Simpan penggunaan sebelum submit. Uji cancel bertabrakan dengan expiry, restart sesudah reservasi dan harga melompat saat M3 CROSS habis. Aturan expiry SIGNAL dibanding BARS/MINUTES serta izin fallback tetap HOLD.

### CA02-07 · P0 · Late fill membatalkan asumsi terminal

Q55, OD-03, R2-C11 dan bukti AG. Status cancel final pada satu catatan dapat berkonflik dengan deal yang masuk kemudian. Mengabaikan deal menyembunyikan risiko. Menambah deal tanpa koreksi bukti lain menggandakan volume.<br /><b>Usulan</b> · Verifikasi volume dalam unit langkah volume. Pada bukti final lengkap, diminta = terisi kumulatif + working + batal/berakhir tanpa fill. Untuk posisi terkait pada fixture terisolasi, terbuka = masuk − keluar. Hitung per order dan per posisi secara terpisah. Saat tidak cocok, rekonsiliasi ulang, tahan entry/fallback dan tangani eksposur yang teridentifikasi sesuai kewenangan. Koreksi atau penghapusan deal memerlukan histori terbaru. Jangan menimpa dengan notifikasi lama. Uji duplikasi, urutan terbalik, dua komisi sama, perubahan histori serta sisa 0,10 setelah close. Kelola atau tutup late fill selama veto masih OD-03.

### CA02-08 · P0 · Partial fill membuka celah kepemilikan dan proteksi

H158–160,212–213,346–352, Q25, Q34, Q37, Q50–52, OD-03. H mencatat kepemilikan saat ACTIVE setelah proteksi, padahal partial kecil atau repair gagal mungkin harus ditutup sebelumnya. SELL dengan SL nol lolos jika hanya memakai pembanding SL ≤ open. Trailing OFF historis juga bertentangan dengan Q50.1.<br /><b>Usulan</b> · Kaitkan fill yang terbukti dengan intent segera, kemudian verifikasi hard SL/TP server dan status trailing wajib. Pisahkan keberadaan proteksi dasar, validitas harga dan syarat PROTECTED untuk scale-in. Validasi angka finit positif untuk instrumen target, sisi, tick dan bukti server. SL awal valid tidak otomatis memenuhi syarat scale-in. Jangan melonggarkan stop saat ada tambahan fill. Bila posisi belum dapat dikaitkan, karantina dan alarm. Uji SELL nol, TP hilang, partial di bawah/tepat/di atas batas, close ditolak dan fill susulan saat repair. MinFillRatio vs ACCEPT belum dipilih.

## C · Exit, penutupan dan reversal

### CA02-09 · P1 · Salah target dan benturan close dengan modify

CA01-11/12, Q19, Q22–24, H182,211–213. Dalam hedging, dua posisi searah satu simbol dapat mempunyai waktu fill berbeda. Ticket posisi dapat berubah pada operasi server. Menutup berdasarkan simbol saja dapat menargetkan posisi yang salah.<br /><b>Usulan</b> · Lacak riwayat dengan identifier posisi, pilih ulang ticket aktif, cocokkan akun, ownership, arah dan sisa volume tepat sebelum aksi. Gabungkan alasan close untuk target sama. Jika modify sudah dikirim, rekonsiliasi hasil dan jangan terapkan state lama ke pengganti. Uji X1 hanya sesudah konfirmasi yang memenuhi syarat per fill, partial manual, SL broker bersamaan dan posisi eksternal. Jangan menganggap permintaan close sukses sebagai bukti flat.

### CA02-10 · P0 · Reverse-open mendahului penyelesaian sisi lama

Q10/13/22 \[S\], Signal.Reversal \[P\], OD-04. Posisi nol sesaat bisa disusul fill order lama. Pada hedging, membuka arah berlawanan dapat meninggalkan dua sisi.<br /><b>Usulan</b> · Pisahkan keputusan close dari evaluasi reverse-open. Periksa flat target terkait, tanpa working lama yang dapat menghidupkan sisi lama, tanpa intent ambigu terkait, konsensus, umur, permission, risk, otoritas dan ownership. Terapkan pula gate umum. Veto setelah close menahan pembukaan balik. Bila veto sudah ada sebelum close, pilihan tutup/tahan dan menunggu/batal tetap terbuka. Uji veto di tiga waktu, close parsial, startup, X1, close terakhir basket, perubahan generation dan sinyal lawan baru. Jangan menerbitkan normal entry sebagai pengganti reverse yang diblokir.

### CA02-11 · P1 · Basket diarsip sebelum semua kewajiban selesai

Q26, Q38, Q56–57, H169,182, OD-05. Weekend close atau basket closing dapat melihat posisi nol sementara pending masih hidup. Cooldown dapat dimulai dua kali bila close manual dan SL menghasilkan dua laporan.<br /><b>Usulan</b> · Saat CLOSING, hentikan pending virtual, awasi pembatalan order broker dan semua fill terkait. Periksa posisi, order, intent dan hasil deal per siklus sebelum arsip. Catat sebab dan net terpisah, satu penyelesaian per siklus. Uji hari libur, jeda pasar, penolakan cancel/close dan late fill setelah kondisi tampak flat. Klasifikasi streak, cooldown dan batas siklus reversal masih terbuka.

### CA02-12 · P1 · Jurnal tidak cukup untuk rekonstruksi

H343–356,374,385–391 dan R2-C17. Satu ticket dan satu field state tidak menjelaskan status partial, cancel, repair dan reverse bersamaan. ID intent yang dapat dipakai ulang setelah posisi tutup berisiko ambigu saat histori terlambat.<br /><b>Usulan</b> · Gunakan satu catatan intent dengan hubungan opportunity, attempt, order, deal, identifier posisi, ticket aktif, generation, target, alasan, volume dan waktu server/observasi. Simpan status terpisah hanya jika dapat berubah independen. Pertahankan jejak koreksi dan hubungan close → reverse. Uji pemutaran ulang dalam urutan berbeda, aksi yang sama dua kali, crash antara submit dan persist serta histori belum lengkap. Jangan mengandalkan comment sebagai identitas.

## Penyederhanaan dan batas audit

- Satu jalur validasi risiko baru untuk market, pending ketika memerlukan otorisasi, fallback, re-entry, tambahan dan reverse-open. Satu dispatcher dengan aturan sesuai tindakan untuk close, cancel dan repair.
- Satu rekonsiliasi terhadap posisi, order dan deal. Pisahkan fakta broker dari niat lokal. Gunakan hasil yang sama untuk dashboard, guard dan recovery. Hindari mesin status tunggal yang memaksa satu pilihan antara posisi aktif dan order tersisa.
- Urutan bukti berikut bila diizinkan ialah kapasitas portofolio → proteksi posisi → basket dan account guard → recovery. Belum ada izin pengembangan. <b>OD-01–05, keputusan baru, PRD, tiket, demo dan live tetap HOLD.</b>

## Sumber

H = [HANDOFF v1.3](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md#L207-L224) dan [Lampiran A–D](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md#L343-L391). S = [SPEC v2.1 §4](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/SPEC-v2.1.md#L35-L43). Snapshot Git b9b732e. P = substansi primer, S dalam kurung siku = bukti sebagian.<br /><mention url="https://app.notion.com/p/445fe767ef7a811a93aafd0f877892d8">20261229 · Codex · Q58-R2 · Rekonsiliasi C01–C17 dan OD-01–05 · HOLD</mention> dan <mention url="https://app.notion.com/p/445fe767ef7a817f83ccf5994971dd20">20261229 · Antigravity · Independent Verification of Codex Q58-R2 (C01–C17 & OD-01..OD-05)</mention>. Kasus AG digunakan sebagai pembanding. Skrip asli AG tidak dijalankan ulang.<br />MetaQuotes · [OrderSend](https://www.mql5.com/en/docs/trading/ordersend) · [Urutan transaksi dan koreksi deal](https://www.mql5.com/en/docs/event_handlers/ontradetransaction) · [Filling pending](https://www.mql5.com/en/docs/constants/tradingconstants/orderproperties) · [Identitas posisi](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties). Dokumentasi API tidak membuktikan perilaku broker target.

<page url="https://app.notion.com/p/445fe767ef7a8124a755cfc7e17c55e4">
CA-02 · Bukti 18 pemeriksaan dan 360 urutan notifikasi · HOLD
</page>
</content>
</page>
---

## CA-03 · Position sizing, modal minimum dan risiko portofolio · HOLD

Source: https://app.notion.com/p/445fe767ef7a8107a287efe309b053fb

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8107a287efe309b053fb as of 2026-12-29T10:05:43.411Z:
<page url="https://app.notion.com/p/445fe767ef7a8107a287efe309b053fb">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"CA-03 · Position sizing, modal minimum dan risiko portofolio · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 HOLD · PARTIALLY VERIFIED · NOT READY / DISARMED</b> · CA03-20261229-CHATGPT-01 · 29 Desember 2026 WIB<br />Dasar <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/445fe767ef7a81289fcbd28def9857a6">CA-02 · Entry, exit, reversal, pending dan siklus eksekusi · HOLD</mention> · Git b9b732e. Audit desain. Seluruh koreksi berstatus PROPOSED. Prioritas risiko ditetapkan auditor untuk pembahasan. Belum ada keputusan baru.

## Kesimpulan

<b>12 temuan · 7 P0 dan 5 P1.</b> Angka ini mencakup pendalaman temuan sebelumnya. Jangan menjumlahkannya sebagai risiko unik lintas audit.

- <b>Ukuran lot</b> ditentukan dari risiko per transaksi. <b>Izin menambah eksposur</b> juga membutuhkan ruang simbol, cluster, portofolio, basket, guard dan margin. Lolos satu pemeriksaan tidak menggantikan pemeriksaan lain.
- <b>Fixed lot dan batas satu posisi</b> dapat berjalan bersama. Satu posisi hanya membatasi jumlah. Jika lot tetap melanggar risiko pada SL ATR terkini, Q29 REJECT berlaku. Jangan mengubah lot, jarak SL atau profil secara diam-diam. Q28 DYNAMIC terkait alokasi multi-posisi. Rumusnya belum disahkan.
- <b>Capital Feasibility</b> perlu membedakan modal minimum karena risiko lot terkecil, modal karena margin, batas nominal dan blokir operasional. Jika hambatannya izin, spesifikasi atau cap nominal, tambahan modal belum tentu membantu.

## Bukti numerik sintetis

51.840 baris model ukuran dibandingkan dengan enumerasi semua volume legal dalam fixture integer. Nol perbedaan, nol fixed lot diterima dengan volume yang berubah. Dari 12.960 kasus ukuran otomatis, memaksa volume minimum melampaui anggaran pada 7.842 kasus. Pembulatan ke terdekat menghasilkan volume di atas anggaran pada 3.122 kasus. Kedua kelompok bisa bertumpang tindih. Ini domain buatan tanpa bobot probabilitas. Tidak ada data akun atau hasil broker.

## A · Harga, volume dan kelayakan modal

### CA03-01 · P0 · Risiko dihitung sebelum harga akhir

Q34–35, Q43, Q50–53 · H117–124,146–161. Tick pembulatan, spread atau pergeseran fill dapat mengubah jarak efektif. Dua unit dengan risiko awal 99 per unit muat dalam 200. Pada 101 hasilnya 202. Stop yang dipindah untuk lolos minimum mengubah risiko dan RR.<br /><b>Usulan</b> · Gunakan ATR bar referensi tertutup. Bentuk harga akhir pada grid tick, cek sisi dan jarak setelah pembulatan, hitung ulang RR, risiko dan batas sebelum kirim. Pisahkan batas strategi MinSL/MaxSL dari stops/freeze sesuai jenis operasi. Hitung ulang saat fill. Uji BUY/SELL, gap, tick berbeda dari point, jarak persis batas dan satu tick di luarnya. Spread berbasis ATR Q43 harus independen dari pengali SL historis H119 kecuali profil memilih basis tersebut.

### CA03-02 · P0 · Pembulatan dan penyamaan FIXED dengan sizing otomatis

Q27–30 · H138–153. Minimum lot dan step menentukan apakah ada solusi. Membulatkan ke atas atau menaikkan volume nol ke minimum mematahkan STRICT. Volume valid per order dapat melebihi batas kumulatif satu arah karena pending atau posisi lain.<br /><b>Usulan</b> · Gunakan satu validator volume. Mode otomatis memilih volume legal terbesar di bawah target dan batas yang berlaku, kemudian memverifikasi ulang nilai uang pada volume tersebut. FIXED menguji nilai yang diminta persis. Tolak ketidaksesuaian grid, min/max, batas arah, kuota order dan cap tanpa risk bypass. Uji volume diskret non-desimal, min tidak sama dengan step, simbol dengan alias, volume lain yang tidak dikelola dan jumlah order broker.

### CA03-03 · P1 · Kerugian per lot dan risiko bersih bercampur

Q27, Q34, Q53 · H146–153,169. Estimasi laba/rugi harga dalam mata uang akun perlu dipisahkan dari biaya aktual dan biaya masa depan. Jika harga open sudah memakai ask BUY dan exit memakai bid, menambah spread yang sama lagi mengurangi lot dua kali. Mengabaikan biaya keluar yang belum dibukukan dapat melebihkan ruang.<br /><b>Usulan</b> · Tolak hasil kalkulasi gagal, tidak finit, nol atau tanda salah untuk SL awal. Verifikasi kerugian pada volume akhir dengan harga dan kurs terbaru. Pisahkan risiko harga, biaya telah tercatat dan asumsi biaya tersisa. Dokumentasikan komponen yang masuk tiap cap. Jangan memungut ulang komisi awal saat menghitung net basket. Uji akun lintas mata uang, perubahan kurs, komisi dua sisi dan instrumen yang tidak menerima satu lot sebagai ukuran transaksi.

### CA03-04 · P1 · Modal minimum tunggal menyembunyikan hambatan

Q29–30, Q45–46 · H146–154,235–240. Jika risiko minimum per transaksi 12 dan batas 1%, RiskBase minimum bersyarat 1.200. Balance 1.500 dan equity 900 tetap gagal. Jika ruang nominal tersisa 11, angka 1.200 tidak memecahkan masalah. FIXED yang lebih besar memerlukan perhitungan sendiri.<br /><b>Usulan</b> · Dashboard menampilkan simbol, mode, volume min/permintaan/legal, risiko minimum dan aktual, RiskBase, margin proyeksi, batas pengikat, waktu data dan alasan. Hitung kebutuhan basis risiko sebagai kerugian volume uji dibagi fraksi positif saat asumsi tetap. Tampilkan estimasi modal hanya bila batas lain dapat dihitung dan konsisten. Pisahkan INSUFFICIENT CAPITAL, CAP, INVALID SPEC, DATA dan GATE. Tanpa rekomendasi top-up otomatis. Uji basis nol, komponen tidak diketahui, equity turun, maksimum posisi tercapai dan fixed lot di atas minimum.

## B · Risiko berlapis

### CA03-05 · P1 · DYNAMIC belum punya aturan pembagian

Q24–25, Q27–28, Q36. Membagi ulang sisa anggaran dengan jumlah maksimum posisi dan kemudian membaginya lagi dengan slot kosong memperkecil ukuran tanpa aturan owner. Mengalokasikan seluruh sisa ke posisi pertama pun menghilangkan ruang untuk sinyal kedua.<br /><b>Usulan</b> · Bedakan target per trade, sisa cap agregat dan kebijakan pembagian. Satu posisi tidak memerlukan pembagian antar-slot. Multi-posisi perlu pembanding alokasi setara dan alokasi sisa yang dibatasi target. Tolak fixed lot yang tidak muat sesuai default. Uji batas 1/2/3 posisi, termasuk posisi pertama sudah protected dan working order. Tidak memilih bobot atau rumus DYNAMIC.

### CA03-06 · P0 · Override melonggarkan cap induk

Q27–33, Q36 · H129–141. H lama memakai cluster hanya untuk jumlah posisi. Override angka persen tanpa memperhitungkan pemakaian aktual dapat mengizinkan eksposur melebihi cluster. Contoh sisa global 30, cluster 2, simbol 30. Ruang uang efektif 2 bila cluster aktif dan 30 bila lapis itu nonaktif, sebelum gate lain.<br /><b>Usulan</b> · Resolusi profil sekali per simbol, sertakan asal nilai dan unit. Hitung ruang masing-masing cap dalam unit sejenis setelah pemakaian dan reservasi. Ambil minimum hanya di antara batas sejenis. Jangan menjumlahkan beban yang sama antara cluster dan global. Cluster OFF hanya meniadakan aturan cluster opsional. Jika mapping wajib hilang atau ganda pada Static Single Cluster, jangan memilih cluster paling longgar. Uji perpindahan cluster dengan posisi lama dan alias ganda. Mandat keras harus tetap berlaku.

### CA03-07 · P0 · Risiko dari open dan dari harga kini tidak ekuivalen

Q25–26, Q38–41 · H120–122,169–174. BUY open 100, harga likuidasi 140 dan SL 105. Risiko harga dari open tanpa kredit profit nol, tetapi potensi penurunan dari sekarang 35 per unit. Net 40 dikurangi 35 lalu risiko baru 6 menjadi −1. Menggunakan nol menghasilkan +34. Status PROTECTED tidak menghapus potensi penurunan.<br /><b>Usulan</b> · Pertahankan dua ukuran. Risiko terbuka dari entry dibatasi tanpa kredit stop profit. Stress basket memakai perubahan dari harga likuidasi terkini ke stop, biaya sisa dan eksposur kandidat satu kali. Equity guard menguji cakupan seluruh akun. Jangan kurangi rugi floating yang sudah ada untuk kedua kali. Uji SELL simetris, beberapa stop BE serentak, posisi eksternal dan perubahan RiskBase tanpa entry baru.

### CA03-08 · P0 · Batas entry menerima kondisi yang memicu close

H121,171–174 · Q26, Q47–49. H121 mengizinkan proyeksi net sama dengan negatif Basket SL. H171 memerintahkan close pada kesamaan tersebut. Contoh net −94, tambahan stress 6 dan batas −100. Ketika lock mengizinkan penambahan, floor aktif dapat lebih ketat dibanding Basket SL.<br /><b>Usulan</b> · Uji proyeksi net secara ketat di atas ambang penutupan efektif yang berlaku, termasuk lock jika aktif. Pertahankan pembanding cap nominal terpisah. Ambang nominal dan persentase perlu anchor serta konversi eksplisit. Uji tepat batas dan satu unit akuntansi di kedua sisi. OD-01 tetap terbuka. Izin penambahan saat lock tidak dapat melewati CLOSING.

### CA03-09 · P0 · Margin dan stop-out berbeda unit

H186,249–252 · Q30–31, Q39. Persen margin level tidak dapat dibandingkan langsung dengan nominal stop-out. Estimasi margin satu order mengabaikan posisi dan pending saat ini. Mengurangkan margin working yang sudah masuk snapshot broker sekali lagi juga salah.<br /><b>Usulan</b> · Pisahkan mode persen dan uang berdasarkan akun. Periksa proyeksi margin bebas, rasio bila penyebut positif, aturan stop-out sesuai definisi broker serta buffer yang berlaku. Rekonsiliasi komponen yang sudah dicadangkan broker. Validasi hasil OrderCheck dan detailnya pada request akhir. Jangan menganggap sukses preflight menjamin fill. Uji margin nol, hedging, leverage berubah, mode uang, order eksternal, nilai kosong dan race sesudah check.

## C · Alokasi dan proteksi

### CA03-10 · P0 · Reservasi dilepas terlalu dini

CA02-04/07, OD-03 · Q31–33, Q54–55. Reservasi awal 60, posisi lain 40. Setelah partial, risiko terisi 36 dan working 30. Total 106 terhadap cap 100. Menghitung hanya volume terisi menghasilkan 76. Menahan 60 sekaligus menambah 36 dan 30 juga salah.<br /><b>Usulan</b> · Pindahkan beban per bagian order dan rekonsiliasi ulang harga, SL, biaya dan margin. Catat pelanggaran 6 walau ruang order berikut nol. Pertahankan ketidakpastian secara konservatif sampai ada bukti final. Jangan membuka tambahan. Kebijakan mengurangi eksposur tetap terbuka. Uji fill setelah cancel, crash antara fill dan persist, serta dua order berbeda yang memakai simbol sama.

### CA03-11 · P1 · FIRST sensitif pada urutan loop

Q32 · CA02-04. Polling dapat memberi prioritas ke simbol yang kebetulan berada di baris atas. Pemakaian prioritas custom sebagai kunci pertama akan menggeser kesempatan yang sah lebih dahulu.<br /><b>Usulan</b> · Bedakan waktu arah lahir dari saat seluruh syarat entry pertama terpenuhi. Untuk uji pakai waktu eligible lalu prioritas custom hanya jika seri lalu ID stabil. Cek ulang seluruh cap sesudah tiap penerimaan. Uji pengacakan urutan, trigger virtual berbarengan, perbedaan waktu data dan penolakan kandidat pertama. Definisi waktu FIRST yang otoritatif belum dibekukan.

### CA03-12 · P1 · PROTECTED dapat terlihat impas saat net masih rugi

Q24–25, Q34, Q37, Q50–52 · R2-C06 dan CA02-08. BE harga dengan laba kotor 1 dan biaya tersisa 2 masih rugi 1. SELL SL nol, TP hilang, modify belum terkonfirmasi atau SL sebelumnya yang lebih ketat tidak boleh dibaca sebagai aman.<br /><b>Usulan</b> · Bedakan proteksi dasar terverifikasi, status layak scale-in, dan kelayakan risiko gabungan. Gunakan posisi lama terkait, volume aktual, bukti server, batas harga dan proyeksi net setelah biaya tanpa menghitung dua kali. Uji averaging dengan sinyal baru dan cap penuh. Q25 tidak memberi izin martingale atau melewati cap.

## Penyederhanaan

Satu resolver profil → satu snapshot risiko bertimestamp → satu validator volume dan proyeksi → satu ledger reservasi bersama CA-02. Dashboard membaca hasil yang sama. Pertahankan nilai mentah, ruang bertanda, alasan utama dan semua pelanggaran. Jangan menambahkan sakelar khusus per instrumen untuk formula yang sama.

## Sumber dan batas

[H §6–8](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md#L110-L186) · <mention url="https://app.notion.com/p/445fe767ef7a811a93aafd0f877892d8">20261229 · Codex · Q58-R2 · Rekonsiliasi C01–C17 dan OD-01–05 · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a817f83ccf5994971dd20">20261229 · Antigravity · Independent Verification of Codex Q58-R2 (C01–C17 & OD-01..OD-05)</mention>.<br />MetaQuotes · [ordercalcprofit](https://www.mql5.com/en/docs/trading/ordercalcprofit) · [ordercalcmargin](https://www.mql5.com/en/docs/trading/ordercalcmargin) · [ordercheck](https://www.mql5.com/en/docs/trading/ordercheck) · [marketinfoconstants](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants) · [accountinformation](https://www.mql5.com/en/docs/constants/environment_state/accountinformation) · [mqltradecheckresult](https://www.mql5.com/en/docs/constants/structures/mqltradecheckresult). Tidak ada nilai broker, uji MT5, estimasi profitabilitas atau modal riil. Tidak ada perubahan register, Git, PRD, tiket maupun status trading.

<page url="https://app.notion.com/p/445fe767ef7a81e1862ed965fa8258be">
CA-03 · Lampiran uji logika dan reproduksi · HOLD
</page>
</content>
</page>
---

## CA-04 · Proteksi individual, basket, profit lock dan cooldown · HOLD

Source: https://app.notion.com/p/445fe767ef7a815c976fd249d9739df5

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a815c976fd249d9739df5 as of 2026-12-29T10:07:18.971Z:
<page url="https://app.notion.com/p/445fe767ef7a815c976fd249d9739df5">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-04 · Proteksi individual, basket, profit lock dan cooldown · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 HOLD · PARTIALLY VERIFIED · 29 Desember 2026 WIB</b> · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · [Handoff H](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md) · [SPEC S](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/SPEC-v2.1.md). Lanjutan audit desain. Penomoran CA-04–06 dipakai untuk pengarsipan. Prioritas dan mitigasi adalah usulan auditor. Tidak ada perubahan keputusan, kode produk, tiket atau pengujian MT5.

## Ringkasan · 4 P0 dan 3 P1

Q47 mengunci default desain STEP unlimited. Kebutuhan menyimpan tabel independen sebagai opsi masih OD-01. Q50.1 mengunci hard SL, hard TP dan trailing individual ON. Perhitungan basket tidak boleh melemahkan proteksi posisi.

### CA04-01 · P0 · Proteksi wajib dan aktivasi trailing

H157–160,311, Q37, Q50–52 dan CA02-08. Modul trailing aktif sejak awal tidak berarti SL langsung dipindah ke BE. Jika BE mengirim modify sesudah trailing yang lebih ketat, update terlambat dapat melonggarkan SL.<br /><b>Usulan</b> · Pisahkan status wajib, kesiapan aktivasi dan stop terverifikasi. Saring kandidat harga yang sah lalu gabungkan stop lama, BE dan trail dengan maksimum untuk BUY dan minimum untuk SELL. Satu modify efektif per target. Revalidasi volume, TP dan ticket sebelum kirim. Uji status request ambigu, freeze, partial close manual dan respon terbalik. Kegagalan memajukan trail tidak identik dengan hilangnya SL wajib.

### CA04-02 · P1 · STEP dan tabel independen berbeda

Q47, H173 dan OD-01. Uji formula kandidat floor = 30 + 100 × floor((peak − 150)/100) sejak 150. Pada 220 → 55, tabel contoh menutup dan STEP menahan. Pada 250 → 100, hasil berbalik. Dari 309.876 pasangan peak dan net akhir integer, keputusan berbeda 56.230 kali. STEP sendiri menutup pada 53.730 pasangan dan tabel sendiri pada 2.500. Ini perbandingan dua titik, tanpa distribusi harga.<br /><b>Usulan</b> · Jangan konversi profil lama diam-diam. Simpan semantik formula bersama versi profil. Bila tabel dipertahankan, gunakan mesin evaluasi floor dan penutupan yang sama, cukup fungsi pembentuk floor yang berbeda. Uji tepat aktivasi, loncat interval, trail nol, P ≥ A dan peak menurun. Status opsi tambahan HOLD.

### CA04-03 · P0 · Rekonstruksi peak menurunkan proteksi

H220–228, Q38, OD-02. Dua lintasan berakhir di 240, tetapi peak 240 menghasilkan floor 30 dan peak 450 menghasilkan 330. Lintasan kedua seharusnya memicu close jika proteksi aktif. Sesudah downtime, net sekarang tidak dapat membuktikan peak. Menggunakan posisi terbuka tertua juga bisa menghilangkan deal awal simbol yang telah flat.<br /><b>Usulan</b> · Persist identitas siklus, batas awal, peak teramati, floor tertinggi dan latch close. Jangan beri label faktual pada rekonstruksi tanpa data. Uji checkpoint rusak, perubahan profil, siklus lintas hari dan profit intrabar yang hilang saat offline. Wewenang mengelola posisi lama tetap mengikuti recovery.

### CA04-04 · P0 · Perhitungan net dua kali

H169, Q38, CA03-03. Partial close memindahkan floating menjadi realized. Sebelum close 42 floating dikurangi biaya 2 = 40. Sesudahnya 20 realized dan 22 floating dikurangi biaya 2 tetap 40. Biaya lain dengan nilai sama dan ticket berbeda mengubah net menjadi 38.<br /><b>Usulan</b> · Rekonsiliasi satu snapshot per siklus, bedakan deal, posisi dan koreksi. Periksa swap, fee, komisi dua sisi, partial manual dan transaksi saldo. Uji notifikasi berulang serta pergantian hari. Jangan mengaktifkan floor dari gabungan realized baru dan floating lama.

### CA04-05 · P0 · CLOSING kalah oleh pembaruan net

H167–178, CA02-11, Q26, Q48–49. Trigger bukan akhir siklus. Setelah sebagian posisi keluar, sisa bisa kembali untung. Menghitung ulang syarat tanpa latch memungkinkan entry atau mengarsipkan basket saat masih ada pending.<br /><b>Usulan</b> · Satu latch yang tahan restart. Kumpulkan sebab bersamaan dan catat urutan prioritas. Arsip sesudah posisi, order dan intent terselesaikan serta deal cocok. Dari 16 kombinasi abstrak hanya satu aman untuk arsip. Uji late fill, penolakan close, penghentian sesi dan profit pulih sesudah trigger.

### CA04-06 · P1 · Unit dan biaya berubah di tengah siklus

H170–175, Q26, Q48, CA03-08. Jika persentase memakai equity bergerak, ambang dapat melonggar ketika equity turun. Jika P sudah net tetapi biaya yang telah dibukukan ditambahkan lagi sebagai buffer, floor dapat mencapai activation.<br /><b>Usulan</b> · Catat unit, basis dan konversi nominal pada awal siklus. Bedakan biaya tersisa dari biaya dibukukan. Tampilkan floor efektif. Uji TP dan activation bersamaan, floor tepat tersentuh, override saat ada posisi dan penambahan yang menghabiskan headroom. Anchor, biaya dan izin penambahan tetap OD-01.

### CA04-07 · P1 · Cooldown, churn dan loss streak

Q11, Q48–49, OD-05. SL dapat menutup positif, profit lock dapat berakhir negatif. Basket yang tetap aktif karena simbol B dapat menutupi sinyal berulang simbol A.<br /><b>Usulan</b> · Bedakan sebab proteksi, hasil uang dan konsumsi event. Catat satu hasil final per siklus. Uji net negatif, nol, positif untuk setiap sebab dan koreksi terlambat. Ukur frekuensi per simbol sebelum menambah guard. Jangan menyimpulkan aturan reset atau arti opsi Q49 yang hilang.

## Batas

Uji logika terlampir. Tabel bebas hanya fixture reproduksi dari pembahasan OD-01. Tidak ada pemilihan mode atau kalibrasi.

<page url="https://app.notion.com/p/445fe767ef7a817b9941efb2f08916b6">
CA-04 · Lampiran uji logika dan reproduksi · HOLD
</page>
</content>
</page>
---

## CA-05 · Account Guard, restart, recovery dan jadwal · HOLD

Source: https://app.notion.com/p/445fe767ef7a8151b7e8f4c7d00ac03a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8151b7e8f4c7d00ac03a as of 2026-12-29T10:08:03.095Z:
<page url="https://app.notion.com/p/445fe767ef7a8151b7e8f4c7d00ac03a">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-05 · Account Guard, restart, recovery dan jadwal · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 HOLD · PARTIALLY VERIFIED · 29 Desember 2026 WIB</b> · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · [Handoff H](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md) · [SPEC S](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/SPEC-v2.1.md). Lanjutan audit desain. Penomoran CA-04–06 dipakai untuk pengarsipan. Prioritas dan mitigasi adalah usulan auditor. Tidak ada perubahan keputusan, kode produk, tiket atau pengujian MT5.

## Ringkasan · 4 P0 dan 3 P1

Q44.2 mendukung AUTO\_RESUME sebagai default desain dan PROTECTION untuk posisi lama. Q41 menghendaki trailing floor internal terus naik. H49, H186, H222 dan H311 belum selaras. Tidak ada penyertifikasian mandat prop firm.

### CA05-01 · P0 · Resume menaikkan hak setelah restart

Q44, OD-02, CA01-03, CA02-02. Profil identik saja tidak cukup. ARMED di file lama dapat mendahului Pause atau HALT. Mengubah status OFF menjadi ARMED karena koneksi pulih menciptakan risiko baru.<br /><b>Usulan</b> · Gunakan batas terendah dari otoritas tersimpan yang terbukti, kebijakan startup dan izin kini. Pertahankan overlay PAUSED/HALT/CLOSING, cek identitas, checkpoint, ownership, intent, guard dan kesegaran. Rebaseline sinyal. Jalur perlindungan untuk posisi lama memerlukan hak serta target yang terbukti. Matriks lampiran menguji batas atas sederhana, tidak membuktikan bahwa semua kegagalan harus meniadakan proteksi. Uji perbedaan akun/server, instans ganda, profil berubah, restart saat reverse dan operator menekan pause sebelum crash.

### CA05-02 · P0 · Nol posisi tidak membuktikan akun bebas risiko

H211–224 dan CA02-07. Kedua slot korup dan tidak ada posisi, namun order broker dapat masih working. Mengandalkan status DISARMED saja tidak membatalkan order. Magic yang mirip tidak cukup untuk kepemilikan.<br /><b>Usulan</b> · Rekonsiliasi posisi, order, deal dan request belum pasti sebelum menganggap eksposur nol. Tampilkan exposure eksternal dan karantina tanpa mengelolanya. Bedakan batas manual, izin cancel dan kepemilikan yang sah. Uji late fill sesudah restart dan histori belum lengkap. Pemulihan spesifik tetap OD-02/03.

### CA05-03 · P0 · Headroom internal dapat menyembunyikan breach eksternal

H186, Q39–42. Equity 950 dan floor internal 900 tampak menyisakan 50. Jika floor eksternal relevan 960, headroom sebenarnya −10 untuk pemeriksaan equity yang sama. Floor basket berbasis net siklus tidak dapat langsung dibandingkan dengan nilai equity.<br /><b>Usulan</b> · Evaluasi setiap mandat menurut metrik, zona waktu dan anchor sendiri. Gabungkan hanya batas bawah equity dalam unit serta cakupan yang sama dengan mengambil yang tertinggi. Pertahankan headroom negatif dalam laporan. Uji internal terus naik setelah modal awal, payout, reset harian, aturan balance versus equity dan posisi eksternal. Tidak menetapkan profil penyedia tertentu.

### CA05-04 · P1 · Reset, arus kas dan anchor

Q40–42, H186,220. Saldo 1.000 menjadi 1.120 setelah deposit 200 dan penarikan 100 berarti selisih bersih di luar arus kas 20. Menyamakan selisih saldo 120 dengan PnL mendistorsi watermark. Riwayat deal tidak merekonstruksi setiap puncak equity intrabar.<br /><b>Usulan</b> · Tandai boundary dan dasar tiap periode. Pisahkan event arus kas dari keuntungan. Jika klasifikasi hilang, tunjukkan operasi dan metrik yang terdampak, coba rekonsiliasi terarah, pertahankan hak kelola lama yang terbukti. Jangan menghapus floor eksternal atau memulihkan entry berdasarkan asumsi. Uji DST, reconnect lintas reset, data terlambat dan payout sebelum reset. Kebijakan saat bukti tidak cukup tetap terbuka.

### CA05-05 · P0 · Filter sebelum jadwal tidak meniadakan risiko pending broker

Q54–57, Schedule.Actions, CA02-06/07. Pending yang telah diterima broker dapat tetap aktif meski jadwal EA memblokir entry. Weekend Close All saat pasar sudah berhenti juga tidak membuktikan akun flat.<br /><b>Usulan</b> · Bedakan trigger virtual dan working broker. Ketika memasuki blok, cegah kiriman baru, identifikasi sisa working yang relevan, lakukan pembatalan sesuai izin dan pertahankan reservasi sampai terbukti selesai. Jika fill terjadi, segera rekonsiliasi proteksi. Aksi tutup atau kelola mengikuti OD-03. Uji pasar tutup dini, spread tinggi, cancel ditolak dan koneksi putus.

### CA05-06 · P1 · Tumpang tindih jadwal menghasilkan celah re-entry

H188–203, Q7, Q56–57. HIGH ±30 menit, rollover ±90 Manage Only dan weekend ±90 Close All untuk managed. Mengakhiri satu filter saat yang lain masih aktif berpotensi memicu konfirmasi terlalu dini.<br /><b>Usulan</b> · Evaluasi seluruh jendela aktif per simbol, satu alasan utama dengan daftar sebab. Gabungkan interval yang tumpang tindih untuk blokir entry, pertahankan tindakan khusus dan latch close. Konfirmasi sesudah semua blokir relevan selesai. Hitung lead sebelum sesi terakhir dan lag setelah pembukaan berikut sesuai jadwal simbol. Uji jendela lintas tengah malam, hari libur, rollover bersamaan weekend dan sesi yang bersebelahan. Konvensi batas waktu lampiran masih usulan.

### CA05-07 · P1 · Kalender kosong dan pengakuan alarm

H201–203, Q46.2, R2-C08/09. Kalender tanpa event relevan berbeda dengan gagal akses. Pemetaan mata uang profit saja dapat menghilangkan berita relevan untuk simbol lintas mata uang. Link cadangan visual tidak menjamin sumber mesin valid.<br /><b>Usulan</b> · Verifikasi sumber, cakupan waktu, timezone, kesegaran dan daftar mata uang atau event per simbol. Bedakan kosong yang terbukti dari NA. Saat filter aktif dan tidak dapat diverifikasi, acknowledgement tidak otomatis memberi izin. UI menampilkan waktu server, impact, nama event, simbol dan akhir blokir. Uji event revisi, kalender kosong, DST, koneksi hilang dan filter OFF. Ketersediaan kalender di tester belum diuji.

## Pengurangan redundansi

Gunakan satu snapshot otoritas untuk gate dan UI. Simpan reason per sumber, hindari sakelar 24/5 yang menduplikasi sesi bila pemetaan setara belum dibuktikan. Kebutuhan sesi khusus tetap dipertahankan. Hasil kalender, reset dan recovery harus dapat diaudit per simbol atau per akun sesuai pemilik data.

<page url="https://app.notion.com/p/445fe767ef7a81479813ff6e0797ff42">
CA-05 · Lampiran uji logika dan reproduksi · HOLD
</page>
</content>
</page>
---

## CA-06 · Dashboard, jurnal, baseline dan integritas gate G0–G7 · HOLD

Source: https://app.notion.com/p/445fe767ef7a813ba605c530229b0b52

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a813ba605c530229b0b52 as of 2026-12-29T10:08:49.782Z:
<page url="https://app.notion.com/p/445fe767ef7a813ba605c530229b0b52">
<ancestor-path></ancestor-path>
<properties>
{"title":"CA-06 · Dashboard, jurnal, baseline dan integritas gate G0–G7 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 HOLD · PARTIALLY VERIFIED · 29 Desember 2026 WIB</b> · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · [Handoff H](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/HANDOFF-v1.3.md) · [SPEC S](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/docs/spec/SPEC-v2.1.md). Lanjutan audit desain. Penomoran CA-04–06 dipakai untuk pengarsipan. Prioritas dan mitigasi adalah usulan auditor. Tidak ada perubahan keputusan, kode produk, tiket atau pengujian MT5.

## Ringkasan · 2 P0 dan 4 P1

Pemeriksaan desain lintas dashboard, logging dan validasi. Tidak ada akses dataset, pembukaan holdout, penilaian edge, order atau pengujian program. Status penyegelan aktual G7 belum diverifikasi.

### CA06-01 · P1 · Panel menampilkan angka dengan cakupan berbeda

Q30, Q38, Q45–46 dan H232–244. Balance, equity, net managed, floating per simbol dan hasil akun termasuk operasi eksternal mempunyai cakupan berbeda. Drawdown dari peak 1.100 ke equity 1.010 adalah 90. Dengan floor 990, headroom 20. Menyamakan dua metrik dapat menyembunyikan sisa batas.<br /><b>Usulan</b> · Label scope, satuan, anchor, timestamp dan status data pada tiap panel. Tampilkan Balance, Equity, DD, floor dan headroom pada snapshot sama. Pisahkan drawdown periode dari batas guard berjalan. Tampilkan capital feasibility, exposure working, posisi tanpa proteksi dan news pada simbol. Uji transaksi kas, pergantian hari, akun lain setelah reconnect, serta panel hidden dengan guard aktif.

### CA06-02 · P1 · Watermark dan rata-rata tidak dapat direkonstruksi lengkap dari trade history

Q38, Q46, H220–244. Dua posisi dapat mempunyai net akhir sama dan excursion yang berbeda. Rata-rata per tick memberi bobot lebih ke periode ramai.<br /><b>Usulan</b> · Pisahkan observed high/low, nilai saat close, MAE/MFE per posisi dan basket, serta mean per observasi, per trade atau berbobot waktu. Cantumkan denominator dan cakupan. Periode daily, weekly, monthly, all time perlu batas eksplisit. Jangan mengisi gap dengan nol. Uji partial, tick jarang dan sesi offline. Kriteria sampling belum dipilih.

### CA06-03 · P0 · Kontrol UI dapat mengeksekusi target yang sudah berubah

Q4, Q44–46, H182,242 dan CA02-09. Daftar posisi dapat berubah setelah preview. Menyimpan indeks baris atau hanya simbol dapat mengenai ticket yang berbeda. Close Entire Account historis bertentangan dengan batas managed.<br /><b>Usulan</b> · UI mengirim intent berisi ruang lingkup dan identitas target dari snapshot, kemudian dispatcher memverifikasi hak serta posisi aktual. Perubahan target material membatalkan konfirmasi lama. Pisahkan emergency yang sudah berwenang dari aksi manual yang menunggu konfirmasi. Uji sort ulang, klik ganda, pending partial, akun berubah, status stale, serta tombol saat DISARMED. Tidak memperluas kontrol ke posisi eksternal.

### CA06-04 · P1 · Baseline riset belum mewakili konfigurasi wajib

H255–265, S88–95, Q50, Q53. B0 dan B1 historis membedakan ketiadaan guard dan penggunaan guard. Trailing wajib operasional lebih baru dari instruksi baseline tanpa trailing. Menggabungkan kedua perubahan menghilangkan atribusi.<br /><b>Usulan</b> · Tandai kontrol diagnostik khusus riset, pisahkan efek guard dan efek trailing dengan perubahan satu faktor di data development. Profil yang diklaim mewakili operasi harus memuat semua proteksi wajib. Tidak ada jalur menyalin kontrol tanpa guard ke EA. Uji kesamaan sinyal, biaya, kesempatan, latensi dan periode. Kontrak baseline masih perlu review.

### CA06-05 · P1 · Perbandingan MARKET dan LIMIT bias jika hanya fill dihitung

Q53–55, H261–264. Dari 10 kesempatan, LIMIT memperoleh 5 pada dua fill dan MARKET memperoleh 2 pada sepuluh fill. Peringkat per fill 5 lawan 2 berbalik menjadi 1 lawan 2 per kesempatan. Ini ilustrasi sintetis.<br /><b>Usulan</b> · Simpan semua opportunity\_id termasuk ditolak, tidak terisi, partial, expiry dan fallback. Laporkan hasil bersih per kesempatan bersama hasil per fill, waktu di pasar, biaya dan cap. Bedakan pembanding sinyal bersama dari simulasi portofolio yang jalurnya sudah berbeda. Uji re-entry, penolakan spread dan fallback yang memakai ID sama.

### CA06-06 · P0 · Holdout digunakan sebelum seleksi selesai

S110,153–158, H258–265, P1-C12, R2-C15. S155 menyebut G7 saat baseline. S158 melakukan ablation sesudahnya. Menggunakan kembali hasil G7 sebagai kriteria seleksi atau menguji versi yang diubah pada sampel sama merusak independensi klaim akhir.<br /><b>Usulan</b> · Gunakan development dan validasi berjalan untuk seleksi serta ablation. Bekukan kandidat, kriteria, biaya, identitas data serta bukti pembatasan akses. Tinjau kelayakan G7 satu kali hanya setelah seluruh prasyarat lulus dan diizinkan. Perubahan material pasca-unseal memerlukan sampel independen baru untuk klaim baru. Jangan melakukan rescue tuning pada holdout.

## Status gate yang masih membutuhkan bukti

| Tahap | Bukti keluar yang belum tersedia di audit ini | Status |
| --- | --- | --- |
| D05 / Stage 0.1 | Provider referensi, kontrak, ketahanan swap, MTF, anti-repaint, Edge Dossier dan kriteria beku | HOLD |
| Stage 0.2 | Spesifikasi simbol dan akun, profit, margin, filling, kalender serta biaya demo | HOLD |
| G0 | Timestamp, kualitas, replay kausal dan paritas lintas TF | Belum dijalankan |
| G1 | Biaya seluruh trade dan sampel efektif, benchmark acak dan buy-and-hold dengan exposure setara | Belum dijalankan |
| G2 | Plateau bila ada optimasi, alasan bila dilewati | Belum dijalankan |
| G3 | Fold berurutan, purge berdasarkan overlap, embargo, reset state | Belum dijalankan |
| G4 | Seluruh trial termasuk gagal, return series dan dependensi konfigurasi untuk anti-overfit | Belum dijalankan |
| G5 | Stress biaya, urutan siklus, delay, gap, fill, skip trade dan parameter | Belum dijalankan |
| G6 | Pasar tambahan dan ketergantungan NAS100/US30 | Belum dijalankan |
| G7 | Manifest final, bukti segel, izin eksplisit, catatan unseal unik | Tidak dibuka oleh audit |
| Paritas dan kesiapan | Model 4, data maju sesudah perubahan material, fault injection, SHADOW dan demo | NOT VERIFIED |
| G1–G7 tetap membutuhkan pembanding sesuai H261 dan S114. Hasil sintetis hanya menguji mikrocontoh. Fase 9/live berada di luar V1 berdasarkan Q6. Tidak ada perubahan urutan normatif melalui laporan ini. |  |  |

<page url="https://app.notion.com/p/445fe767ef7a81009a1dd3c8676ea925">
CA-06 · Lampiran uji logika dan reproduksi · HOLD
</page>
</content>
</page>
---

## P1 · Indeks CA-01–06 dan grill OD-01–05 · HOLD

Source: https://app.notion.com/p/445fe767ef7a81559641deaf142b0f29

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81559641deaf142b0f29 as of 2026-12-29T10:09:33.132Z:
<page url="https://app.notion.com/p/445fe767ef7a81559641deaf142b0f29">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"P1 · Indeks CA-01–06 dan grill OD-01–05 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>P1 · REVIEW DESAIN · HOLD · NOT READY / DISARMED</b> · CA03-06-20261229-CHATGPT · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>

## Hasil akhir putaran audit

| Laporan | Cakupan | P0 | P1 | P2 |
| --- | --- | --- | --- | --- |
| <mention url="https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5">CA-01 · Audit silang PIN, MTF, siklus sinyal dan permission · HOLD</mention> | PIN, MTF dan izin | 6 | 6 | 1 |
| <mention url="https://app.notion.com/p/445fe767ef7a81289fcbd28def9857a6">CA-02 · Entry, exit, reversal, pending dan siklus eksekusi · HOLD</mention> | Eksekusi dan reversal | 7 | 5 | 0 |
| <mention url="https://app.notion.com/p/445fe767ef7a8107a287efe309b053fb">CA-03 · Position sizing, modal minimum dan risiko portofolio · HOLD</mention> | Sizing dan portfolio risk | 7 | 5 | 0 |
| <mention url="https://app.notion.com/p/445fe767ef7a815c976fd249d9739df5">CA-04 · Proteksi individual, basket, profit lock dan cooldown · HOLD</mention> | Proteksi dan basket | 4 | 3 | 0 |
| <mention url="https://app.notion.com/p/445fe767ef7a8151b7e8f4c7d00ac03a">CA-05 · Account Guard, restart, recovery dan jadwal · HOLD</mention> | Guard, recovery dan jadwal | 4 | 3 | 0 |
| <mention url="https://app.notion.com/p/445fe767ef7a813ba605c530229b0b52">CA-06 · Dashboard, jurnal, baseline dan integritas gate G0–G7 · HOLD</mention> | Dashboard dan gate riset | 2 | 4 | 0 |
| Total catatan | Sebelum deduplikasi | 30 | 26 | 1 |
| <b>57 catatan</b>, kebetulan sama dengan jumlah nomor Q. Satu isu dapat muncul di beberapa audit. Belum ada bukti 57 bug produk. CA-04–06 adalah label pengarsipan lanjutan. Setiap laporan memiliki lampiran bukti sintetis. |  |  |  |  |

## Konsolidasi lintas modul

| Tema yang diperiksa bersama | Catatan terkait | Bukti penutupan yang diperlukan |
| --- | --- | --- |
| Snapshot dan asal sinyal | 01-02/04/06/07, 02-02, 05-01 | Satu cutoff konsisten, origin stabil, tidak ada replay setelah restart |
| Wewenang dan ruang lingkup target | 01-10/11/12, 02-01/09/10, 06-03 | Protected close terpisah dari entry, managed only, veto dan reversal dapat ditelusuri |
| Order, fill dan reservasi | 02-04/06/07, 03-10/11, 05-05 | Setiap tiket hanya dihitung sekali, sisa kerja tetap tercakup, tanpa fallback ganda |
| Sizing dan kapasitas | 03-01–06/09, 06-01 | Satu hasil sizing dan alasan yang identik untuk dispatcher dan UI |
| Kelayakan scale-in | 02-08, 03-07/08/12, 04-01 | SL/TP aktual, net BE, stress dan izin tambah diperiksa terpisah |
| Net, peak dan penutupan siklus | 02-11, 04-02–07, 05-03/04 | Satu hasil per siklus, tidak mengarang peak, batas akun tidak tercampur |
| Restart dan integritas jurnal | 02-12, 04-03, 05-01/02, 06-02 | Replay idempoten dan tidak menaikkan kewenangan |
| Jam dan izin sesi | 01-08/09, 05-05–07 | Tidak ada celah re-entry saat filter bergantian |
| Validitas hasil riset | 06-04–06 | Konfigurasi beridentitas, opportunity lengkap dan satu unseal sah |
| Pengelompokan ini memandu review dan tidak menutup catatan apa pun. |  |  |

## Gate desain sebelum keputusan pemilik

<b>HOLD.</b> Tidak ada pelaksanaan G0–G7. Bukti keluar tiap gate ada di CA-06. Urutan berikut mengurangi keputusan berulang. Setiap pertanyaan adalah bahan grill terbuka, tidak ada rekomendasi yang dijadikan default baru.

1. <b>OD-01 · Basket.</b> Q47 sudah menetapkan STEP unlimited sebagai default. Pertanyaan pertama hanya kompatibilitas tabel bebas. A mempertahankan sebagai opsi nondefault dengan mesin close bersama. B mempertahankan hanya pembacaan/diagnostik profil lama dan menolak pemakaian tabel untuk profil baru. C menghentikan dukungan tabel dan menolak konfigurasi lama yang tidak ekuivalen. A paling menjaga fleksibilitas. B/C mengubah cakupan dukungan dan memerlukan persetujuan. Jangan migrasi otomatis. Sesudah isu kompatibilitas, bahas net biaya, satuan dan izin tambah pada lock secara terpisah.
2. <b>OD-02 · Recovery.</b> Q44.2 tetap AUTO\_RESUME secara desain. Tentukan bukti minimum hak lama, kewenangan proteksi ketika checkpoint tidak lengkap, dan prosedur bila peak hilang. Pisahkan kebijakan PAUSED dari DISARMED.
3. <b>OD-03 · Partial dan late fill.</b> Bedakan fill sah tapi terlambat dilaporkan dari fill aktual sesudah veto. Kapan kelola dan kapan tutup bagian terisi? Bagaimana sisa working dan MinFillRatio ditangani? Tahan risiko baru sampai eksposur diketahui.
4. <b>OD-04 · Reversal.</b> Saat veto sudah diketahui sebelum close, apakah posisi lama ditahan atau ditutup? Jika veto berakhir kemudian, apakah memerlukan event baru atau boleh konfirmasi ulang selama kesempatan asli masih sah? Tidak ada reverse-open selama veto.
5. <b>OD-05 · Streak.</b> Bedakan pemicu, hasil final net, cooldown dan koreksi deal. Putuskan perlakuan positif, nol serta koreksi setelah arsip.

## Definisi teknis yang tidak boleh diisi otomatis

- Clock konfirmasi, makna NONE/re-arm, schema provider, cap saat pergantian profil dan umur pending harus dipisahkan dari persetujuan fitur.
- Q28 DYNAMIC belum punya rumus alokasi. Q30 STRICT tidak memberi izin menaikkan lot minimum. Q31–33 memerlukan pemetaan cluster aktif dan scope mandat. Q35 REJECT berlaku pada dua batas jarak.
- Q40–42 memerlukan definisi reset dan cashflow. Q49.2/49.3 membutuhkan arti opsi bila sumber primer tersedia. Q56–57 perlu pembuktian sebelum menghapus fitur.
- Sesudah keputusan eksplisit baru lakukan penyelarasan dokumen serta uji kontrak yang diizinkan. Tidak ada persetujuan PRD, repo, implementasi, demo atau live melalui halaman ini.
</content>
</page>
---

## P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD

Source: https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673 as of 2026-12-30T04:59:14.525Z:
<page url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
[FA-01 · Final Architecture Cross-Audit](https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7) · 30 Desember 2026 WIB · MDR-20261230-08. 57 ID CA / 41 kelompok K / 15 temuan lintas modul. F02 dan F08 perlu penelusuran bukti sebelum eskalasi. Daftar grill terdahulu bersifat historis. Rekomendasi PROPOSED. PRD dan development HOLD. MT5 NOT VERIFIED.

<b>MDR-20261229-19 · K05 APPROVED · Q7</b> · Opsi B. Jika konfirmasi ulang satu bar berlaku setelah filter berakhir, tunggu satu bar penuh pada TF tercepat dari semua slot TF aktif milik PIN ENTRY Directional aktif. Permission, Regime dan Exit tidak menentukan waktu tunggu. Validasi ulang arah, izin, freshness dan seluruh gate saat evaluasi. Tidak perlu bar lintas TF tutup serempak. Konfirmasi tidak memperpanjang umur sinyal. Aturan internal tetap tanpa parameter tambahan. Development HOLD.<br />Basis rata-rata disetujui dalam keputusan berikut.<br /><b>MDR-20261229-20 · K29/Q38 APPROVED</b> · Opsi C untuk basket dan posisi individual, dihitung terpisah tanpa parameter tambahan. Hitung Avg MFE (rata-rata profit maksimum), Avg MAE (rata-rata kerugian maksimum) dan Avg Realized (rata-rata hasil bersih) per siklus basket atau posisi yang selesai. Hitung juga Time-Weighted Floating, rata-rata floating berbobot durasi. Tampilkan untuk Daily, Weekly, Monthly dan All Time. Development HOLD.<br /><b>MDR-20261230-01 · K29.2 APPROVED · Q38</b> · Opsi C — Hybrid, aturan internal tetap tanpa parameter tambahan untuk basket dan posisi individual. Realized PnL mengikuti waktu setiap realisasi aktual. Atribusikan MFE/MAE satu kali ke periode penutupan akhir dengan riwayat siklus penuh. Catat watermark, floating, drawdown dan headroom pada periode terjadinya. Untuk Time-Weighted Floating, bagi durasi di setiap batas periode dan gunakan hanya durasi dalam periode terkait. Berlaku untuk Daily, Weekly, Monthly dan All Time. Development HOLD.<br /><b>MDR-20261230-02 · K29.3 APPROVED · Q38</b> · Opsi C — Data Coverage. Aturan internal tetap tanpa parameter tambahan untuk basket dan posisi individual. Pertahankan data valid. Hitung Realized PnL penuh setelah rekonsiliasi. Tandai MFE/MAE terdampak sebagai <code>PARTIAL</code>. Time-Weighted Floating hanya menggunakan durasi teramati. Kalibrasi utama menggunakan sampel lengkap per metrik dan menampilkan jumlah sampel yang dikecualikan. Tidak mengubah aturan recovery atau trading. Development HOLD.<br /><b>MDR-20261230-03 · K38 APPROVED · Q46</b> · Hybrid, aturan internal tetap tanpa parameter tambahan. Filter simbol, cluster atau periode hanya memengaruhi tampilan. Balance, Equity, Margin, Account Drawdown, Floor, Headroom, Basket Protection, Account Guard, Total Exposure dan Risk Utilization tetap global. Realized dan Floating PnL, Win Rate, Profit Factor, Expectancy, MFE, MAE, statistik trading, kurva performa dan riwayat transaksi mengikuti filter. Risk Engine dan Protection tetap independen. Development HOLD.<br /><b>MDR-20261230-04 · K39 APPROVED · Q50</b> · Layered Evaluation, metodologi riset internal tetap tanpa parameter tambahan. Diagnostic hanya offline dengan PIN dan hard SL/TP. Baseline menambahkan Break Even dan Trailing. Full System menggunakan seluruh proteksi EAX. Gunakan data pembanding yang konsisten dan perhitungkan biaya di setiap tahap. Hasil Diagnostic negatif perlu dievaluasi dan tidak otomatis menggugurkan strategi. Hanya konfigurasi lengkap yang lolos seluruh gate validasi dapat menjadi kandidat demo. Hard SL, hard TP dan trailing individual tetap wajib aktif secara operasional. Development HOLD.<br /><b>MDR-20261230-05 · K40 APPROVED · Q53–55</b> · Opportunity-Based Evaluation. Metodologi riset internal tetap tanpa parameter tambahan. Bandingkan MARKET, LIMIT dan STOP dengan sumber sinyal dan periode yang sama. Prioritaskan expectancy neto per seluruh peluang dan laporkan juga expectancy per transaksi terisi, fill rate, slippage, drawdown dan profit neto. Sertakan penolakan, kedaluwarsa, pembatalan dan partial fill sesuai volume aktual. Fallback tetap bagian dari satu peluang asal. MARKET tetap default. Pemilihan metode tunduk pada validasi risiko dan robustness. Development HOLD.<br /><b>MDR-20261230-06 · K41 APPROVED · Single-Use Holdout</b> · Aturan riset internal tetap tanpa parameter EA tambahan. Bekukan konfigurasi final sebelum G7 dibuka satu kali. Jika gagal, tolak kandidat dari demo. Data yang sudah dibuka kehilangan status holdout independen. Riset ulang diperbolehkan dengan seluruh trial sebelumnya tetap tercatat. Validasi berikutnya wajib memakai holdout independen baru yang belum tersentuh. Jika belum tersedia, tunggu data baru atau jalankan forward test riset tanpa order. Persetujuan ini tidak membuka G7. Development HOLD.<br /><b>MDR-20261230-07 · OD-04.2 APPROVED · K17/Q10</b> · Opsi B — Revalidate. Aturan internal tetap tanpa parameter baru. Sesudah seluruh blokir sementara berakhir, tunggu satu bar penuh TF Directional aktif tercepat sesuai K05. Verifikasi penyelesaian sisi lama, seluruh PIN, permission dan semua batas risiko sebelum entry balik. Jendela eksekusi maksimum satu bar setelah konfirmasi ulang, tanpa memperpanjang umur sinyal asli. Batalkan jika keselarasan hilang, sinyal kedaluwarsa, restart atau PIN diganti. Jangan simpan instruksi order lama atau lewati filter. Development HOLD.<br /><b>MDR-20261230-08 · K35/Q42 APPROVED · Cash Flow Adjusted</b> · Opsi B, aturan internal tetap tanpa parameter tambahan. Untuk setiap arus kas terverifikasi, Δ = deposit positif atau penarikan/payout negatif. Terapkan satu kali melalui rekonsiliasi otomatis. HWM internal baru = HWM lama + Δ. Floor internal baru = floor lama + Δ. Arus kas tidak masuk PnL trading. Batas eksternal tetap mengikuti aturan prop firm. Scaling mengikuti profil akun yang sesuai. Development HOLD.<br />Berikutnya · pemeriksaan konsistensi lintas keputusan sebelum finalisasi PRD. Tidak ada izin implementasi atau pembukaan G7.

<b>MDR-20261229-18 · K32 APPROVED · Q48</b> · Fixed Cycle RiskBase. Untuk Basket SL, Basket TP dan Profit Lock dalam persen, hitung <code>CycleRiskBase = min(Balance, Equity)</code> sekali sebelum entry pertama siklus. Kunci basis konversi sampai siklus selesai. Floor STEP atau CONTINUOUS tetap mengikuti aturan lock. Hitung ulang basis pada siklus berikutnya. Satuan nominal mata uang akun tetap tersedia. Account Guard independen. Tanpa parameter baru. Development HOLD.<br />K32 selesai pada tingkat kebijakan. Acuan waktu K05 diselesaikan dalam MDR-20261229-19.

<b>MDR-20261229-17 · Q28 APPROVED · K20</b> · Dynamic Remaining untuk alokasi risiko multi-posisi tanpa parameter tambahan. <code>RiskAllocation = RemainingSymbolRisk / RemainingEntrySlots</code>. Gunakan sisa anggaran risiko simbol dan slot entry yang benar-benar tersedia setelah memperhitungkan posisi dan reservasi tanpa menghitung ganda. Jika slot atau anggaran habis, tidak ada entry tambahan. Alokasi adalah batas sebelum seluruh pemeriksaan risiko yang berlaku, termasuk per transaksi, simbol, cluster, portofolio, basket, margin dan proteksi. Posisi BE tetap memakai slot dan masuk stress risk. FIXED tetap menguji volume yang diminta. Tidak mengubah TP. Development HOLD.<br />K20 selesai di tingkat kebijakan. Pertanyaan lanjutan K32 · Q48, basis konversi saat parameter basket memakai persentase. Belum diputuskan.

<b>MDR-20261229-16 · OD-05.1 APPROVED · K33</b> · Aturan internal tetap tanpa parameter klasifikasi tambahan. Setelah seluruh transaksi satu siklus basket direkonsiliasi, hitung Realized Net PnL setelah biaya aktual satu kali per siklus, apa pun penyebab close. Positif = WIN, reset loss streak ke 0. Negatif = LOSS, tambah 1. Nol = BREAK EVEN, streak tetap. Cooldown protektif independen dari klasifikasi. Ambang jumlah consecutive loss dan durasi cooldown tetap configurable. Development HOLD.<br />Berikutnya OD-05.2 · K33, kapan guard boleh memicu cooldown lagi sesudah masa tunggu selesai.

<b>MDR-20261229-15 · OD-04.3 APPROVED · K07</b> · Aturan internal tetap tanpa parameter tambahan. X1 hanya boleh menutup posisi managed yang memenuhi syarat bila konfirmasi sinyal exit baru terjadi setelah posisi itu terbuka, <code>exit_confirmed_at > position_opened_at</code>. Bandingkan per posisi menggunakan waktu fill aktual dan basis waktu yang sama. Sinyal lama yang masih aktif, baru terbaca setelah fill, atau dikonfirmasi tepat saat fill tidak memenuhi syarat. Waktu buka candle tidak menentukan urutan. X1 OFF, mode OPPOSITE dan ExitVeto ON tetap mengikuti Q19/Q23. Proteksi independen. Development HOLD.<br />K07 selesai pada tingkat kebijakan. Berikutnya OD-05.1 · K33, hasil net siklus dan loss streak.

<b>MDR-20261229-14 · OD-04.1 APPROVED · K17</b> · Bila reversal aktif dan konsensus Directional lawan valid, tutup posisi managed arah lama. Saat news memblokir entry, BUY ditutup atas konsensus SELL dan SELL tidak dibuka. Berlaku simetris. News sendiri tidak memicu close. Verifikasi hasil close dan kewajiban sisi lama sebelum mempertimbangkan entry baru. Berakhirnya blokir tidak memicu order otomatis. Untuk konfirmasi ulang lihat Q7/Q10 dengan status bukti S. Ey tidak menyetujui penambahan opsi HOLD atau parameter ReversalOnEntryBlock melalui jawaban ini. Development HOLD.

<b>MDR-20261229-13 · OD-03.4 APPROVED · K13</b> · PendingMode configurable global, per cluster dan per simbol sesuai strategi dan broker. Default VIRTUAL, opsi BROKER. VIRTUAL memantau target di EA dan memvalidasi ulang seluruh syarat entry sebelum submit. Bila trigger mengirim MARKET, harga LIMIT tidak dijamin. BROKER menempatkan pending di server sesuai spesifikasi simbol dan tetap tunduk pada aturan cancel, rekonsiliasi serta late fill. Pengaturan ini hanya untuk pending. Q53.1 tetap MARKET untuk default entry dan OD-03.3 tetap CANCEL untuk default expiry. Development HOLD.<br />K13–K16 selesai pada tingkat kebijakan. Lanjut OD-04.1 · K17, posisi lama ketika veto entry sudah aktif sebelum close.

<b>MDR-20261229-12 · OD-03.3 APPROVED · K14</b> · PendingExpiryFallback configurable global, per cluster dan per simbol. Default CANCEL mengakhiri kesempatan dan menunggu sinyal baru. Opsi MARKET hanya satu kali per kesempatan setelah expiry waktu alami terkonfirmasi final, fill kumulatif nol, sinyal asli masih valid, dan seluruh gate entry, harga, sizing serta risiko lulus validasi ulang. Tanpa fallback pada manual cancel, veto, timeout atau hasil ambigu. Tidak memperpanjang MaxAgeBars. Q53 MARKET tetap default jenis entry. Development HOLD.<br />K14 selesai pada tingkat kebijakan. Berikutnya OD-03.4 · K13, lokasi pending order.

<b>MDR-20261229-11 · OD-03.2 APPROVED · K15</b> · CONDITIONAL adalah aturan internal tetap untuk late fill tanpa parameter tambahan. Bedakan waktu eksekusi broker dari keterlambatan laporan. Rekonsiliasi volume dan identitas, verifikasi hard SL/TP, hitung ulang risiko dan cegah duplikasi. Kelola posisi managed jika hanya ada blokir entry seperti news, spread abnormal atau rollover Manage Only. Tutup sesuai kewenangan bila Weekend Close All, basket CLOSING, Account Guard memerintahkan close atau proteksi wajib gagal diverifikasi dan diperbaiki. Jika batas risiko terlampaui, mitigasi sesuai aturan risiko. Perintah proteksi yang berlaku tetap diprioritaskan. Sisa order mengikuti OD-03.1. Development HOLD.<br />K15 selesai pada tingkat kebijakan. Berikutnya OD-03.3 · K14, fallback setelah expiry waktu alami tanpa fill.

<b>MDR-20261229-10 · OD-03.1 APPROVED · K16</b> · ACCEPT adalah aturan tetap untuk partial fill entry. Hapus <code>MinFillRatio</code> dari desain tanpa parameter pengganti. Sejak fill pertama, tandai sinyal terpakai, verifikasi hard SL/TP segera dan hitung ulang risiko dari harga serta volume aktual. Kelola volume terisi selama risiko dan proteksi valid. Batalkan sisa aktif dan rekonsiliasi hingga final. Jangan mengirim order pengganti untuk mengejar kekurangan. Pertahankan reservasi atas sisa yang belum pasti. Jika proteksi atau risiko gagal, aturan keselamatan tetap berlaku. Development HOLD.<br />K16 selesai pada tingkat kebijakan. Lanjut OD-03.2 · K15, fill sesudah veto entry.

<b>MDR-20261229-09 · OD-02.4 APPROVED · K35</b> · HYBRID RECOVERY otomatis tanpa parameter baru untuk Account Guard PROP dan PORTFOLIO. Gunakan checkpoint periode yang sah atau rekonstruksi balance saat reset dari riwayat broker dengan memisahkan arus kas dan PnL. Pertahankan trailing floor yang berlaku. Jangan mengarang equity historis. Jika bukti belum lengkap, gunakan batas konservatif hanya bila terbukti aman. Jika tidak, fallback PROTECTION dan rekonsiliasi otomatis hingga syarat AUTO\_RESUME terpenuhi sesuai kewenangan sebelumnya. Batas, jadwal reset dan aturan profil tetap configurable. Development HOLD.<br />Lanjut OD-03.1 · partial fill. Utamakan keputusan sederhana dengan dampak terukur terhadap hasil, keselamatan dan kesehatan akun.

<b>MDR-20261229-08 · OD-02.3 APPROVED · K29</b> · RESTORE & CONTINUE menjadi aturan internal tetap tanpa parameter tambahan untuk STEP unlimited dan Continuous Trailing. Setelah rekonsiliasi siklus basket yang sama, gunakan <code>RecoveredPeak = max(SavedPeak, CurrentBasketNet)</code>. Untuk lock aktif, <code>RecoveredFloor = max(SavedFloor, CalculatedFloor)</code> dengan floor dihitung dari RecoveredPeak. Pertahankan peak dan floor terverifikasi. Bila net menyentuh atau berada di bawah floor aktif, jalankan prosedur close sesuai otorisasi. Simpan setiap kenaikan floor dan perubahan kritis siklus. Catat periode offline sebagai tidak teramati. Jika semua checkpoint rusak dan floor yang diperlukan tidak dapat dipercaya, pertahankan PROTECTION sesuai OD-02.1. Pemulihan berjalan otomatis tanpa arming manual saat seluruh syarat terpenuhi. Development HOLD.<br />Lanjut OD-02.4 · K35, acuan Account Guard saat reset harian atau mingguan terlewat.

<b>MDR-20261229-07 · OD-02.2 APPROVED · K34</b> · AUTO\_CANCEL wajib hanya selama fallback PROTECTION, tanpa parameter tambahan. Batalkan sisa pending entry broker yang terbukti managed dan nonaktifkan pending virtual. Pertahankan hard SL/TP posisi lama. Jangan sentuh order eksternal atau yang kepemilikannya belum terbukti. Tahan reservasi sampai hasil akhir terkonfirmasi dan volume cocok. Jika terjadi fill selama cancel, segera rekonsiliasi dan verifikasi proteksi volume terisi. Kebijakan akhir late fill tetap OD-03. Pending yang dibatalkan tidak dikirim ulang otomatis. Restart dengan rekonsiliasi lengkap tanpa fallback mengikuti AUTO\_RESUME dan validasi pending aktif. Tidak ada perubahan otorisasi trading. Development HOLD.<br />Lanjut OD-02.3 · K29, pemulihan saat peak basket tidak dapat dibuktikan.

<b>MDR-20261229-06 · OD-02.1 APPROVED · Q44.2 / K34</b> · Jika AUTO\_RESUME belum memenuhi syarat penuh, gunakan fallback PROTECTION otomatis sesuai kewenangan yang terbukti. Kelola posisi managed terverifikasi dengan proteksi yang diketahui, blokir entry baru dan rekonsiliasi otomatis. Setelah semua syarat terpenuhi, pulihkan otomatis sesuai otorisasi sebelumnya tanpa arming manual. Jangan menaikkan hak sebelumnya, menghapus PAUSED/HALT, memutar ulang sinyal lama atau mengubah pilihan eksplisit PROTECTION menjadi AUTO\_RESUME. Identitas posisi meragukan dikarantina. Akun/server berbeda tetap DISARMED. Development HOLD.<br />K34 parsial. Grill berikutnya OD-02.2 membahas pending entry broker selama fallback. Tidak ada perubahan izin trading.

<b>MDR-20261229-05 · OD-01.2 APPROVED · Basket.EntryOnLock</b> · Ey menjawab “Setuju.” atas dua parameter configurable. Default PROTECTED untuk STEP unlimited dan Continuous Trailing, <code>AllowEntryOnLock = ON</code> dan <code>LockRiskBuffer = 0</code>. OFF membekukan entry saat lock aktif. ON dengan buffer positif menambah cadangan. Hanya lolos gerbang ini jika <code>NetStress > ActiveFloor + LockRiskBuffer</code> dalam satuan yang sama. Hitung risiko posisi lama dan kandidat, serta biaya tersisa sekali. Kesamaan ditolak. Semua gate lain tetap berlaku. CLOSING melarang entry. Buffer ini membatasi entry, tidak mengubah floor penutupan. Development HOLD.<br /><b>Progres</b> · K26 selesai pada tingkat kebijakan. K32 parsial. Angka konsolidasi dan daftar pertanyaan di bawah merupakan riwayat sebelum persetujuan ini. Lanjut OD-02, pemulihan dengan bukti parsial.

<b>P1 · REDESAIN · DEVELOPMENT HOLD</b> · 29 Desember 2026 WIB · CONS-20261229-01<br />Dasar <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> dan arahan terbaru Ey. Handoff dan scaffold merupakan draf yang dapat diubah. Gunakan kebutuhan pemilik dan bukti pengujian untuk menilai alternatif. Tidak ada kewajiban mempertahankan struktur lama. Belum ada persetujuan desain baru.

## Hasil rekonsiliasi

| Tahap | P0 | P1 | P2 | Jumlah |
| --- | --- | --- | --- | --- |
| Catatan sumber | 30 | 26 | 1 | 57 |
| Kelompok setelah konsolidasi | 26 | 14 | 1 | 41 |
| Masih perlu ditindaklanjuti | 26 | 13 | 1 | 40 |
| <b>26 T</b> · Dapat dilanjutkan sebagai kajian teknis dan spesifikasi uji dalam batas keputusan yang ada. Belum diimplementasikan atau dibuktikan di MT5. |  |  |  |  |
| <b>14 G</b> · Ada konsekuensi kebijakan atau makna yang belum tegas. Gabungkan pertanyaan terkait dan periksa riwayat sebelum bertanya. Bukan 14 permintaan persetujuan baru. |  |  |  |  |
| <b>1 C</b> · Ditutup pemilik untuk ruang lingkup tabel legacy saja. Bukti perbandingan tetap tersedia. |  |  |  |  |
| <b>Metode</b> · 16 pasangan digabung, 25 berdiri sendiri. Gabung bila lingkup tanggung jawab, koreksi dan bukti penerimaan dapat dikelola bersama. Setiap ID sumber berada di satu kelompok utama. Prioritas kelompok mengikuti anggota tertinggi. P0/P1/P2 adalah prioritas audit, bukan status persetujuan. Kelompok adalah unit review, bukan jumlah bug runtime atau jumlah modul wajib. Setiap anggota harus tetap lulus uji tersendiri sebelum kelompok teknis ditutup. |  |  |  |  |

## Urutan grill yang tersisa

1. <b>OD-01.2 · K26 dan K32</b>. Saat profil mengizinkan entry dalam lock, apakah proyeksi stress net cukup harus tetap di atas floor aktif, atau juga memerlukan cadangan ekstra? Rekomendasi audit memakai batas ketat di atas floor efektif dan tidak menambahkan parameter cadangan baru sebelum ada kebutuhan terukur. Biaya tersisa hanya sekali. Nol ruang di batas close berarti tolak tambahan. Ini pertanyaan pertama yang masih terbuka.
2. <b>OD-02 · K29, K34, K35</b>. Kewenangan yang aman saat sebagian bukti recovery hilang. Pertahankan AUTO\_RESUME dan opsi PROTECTION.
3. <b>OD-03 · K13–K16</b>. Efek harga dan lifecycle pending, izin fallback, penanganan fill sesudah veto dan sisa partial. MARKET tetap default, LIMIT tetap tersedia.
4. <b>OD-04 · K05, K07, K17</b>. Waktu sinyal exit, konfirmasi sesudah filter dan veto yang timbul di antara dua aksi. Pertahankan X1 OFF, OPPOSITE dan ExitVeto ON saat relevan.
5. <b>OD-05 · K33</b>. Aturan streak dan cooldown ketika pemicu serta hasil uang berbeda.
6. <b>Q28 · K20</b>. Pembagian risiko DYNAMIC antarposisi. Jangan meminta keputusan lagi untuk kasus satu posisi atau default sizing.<br />Capaian Q45–46 UX dan Q47–57 tetap tercatat. Tidak mengulang grill fitur yang sudah dipilih. Urutan ini menata pekerjaan desain setelah Q58. Tidak membuka G7 atau memberi izin development.

## Peta konsolidasi

<mention url="https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5">CA-01 · Audit silang PIN, MTF, siklus sinyal dan permission · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a81289fcbd28def9857a6">CA-02 · Entry, exit, reversal, pending dan siklus eksekusi · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a8107a287efe309b053fb">CA-03 · Position sizing, modal minimum dan risiko portofolio · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a815c976fd249d9739df5">CA-04 · Proteksi individual, basket, profit lock dan cooldown · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a8151b7e8f4c7d00ac03a">CA-05 · Account Guard, restart, recovery dan jadwal · HOLD</mention> · <mention url="https://app.notion.com/p/445fe767ef7a813ba605c530229b0b52">CA-06 · Dashboard, jurnal, baseline dan integritas gate G0–G7 · HOLD</mention><br />Setiap baris berisi seluruh ID anggota. Rincian dan counterexample tetap di laporan sumber.

### PIN

| ID · prioritas · jalur | Sumber | Topik dan masalah | Bukti penerimaan yang diusulkan |
| --- | --- | --- | --- |
| K01 · P1 · T | CA01-01 | Q4b,12,15,18 · Peran efektif bisa kehilangan sumber arah | Tolak konfigurasi tanpa Directional. D/D/P tetap bekerja bersama R1 dan X1. Ganti provider tanpa recompile EA. |
| K02 · P0 · T | CA01-02 | Q18 · Payload bisa lolos meski dua field menempati indeks sama | Uji indeks unik, versi, enum per TF, payload terpotong dan pergantian generasi. Jumlah buffer belum terkunci. |
| K03 · P0 · T | CA01-04 + CA01-05 | PIN.MTF, Q-E · Bar lama atau data belum siap ikut konsensus | Pada cutoff yang sama, tolak M3 lama saat M10 sudah baru dan keduanya jatuh tempo. Bedakan NONE sah, warmup, gap sesi dan repaint dengan replay kausal. |
| K04 · P0 · T | CA01-03 + CA01-07 | Q4b,8,44 · Perubahan keadaan teknis disalahartikan sebagai kesempatan baru | Uji A→B→A, restart, polling, SL, izin pulih dan pergantian arah sah. Pertahankan konsumsi dan bentuk baseline baru tanpa replay. |
| K05 · P1 · G | CA01-06 + CA01-08 | Q7–10,20 · Umur sumber dan waktu konfirmasi dapat bertabrakan | Bandingkan N−1/N dan filter pulih 10.10.20. CROSS M3 yang berakhir 10.15 tidak diperpanjang oleh konfirmasi. Perjelas cakupan clock untuk TF Permission. |
| K06 · P0 · T | CA01-09 + CA01-10 | Q12–16,21 · Arah dan izin tercampur | Izin BUY dan SELL yang berlawanan menghasilkan irisan kosong. Simpan arah mentah. BLOCK atau NA sendiri tidak memicu close. Kebijakan reverse di OD-04. |
| K07 · P0 · G | CA01-11 | Q19,23 · Waktu X1 yang menentukan posisi sasaran belum tegas | Bandingkan bar mulai sebelum fill dan konfirmasi sesudahnya, sinyal lama terlambat terbaca, serta timestamp sama. OFF tidak memveto. |
| K08 · P2 · T | CA01-13 | R2-C02 · Alasan penolakan berubah menurut urutan evaluasi | Enam permutasi BUY/SELL/NONE tetap tertahan. Rekam semua sebab dan alasan utama yang konsisten. |

### Eksekusi

| ID · prioritas · jalur | Sumber | Topik dan masalah | Bukti penerimaan yang diusulkan |
| --- | --- | --- | --- |
| K09 · P0 · T | CA01-12 + CA02-09 + CA06-03 | Q22–24,45 · Identitas target berubah antara keputusan dan aksi | Dua ticket satu simbol, sort UI, close manual dan modify terlambat. Verifikasi scope dan volume terkini, satu aksi efektif per target. |
| K10 · P0 · T | CA02-01 | Q22,44,50 · Gate pembukaan risiko ikut menghambat proteksi | Uji news, spread, PAUSED, PROTECTION dan DISARMED per jenis tindakan. Hormati otoritas yang terbukti. |
| K11 · P0 · T | CA02-02 + CA02-12 | Q44,53–55 · Checkpoint tidak menjelaskan efek request saat crash | Rekonstruksi opportunity, attempt, intent, deal dan target dari crash sebelum dan sesudah submit. Tanpa kirim ulang bila hasil belum pasti. |
| K12 · P1 · T | CA02-03 | Q9,52–53 · Retry filter, request dan repair memakai anggaran sama | Retry tidak memperpanjang usia, menaikkan deviasi atau menghabiskan jatah repair. Uji dua retcode beruntun. |
| K13 · P1 · G | CA02-05 | Q53–55 · Lokasi pending mengubah jaminan harga dan kemampuan veto | Bandingkan virtual dan broker pada gap, freeze dan pasar tutup. Pertahankan MARKET default dan opsi LIMIT. |
| K14 · P0 · G | CA02-06 | Q54–55 · Fallback berpotensi menciptakan order kedua | Bandingkan expiry waktu alami tanpa fill dengan cancel, veto, partial, sinyal mati dan timeout. Pastikan paling banyak satu fallback bila diizinkan. |
| K15 · P0 · G | CA02-07 + CA05-05 | OD-03, Q55–57 · Cancel dan filter lokal tidak menjamin risiko broker hilang | Pisahkan waktu eksekusi dari waktu laporan. Rekonsiliasi fill, sisa dan pembatalan ketika veto mulai. Tentukan aksi atas volume terlambat. |
| K16 · P0 · G | CA02-08 | OD-03, Q50–55 · Partial fill tidak mempunyai perlakuan final yang jelas | Pastikan proteksi setiap volume teridentifikasi sejak fill. Uji batas minimum, repair gagal dan sisa bertambah. Tentukan apakah terima atau tutup. |
| K17 · P0 · G | CA02-10 | OD-04, Q10,13 · Kewajiban sisi lama belum selesai ketika reversal dimulai | Tahan reverse-open selama veto, working lama atau intent ambigu. Pisahkan veto sebelum close dari veto sesudahnya dan hak konfirmasi ulang. |

### Risiko

| ID · prioritas · jalur | Sumber | Topik dan masalah | Bukti penerimaan yang diusulkan |
| --- | --- | --- | --- |
| K18 · P0 · T | CA03-01 + CA03-03 | Q27,34–35,43,53 · Harga dan biaya sizing berbeda dari eksposur sebenarnya | Hitung kembali sesudah pembulatan tick, perubahan kurs dan fill. Uji spread sudah tercakup dan komisi dua sisi tanpa hitung ganda. |
| K19 · P0 · T | CA03-02 + CA03-04 | Q27,29–30 · Volume layak dan angka modal memakai dasar berbeda | Satu validator untuk sizing dan panel. Uji lot minimum, batas arah, grid, modal, fixed lot dan cap nominal yang tidak selesai dengan top-up. |
| K20 · P1 · G | CA03-05 | Q24,28 · DYNAMIC belum memiliki aturan pembagian | Bandingkan penjatahan per slot dan sisa anggaran pada batas 1/2/3 posisi. Jangan pecah fixed lot atau terapkan DYNAMIC ke TP. |
| K21 · P0 · T | CA03-06 | Q31–33,36 · Override dapat melewati cap yang mengikat | Uji mapping cluster hilang, alias, perubahan cluster dan OFF. Bandingkan sisa sejenis setelah pemakaian tanpa melemahkan mandat induk. |
| K22 · P0 · T | CA02-04 + CA03-10 | Q31–33, OD-03 · Eksposur hilang atau tergandakan saat berpindah status | Dua kandidat 6 pada sisa 10 hanya satu lolos. Partial 36 + sisa 30 + posisi lain 40 terhadap cap 100 harus menampilkan defisit 6. |
| K23 · P1 · T | CA03-11 | Q32 · FIRST mengikuti urutan loop | Balik urutan simbol. Pada waktu eligible berbeda, yang lebih awal didahulukan. Gunakan prioritas kustom hanya untuk seri. |
| K24 · P0 · T | CA03-07 + CA03-12 | Q25,38,50 · Status PROTECTED dianggap menghapus semua risiko | Pisahkan risiko dari entry, kelayakan BE bersih biaya dan potensi giveback dari harga sekarang. Uji SL nol, BUY/SELL dan beberapa BE serentak. |
| K25 · P0 · T | CA03-09 | Q30–31,39 · Margin nominal dan rasio dibandingkan langsung | Uji stop-out uang dan persen, margin nol, pending yang sudah dibukukan dan posisi eksternal. Verifikasi proyeksi akhir. |

### Basket

| ID · prioritas · jalur | Sumber | Topik dan masalah | Bukti penerimaan yang diusulkan |
| --- | --- | --- | --- |
| K26 · P0 · G | CA03-08 | OD-01.2, Q26,47–48 · Batas risiko mengizinkan equality yang memicu close | Uji floor 30 dan proyeksi net 29, 30, 31. Bedakan izin entry saat lock, syarat tambahan dan CLOSING. |
| K27 · P0 · T | CA04-01 | Q37,50–52 · BE dan trailing bersaing mengubah stop | Uji kandidat berlawanan urutan untuk BUY/SELL. Stop terverifikasi tidak mundur. ON tidak memaksa aktivasi sebelum ambang. |
| K28 · P1 · C | CA04-02 | OD-01.1, Q47 · Kompatibilitas tabel legacy selesai | Hanya STEP unlimited default dan Continuous Trailing. Tidak ada migrasi tabel. Ketidakekuivalenan matematis dipertahankan sebagai catatan historis. |
| K29 · P0 · G | CA04-03 + CA06-02 | OD-02, Q38,44,46 · Peak dan watermark yang hilang dapat dianggap terukur | Dua riwayat berakhir pada 240 dengan peak 240 atau 450. Simpan cakupan data dan basis rata-rata. Jangan pulihkan floor berdasarkan perkiraan sebagai fakta. |
| K30 · P0 · T | CA04-04 | Q38,48 · Floating dan realized dihitung ganda | Partial close tanpa biaya baru menjaga net. Komisi lain bernilai sama pada tiket berbeda tetap dihitung. |
| K31 · P0 · T | CA02-11 + CA04-05 | Q26,38,48–49 · CLOSING dan arsip tidak memiliki satu syarat akhir | Uji profit pulih setelah trigger, pending hidup dan close ditolak. Arsip satu kali setelah posisi, order, intent dan deal terverifikasi. |
| K32 · P1 · G | CA04-06 | OD-01, Q47–48 · Unit dan biaya floor dapat berubah di tengah siklus | Uji konversi nominal, basis persentase, biaya tercatat versus tersisa, dan perubahan profil. Satuan tetap configurable. |
| K33 · P1 · G | CA04-07 | OD-05, Q11,49 · Alasan close disamakan dengan hasil finansial | Uji net negatif, nol dan positif untuk SL, lock dan manual. Putuskan cooldown dan streak secara independen. |

### Operasi

| ID · prioritas · jalur | Sumber | Topik dan masalah | Bukti penerimaan yang diusulkan |
| --- | --- | --- | --- |
| K34 · P0 · G | CA05-01 + CA05-02 | OD-02, Q44,55 · Bukti recovery belum cukup untuk memulihkan otoritas | AUTO\_RESUME tetap default. Uji checkpoint hilang, akun berbeda, order tanpa posisi, PAUSED dan veto lama. Putuskan hak minimum saat bukti parsial. |
| K35 · P0 · G | CA05-03 + CA05-04 | Q39–42 · Basis guard berbeda dan dapat berubah saat reset | Uji payout, deposit, perubahan hari dan batas eksternal di atas internal. Floor internal tetap mengikuti peak. Bedakan anchor yang dapat dipulihkan. |
| K36 · P1 · T | CA05-06 | Q7,56–57 · Satu jendela berakhir sementara filter lain masih berlaku | Gabungkan blokir tanpa kehilangan aksi per jendela. Uji waktu lintas hari dan sesi berdampingan. |
| K37 · P1 · T | CA05-07 | Q46, News.Window · Kalender kosong dianggap sehat tanpa bukti | Uji mapping simbol, zona, horizon, koneksi dan alarm. Bedakan kosong valid dan NA. Tautan visual tidak memberi otorisasi. |
| K38 · P1 · T | CA06-01 | Q30,38,45–46 · KPI berbeda scope atau waktu | Pastikan equity 1.010, peak 1.100, floor 990 menghasilkan DD 90 dan headroom 20. UI tersembunyi tidak memengaruhi guard. |

### Riset

| ID · prioritas · jalur | Sumber | Topik dan masalah | Bukti penerimaan yang diusulkan |
| --- | --- | --- | --- |
| K39 · P1 · T | CA06-04 | Q50, S88–95 · Kontrol diagnostik bercampur dengan baseline operasi | Labeli kontrol riset. Pisahkan pengaruh guard dan trailing. Jangan ekspor profil yang kehilangan proteksi wajib. |
| K40 · P1 · T | CA06-05 | Q53–55 · Seleksi berdasarkan fill saja menyesatkan | Hitung per opportunity dan per fill, termasuk ditolak, expiry dan partial. Satu fallback tetap satu kesempatan. |
| K41 · P0 · T | CA06-06 | P1-C12, S110–158 · Seleksi berlanjut sesudah holdout | Pisahkan seleksi dev dan evaluasi final. Tinjau manifest, bukti segel dan otorisasi sebelum satu pembukaan. Audit ini tidak membuka G7. |

## Batas yang sengaja dipertahankan

- K04 dan K11 sama-sama menekan duplikasi. Yang pertama menentukan apakah sinyal baru sah. Yang kedua menentukan apakah broker sudah menerima request.
- K15 dan K22 memakai fill yang sama. K15 mengatur tindakan atas eksposur, K22 menjaga nilai reservasi.
- K24 tidak menggantikan K26. Posisi yang layak scale-in masih perlu lulus anggaran basket.
- K28 selesai. K26 dan K32 tidak membuka lagi pilihan STEP unlimited dan Continuous Trailing.
- K29 dan K34 terhubung. Memulihkan hak tidak mengembalikan peak yang tidak pernah tercatat.

## Status

<b>Pemetaan dokumen VERIFIED. Desain PARTIALLY VERIFIED. Runtime MT5 NOT VERIFIED.</b> Lampiran uji terdahulu dirujuk sesuai cakupannya. Audit ini tidak menjalankan ulang MT5, mengubah kode, membuat tiket atau mengesahkan PRD.

<page url="https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7">
FA-01 · Final Architecture Cross-Audit · MDR-20261230-08 · HOLD
</page>

<page url="https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2">
FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD
</page>
</content>
</page>
---

## FA-02 — Independent Adversarial Review · Codex CLI × AG — HOLD

Source: https://app.notion.com/p/445fe767ef7a8197a9e6e7d5ef44c39f

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8197a9e6e7d5ef44c39f as of 2026-12-30T04:59:11.330Z:
<page url="https://app.notion.com/p/445fe767ef7a8197a9e6e7d5ef44c39f">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FA-02 — Independent Adversarial Review · Codex CLI × AG — HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>DESIGN REVIEW · PRD FINALIZATION HOLD · DEVELOPMENT HOLD · NOT READY / DISARMED</b><br />30 Desember 2026 WIB · Basis <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> (<code>MDR-20261230-08</code>) · Target <mention url="https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7">FA-01 · Final Architecture Cross-Audit · MDR-20261230-08 · HOLD</mention> · Git <code>main</code> @ <code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code> (tanpa perubahan).

## Ringkasan Eksekutif

- <b>Verdict:</b> <b>HOLD</b> — FA-01 akurat mengidentifikasi risiko struktural (<b>13 VALID / CONFIRMED</b>, <b>2 PARTIALLY VALID / PARTIALLY\_CONFIRMED</b>: <code>F02</code> & <code>F08</code>, <b>0 INVALID / REJECTED</b>), tetapi belum cukup untuk membekukan PRD.
- <b>Temuan Baru Adversarial:</b> <b>19 temuan</b> (<code>15 Critical</code>, <code>4 Major</code>): <code>ADV-001..ADV-015</code> (Codex CLI <code>gpt-6.3-astra</code>, effort <code>high</code>, session <code>01a2c3af-9ea7-7602-a032-b1fee2ec201e</code>, exit <code>0</code>, 18m59s) + <code>ADV-016..ADV-019</code> (Antigravity verifikasi independen).
- <b>3 Kelemahan Terbesar:</b>
  1. Multi-posisi hedging & state eksekusi non-atomik (<code>ADV-003</code>, <code>ADV-011</code>, <code>ADV-015</code>, <code>F04</code>, <code>F05</code>).
  2. Ambiguitas <code>CycleRiskBase</code>, distorsi cash-flow <code>K35</code> (baik % trailing maupun deposit/payout ekstrem), dan <code>Q28</code> BE budget-reuse (<code>F08</code>, <code>ADV-006</code>, <code>ADV-007</code>, <code>ADV-017</code>, <code>ADV-019</code>).
  3. Celah timing/packaging/runtime (<code>F02</code>, <code>ADV-001</code>/<code>ADV-016</code>, <code>ADV-002</code>, <code>ADV-012</code>, <code>ADV-018</code>).
- <b>Rekomendasi </b><b><code>EntryMode ALL</code></b><b>:</b> <b>Alternative D</b> (Batch Walk-Forward Orchestration di research runner; EA tetap <code>MARKET | LIMIT | STOP</code> tanpa parameter baru).
- <b>Status Keputusan Pemilik:</b> Tidak ada keputusan pemilik yang diubah. Seluruh usulan berstatus <b>PROPOSED</b>. <code>G7</code> tetap tersegel.

## Daftar Subhalaman Audit FA-02

1. <code>01 · Codex CLI Independent Audit</code> — Ringkasan forensik lengkap audit independen primer Codex CLI (<code>FA-01-CODEX-ADVERSARIAL-REVIEW.md</code>, 159.252 byte).
2. <code>02 · AG Independent Verification</code> — Verifikasi independen 10 titik oleh AG, reproduksi <code>ADV-001..015</code>, temuan <code>ADV-016..019</code>, verifikasi dokumentasi MQL5 & suite <code>35/35</code>.
3. <code>03 · Cross-Reconciliation</code> — Rekonsiliasi silang lengkap <code>57 CA / 41 K / 15 F / 19 ADV</code>, resolusi <code>F02</code> & <code>F08</code>, matriks simplifikasi & readiness PRD.
4. <code>04 · Entry Mode ALL Evaluation</code> — Evaluasi 20 kriteria Alternatif A/B/C/D, counterexample sintetis & protokol Walk-Forward.
5. <code>05 · Owner Decision Queue</code> — Antrean <code>OD-Q1..OD-Q12</code> (tanpa membuka kembali <code>OD-01..OD-05</code>).
6. <code>06 · Evidence Manifest</code> — SHA-256 snapshot 37/37, provenansi Codex CLI, Python <code>3.14.11</code>, deliverable & paket <code>EAX-FA02-Offline.zip</code>.
7. <code>07 · Runtime Verification Backlog</code> — 22 item uji runtime <code>RV-01..RV-22</code> (<code>NOT RUN / NOT VERIFIED</code>).

<page url="https://app.notion.com/p/445fe767ef7a81eba1e7f34e8dc54e1a">
01 · Codex CLI Independent Audit
</page>

<page url="https://app.notion.com/p/445fe767ef7a813ea915c20611bc2873">
02 · AG Independent Verification
</page>

<page url="https://app.notion.com/p/445fe767ef7a81fe8966d67141ba828e">
03 · Cross-Reconciliation
</page>

<page url="https://app.notion.com/p/445fe767ef7a81ea90a5e2f5da05eb83">
04 · Entry Mode ALL Evaluation
</page>

<page url="https://app.notion.com/p/445fe767ef7a81a3bb63fe82260f5209">
05 · Owner Decision Queue
</page>

<page url="https://app.notion.com/p/445fe767ef7a818abb26de2f5407d5f6">
06 · Evidence Manifest
</page>

<page url="https://app.notion.com/p/445fe767ef7a8135bcf2df89d3f9e255">
07 · Runtime Verification Backlog
</page>

<page url="https://app.notion.com/p/445fe767ef7a81389990ece7c27dbca5">
FA-03 · Rekonsiliasi ChatGPT × DeepSeek × Codex CLI × AG · Entry Mode ALL · HOLD
</page>
</content>
</page>