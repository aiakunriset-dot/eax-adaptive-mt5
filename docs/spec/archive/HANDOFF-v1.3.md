# EAX Adaptive MT5 — Developer Handoff v1.3

**Platform:** MetaTrader 5 / native MQL5 · **Broker:** agnostik (diuji awal di demo) · **Akun:** hedging · **Status:** logika dan arsitektur terkunci setelah konsolidasi audit, implementasi belum dimulai · **Live:** DISARMED / NOT READY

Dokumen ini menggantikan Handoff v1.2. Perubahan utama dari v1.2: (1) aktivasi komponen bertahap. Basket TP, Lock 5-step, trailing, dan filter jadwal/news tetap modul wajib tetapi **default nonaktif** sampai lolos ablation (bagian 2.1); (2) kategori data dan aturan bukti (data pemilihan, holdout historis yang disegel, data maju); (3) urutan kerja baseline-dulu: baseline historis di Python sebelum EA atau SHADOW dibangun; (4) Edge Dossier dan kriteria lolos/berhenti yang dibekukan sebelum data dilihat; (5) benchmark entri acak dan inferensi berbasis siklus. Ringkasan audit sebelumnya ada di Lampiran E.

## 1. Tujuan

EA native MT5 yang mengambil sinyal entry dari PIN indikator EAX (plugin), menjaga risiko secara deterministik, mengelola posisi dan basket, dan menyediakan dashboard sebagai informasi, panel kontrol, dan kokpit. MT5 native adalah satu-satunya otoritas live. Python hanya untuk riset. AI/LLM tidak punya otoritas trading. Tidak ada klaim profitabilitas sebelum bukti OOS yang sah.

## 2. Keputusan terkunci

- Native MQL5. Akun **hedging** saja; akun netting/exchange ditolak saat inisialisasi (fail-closed).
- **Agnostik broker:** tidak ada asumsi nama simbol, spesifikasi, mode filling, atau jadwal. Semua dibaca dari terminal saat runtime.
- Prioritas riset awal: NAS100, US30, XAUUSD. Watchlist manual.
- Tidak ada logika komisi di EA. Biaya broker dibaca dari deal untuk jurnal dan riset saja.
- **Dilarang:** BR%, CSM, BQR, GAP, Strength%, leave-one-out, heatmap, EAX auto-basket, sinyal Python-JSON, DLL, Global Variables sebagai bus sinyal, Market Depth (OnBookEvent) sebagai pemicu, martingale, grid, averaging, self-modifying live learning, EventBus generik.
- Nilai angka (risiko, ATR, batas, jadwal) **tidak ditetapkan di dokumen ini**. Semuanya input pengguna, hasil kalibrasi demo, atau hasil riset. Tidak ada angka karangan.
- Status VERIFIED hanya dengan bukti uji. Desain dan dokumen bukan bukti.

### 2.1 Aktivasi komponen (v1.3)

Dua kategori. **Aktif tanpa syarat:** kontrol risiko dan operasi. **Modul wajib, aktivasi lewat bukti:** pembentuk payoff. Keduanya wajib diimplementasikan dan diuji penuh di Strategy Tester. Perbedaannya hanya status default.

| Komponen | Status default | Aktivasi |
| --- | --- | --- |
| SL keras individual, Account Guard, Basket SL | Aktif tanpa syarat | Tidak bisa dinonaktifkan |
| Rekonsiliasi, recovery, perlindungan gap weekend, blokir saat jadwal UNKNOWN atau pasar tutup | Aktif tanpa syarat | Tidak bisa dinonaktifkan |
| TP keras individual (ATR sederhana) | Aktif sebagai bagian baseline. Wajib tersedia dan terverifikasi di server | Pengali ATR ditetapkan riset |
| Basket TP | Modul wajib, nonaktif | Lewat ablation |
| Global Basket Profit Lock 5-step, termasuk freeze entry setelah step 1 | Modul wajib, **nonaktif**. A1..A5 dan P1..P5 belum ditetapkan | Lewat ablation |
| Trailing ATR | Modul wajib, nonaktif | Lewat ablation |
| Filter news, sesi, dan rollover sebagai filter sinyal | Modul wajib, nonaktif | Lewat ablation |

Syarat aktivasi tiap komponen pembentuk payoff:

1. Baseline (satu PIN, SL/TP ATR sederhana) sudah lolos validasi biaya dan statistik.
2. Komponen diuji sebagai tahap ablation tersendiri.
3. Kontribusinya terbukti pada expectancy, drawdown, distribusi profit, dan robustness, bukan hanya kenaikan win rate atau penurunan drawdown.
4. Parameter dan kriteria penerimaan dibekukan sebelum pengujian.
5. Aktivasi produksi butuh validasi integrasi dan persetujuan eksplisit pemilik.

Menonaktifkan Lock atau modul pembentuk payoff lain **tidak** menonaktifkan Basket SL, Account Guard, SL keras individual, rekonsiliasi, recovery, atau perlindungan gap weekend.

## 3. Mode dan state

| Mode | Perilaku |
| --- | --- |
| DISARMED (default) | Tidak ada order. Dashboard tetap informatif |
| SHADOW | Pipeline penuh berjalan, entry/exit hipotetis dicatat ke jurnal, **tanpa order** |
| ARMED | Order nyata. Akun live hanya jika AllowLive=true (default false) |

Overlay state: **PAUSED** (tanpa entry baru), **CLOSING** (penutupan basket berjalan, tanpa entry baru), **HALT** (tanpa entry baru, reset manual atau otomatis sesuai guard). Satu mesin state dengan tabel transisi dan pemilik perintah yang jelas. Restart tidak mereset HALT atau DISARMED, dan setelah restart EA **selalu DISARMED**: operator mengaktifkan SHADOW atau ARMED secara manual setelah pemulihan lulus. Tidak ada auto-resume.

## 4. Arsitektur

Modul: Configuration, Market (kuotasi, bar, spesifikasi, ATR, kesehatan data), Signals (registry PIN, adapter), Decision, Risk, Protection (SL/TP/Trail individual dan basket), Execution (mesin state intent), Positions (kepemilikan, karantina), Schedule (rollover/weekend/news), Persistence, Reconciliation, Dashboard, System (state, HALT, guard instans), Journal.

Aturan dependensi:

