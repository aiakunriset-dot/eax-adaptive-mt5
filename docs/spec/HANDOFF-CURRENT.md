# EAX Adaptive MT5 — Current Developer Handoff

**MDR-20261231-29 · logically frozen by MDR-20270101-01 · physical contract PARTIALLY VERIFIED**

**LOGICAL DESIGN FROZEN · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED**

## Current handoff and authority

Read [AGENTS.md](../../AGENTS.md), [DECISIONS.md](../DECISIONS.md), [ACTIVE-DESIGN.md](ACTIVE-DESIGN.md) and [the canonical GitHub MDR](../notion-migration/master-decision-register.md) and [SSOT](../notion-migration/START-HERE.md). The active design snapshot includes the logical parameter dictionary, architecture, algorithms and 40 acceptance criteria. This handoff does not duplicate them or establish a second authority. See [FDC snapshot](../notion-migration/current-design-and-protocol.md). Historical Notion links below are provenance.

- Owner authorized GitHub cutover reconciliation, historical evidence recovery, and D05-C isolated non-trading proof. Antigravity remains the designated production code writer per D01. Owner merges.
- D05-B has scoped independent review evidence. Retain MACD, RSI and ADX as the native regression baseline. D05-C exercised JackJill v1.02 from the private resource branch and is VERIFIED within the bounded fixture, pending independent review. See [D05-C proof and reviewer handoff](../../reports/d05c-20270101/REPORT.md), [D05-C journal](../journal/20270101-codex-eax-d05-c.md), and [prior evidence manifest](../../reports/wp01-20270101/recovery-manifest.json).
- TPV-01 remote inventory succeeded against main commit [b9b732e](https://github.com/aiakunriset-dot/eax-adaptive-mt5/commit/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f); local environment and worktree remain unverified. The 27 Dec smoke report is historical only; there is no product EA or PIN provider at that inspected commit.
- TPV-02–06 remain unverified. First obtain authorization for bounded non-trading proof, inspect the actual local environment, and establish the PIN ABI/loader, parameter schema, broker manifest and recovery evidence. Do not claim tester parity or infer a physical buffer map, broker values, or calibrated defaults.
- The historical Q49/Q51 evidence gaps do not reinstate superseded modes. MDR-29 governs V1 R-based protection. Mandatory SL/TP/trailing, continuous basket lock, strict account and risk enforcement are preserved. Native MQL5 remains the sole live authority; Python is offline research only.
- V1 scope ends at demo, which remains HOLD. A valid design/profile or recovery policy never authorizes trading. Stop on unresolved material divergence and obtain owner approval for a change in requirement.

## Technical proof register and historical evidence

The following is a faithful Markdown rendering of FDC-07 and the subsequent TPV-01 inventory in Notion (2026-12-31). The earlier FDC-07 statements about unavailable GitHub access/alias information describe the earlier observation and are superseded by the later TPV-01 entry where applicable. The last TPV-01 statements about document drift and no GitHub writes describe its original inspection, not this documentation-only sync. This snapshot does not certify runtime or edge.

---

## FDC-07 · Final Technical & Parameter Contract Verification · MDR-20261231-29

2026-12-31 WIB. **PARTIALLY VERIFIED — pemeriksaan read-only selesai; bukti terminal dan ABI fisik BLOCKED.** Scope lanjutan FDC-06: validasi kelayakan API, gap kontrak, provenance dan paket pembuktian. Tidak membuat PRD, source, prototype, tester run, tiket, perubahan profil atau trade. G7 tetap SEALED. MDR tidak diamendemen.

### 1. Inventory bukti

- [EAX Master Decision Register · Q1–Q57](https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048), [EAX · Konsolidasi keputusan desain aktif](https://app.notion.com/p/446fe767ef7a81158628dcee15f28071), FDC-01–06 dan [20261230 · ChatGPT · MDR-20261230-36 · S5 approved · HOLD](https://app.notion.com/p/446fe767ef7a81afa6f8f4bc5516fd43) dibaca ulang.
- [CA-01 · Audit silang PIN, MTF, siklus sinyal dan permission · HOLD](https://app.notion.com/p/445fe767ef7a81deae8dc9e7b2f60dc5) mencatat tabrakan indeks pada rancangan buffer 25; kandidat 27 buffer hanya lolos hitungan ruang. [EAX — Audit Penyederhanaan Q1–Q57.md](https://app.notion.com/p/445fe767ef7a81c692d1d80ffb5b11b6) mengusulkan sekitar 7 buffer. Tidak ada satu pun jumlah disahkan sebagai ABI fisik. S5.2 secara eksplisit menunda host, indeks dan jumlah buffer sampai prototipe. Jangan aktifkan salah satu usulan sebagai kontrak produksi.
- Pencarian file sumber Q51, handoff/PIN dan spesifikasi broker tidak menghasilkan dokumen cocok dalam konteks sesi. Repo GitHub aiakunriset-dot/eax-adaptive-mt5 tidak dapat dibuka melalui akses web sesi; status private/public dan HEAD tidak disimpulkan. GitHub connector ditemukan tetapi belum terhubung. Riwayat commit dalam Notion adalah referensi historis, bukan HEAD terverifikasi.
- Q51 primer yang tersedia mengonfirmasi parameter TP, ATR, trailing, BE customizable. MDR-29 telah mengesahkan satuan R serta algoritma V1. Daftar mode historis Q51 dan huruf Q49.2/49.3 masih DATA TIDAK TERSEDIA. Ini gap provenance, bukan izin menambah atau menghidupkan mode lama, dan tidak otomatis membatalkan aturan aktif.
- Dokumentasi MetaQuotes dan halaman publik Afterprime diperiksa. MT5 build aktual, compiled EX5 provider, terminal account spec, commit/worktree, hasil tester serta data broker aktual belum tersedia.

### 2. Kontrak PIN minimum — logis, bukan ABI yang dibekukan

| Kelompok bukti | Isi minimum yang wajib dapat diverifikasi |
| --- | --- |
| Binding | simbol channel, tujuan ENTRY/EXIT, slot E1–E3/X1/R1, provider/version, effective parameter identity dan generation |
| TF | mask TF aktif 1–3, TF masing-masing, bar sumber tertutup dan waktu/umur; inactive bukan NA |
| Result | arah BUY/SELL atau tidak ada arah; permission ALLOW/BLOCK; event presence dan readiness/health terpisah |
| Lifecycle | baseline STATE/EVENT/CROSS, cutoff evaluasi, kesempatan/konsumsi, event baru dan alasan veto |
| Integrity | pembacaan lengkap, payload dari generasi/cutoff yang sama, nilai domain sah dan pemetaan sentinel per versi |

Jumlah field atau buffer fisik bukan ukuran kualitas. Jangan memindahkan AND antarslot ke provider atau menghapus bukti TF yang diperlukan untuk RC-19. MTF aggregation satu PIN harus menghasilkan arah selaras dan bukti TF. Reader hanya mengaktifkan schema/provider yang didukung dan mapping buffer eksplisit; EMPTY\_VALUE/0/warna/panah tidak boleh diasumsikan berarti BUY/SELL. Jika field dibawa melalui double, buktikan representasi eksak ID/timestamp/enum; jangan cast ticket 64-bit sembarang menjadi double. Identitas stabil, generation, validitas waktu dan bukti snapshot wajib konsisten. Dua sequence sama saja tidak membuktikan snapshot jika generation dapat berubah atau writer/reader berbeda cutoff. Aturan fisik yang dipilih harus diuji terhadap mixed payload, stale bar dan reload A→B→A.

**API kelayakan:** iCustom menerima indikator EX5 dan input sesuai tipe/urutan. IndicatorCreate(IND\_CUSTOM, MqlParam\[\]) adalah kandidat native untuk payload input bertipe dinamis; bukan keputusan implementasi. BarsCalculated memeriksa kesiapan kalkulasi tetapi tidak membuktikan kesesuaian waktu. CopyBuffer mengembalikan count atau error; require exact count dan mapping waktu bar; index 0 adalah bar berjalan, bukan baseline closed-bar. IndicatorRelease dapat melepas handle terminal, tetapi dokumentasi menyatakan tidak dijalankan di Strategy Tester; invalidasi generation/handle secara logis tetap wajib di kedua environment.

**Temuan teknis utama TCV-01:** iCustom nama nonkonstan dan IndicatorCreate memerlukan deklarasi tester\_indicator menurut MetaQuotes. Pemuatan runtime native memungkinkan, tetapi arbitrary plugin tanpa recompile dan distribusi dependency tester belum terbukti. Kandidat: gunakan katalog provider versi terdaftar dengan dependency tester yang tersedia; evaluasi apakah penambahan provider yang belum terdaftar dapat memenuhi syarat tanpa mengubah biner Dashboard. Uji A→B→A pada hash biner Dashboard sama, termasuk indikator dengan dependency transitif dan penggantian parameter; uji onboarding C yang sebelumnya tidak ada pada katalog. Jangan menyatakan daftar awal A/B membuktikan onboarding tak terbatas. Jika onboarding C tidak dapat memenuhi syarat dalam Strategy Tester, laporkan limit eksplisit dan minta keputusan owner tentang kompromi; jangan diam-diam mengubah requirement, memakai DLL/bridge, membuat host/plugin baru atau mengklaim parity. Tidak menetapkan katalog/host sebagai arsitektur final.

Sumber: [iCustom](https://www.mql5.com/en/docs/indicators/icustom), [IndicatorCreate](https://www.mql5.com/en/docs/series/indicatorcreate), [CopyBuffer](https://www.mql5.com/en/docs/series/copybuffer), [BarsCalculated](https://www.mql5.com/en/docs/series/barscalculated), [IndicatorRelease](https://www.mql5.com/en/docs/series/indicatorrelease).

### 3. Kontrak parameter — fungsional vs fisik

S5.3 mengikat: REJECT versi tidak didukung, field unknown, deprecated atau konflik; kumpulkan semua error, reject atomik, pertahankan proteksi/mandat lama dan block tambahan risiko. Tidak silent migration. Scope profil mengikuti FDC-03/MDR, bukan semua field bebas override. EAX Hard SL/TP dan trailing wajib; BE configurable. Hanya dua sizing modes; MONEY unit. Hanya Continuous basket lock.

| Kelompok | Dapat dikunci sebagai semantik desain | Bukti masih diperlukan |
| --- | --- | --- |
| PIN | role, 1–3 TF aktif, lifecycle, generation, fail closed | provider input order/type/schema, buffer mapping, binary hash |
| Risk | RiskCapital, B per kesempatan, RC-16, cap inclusive, no auto-increase | nilai cap, risk percent/lot yang dikalibrasi, broker spec dan model biaya |
| Individual | ATR\_RR, InitialR, R-unit activation/lock/distance, A>L≥0 D>0, non-loosening | ATR/BE/trail numeric, default BE, legal tick & fill fragmentation |
| Basket/guard | continuous lock, same-unit FirstLock≥0 Trail>0, buffer nonnegatif default 0, MDR-23/26 | nominal/persen/jam reset yang sah, profil eksternal terverifikasi |
| Execution | expiry absolut, virtual default, price/stress, partial finality, retry existing | satuan/range fisik offset/slippage/retry, stress calibration, capabilities |
| Operations | scope, recovery, kalender dan aturan reload | schema fisik, timezone/calendar mapping, persistensi crash |

Parameter numerik tuning dan profil broker bukan keputusan owner yang harus diulang sekarang. Semantik/satuan/domain wajib eksplisit sebelum implementasi. Nilai yang belum ditetapkan tidak boleh ditambahkan default sembarang atau dianggap nol. Tidak menetapkan format file fisik, nama variabel MQL5 atau range produksi tanpa bukti. Saat schema fisik dibuat kelak, tiap field perlu ID, tipe, unit, domain, scope/inheritance, default yang disahkan atau required, sumber MDR dan AC; tidak menciptakan field kedua untuk satu fungsi. Parameter internal tetap dihitung oleh sistem.

### 4. Kontrak risk, broker dan rekonsiliasi

**TCV-02:** OrderCalcProfit memberi estimasi dalam mata uang akun saat kondisi pasar saat ini; tidak mengonversi ulang. Hitung biaya relevan sekali dan gunakan skenario konservatif TC-03/28. OrderCalcMargin menghitung margin terisolasi tanpa posisi/pending berjalan; tidak dapat menjadi satu-satunya bukti margin portofolio. Gunakan informasi akun aktual, posisi/reservasi, aturan hedged margin dan skenario rencana, OrderCheck atas request yang relevan sebelum submit, lalu revalidate/rekonsiliasi server; OrderCheck bukan jaminan eksekusi. Untuk LAYERING, satu OrderCheck yang lulus tidak membuktikan seluruh leg dapat didanai. Ini penegasan implementasi gate existing, bukan cap/engine baru.

**TCV-03:** OrderSend true bukan bukti fill; periksa retcode dan rekonsiliasi order/deal/position/history. OnTradeTransaction memiliki urutan kedatangan tidak dijamin; queue 1024; callback panjang dapat menyebabkan event lama terlewat. Jangan menjadikan urutan callback atau UI refresh sebagai sumber finalitas. Handler ringan, reconciler dari snapshot broker yang tervalidasi; simpan intent dan deduplikasi, partial/cancel/late fill/ambigu sesuai F04/MDR-27. POSITION\_IDENTIFIER stabil sepanjang lifecycle, POSITION\_TICKET dapat berubah akibat operasi server; gunakan identifier dengan identitas akun/server/instance untuk korelasi riwayat, current verified ticket untuk request. Identitas asal dan mandat tetap wajib, identifier tidak memberi kewenangan sendiri. Uji fragmentasi deal/posisi, duplicate, out-of-order, ticket change, restart dan recovery CLOSING tanpa replay order. Persistensi lokal native adalah kandidat teknis, bukan format/checkpoint implementation yang telah dibuktikan.

**Instrument manifest read-only wajib:** canonical symbol, nama broker aktual, account currency/mode/build, timestamp server, Bid/Ask/quote time, tick size/point/digits, contract size, tick value profit/loss, volume min/max/step/limit, trade calc/mode, order/filling/execution/expiration flags, stops/freeze, GTC SL/TP persistence bila relevan, margin rates/hedged margin, profit/margin currency, sesi per tanggal, swap/fee history yang relevan. Capability check per simbol; ORDER\_TIME\_SPECIFIED hanya bila flag dan perilaku persisten terbukti. VIRTUAL default; tidak melepas hard SL/TP. Setelah metadata berubah, revalidate rencana, tanpa silent resize.

Afterprime public pages menyebut NAS100 dan JPN225 (alias kandidat JP225), XAUUSD dan XAGUSD. Halaman XAUUSD mempublikasikan contract size 100 dan min/step 0,01 lot. Angka hanya cross-check publik, bukan data akun target. WTIUSD alias aktual belum ditemukan dalam sumber yang diperiksa. Laporan pengguna sebelumnya tentang leverage 1:200 tidak membuktikan leverage tiap CFD. Semua lima instrumen: actual terminal metadata NOT VERIFIED; jangan memakai nilai publik sebagai konstanta atau menetapkan komisi universal. Sumber: [Afterprime indices](https://afterprime.com/indices), [metals](https://afterprime.com/metals), [XAUUSD](https://afterprime.com/metals/xauusd).

Sumber platform: [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit), [OrderCalcMargin](https://www.mql5.com/en/docs/trading/ordercalcmargin), [OrderCheck](https://www.mql5.com/en/docs/trading/ordercheck), [OrderSend](https://www.mql5.com/en/docs/trading/ordersend), [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction), [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties), [Symbol Properties](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants).

### 5. Paket pembuktian minimum — spesifikasi acceptance, belum dijalankan

| Proof | Input / acceptance wajib | Bukti hasil yang diperlukan |
| --- | --- | --- |
| TPV-01 Inventory | repo path/branch/HEAD/working tree/dependency, MT5/MetaEditor build; source provider atau binary legal + documented contract | manifest commit/hash, environment, daftar gap |
| TPV-02 PIN loader | A→B→A, parameter berbeda, provider hilang/unknown version, C baru; Dashboard hash tetap; terminal dan tester | log compile/handle/read serta binary/dependency manifest; invalid → BLOCK |
| TPV-03 PIN integrity | 1/2/3 TF, mismatch, stale, short copy, sentinel, mixed generation, history update, CROSS baseline, repaint/prefix | trace per TF/cutoff, no stale/duplicate; tester vs terminal parity pada input identik yang sah |
| TPV-04 Profile | valid/invalid version, unknown/deprecated/conflict, G/C/S override, NaN/infinity, units | reject atomik lengkap; proteksi lama tidak hilang; parameter mapping tertelusur |
| TPV-05 Broker read-only | 5 instrumen prioritas, account/quote/spec, profit/margin estimates BUY/SELL, minimum volume, tick/stops, capability | export aktual timestamp/build, sumber, mismatch; tidak kirim order |
| TPV-06 Execution & recovery fixture | partial/cancel/late fill, order event permuted, ambiguous request, changed ticket, restart, loss of checkpoint | deterministic replay, no duplicate, reservation conserved, verified obligations survive; synthetic/no order bukan broker runtime PASS |

Satu proof record: ID, MDR/AC, versi/hash, environment, input, command atau langkah, expected, actual, evidence path, verdict. Tidak ada angka jumlah test PASS yang dibuat-buat. Tidak menjalankan fixture atau prototype pada sesi ini. Pengujian D05 edge tetap di tahap research G0–G6 terotorisasi, bukan dibuktikan oleh loader.

### 6. Gate keputusan dan stop condition

| Aspek | Verdict sesi ini |
| --- | --- |
| Kontrak keputusan V1 / FDC logis | tersedia; seluruh owner grill yang diketahui CLOSED |
| Kelayakan API MQL5 | VERIFIED pada dokumentasi, bukan implementasi |
| PIN host/ABI/plug-and-play tester | BLOCKED, membutuhkan technical proof |
| Kamus parameter logis | PARTIALLY VERIFIED; numeric/physical schema belum dibuktikan |
| Repo inventory dan sinkronisasi | BLOCKED, akses HEAD/source belum tersedia |
| Afterprime public instrument reference | PARTIALLY VERIFIED; terminal account spec belum tersedia |
| Runtime, broker behavior, edge | NOT VERIFIED |
| Design freeze fisik/PRD/development | HOLD |
| G7/live | SEALED / DISARMED |

Rekomendasi: stop audit desain berulang; baseline MDR-29 dan FDC tetap candidate logical freeze, tanpa menutup gap fisik secara fiktif. Langkah berikut hanya Technical Proof Validation (TPV-01–06) dengan persetujuan scope tersendiri untuk bukti teknis non-trading; inventory dan pengambilan data read-only diutamakan, prototype terisolasi tidak boleh mengirim order, tidak merupakan EA produksi. PRD, development produksi, demo trading/live, perubahan repo utama dan pembukaan G7 tetap HOLD. TPV-06 tidak membuktikan broker fill/rejection aktual; pengujian broker terpisah pada fase berwenang. Jika proof gagal, perbaiki kontrak terkait saja dan minta owner decision hanya jika ada perubahan material. Tidak mengulang seluruh grill. Final design freeze bukan otomatis READY.

**Tidak ada keputusan teknis fisik, nilai parameter produksi, perubahan fitur, trading atau otorisasi yang dibuat tanpa owner.** Kandidat IndicatorCreate/katalog provider dan penyimpanan native adalah rekomendasi teknis yang belum dikunci.

## TPV-01 · GitHub remote inventory · 31 Desember 2026

Akses GitHub berhasil setelah koneksi pengguna. Read-only. Repo [eax-adaptive-mt5](https://github.com/aiakunriset-dot/eax-adaptive-mt5), private, default/main, satu branch dalam daftar API. [HEAD remote b9b732e1dc538230f6ce2c4d8225dc80712c6b5f](https://github.com/aiakunriset-dot/eax-adaptive-mt5/commit/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f), 27 Dec 2026 10:43:57 UTC. Recursive tree tidak truncated; 12 blob: `AGENTS.md`, skill quant-pro, .gitignore, DEBT, DECISIONS, PRD, SPEC-v2.1, HANDOFF-v1.3, SmokeOk/SmokeFail, smoke report, ticket template. Tidak ada EA produksi, provider PIN, research pipeline, workflow CI atau test suite produk dalam tree ini. Actions runs total 0. Local worktree/branch/build aktual tidak dapat diperiksa lewat remote. HEAD unsigned menurut metadata; bukan bukti perubahan jahat.

### Bukti historis yang ditemukan

[reports/000-smoke.md](https://github.com/aiakunriset-dot/eax-adaptive-mt5/blob/b9b732e1dc538230f6ce2c4d8225dc80712c6b5f/reports/000-smoke.md) mencatat 27 Dec: Afterprime-Ltd demo hedging USD, terminal build 6410, SmokeOk 0 error/0 warning, SmokeFail 2 error yang diharapkan. MACD Sample bawaan EURUSD M15 M1 OHLC 14–18 Dec dilaporkan selesai, jurnal tersedia dalam excerpt. Ini bukti historis tercatat, bukan rerun independen atau uji EAX. Market Watch yang dilaporkan: XAUUSD, XAGUSD, XTIUSD, NAS100, JPN225, USDJPY. XTIUSD adalah kandidat alias WTI yang kini memiliki bukti historis, bukan spesifikasi terminal terkini. Tidak ada kontrak/tick/volume/margin lengkap. TPV-05 tetap belum lulus.

### Drift dokumentasi terhadap MDR-29

| File/area | Baseline lama | Keputusan aktif |
| --- | --- | --- |
| SPEC §3 | LEADER/TRIGGER/FILTER/SCHEDULE | E1–E3/X1/R1, 1–3 TF per PIN |
| SPEC §4 | X1 usulan, close managed | RC-11, X1 asal EAX, ExitVeto |
| SPEC §8 | reset state per fold | MDR-48 state/kewajiban lintas fold |
| SPEC §11 dan Handoff §8 | Lock 5-step | Continuous saja, OD-Q8 |
| Handoff §7 | Trail ATR default OFF | Q50/MDR-29 trail wajib, R-based |
| Handoff startup | selalu DISARMED setelah restart | AUTO\_RESUME dibatasi otorisasi, PROTECTION fallback; proyek tetap DISARMED |
| Handoff risk/parameter | MinFillRatio, SLStressMult dan ambang lama | partial positif, RC-16/F04/MDR-28; jangan migrasi parameter diam-diam |
| Handoff scope/basket | cakupan lama, flat langsung reset | RC-05/AD, RC-02.6/FIA, MDR-16/27 |
| DECISIONS D02–05 | OPEN historis | MDR memuat keputusan berikutnya; inventaris PIN masih belum terbukti |
| `PRD.md` | template kosong | tetap HOLD; bukan PRD disetujui |

Repo dan MDR tidak sinkron; ini blocker handoff implementasi, bukan alasan membuka grill desain. Pertahankan commit historis; usulan sinkronisasi dokumentasi melalui developer yang berwenang setelah persetujuan eksplisit, tanpa kode atau PRD. D01 menetapkan Antigravity code writer; tidak ada tindakan tulis GitHub dalam sesi ini. Remote TPV-01 VERIFIED, TPV-01 keseluruhan PARTIALLY VERIFIED (local environment tidak dibuktikan). TPV-02–04 dan 06 belum diuji; TPV-05 memiliki bukti alias historis saja. Design freeze/PRD/development HOLD, G7 SEALED, NOT READY / DISARMED.