- Dashboard bukan dependensi eksekusi atau proteksi. Perintah dashboard lewat **satu antrean perintah** yang sama dengan logika otomatis, idempoten, dan tercatat.
- Provider sinyal tidak mengirim order. Risk tidak mengirim order. Eksekusi tidak menentukan kelayakan sinyal.
- State broker (posisi, order, deal) adalah kebenaran aktual.
- **Guard satu instans** per akun (pemindaian chart untuk program yang sama). Instans kedua menolak start.
- **Model event:** loop cepat berbasis timer milidetik (basket, guard, trail, rekonsiliasi) ditambah OnTick untuk simbol chart. Handler OnTradeTransaction dan OnChartEvent hanya mengantre. Setiap siklus membaca snapshot baru dari broker (posisi, order, akun), bukan data event yang sudah lama. Interval loop (FastLoopMs) diukur di demo. Redraw UI berjalan di loop lambat dengan anggaran waktu terukur.
- Error runtime di UI dapat menghentikan seluruh EA. UI dibuat tipis, batas indeks diperiksa. Pengaman terakhir adalah SL server-side di tiap posisi.
- Handle indikator dibuat sekali di OnInit dan dilepas di OnDeinit. CopyBuffer memakai retry terbatas dan log yang dibatasi lajunya.
- Latensi (kuotasi, keputusan, submit, konfirmasi) diukur di SHADOW dan demo. Tidak ada target latensi sebelum ada hasil ukur.

## 5. PIN dan sinyal

### 5.1 Peran

| Peran | Fungsi |
| --- | --- |
| LEADER (opsional) | Arah (BUY/SELL/NEUTRAL) sebagai state dengan masa berlaku |
| TRIGGER | Event entry |
| FILTER | ALLOW atau BLOCK (opsional per arah). Veto tidak bisa dirata-ratakan |
| SCHEDULE | Jam: rollover, weekend, news (bagian 9) |

Logika multi-PIN **hanya AND**: semua syarat terpenuhi. Filter regime atau choppy diimplementasikan sebagai PIN FILTER (ALLOW/BLOCK), bukan modul terpisah. Mode lain (K dari N, skor) hanya ditambah jika riset membuktikan perlunya.

### 5.2 Konfigurasi tiap PIN

pin\_id stabil, provider (native atau adapter iCustom/IndicatorCreate), jalur indikator, parameter input bertipe, simbol, timeframe, peta buffer (buffer arah atau buffer panah), pemetaan arah, peran, max\_age\_bar, enabled, versi profil.

**Inventaris PIN (file, buffer, semantik) belum terverifikasi dan merupakan bloker Phase 0.** Jangan menebak nama file, buffer, atau input.

### 5.3 Aturan sinyal (satu aturan)

- Adapter menormalkan keluaran menjadi **(arah, event)**. Event = panah muncul atau state berubah, pada bar tertutup terbaru.
- **Sinyal baru** = event yang diamati pertama kali oleh EA. Umur dihitung sejak waktu pengamatan EA, bukan posisi bar panah (panah bisa tergeser mundur).
- max\_age\_bar TRIGGER = jendela entry setelah sinyal diamati (0 = hanya bar itu). Untuk LEADER = masa berlaku (0 = sampai berubah).
- Sinyal **basi** jika: umur melebihi batas, arah berubah, heartbeat PIN gagal (bar valid terakhir PIN bukan bar tertutup terbaru), PIN tidak terbaca, atau handle/buffer invalid. Sinyal basi tidak pernah memicu entry.
- Satu sinyal hanya dipakai sekali (consumed). Panah berulang searah dalam satu rangkaian dianggap satu sinyal. signal\_id = pin + simbol + arah + bar sumber + versi profil, dipersist.
- **Arming:** setelah attach, restart, atau ganti profil, kondisi PIN saat itu hanya baseline. Entry hanya pada sinyal baru setelahnya.
- Entry butuh LEADER valid dan searah (jika ada LEADER) pada bar tertutup yang sama dengan TRIGGER yang masih dalam jendelanya.
- Leader berbalik saat posisi terbuka: diabaikan. Posisi hanya keluar lewat trigger exit (bagian 7 dan 8).
- Konfigurasi PIN berubah = reload EA dengan pemulihan state. Tidak ada hot-swap saat runtime. Cache dan sinyal lama tidak pernah dipakai ulang.
- Permission UNKNOWN (PIN hilang, basi, invalid, inisialisasi belum selesai, data gagal) selalu memblokir entry. BLOCK tidak menutup posisi yang sudah ada.

### 5.4 Verifikasi PIN (kotak hitam)

Di mode SHADOW lakukan record-and-compare: simpan nilai buffer saat bar tertutup lalu bandingkan dengan nilai historis yang dihitung ulang. Beda berarti repaint, dan PIN tidak lolos. Periksa juga masa berlaku lisensi dan kompatibilitas Strategy Tester. Indikator pihak ketiga hanya yang berformat MT5 dan terverifikasi.

## 6. Pipeline keputusan dan syarat entry

Snapshot → kesehatan data → baca PIN → validasi sinyal → gerbang jadwal → keputusan → kelayakan instrumen → rencana SL/TP ATR → sizing → otorisasi risiko → validasi broker → intent → eksekusi → rekonsiliasi → persistensi. Setiap penolakan punya reason code. Tidak ada bypass senyap.

Syarat entry (semua harus terpenuhi):

1. Mode ARMED atau SHADOW; bukan PAUSED, HALT, atau CLOSING.
2. Simbol aktif, sesi buka, kesehatan data READY (semua timeframe yang dipakai tersinkron, kuotasi tidak basi).
3. Gerbang jadwal tidak memblokir (UNKNOWN memblokir).
4. Semua FILTER ALLOW untuk arah itu.
5. LEADER (jika ada) valid dan searah. TRIGGER sinyal baru dalam jendelanya dan belum consumed.
6. Mode arah global mengizinkan. Posisi berlawanan di simbol yang sama ditolak kecuali AllowOppositeOnSymbol=true. MaxPosPerSymbol, MaxPosPerCluster, dan MaxPosTotal belum tercapai.
7. Jika modul Lock diaktifkan: Lock belum aktif (step 0). MaxCyclesPerDay, cooldown, dan MaxCycleAgeHours (jika diaktifkan) terpenuhi.
8. Spread ≤ MaxSpreadPctOfSL × jarak SL.
9. Sizing menghasilkan volume valid dan risiko per trade ≤ MaxRiskPerTradePct × RiskBase.
10. **Anggaran terburuk:** net siklus dikurangi Σ (kerugian dari harga sekarang ke SL) × SLStressMult, semua posisi termasuk yang baru, tetap ≥ −Basket SL.
11. **Batas risiko terbuka tanpa kredit profit:** Σ risiko entry ke SL semua posisi termasuk yang baru (SL yang sudah melewati titik impas dihitung 0) ≤ MaxOpenSLRiskPct × RiskBase. Batas ini tetap berlaku saat terminal offline.
12. Margin guard lulus (bagian 8).
13. Validasi broker lulus (stops/freeze level, volume step, mode filling).
14. Intent dipersist sebelum submit.

## 7. Konfigurasi, sizing, dan proteksi individual

### 7.1 Pengaturan global (berlaku untuk semua simbol)

DirectionMode (LONG\_ONLY | SHORT\_ONLY | BOTH), AllowOppositeOnSymbol (default false), MaxPosTotal, MaxPosPerSymbol, MaxPosPerCluster, ATR\_Period, ATR\_TF, SL\_ATR\_Mult, TP\_ATR\_Mult, Trail\_ATR\_Mult, TrailMinStepATR, MaxSpreadPctOfSL, MaxRiskPerTradePct, SLStressMult (≥ 1), MaxOpenSLRiskPct, MaxDeviationPoints, MinFillRatio. ATR dihitung pada bar tertutup referensi. Antarmuka awal hanya menampilkan satu nilai global untuk semua simbol. Struktur data internal (SymbolConfig) mendukung override per simbol untuk ATR\_Period, ATR\_TF, SL\_ATR\_Mult, TP\_ATR\_Mult, dan Trail\_ATR\_Mult dengan fallback ke nilai global, supaya riset tidak memaksa refactoring. Override baru dipakai jika riset membuktikan perlunya.

### 7.2 Tabel simbol (hanya ini yang per simbol)

| Kolom | Isi |
| --- | --- |
| Simbol / alias | Nama broker, dipetakan otomatis dan bisa diedit |
| Aktif | ON/OFF |
| ClusterGroup | Label bebas (misalnya US\_INDEX). Hanya dipakai oleh MaxPosPerCluster |
| Mode lot | FIXED atau FRACTION |
| Nilai | Lot (FIXED) atau persen risiko dari RiskBase (FRACTION) |

Volume min/max/step dibaca dari broker. Nilai di tabel hanyalah permintaan, bukan persetujuan.

### 7.3 Sizing

- **RiskBase = min(balance, equity)** pada saat keputusan sizing. Nilainya tidak pernah melebihi balance. Saat floating posisi lain negatif, ukuran entry baru otomatis mengecil. Perilaku ini disengaja.
- Kerugian per lot di SL dihitung dengan OrderCalcProfit dari harga entry (ask untuk buy, bid untuk sell) ke SL. Tidak memakai rumus tick value yang bisa bernilai 0. Developer wajib mengkalibrasi hasilnya terhadap deal tertutup nyata di demo (Stage 0.2). Hasil gagal, nol, atau tidak finit berarti simbol diblokir (CALC\_INVALID).
- FRACTION: lot = risiko uang ÷ kerugian per lot, dibulatkan **ke bawah** ke volume step. Hasil nol berarti NO\_SIZE.
- FIXED: tetap melewati MaxRiskPerTradePct; ditolak jika risikonya di SL melebihi batas.
- Volume minimum broker yang melebihi risiko yang diizinkan berarti **ditolak**, tidak pernah dinaikkan. SL tidak pernah dilebarkan diam-diam. Jarak SL di bawah minimum broker berarti trade ditolak.
- SLStressMult tidak mengubah sizing. Ia hanya memperbesar kerugian ke SL pada anggaran terburuk (bagian 6, syarat 10). Nilainya dikalibrasi dari statistik fill SL di demo.
- Dashboard menampilkan risiko minimum yang mungkin per simbol (penting untuk indeks dengan lot minimum besar).

### 7.4 SL/TP/Trail individual

- SL dan TP dipasang **di request awal**. Jika verifikasi pasca-eksekusi gagal, **posisi itu ditutup** (bukan hanya entry baru diblokir).
- **Trailing ATR** (modul wajib, **default nonaktif**, aktivasi lewat ablation): pada bar tertutup, SL hanya bergerak ke arah profit, dengan langkah minimum, menghormati stops/freeze level, jumlah modify dibatasi, dan kegagalan modify dibatasi retry-nya.
- Exit individual (SL/TP tersentuh) **hanya menutup posisi itu**. Siklus berlanjut, kecuali exit itu membuat net menyentuh Basket SL atau, bila Lock diaktifkan, floor Lock, yang menutup semua posisi managed.
- Partial fill: jika volume terisi < MinFillRatio, tutup volume terisi itu (PARTIAL\_FILL\_ABORTED) dan tandai sinyal consumed. Jika ≥ MinFillRatio, proteksi dipasang pada volume terisi dan sisa tidak dikirim ulang. MinFillRatio = 0 berarti tidak pernah menutup.
- MaxDeviationPoints dikirim di request. Harga niat dan harga fill dicatat. Tidak ada retry dengan deviasi yang lebih longgar.

## 8. Basket, siklus, dan guard akun

### 8.1 Siklus (global)

Satu siklus untuk semua posisi managed di semua simbol. IDLE → ACTIVE (entry pertama) → CLOSING → IDLE.

- **Net basket** = Σ deal siklus (profit + komisi + swap + fee, dibaca dari broker) + floating posisi managed (profit + swap). Exit individual dan partial close masuk lewat deal. Dievaluasi pada setiap transaksi deal dan pada loop cepat. EA tidak menghitung komisi sendiri.
- Semua ambang basket (SL, TP, aktivasi dan floor Lock) berupa nominal uang dalam mata uang akun. Anchor net = 0 pada awal siklus.
- **Basket SL** (aktif tanpa syarat): net ≤ −SL menutup semua posisi managed.
- **Basket TP** (modul wajib, default nonaktif): net ≥ TP menutup semua posisi managed. Aktivasi lewat ablation.
- **Lock 5-step** (modul wajib, **default NONAKTIF** sampai lolos ablation; A1..A5 dan P1..P5 belum ditetapkan): lima pasangan (A1..A5 = Activation Profit, P1..P5 = Protected Profit), semua nominal uang. A1 < A2 < A3 < A4 < A5. P1 ≤ P2 ≤ P3 ≤ P4 ≤ P5 dan Pi < Ai. Step aktif k = step tertinggi yang pernah tercapai dalam siklus (net ≥ Ak). k hanya naik, bisa melompat beberapa step, dan dipersist. Floor efektif = Pk + BasketCostBuffer. Net ≤ floor efektif menutup semua posisi managed. Di atas A5 floor tetap P5.
- **Freeze entry setelah step 1** hanya berlaku saat Lock aktif (nonaktif bersama Lock). Saat Lock aktif, A1 dengan sendirinya menjadi ambang berhenti menambah posisi.
- Konfigurasi tidak valid (inisialisasi gagal, CONFIG\_INVALID): Basket SL ≤ 0 (selalu). Saat Lock atau Basket TP diaktifkan: urutan A atau P melanggar aturan di atas, Pi ≥ Ai, P1 < 0, atau Basket TP ≤ A5 bila keduanya aktif.
- Siklus berakhir saat posisi managed = 0 atau saat trigger basket. Arsipkan PnL, reset anchor, peak, step, dan floor. Setelah itu entry hanya dengan **sinyal baru**.
- MaxCycleAgeHours (0 = off): jika usia siklus melewati batas, tidak ada entry baru sampai siklus flat. Posisi tidak ditutup. SHADOW mengukur durasi siklus sebagai dasar menetapkannya.
- MaxCyclesPerDay dan CooldownAfterBasketSL (0 = off) mencegah churn.

### 8.2 Penutupan

Scope: Close Symbol (managed), Close Managed, Close Basket, Close Entire Account (cakupan berbahaya: pratinjau tiket terdampak plus konfirmasi dua tahap). Penutupan **berurutan**, dimulai dari kerugian terburuk. Eksekusi sinkron; close paralel/async hanya dipertimbangkan jika latensi close terukur bermasalah. Tiap operasi punya close ID unik, scope, tiket target, alasan, inisiator, dan hasil rekonsiliasi. Gagal setelah retry terbatas berarti HALT. Penutupan tidak pernah mereset HALT, kill switch, atau status CLOSING. Tidak ada close duplikat saat permintaan sebelumnya belum terselesaikan. Posisi manual atau milik EA lain tidak disentuh kecuali Entire Account dipilih. Kepemilikan tidak pasti berarti jangan ditutup.

### 8.3 Guard akun (berbasis equity)

DailyLossPct (terhadap balance awal hari), WeeklyLossPct, DrawdownPct (dari high-water mark balance yang dipersist), MinMarginLevel. Semuanya dievaluasi atas equity. Level stop-out dibaca dari akun, dan MinMarginLevel harus berada di atasnya dengan buffer yang kamu tetapkan. Margin bebas sesudah order tidak boleh di bawah buffer, tanpa asumsi offset hedge. Aksi guard: HALT atau HALT + tutup managed. Reset harian dan mingguan otomatis di batas periode (DayStartHour, hari awal minggu), reset drawdown manual. Deposit dan withdraw (deal bertipe balance) menyesuaikan anchor. Guard hanya bisa menutup posisi managed; peringatan tampil jika ada posisi non-managed.

## 9. Jadwal: rollover, weekend, news

Semua jadwal memakai waktu server dari TimeTradeServer (bukan TimeCurrent, yang berhenti saat tidak ada kuotasi). Rollover dan news punya aksi OFF | NO\_NEW\_ENTRY | CLOSE\_ALL. Weekend/penutupan punya aksi yang diatur manual: **CLOSE\_ALL** atau **HOLD\_WITH\_PROTECTION**.

- NO\_NEW\_ENTRY: hanya mengelola posisi yang ada (SL/TP/Trail/basket tetap berjalan).
- CLOSE\_ALL: menutup semua posisi managed, siklus berakhir, entry kembali hanya dengan sinyal baru sesudah jendela.
- HOLD\_WITH\_PROTECTION (weekend): sejak lead time tidak ada entry baru. Posisi dipertahankan dengan SL/TP server-side dan proteksi basket selama terminal aktif. Anggaran terburuk memakai SLStressMult dan dashboard menandai eksposur weekend. Risiko gap melewati SL tetap ada dan hanya dibatasi oleh MaxOpenSLRiskPct.
- Data jadwal tidak tersedia atau tidak dapat diverifikasi berarti **UNKNOWN**, dan entry diblokir. Jika EA mulai di dalam jendela, evaluasi langsung.

| Guard | Sumber | Parameter |
| --- | --- | --- |
| ROLLOVER | Batas hari server (DayStartHour). MT5 tidak menyediakan jam rollover secara langsung, jadi ini proksi yang harus diverifikasi terhadap dokumen broker atau pelebaran spread yang teramati | menit sebelum/sesudah, aksi |
| WEEKEND / PENUTUPAN | Sesi trading per simbol dari terminal. Penutupan lebih panjang dari MinClosureHours dianggap weekend/libur | lead time (menit), aksi CLOSE\_ALL atau HOLD\_WITH\_PROTECTION |
| NEWS | Kalender ekonomi bawaan MT5. Impact LOW, MODERATE, HIGH dipilih (multi-pilih). Daftar mata uang bawaan = mata uang profit watchlist, ditampilkan untuk dikonfirmasi | menit sebelum/sesudah, aksi |

Catatan kalender: verifikasi zona waktu data kalender terhadap waktu server (uji dengan event yang diketahui). Jika kalender tidak mengembalikan event apa pun dalam horizon yang luas, statusnya UNKNOWN. Di awal sesi pasar ada masa tunggu CalendarGraceMin agar kalender sinkron. Sesudahnya UNKNOWN tetap memblokir entry sampai operator memberi pengakuan eksplisit (AcknowledgeNoCalendar) dengan masa berlaku AckValidHours, tercatat di jurnal. Tidak ada sumber berita eksternal.

## 10. Eksekusi dan rekonsiliasi

- Tiap request: lolos semua gerbang, punya otorisasi risiko, SL/TP awal, **intent ID unik**, dipersist sebelum submit, direkonsiliasi sesudahnya. Mesin state ada di Lampiran A.
- Order dikirim sinkron di v1. Async hanya dipertimbangkan jika latensi terukur bermasalah.
- Timeout atau koneksi putus menghasilkan status **UNKNOWN**. Tidak ada pengiriman ulang buta: rekonsiliasi dulu terhadap posisi, order, dan deal broker. Jendela rekonsiliasi dan backoff adalah parameter yang diukur di demo. Gagal setelah N upaya berarti HALT.
- Klasifikasi retcode (divalidasi terhadap dokumentasi MetaQuotes build target): requote atau harga berubah → retry sekali dengan harga baru; fill tidak valid → ganti mode filling sesuai flag simbol (sekali); no money, market closed, trade disabled, volume/stops invalid, batas order/volume/posisi broker → tanpa retry; timeout, koneksi, atau tidak diketahui → rekonsiliasi dulu.
- **Magic 64-bit:** bit atas = ID instans/strategi, bit bawah = nomor urut intent (dipersist, tidak dipakai ulang selama masih ada posisi dengan nomor itu). Comment hanya metadata tambahan. Round-trip 64-bit diverifikasi di tiap broker target (Stage 0.2). Jika broker memotong magic, dipakai skema cadangan 32-bit plus peta intent persisten.
- **Kepemilikan:** posisi dengan ID instans yang cocok dan ada di peta intent = managed. Magic cocok tanpa intent, atau magic lain = karantina (dilaporkan, tidak dikelola, tidak ditutup kecuali Entire Account).
- **Intervensi manual:** SL/TP yang dilonggarkan atau dihapus dikembalikan (retry terbatas, gagal berarti posisi ditutup); yang diperketat diterima dan state diperbarui; close atau partial close manual direkonsiliasi sebagai exit.
- Mode filling dipilih dari flag simbol setiap init, tanpa probing dengan order.
- Sebelum order: periksa izin trading terminal, izin EA, izin akun, dan mode trading simbol.
- Disconnect, latensi, slippage, spread abnormal, restart, posisi tak cocok, kegagalan modify/close: semua punya penanganan dan reason code (Lampiran B).

## 11. Persistensi dan pemulihan

Dua slot (A/B) dengan nomor urut, versi skema, dan CRC. Format teks key=value agar bisa diperiksa manual. Urutan tulis: tulis penuh ke slot yang bergantian, flush, baca ulang dan verifikasi, baru nomor urut naik. Skema ada di Lampiran D. Isi: mode/state, profil dan versi PIN, intent eksekusi dan close, siklus (anchor, peak, step Lock, status), signal\_id yang sudah dipakai, anchor harian/mingguan, high-water mark balance, log perintah.

Jika kedua slot gagal validasi: ada posisi managed terbuka berarti HALT dan rekonstruksi (di bawah); tidak ada posisi berarti DISARMED.

Urutan pemulihan: muat state → baca posisi/order/deal broker → rekonsiliasi → selesaikan intent tak pasti → validasi kepemilikan → pulihkan pelacakan proteksi → inisialisasi ulang PIN → validasi data → entry tetap nonaktif sampai semua gerbang lulus.

**State hilang atau korup dengan posisi managed terbuka:** HALT. Net siklus direkonstruksi dari history deal milik ID instans (bit atas magic), mulai awal hari server dari hari posisi terbuka tertua. Siklus ditandai **RECONSTRUCTED** (perkiraan, bukan fakta). Peak = max(net rekonstruksi, net saat ini) dan step Lock ditentukan dari peak itu. Posisi tetap dijaga SL hard dan basket. Net tidak pernah direset ke nol. Jika history belum sinkron, HALT berlanjut. Operator wajib meninjau sebelum Resume.

**Batasan:** saat terminal mati hanya SL/TP server-side yang melindungi, dan basket lokal ikut mati. MaxOpenSLRiskPct membatasi kerugian maksimum pada kondisi ini (Σ risiko entry ke SL tanpa kredit profit). Dashboard menampilkan banner basket offline saat koneksi hilang. Runbook operator (VPS, alert, prosedur manual) masuk dokumentasi operasi.

## 12. Dashboard

Informasi, panel kontrol, kokpit. Tipis, di luar jalur kritis, tidak pernah memakai data tiruan sebagai data akun.

- **Header:** koneksi (banner basket offline saat terputus), mode/state, versi EA dan profil, waktu server, status entry.
- **Akun:** balance, equity, RiskBase, floating, margin level, PnL harian/mingguan, drawdown, status guard.
- **Pasar:** satu baris per simbol (spread, status data, status sinyal LONG/SHORT/WAIT/BLOCK, reason code, risiko minimum yang mungkin).
- **Sinyal:** daftar PIN, peran, arah, umur, status, hasil keputusan, alasan veto/basi/konflik.
- **Risiko dan basket:** net, peak, step Lock dan floor, anggaran terburuk tersisa, risiko terbuka terhadap MaxOpenSLRiskPct, status RECONSTRUCTED. Posisi tanpa SL ditandai pelanggaran kritis.
- **Posisi:** tiket, simbol, arah, volume, harga, SL, TP, floating, R, plus daftar posisi karantina.
- **Jadwal:** status rollover/weekend/news dan kalender, UNKNOWN terlihat jelas.
- **Jurnal/alert:** keputusan diterima dan ditolak, perubahan state, siklus order.
- **Kontrol:** Pause/Resume, Close Symbol, Close Managed, Close Basket, Close Entire Account (pratinjau tiket), Halt, toggle simbol/PIN. Semua lewat antrean perintah, konfirmasi dua tahap untuk yang berbahaya, hasil terlihat dan tercatat.

Kurva equity dan PnL periodik ditunda sampai persistensi history terbukti.

## 13. Agnostik broker

- Resolver simbol dengan tabel alias yang dapat diedit. Prefiks atau sufiks broker tidak diasumsikan.
- Baca saat runtime: digits, point, tick size/value, contract size, volume min/max/step, stops/freeze level, mode eksekusi, mode filling, mode kalkulasi, sesi. Nilai tidak valid berarti simbol diblokir.
- Sidik jari broker dan spesifikasi dicatat di jurnal. Jika berubah (misalnya demo ke live), entry diblokir sampai divalidasi ulang.
- Mode filling dipilih dari flag simbol. Mode eksekusi non-market ditangani secara eksplisit atau ditolak.
- Kalibrasi OrderCalcProfit, round-trip magic 64-bit, ketersediaan dan zona waktu kalender, serta mode filling diverifikasi di tiap broker target lewat skrip diagnostik Stage 0.2 sebelum SHADOW.

## 14. Validasi dan riset

Urutan kerja: **ekspor buffer PIN → baseline historis di Python → (jika lolos) kerangka SHADOW dan engine PIN → konfirmasi data maju → ablation berurutan → baru eksekusi**. Sistem tidak dibangun penuh sebelum PIN terbukti punya edge setelah biaya.

- **Edge Dossier** per PIN wajib sebelum riset: hipotesis yang dapat dipalsukan, mekanisme edge, kondisi kerja, perkiraan peluruhan. Aturan lolos dan berhenti (ukuran sampel, ambang, daftar percobaan) ditulis pemilik dan dibekukan **sebelum** data dilihat.
- **Kategori data:** (a) data yang dipakai memilih PIN atau parameter = development, tercemar; (b) holdout historis yang disegel (hash dataset dicatat sebelum pengembangan dan tidak dibuka sampai kriteria beku) = OOS yang sah; (c) data maju setelah strategi dan kriteria dibekukan = OOS prospektif. Karena PIN dipilih setelah melihat hasil historis, data pemilihan tidak boleh diklaim ulang sebagai OOS dan data maju adalah bukti konfirmasi utama.
- **Baseline** = satu PIN + SL/TP ATR sederhana, tanpa Basket TP, Lock, trailing, atau filter tambahan. Ablation menambah satu komponen per tahap dan hanya diterima jika memperbaiki hasil OOS secara terukur (expectancy, drawdown, distribusi profit, robustness).
- **Benchmark:** entri acak dan buy-and-hold dengan eksposur dan biaya setara. PIN harus menambah informasi, bukan sekadar mengikuti arah pasar.
- **Inferensi:** bootstrap berbasis siklus atau blok waktu, bukan IID per trade. NAS100 dan US30 bukan observasi independen. DSR/PBO memakai jumlah percobaan dan sampel efektif yang bisa dipertanggungjawabkan. Semua konfigurasi yang diuji, termasuk yang gagal, dicatat di trial registry **sebelum** dijalankan.
- **Biaya riset:** spread, swap, komisi dari deal, slippage, delay (entry di bar berikutnya), dan biaya per sesi, plus uji guncangan biaya. SHADOW mencatat harga niat, waktu keputusan, fill teoritis, keterlambatan, bid/ask pada T0 dan T0 + 1 detik, serta MAE/MFE. SHADOW bukan bukti fill broker: slippage nyata hanya dari order demo yang teramati.
- **Syarat lulus:** expectancy bersih biaya positif dengan batas bawah interval kepercayaan mendukung nilai positif; sampel efektif memadai; tidak ada leakage atau repaint; bertahan di OOS dan data maju; tahan guncangan biaya; tidak bergantung berlebihan pada satu simbol, periode, atau konfigurasi. Jika gagal, keputusan REJECT / RESEARCH AGAIN, bukan menambah filter sampai backtest terlihat bagus.
- Paritas: fungsi murni (sizing, akuntansi basket, floor Lock 5-step, siklus hidup sinyal) punya implementasi referensi Python untuk uji silang. Perilaku eksekusi diuji di MT5 Tester dan demo. Backtest, SHADOW, demo, dan live tidak dianggap setara. Python tidak mengirim order, tidak mengubah parameter live otomatis, dan tidak menyentuh Tier A. Profil yang disetujui untuk live diverifikasi hash SHA-256-nya saat OnInit.

## 15. Roadmap

| Fase | Isi | Keluar bila |
| --- | --- | --- |
| 0 | Stage 0.1: inventaris PIN, buffer, uji non-repaint, lisensi, kompatibilitas tester, Edge Dossier, aturan lolos dan berhenti dibekukan, hash holdout historis. Stage 0.2: skrip diagnostik broker (kalibrasi OrderCalcProfit, round-trip magic 64-bit, spesifikasi simbol, zona waktu dan ketersediaan kalender, mode filling) | Kontrak PIN dan runtime terverifikasi, kriteria beku |
| 1 | Baseline historis di Python: ekspor buffer PIN, satu PIN + SL/TP ATR sederhana, model biaya, benchmark acak dan buy-and-hold, holdout disegel | Ada bukti edge setelah biaya, atau proyek berhenti |
| 2 | Kerangka SHADOW dan engine PIN (hanya jika fase 1 lolos): konfigurasi, spesifikasi simbol, kesehatan data, jurnal CSV, dashboard minimal | Compile bersih, SHADOW berjalan tanpa order |
| 3 | Konfirmasi data maju di SHADOW: MAE/MFE, biaya, paritas sinyal | Sampel maju memadai dan konsisten dengan baseline |
| 4 | Ablation berurutan: Basket TP, trailing, Lock 5-step, filter jadwal/news (satu per satu) | Keputusan masuk atau keluar tiap komponen dengan bukti |
| 5 | Persistensi A/B, recovery, ledger intent | Uji restart dan file korup lulus |
| 6 | Sizing, proteksi, basket dan guard aktif; kalibrasi Tier A (Monte Carlo) | Uji risiko dan proteksi lulus |
| 7 | Eksekusi, rekonsiliasi, close manager; probe order demo untuk slippage nyata | Uji demo dan fault-injection lulus |
| 8 | Dashboard penuh dan kontrol | Paritas data dan uji kontrol lulus |
| 9 | Kesiapan rilis | Semua gerbang lulus, persetujuan eksplisit pengguna |

## 16. Matriks uji (minimal)

- **PIN:** valid, hilang, buffer invalid, basi, konflik, duplikat, repaint, ganti konfigurasi lewat reload, pemulihan setelah gagal inisialisasi, arming setelah restart.
- **Entry:** tiap syarat bagian 6 ditolak dan lolos; jendela TRIGGER; consumed; RiskBase = min(balance, equity); batas cluster; anggaran terburuk dengan SLStressMult; MaxOpenSLRiskPct; lot minimum dan maksimum; volume step; margin; spesifikasi invalid; OrderCalcProfit gagal.
- **Proteksi:** SL/TP/Trail ATR, pembulatan, stops/freeze, verifikasi server, kegagalan perbaikan proteksi, partial fill di bawah dan di atas MinFillRatio.
- **Basket:** SL/TP, Lock 5-step default nonaktif dan aktif hanya lewat konfigurasi (floor monoton, lompat beberapa step, step tidak turun setelah restart), exit individual tanpa menyentuh Lock, exit individual yang menyentuh Lock, akhir siklus saat flat, cooldown, MaxCycleAgeHours, state hilang dengan RECONSTRUCTED.
- **Jadwal:** rollover, weekend (CLOSE\_ALL dan HOLD\_WITH\_PROTECTION), news (tiap impact), UNKNOWN, masa tunggu dan pengakuan kalender, mulai di dalam jendela.
- **Eksekusi:** diterima, ditolak, timeout menjadi UNKNOWN lalu rekonsiliasi tanpa kirim ulang, partial fill, intent duplikat, disconnect, pasar tutup, spread abnormal, deviasi melebihi batas, kegagalan modify dan close, instans ganda, magic dipotong broker, posisi karantina.
- **Pemulihan:** restart (selalu DISARMED), disconnect/reconnect, eksekusi tak pasti, state tak cocok, file korup, kedua slot korup dengan dan tanpa posisi, HALT dan DISARMED terjaga.
- **Dashboard:** paritas data, otorisasi kontrol, validasi scope, isolasi kegagalan, banner offline.

Setiap uji mencatat: ID, lingkungan, input, hasil yang diharapkan, hasil aktual, bukti/log, PASS/FAIL/NOT TESTED.

## 17. Daftar parameter (semua belum ditetapkan)

Pemilik: pengguna atau riset. Developer tidak boleh mengisi nilai.

| Kelompok | Parameter |
| --- | --- |
| Perdagangan global | DirectionMode, AllowOppositeOnSymbol, MaxPosTotal, MaxPosPerSymbol, MaxPosPerCluster, MaxRiskPerTradePct, MaxSpreadPctOfSL, MinFillRatio, MaxDeviationPoints |
| ATR | ATR\_Period, ATR\_TF, SL\_ATR\_Mult, TP\_ATR\_Mult, Trail\_ATR\_Mult, TrailMinStepATR |
| Risiko terbuka | SLStressMult, MaxOpenSLRiskPct |
| Basket | Basket SL; Basket TP, A1..A5, P1..P5 (nonaktif, ditetapkan hanya setelah baseline lulus dan dibekukan sebelum ablation), BasketCostBuffer, MaxCyclesPerDay, CooldownAfterBasketSL, MaxCycleAgeHours |
| Guard akun | DailyLossPct, WeeklyLossPct, DrawdownPct, MinMarginLevel (plus buffer di atas stop-out), aksi guard |
| Jadwal | DayStartHour, jendela rollover, lead time dan MinClosureHours, aksi weekend (CLOSE\_ALL atau HOLD\_WITH\_PROTECTION), impact news, mata uang news, menit sebelum/sesudah, CalendarGraceMin, AckValidHours, aksi tiap guard |
| Eksekusi dan sistem | FastLoopMs, jendela rekonsiliasi, backoff, jumlah upaya sebelum HALT |
| PIN | max\_age\_bar tiap PIN, enabled |
| Tabel simbol | Alias, aktif, ClusterGroup, mode lot, nilai |

Default perilaku yang tetap: UNKNOWN memblokir entry; Lock 5-step, Basket TP, dan trailing nonaktif (aktivasi lewat ablation, dan jika Lock diaktifkan tidak ada entry setelah step 1); AllowOppositeOnSymbol=false; AllowLive=false; SLStressMult ≥ 1; selalu DISARMED setelah restart.

## 18. Risiko dan hal yang belum diverifikasi

- Inventaris PIN dan semantik sinyal (panah vs state, repaint, lisensi) belum diketahui. Tanpa itu tidak ada pengujian strategi.
- Prior (HYPOTHESIS): sinyal indikator di M3–M5 pada CFD sering tidak lolos setelah biaya. Bukti harus cukup kuat untuk mengalahkan prior ini.
- PIN dipilih setelah melihat hasil historis (seleksi in-sample). Data pemilihan tercemar. Hanya holdout yang disegel dan data maju yang sah sebagai OOS.
- Trade dalam satu siklus dan antar simbol (NAS100, US30) berkorelasi. Sampel efektif jauh lebih kecil dari jumlah trade.
- Zona waktu kalender MT5 dan ketersediaannya per broker perlu diuji. Jam rollover hanya proksi.
- Akurasi OrderCalcProfit dan round-trip magic 64-bit belum terbukti di broker target.
- ATR dan pengali yang sama untuk semua simbol mungkin tidak optimal. Override per simbol hanya jika riset membuktikannya.
- Siklus global berumur panjang hanya dibatasi guard equity, anggaran terburuk, dan MaxCycleAgeHours yang opsional.
- Lot minimum indeks yang besar dapat membuat risiko minimum melebihi batas, sehingga EA tidak trading (dilaporkan sebagai NO\_SIZE).
- HOLD\_WITH\_PROTECTION menyisakan risiko gap melewati SL. MaxOpenSLRiskPct membatasi, tetapi tidak menghilangkannya.
- Net siklus hasil rekonstruksi adalah perkiraan.
- RiskBase = min(balance, equity) membuat entry baru mengecil saat floating posisi lain negatif. Itu disengaja.
- Ambang basket berupa nominal uang dan tidak ikut tumbuh bersama balance. Pemilik meninjaunya berkala.
- Demo tidak mewakili slippage dan eksekusi live. SHADOW bukan bukti fill broker.
- Proteksi lokal mati saat terminal mati.

## 19. Aturan developer dan format laporan

Periksa lingkungan aktual sebelum implementasi. Jangan mengarang API MQL5, spesifikasi broker, buffer PIN, atau hasil uji. Verifikasi semua fungsi terhadap dokumentasi MetaQuotes dan build target. Tidak ada eksekusi live sebelum risiko dan proteksi tervalidasi. Jaga modul dapat diuji terpisah. Tiap kegagalan punya reason code dan log. Tiap perubahan material menyertakan bukti regresi. Tidak ada fitur di luar dokumen ini, dan perubahan arsitektur butuh persetujuan.

Setiap delivery menyertakan: file yang diubah dan tujuannya, arsitektur aktual, hasil compile (build, error, warning), hasil uji per kriteria (PASS/FAIL/NOT TESTED), bukti tester/demo, known issues, asumsi yang belum terverifikasi, risiko residual, pembatasan deployment, serta keputusan akhir READY / READY WITH CONDITIONS / NOT READY.

**Status akhir saat ini: NOT READY** — keputusan audit sudah dikonsolidasi, tetapi belum ada implementasi, inventaris PIN (Stage 0.1), diagnostik broker (Stage 0.2), bukti build, kompilasi, atau pengujian. Live tetap DISARMED.

## Lampiran A — Mesin state eksekusi

| State | Arti | Transisi berikut |
| --- | --- | --- |
| CREATED | Intent dibuat setelah semua gerbang lulus, nomor intent dialokasikan | PERSISTED |
| PERSISTED | Intent tertulis dan di-flush ke slot state | SUBMITTED |
| SUBMITTED | Request dikirim sinkron | FILLED, PARTIAL, REJECTED, UNKNOWN |
| FILLED | Deal terkonfirmasi | PROTECTION\_CHECK |
| PARTIAL | Terisi sebagian | PROTECTION\_CHECK jika ≥ MinFillRatio, selain itu tutup volume terisi lalu CLOSED (PARTIAL\_FILL\_ABORTED) |
| REJECTED | Broker menolak | Selesai dengan reason code, atau satu retry sesuai tabel retcode |
| UNKNOWN | Timeout, koneksi putus, atau hasil tidak diketahui | RECONCILING |
| RECONCILING | Mencocokkan posisi, order, dan deal broker dengan intent, tanpa kirim ulang | FILLED, PARTIAL, REJECTED (hanya jika terbukti tidak ada setelah jendela rekonsiliasi), FAILED (gagal setelah N upaya, HALT) |
| PROTECTION\_CHECK | Memverifikasi SL/TP terpasang di server | ACTIVE; gagal berarti posisi ditutup (PROTECTION\_FAILED) |
| ACTIVE | Posisi terdaftar di peta kepemilikan dan dikelola | Exit individual atau CLOSING |
| CLOSED | Posisi tertutup, deal tercatat | Arsip |
| FAILED | Kegagalan kritis | HALT, operator meninjau |

Transisi hanya maju. UNKNOWN tidak pernah kembali ke SUBMITTED. Nomor intent tidak dipakai ulang selama masih ada posisi dengan nomor itu.

## Lampiran B — Registri reason code v1

| Domain | Kode |
| --- | --- |
| DATA | DATA\_NOT\_SYNCED, DATA\_STALE, HISTORY\_INSUFFICIENT, BAR\_GAP, INVALID\_PRICE, SYMBOL\_NOT\_FOUND, SPEC\_INVALID, CALC\_INVALID |
| SIGNAL | SIGNAL\_NONE, SIGNAL\_STALE, SIGNAL\_CONFLICT, SIGNAL\_CONSUMED, FILTER\_VETO, LEADER\_MISMATCH, PIN\_INVALID, PIN\_NOT\_READY |
| SCHEDULE | SESSION\_CLOSED, ROLLOVER\_BLOCKED, WEEKEND\_BLOCKED, NEWS\_BLOCKED, SCHEDULE\_UNKNOWN, CALENDAR\_UNAVAILABLE |
| POSITION | DIRECTION\_BLOCKED, OPPOSITE\_BLOCKED, MAX\_POS\_TOTAL, MAX\_POS\_SYMBOL, MAX\_POS\_CLUSTER, LOCK\_ACTIVE, CYCLE\_LIMIT, COOLDOWN, CYCLE\_AGE |
| SIZE/RISK | SPREAD\_TOO\_HIGH, NO\_SIZE, RISK\_PER\_TRADE\_EXCEEDED, SL\_TOO\_CLOSE, WORST\_CASE\_EXCEEDED, OPEN\_SL\_RISK\_EXCEEDED, MARGIN\_INSUFFICIENT, MARGIN\_LEVEL\_LOW |
| BASKET | BASKET\_SL, BASKET\_TP, LOCK\_STEP\_UP, BASKET\_LOCK\_TRIGGERED, CYCLE\_RECONSTRUCTED |
| ACCOUNT | GUARD\_DAILY\_LOSS, GUARD\_WEEKLY\_LOSS, GUARD\_DRAWDOWN, GUARD\_MARGIN, HALT\_MANUAL |
| EXECUTION | ORDER\_REJECTED, ORDER\_TIMEOUT, PARTIAL\_FILL\_ABORTED, PROTECTION\_FAILED, RECONCILE\_FAILED, CLOSE\_FAILED, INVALID\_FILL, DEVIATION\_EXCEEDED |
| SYSTEM | MODE\_DISARMED, STATE\_CORRUPT, STATE\_RECONSTRUCTED, INSTANCE\_DUPLICATE, ACCOUNT\_NOT\_HEDGING, SPEC\_CHANGED, CONFIG\_INVALID, HASH\_MISMATCH |

## Lampiran C — Skema jurnal

Format CSV dengan kolom: schema\_ver, ts\_server, ts\_utc, ea\_ver, profile\_ver, module, event, level, symbol, magic, intent\_id, cycle\_id, pin\_id, signal\_id, decision, reason\_code, balance, equity, risk\_base, margin\_level, net, peak, lock\_step, lots\_requested, lots\_approved, price\_intended, price\_fill, slippage\_pts, sl, tp, ticket, deal, position, payload.

- Setiap baris memuat stempel waktu server dan UTC. UTC bergantung pada jam sistem, jadi selisih server−UTC dipantau dan penyimpangan tercatat sebagai peringatan.
- Rotasi harian (YYYYMMDD) dengan kebijakan retensi. Event kritis di-flush langsung, event lain dibuffer di memori dan di-flush berkala.
- Kegagalan menulis jurnal atau disk penuh memblokir entry baru.
- Skema yang sama dipakai SHADOW, demo, dan riset Python.

## Lampiran D — Skema state

- Header: schema\_ver, ea\_ver, seq, crc.
- Mode, overlay (PAUSED, CLOSING, HALT) dan alasannya.
- Profil: versi dan SHA-256. ID instans dan penghitung intent.
- Intent: id, simbol, arah, volume, state, magic, waktu.
- Siklus: id, waktu mulai, status, step Lock, peak, net terakhir, penanda RECONSTRUCTED.
- signal\_id yang sudah dipakai (dibatasi ukurannya).
- Anchor harian dan mingguan, high-water mark balance.
- Sidik jari broker dan spesifikasi.
- Penunjuk log perintah.

## Lampiran E — Ringkasan keputusan audit

32 temuan valid atau valid sebagian (3 CRITICAL, 13 HIGH, 16 MEDIUM) diputuskan sebagai berikut. Status keseluruhan masih desain, bukan verifikasi.

| Kelompok | Keputusan | Bagian |
| --- | --- | --- |
| Edge dan riset | Gerbang Stage 0.1, trial registry pra-registrasi, ambang dari pemilik, Phase 1 diperkecil | 5, 14, 15 |
| Risiko | RiskBase min(balance, equity), SLStressMult, MaxOpenSLRiskPct, MaxPosPerCluster, guard stop-out | 6, 7, 8 |
| Basket | Akuntansi dari deal, Lock 5-step, MaxCycleAgeHours opsional | 8 |
| Eksekusi | Sinkron, mesin state, magic 64-bit, karantina, partial fill, retcode lengkap | 10, Lampiran A |
| State dan recovery | Dua slot teks + CRC, rekonstruksi dari deal, selalu DISARMED setelah restart | 11, Lampiran D |
| Operasional | Weekend CLOSE\_ALL atau HOLD\_WITH\_PROTECTION, grace dan pengakuan kalender, banner offline | 9, 11, 12 |
| Observabilitas | Skema CSV, dual timestamp, rotasi, SHADOW T0 dan T0+1 detik, biaya riset memuat slippage dan delay | 14, Lampiran C |
| Tata kelola | Versioning, hash profil, referensi Python untuk fungsi murni | 14 |

**Klaim audit yang ditolak**

| Klaim | Alasan |
| --- | --- |
| OnTimer minimal 1 detik | Timer milidetik tersedia di MT5 |
| OnBookEvent dan Market Depth sebagai pemicu | Tidak tersedia di banyak feed CFD, melanggar agnostik broker |
| Race condition antar handler | EA satu thread. Masalah nyatanya data event yang basi, ditutup pola snapshot |
| Probing filling mode memakan order | Flag simbol dibaca tanpa order |
| Angka target karangan (latensi, GapBuffer, kelipatan stop-out, batas cluster) | Semua diukur atau ditetapkan pemilik |
| RiskBase dengan rolling floor | Terlalu rumit, cukup min(balance, equity) |
| Modul regime native terpisah | Regime dan choppy adalah PIN FILTER |
| CLOSE\_ALL\_URGENT paralel | Ditunda sampai latensi close terukur |
| Struktur peran dan estimasi minggu | Tidak berlaku, diganti checklist bukti dan tanda tangan pemilik |

### Keputusan v1.3 (16 Desember 2026)

- Lock 5-step wajib diimplementasikan sebagai modul, **default nonaktif** sampai lolos ablation. A1..A5 dan P1..P5 belum ditetapkan. Freeze entry setelah step 1 nonaktif bersama Lock.
- Aktif tanpa syarat: Basket SL, Account Guard, SL keras individual, rekonsiliasi, recovery, perlindungan gap weekend, blokir saat jadwal UNKNOWN atau pasar tutup. Menonaktifkan Lock tidak menyentuh satu pun dari ini.
- Basket TP, trailing, dan filter news/sesi/rollover: modul tersedia, aktivasi lewat ablation.
- Data: tiga kategori (pemilihan, holdout historis yang disegel, data maju). Data maju adalah bukti konfirmasi utama. Holdout yang disegel tetap sah sebagai OOS.
- Urutan: baseline historis di Python lebih dulu. EA dan SHADOW dibangun hanya jika baseline menunjukkan edge setelah biaya.
- Kalibrasi Tier A dengan Monte Carlo ditunda sampai edge terbukti.
