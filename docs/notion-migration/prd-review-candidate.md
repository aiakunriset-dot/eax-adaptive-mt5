# Notion source snapshot — prd-review-candidate.md

Owner authorized documentation migration 2027-01-01. Original source markup retained for provenance; references to attachments are not the attachment bytes. Historical assertions remain reported evidence. No new decision or test authorization.

## EAX — Product Requirements Document v1.0 · MDR-20270101-01 · Review Candidate

Source: https://app.notion.com/p/448fe767ef7a81aca31ada99b84e9cbf

Last edited (connector): 2027-01-01T03:31:25.122Z

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81aca31ada99b84e9cbf as of 2027-01-01T03:31:25.122Z:
<page url="https://app.notion.com/p/448fe767ef7a81aca31ada99b84e9cbf">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a811b8295ea3cd575bd5f" title="03 · Keputusan pemilik dan riwayat desain"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"EAX — Product Requirements Document v1.0 · MDR-20270101-01 · Review Candidate"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>PRD v1.0 — REVIEW CANDIDATE · 1 Januari 2027 WIB</b>

Owner menginstruksikan “Lanjutkan terus project sampai jadi” dan mengonfirmasi “Ya” atas pembukaan fase PRD. Otorisasi penyusunan PRD berlaku sekarang; bukan approval isi PRD, production development, demo/live trading atau pembukaan G7. Baseline <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>, logical design frozen pada MDR-20261231-29. Referensi lengkap <mention url="https://app.notion.com/p/447fe767ef7a8178939ee8bb4d3f5424">EAX — Final Design Consolidation · FDC-01–06 · MDR-20261231-29 · HOLD</mention>. MDR adalah otoritas keputusan, PRD ini turunan; tidak menciptakan aturan baru.

## Product objective and scope

Satu EA Dashboard native MQL5 untuk akun hedging yang menerima PIN indikator plug-and-play, memvalidasi kesempatan, mengendalikan entry/exit, money management, proteksi individual/basket/account, rekonsiliasi, recovery dan operasi manual. Pengguna adalah operator EAX. V1 berakhir pada demo readiness dengan izin terpisah; live di luar V1. Python offline hanya research. Prioritas NAS100, XAUUSD, XAGUSD, JPN225, XTIUSD, alias aktual diverifikasi. Tidak ada target profit, lot, RR, TF atau default numerik yang direka. Success: seluruh AC relevan dibuktikan, edge Full System tervalidasi melalui gate riset dan biaya, tidak ada blocker safety kritis yang diketahui, setup/operasi/recovery terdokumentasi. Compile atau fixture PASS bukan readiness.

Out of scope: external execution, AI/MCP sebagai otoritas, DLL/bridge, BR/BQR/CSM/GAP/strength/heatmap, voting/MUX, grid/martingale, EAX auto-basket lama, CustomBalance, step lock, adaptive live tuning. Tidak ada fitur baru.

## Normative requirements, algorithms and acceptance

Bagian berikut mempertahankan FDC-01–04 sebagai snapshot requirement yang disetujui. Status bukti dalam snapshot bersifat historis; status terkini mengikuti ledger TPV dan readiness di bawah. AC40 mempertahankan negative authorization test: tanpa izin, tindakan fase terkait dilarang; izin PRD sekarang tidak mengizinkan development, demo, live atau G7.

## FDC-01 · Final System Architecture

Greenfield native MQL5, akun hedging; satu EA Dashboard sebagai otoritas keputusan/risk/execution/protection. Provider indikator independen tanpa hak order; perubahan PIN melalui profil terverifikasi dan controlled reload tanpa recompile EA. Tidak ada ketergantungan Python, LLM, DLL, bridge eksternal atau terminal Global Variables untuk eksekusi. Python offline hanya data/research. Batas V1 sampai demo dengan persetujuan tersendiri; live di luar V1.

| Tanggung jawab logis | Input → output | Invarian dan otoritas |
| --- | --- | --- |
| Market Data/Instrument Spec | quote, bar, sesi, broker metadata → snapshot tervalidasi | Sisi Bid/Ask, tick/point, volume, currency, waktu; invalid bukan nol |
| PIN Provider | simbol, identitas, versi, TF, parameter → arah/permission/event + bukti bar/status | E1–E3, X1, R1; 1–3 TF aktif per PIN; tidak mengirim order |
| Signal Validation | snapshot provider + baseline/generation → episode, validitas, consensus | CLOSED bar, AND, umur eksklusif, tidak look-ahead/replay |
| Permission/Schedule | R1, PIN Permission, sesi/news/rollover → ALLOW/BLOCK + alasan | NA fail-closed untuk tambahan risiko; tidak memerintah close tanpa mandat |
| Decision Engine | opportunity, authorization, lifecycle, gate → tindakan sah | entry/close terpisah; satu kesempatan/rencana; prioritas deterministik |
| Risk & Sizing | posisi/order/reservasi, spec, profil, harga proteksi → volume/risk feasibility | satu evaluator; cap, NetStress, EquityStress dan margin independen |
| Execution & Reconciliation | intent tervalidasi → request, deal/order/position truth, status final/ambigu | server berwenang atas fakta; satu aksi efektif; tidak retry ambigu |
| Position & Basket Protection | posisi sah, SL/TP, basis R/siklus, peak/floor → kewajiban close/modify/reduce | proteksi non-loosening; actual threshold inklusif; latch sampai final |
| Account Guard & Recovery | equity, HWM, reset, cash flow, kewajiban → izin, close mandate, recovery | seluruh akun diamati; aksi hanya target sah; STOP/HALT bertahan |
| Dashboard/Logging | output evaluator, broker truth, diagnostik → tampilan/intent manual/jurnal | UI filter tidak mengubah risk; command diverifikasi; offline export tanpa execution authority |

Pemisahan ini merupakan kontrak tanggung jawab, bukan kewajiban 10 file/EA/service. Modul boleh berbagi snapshot immutable yang sah, tidak shared mutable state tanpa otoritas. Implementasi fisik dan event scheduling menunggu fase yang diizinkan. Status diagnostik tidak mengubah tindakan biner.

## FDC-02 · Unified Algorithms

### A. Otoritas, reload, sinyal

- ManagementScope global EAX\_ONLY default, ALL atau BY\_MAGIC (termasuk pilihan MANUAL/EAX). Risiko akun penuh mencakup posisi di luar scope. EAX dan manual default Full Management; EA lain default Basket Management Only. Identitas asal bukan Magic nol saja. Konfirmasi adopsi posisi/pending lama sekali saat perluasan; transaksi cocok baru setelah otorisasi diadopsi otomatis. Perubahan scope tidak meninggalkan kewajiban aktif; STOP tidak membekukan scope, tetapi tidak direset oleh perubahan scope (MDR-11/16).
- Satu validator profil; reject atomik jika invalid, pertahankan mandat/proteksi lama, block entry, tidak ada auto-apply tertunda. Generasi per simbol/slot berubah hanya bila PIN efektif berubah, A→B→A adalah tiga generasi. Invalidasi sinyal dan cancel hanya pending EAX terdampak. Reload tampilan tidak membuat order; perubahan non-PIN validasi ulang rencana asli tanpa reset hak/expiry (RC-18).
- PIN OFF tidak punya handle dan tidak memberi suara. PIN aktif minimal satu TF aktif, maksimum tiga. Semua TF aktif Directional sehat, fresh dan searah menghasilkan satu BUY/SELL; selain itu tidak ada arah eligible. AND seluruh Directional; minimal satu Directional untuk Auto Entry. Permission/R1 semua TF aktif ALLOW; BLOCK/NA menahan entry. X1/R1 default OFF. Closed-bar sinkron pada cutoff evaluasi tanpa menunggu semua TF menutup serempak; data belum siap pada batas evaluasi tidak diisi mundur.
- STATE: valid selama kondisi sah dan N=0 atau age\<N. EVENT: N integer positif, age\<N. CROSS: evaluasi pertama persilangan terkonfirmasi; tanpa retry CROSS atau MaxAgeBars. MTF CROSS memerlukan konsensus baru, baseline arah sebelumnya sah dan minimal satu persilangan TF baru; pulsa tanpa bukti arah tidak cukup. Identitas episode dan generation tidak berubah karena bar baru, arah berulang, veto, recovery, reload atau restart. Pending dari CROSS yang telah sah dapat bertahan jika NONE event normal dan seluruh syarat lain sah. Veto, data rusak, arah lawan atau syarat wajib hilang membatalkan sisa sesuai RC-14.
- Re-entry default NEW SIGNAL; RECONFIRM opsional untuk STATE setelah close biasa yang memenuhi OD-Q10, posisi/pending/intent terkait final, cooldown berakhir, satu bar penuh TF Directional tercepat setelah waktu yang lebih akhir, evaluasi semua gate satu kali. Tidak memberi episode riset kedua. EVENT/CROSS terpakai perlu event baru; expiry/manual CLOSE ALL/CLOSE SYMBOL menunggu episode baru. Entry normal retry pra-submit mengikuti RC-15: batas eksklusif satu periode TF tercepat sejak penolakan sementara pertama; K05/FPC-02 maksimal satu evaluasi pascafilter sah; recovery R1 sehat saja immediate revalidation, tanpa bar tambahan atau kesempatan baru. Reversal mengikuti OD-04.2, close sisi lama terverifikasi dahulu, veto menghalangi pembukaan, maksimum satu bar setelah konfirmasi segar; restart/PIN change/expiry membatalkan hak reverse. X1 hanya close asal EAX yang sah dengan konfirmasi exit sesudah fill; ExitVeto default ON saat X1 aktif; X1 tidak membuka/reverse posisi.

### B. Keputusan tindakan dan prioritas

EntryAllowed = authorization AND scope AND valid\_direction AND permissions AND valid\_time AND live\_opportunity AND capacity AND protection AND risk/margin AND no\_conflicting\_obligation. Semua kondisi wajib sehat dan finit; bila salah satu gagal BLOCK. Ini bentuk agregat, bukan pengganti lifecycle khusus. Gate entry tidak menahan tindakan CLOSE/RESTORE yang sudah sah.

Evaluasi guard/emergency dan basket terlebih dahulu, individual protection, manual close yang sah, X1/opposite close, kemudian reverse/entry; pertahankan urutan dan mandat Q22 beserta amendemen. Gabungkan kewajiban CLOSE sasaran sama, retain alasan, bukan satu order per alasan. CLOSE menang terhadap MODIFY/REDUCE yang bertentangan pada sasaran itu. Jika belum ada close sah, REDUCE hanya menurut MDR-18/27. MODIFY bila proteksi lebih ketat legal. Setiap aksi memverifikasi target, request belum final dan snapshot sebelum kirim. Hasil ambigu bukan sukses/gagal asumtif. Rekonsiliasi broker lebih dahulu. HOLD bukan OPEN, NO REDUCE bukan ALLOW ENTRY.

### C. Entry dan eksekusi

| Model / mode | MARKET | LIMIT | STOP | MARKET\_LIMIT | MARKET\_STOP | LIMIT\_STOP | ALL |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SINGLE | YES | YES | YES | NO | NO | NO | NO |
| LAYERING | NO | NO | NO | YES | YES | YES | YES |
| PYRAMIDING | YES | YES | YES | NO | NO | NO | NO |

10/21 sesuai MDR-20261230-27. SINGLE satu order. LAYERING seluruh leg direncanakan dan dicadangkan dalam satu B; posisi awal rugi tidak melarang leg asli bila seluruh gate sah, tidak membuat hak tambahan baru. MARKET FIRST bila ada MARKET: fill positif terbukti, sisa MARKET final, proteksi dan gate lolos baru pending. Gagal final nol fill/pemasangan pending mengakhiri sisa terkait. Partial positif diterima, cancel sisa order itu, jangan mengejar kekurangan. PYRAMIDING kesempatan baru yang sah sesudah fill sebelumnya, seluruh acuan EAX searah yang masih terbuka harus terproteksi dan net profit individual >0, termasuk proyeksi legal pending; tepat BE gagal. Tidak ada martingale atau averaging baru.

Expiry absolut dikunci saat rencana eligible; semua leg mewarisi expiry sama. now ≥ expiry → CANCEL sisa terkait, NEW SIGNAL; tanpa fallback/RECONFIRM/pengganti. Trigger sebelum expiry saja. VIRTUAL default, BROKER opsional bila kemampuan ORDER\_TIME\_SPECIFIED dan persistensi SL/TP terverifikasi (MDR-28); tidak beralih diam-diam. BUY LIMIT Ask≤trigger; SELL LIMIT Bid≥trigger. BUY STOP Ask≥trigger dan Ask−trigger≤gap sah; SELL STOP Bid≤trigger dan trigger−Bid≤gap sah. Gate harga saja, bukan jaminan fill. Periksa tick, spread, margin, proteksi, biaya, risk. PAUSE cancel final pending EAX dalam mandat, jangan resurrect pada RESUME. Cancel BROKER belum final tetap reserved. Late fill aktual tidak diabaikan; lindungi, hitung aktual, tutup hanya jika kewajiban sah. Pemicu REDUCE merujuk FIA-03.3 MDR-18/27, bukan FG03.3.

### D. Money management — satu evaluator

RiskCapital = min(Balance, Equity) aktual. B = RiskCapital × RiskPercent (fraksi), satu kali per kesempatan. Untuk RISK\_PERCENT baru sebelum reservasi sendiri: S slot simbol bebas, L jumlah order dapat terisi bersama; S≥L≥1, T cap transaksi, R/C/P sisa cap simbol/cluster/portofolio setelah posisi dan reservasi lain relevan dihitung sekali. Cap awal per order = min(B/L, R/S, C/L, P/L, T); C/L dilewati bila cluster OFF. FIXED\_LOT per order utuh atau reject; MONEY hanya unit aktual akun, bukan sizing ketiga. First priority: waktu semua syarat individual terpenuhi; bila seri custom priority efektif kecil dahulu, tanpa peringkat terakhir, lalu ID simbol kanonis alfabetis. Kehilangan syarat menghapus prioritas. Tidak ada reservasi ketika menunggu.

SL/TP awal RC-10: ATR valid bar tertutup dalam harga; periksa MinSL–MaxSL inklusif, REJECT default. Pilih tick pengapit sah terdekat, seri pilih jarak lebih jauh hanya SL awal. TP dari jarak SL final × RR, bulatkan menjauhi entry. Tick size harga, Point konversi stop/freeze, volume step lot, digits tampilan. Validasi harga, margin dan proteksi. RISK\_PERCENT pilih volume legal terbesar yang terbukti lolos semua gate sebelum reservasi; bulatkan turun. LAYERING skala bersama dari minimum ke maksimum masing-masing; evaluasi semua breakpoint unik k/n\_i dengan pecahan eksak (bukan grid penyebut terbesar); monotonic search hanya jika terbukti. Minimum tidak layak → tolak rencana utuh, tidak menggeser SL. Tidak perlu habiskan budget. Rencana aktif mempertahankan plafon, harga, lot dan expiry awal; tidak redistribusi anggaran.

Stress exit posisi: BUY = min(Bid,SL) − s; SELL = max(Ask,SL) + s; s adverse slippage stress sah dalam satuan harga. Kandidat memakai asumsi entry/exit konsisten, nilai s tidak ditebak nol. TC-03: valuasi dalam mata uang akun, kurs/sisi/cutoff sah, gunakan estimasi kerugian konservatif tanpa konversi ganda. EffectiveRisk per posisi = max(OpenToSLRisk, EquityToSLStressRisk) + RemainingCosts; jangan hitung biaya dua kali. Posisi BE tetap memakai slot. Actual risk + reservation/proyeksi memenuhi cap yang berlaku, boleh sama. NetStress = realized net siklus + PnL sisa posisi pada stress exit − baseline adopsi bertanda (jika belum dinetokan) − risiko pending lain − risiko kandidat − biaya tersisa belum tercakup. NetStress harus > batas aktif tertinggi di antara −BasketSL dan floor+buffer bila lock aktif; AllowEntryOnLock juga ON. EquityStress = equity kini − penurunan tambahan ke stress exit setiap posisi (minimum nol per posisi, termasuk eksternal) − risiko pending lain − kandidat − biaya tersisa sekali; wajib > floor equity tertinggi sebanding. Jangan menyamakan ketiga perhitungan, menjumlahkan headroom, atau mengganti mandat eksternal yang berbeda basis. Tidak ada floor yang berlaku: lewati hanya pembanding terkait. Semua gate lain tetap.

Saat trigger, ganti reservasi sendiri dengan proyeksi terkini sekali; partial memindah porsi terisi ke aktual sekali dan tahan sisa sampai final. Saat kapasitas turun, cancel rencana prioritas terendah lebih dulu dan pertahankan reservasi sampai konfirmasi. TC-04: kuota awal B/L tidak menjadi pemicu likuidasi sendiri; cancel sisa yang melanggar anggaran/plafon. REDUCE setelah fill relevan terverifikasi, pengetatan profil atau arus kas sah mengubah kapasitas, hanya bila aktual > cap. Pergerakan harga saja BLOCK tambahan, revalidate pending; guard aktual tetap berjalan. Kurangi hanya EAX sah kontributor terbaru sesuai RC-04/MDR-27, seri pilih tindakan legal cukup dengan excess reduction terkecil, bila tidak cukup terbesar efektif, lalu ID stabil. Volume legal terkecil yang cukup; bila partial mustahil close sah; rekonsiliasi dan hitung ulang setiap aksi. Tanpa target cukup BLOCK/alarm; tidak menyasar manual/EA lain lewat REDUCE. Tidak auto-rebuild volume.

### E. Individual protection — MDR-24/29

Hard SL/TP dan trailing wajib aktif untuk posisi EAX; BE configurable. Lindungi setiap fill segera; InitialR dikunci setelah entry final dan SL awal terkonfirmasi: R0=abs(open−initialSL)>0, finit; simpan bukti awal agar trailing tidak menjadi basis baru. Partial close tidak reset R0/aktivasi/SL. Untuk adopsi Full Management gunakan InitialR terbukti atau basis referensi jarak ATR\_RR closed-bar saat adopsi (bukan riwayat palsu); pertahankan SL ketat dan TP sah. Jika basis belum terbukti, pertahankan proteksi, block tambahan terdampak, reconcile.

P=open aktual; Q=Bid BUY, Ask SELL. Aktivasi pada gerak menguntungkan ≥ threshold×R0; latch bertahan pullback/restart. BE pilih tick paling dekat sisi menguntungkan dengan estimasi net residual≥0, biaya entry teratribusi, swap bertanda dan exit sekali; realized partial tidak mensubsidi BE residual. Jika valuasi BE tidak sah, lewati kandidat BE, bukan hapus hard protection. Trail A>L≥0, D>0, finit; BUY max(P+L×R0,Q−D×R0); SELL min(P−L×R0,Q+D×R0). Lock dibulatkan menuju proteksi, jarak trail menjauhi quote; L boleh mendominasi D. Kandidat ilegal ditolak; kandidat sah lain dapat dipakai. Pilih max BUY/min SELL dari kandidat aktif legal dan SL server sah. Perbaikan minimal satu tick, stop/freeze, TP preserve, tidak ada close/request bertentangan; konfirmasi server. Tidak ada step mode.

Jika proteksi wajib hilang atau SL melemah, BLOCK tambahan dan pulihkan batas terakhir yang terbukti, tidak lebih longgar. Bila batas sudah terpicu atau tidak ada pemulihan legal pada bukti sah, latch CLOSE dalam mandat Full Management. Penolakan peningkatan trail dengan SL/TP lama sah → HOLD. Retry recovery satu upaya awal+N retry profil, hanya setelah final dan kondisi/data baru memungkinkan, tanpa reset tick/reload/restart; final irreparable atau habis → CLOSE. Data hilang/disconnect bukan retry palsu; alarm/reconcile dan pertahankan kewajiban. Tidak menjanjikan close instan saat pasar/broker tidak tersedia.

### F. Basket & Account Guard

Satu basket managed, siklus mulai fill managed positif pertama menurut kronologi broker atau adopsi sah. Basis persen EAX = min(Balance,Equity) snapshot pre-submit order pembuka yang terpilih; seri lengkap tak terurut pilih basis terkecil sesuai CI-04. Fill eksternal/adopsi mengikuti AD-01–03. Siklus aktif tidak reset oleh cash flow, hari, reload atau fill lain. Net adopsi = realized sejak adopsi + floating net sisa − floating awal, sekali. Flat alami dengan pending sah dari peluang sudah terisi menahan siklus; pending independen nol fill tidak menahan. Seri flat/fill lengkap tak terurut → lanjut siklus RC-02.6. CLOSING latch hingga seluruh kewajiban posisi/pending/intent final.

Lock continuous: Activation=FirstLock+Trail; saat peak≥Activation aktif; floor=max(floor sebelumnya, peak−Trail efektif) pada siklus sama. FirstLock≥0, Trail>0, unit sama; tolak invalid. Net≤−BasketSL, Net≥BasketTP, Net≤floor aktif, atau CLOSING → CLOSE. Buffer hanya entry. Uji aturan lama sebelum perubahan; SL tidak dilonggarkan/dinonaktifkan saat aktif, lock terpicu tidak OFF; TP belum terpicu fleksibel. Apply perubahan sah, peak/floor dan basis tetap; koreksi broker current net sekali, peak=max(savedPeak,currentNet), floor tidak turun. Profit lock atau projection failure tidak mengganti mandat lain.

Daily anchor balance terverifikasi saat reset profil; internal daily floor=A(1−d) atau A−D. Maximum floor=equity HWM(1−dmax) atau HWM−Dmax, tidak reset harian dan terus trailing. Eksternal memakai rumus/jadwal kontrak sendiri. Cash flow sah terisolasi sekali sebelum ratchet: persen k=(E+delta)/E, E dan E+delta positif; kalikan anchor/HWM/floor terkait; MONEY tambah delta. Tidak reset breach/basis basket atau naikkan posisi otomatis. Credit/perubahan saldo belum jelas → block tambahan, rekonsiliasi, jangan mengarang floor/breach dari snapshot tidak sebanding; guard independen sah berjalan. Pelonggaran floor atau penonaktifan proteksi mengikat saat eksposur/pending terkait → reject; uji batas lama lalu baru. Equity aktual≤floor aktif → close target sah; EquityStress≤floor saja → block. Daily breach pulih setelah periode baru sah dan kewajiban selesai; maximum breach HALT sampai reset manual sah; reset tidak mengarm atau melepas STOP.

Akhir siklus final: WIN reset streak, LOSS tambah, BE tetap; loss baru pada/di atas ambang memicu cooldown sekali. Koreksi transaksi ke siklus asal, replay streak dengan aturan historis dan sisa cooldown sampai akhir interval terlama yang masih sah; bukan restart timer. Tidak replay order.

### G. Operasi & research

AUTO\_RESUME default terbatas otorisasi terbukti; PROTECTION fallback/opsi mengelola posisi lama, cancel pending EAX, rekonsiliasi. Persistensi otorisasi/guard/basket dipulihkan terpisah, bukti identitas akun/server/instans dan intent/episode/SL terkait wajib untuk melanjutkan hak lama. Jika episode tak terbukti → baseline tanpa entry historis; jika rencana sah terbukti dan mandat recovery mengizinkan, jangan menciptakan hak baru. Emergency Stop latch manual reset; target independen mengikuti scope efektif saat kejadian, kewajiban lama bertahan. CLOSE ALL/SYMBOL cancel cakupan dan tunggu NEW SIGNAL, CLOSE PROFIT/LOSS selektif + pending terkait. Manual target diverifikasi, close tidak ditahan veto entry.

Sesi server broker Senin–Jumat, Session Filter OFF default; bila ON gabung tiga window aktif \[awal,akhir), lintas malam/DST; no window BLOCK. News HIGH ±30 menit default; rollover ±90 MANAGE ONLY, weekend ±90 CLOSE ALL managed, jadwal broker per simbol/tanggal; early close dan libur mengikuti RC-17/DLCA-07.1. News CLEAR/BLOCK/NA, jadwal wajib invalid BLOCK. K05 setelah veto terakhir sesuai sumber; tidak mengasumsikan WIB universal. Dashboard MAIN/PINS/POSITIONS/RISK/STATS/SYSTEM; risk akun/basket global; filter analitik hanya view, TWF/coverage per metrik RC-20, NA bukan nol.

Research offline: Diagnostic PIN+hard SL/TP, Baseline BE/trail, Full System seluruh proteksi. Data audit→baseline→optimization→ablation→WF→OOS→robustness/stress. Identitas episode sumber sebelum gate/model, denominator seluruh episode sumber dalam sampel yang lahir sebelum T, bukan hanya episode final; net profit per episode hanya untuk perbandingan dengan bukti wajib final; non-fill final tanpa biaya nol, missing/incomplete bukan nol. T dan H eksklusif, T\<H; episode lahir\<T, bukti final\<H, termasuk hak RECONFIRM; simulasi normal sampai H, tidak forced close atau memilih subset. Perbandingan incomplete→INCONCLUSIVE. ALL research tiga simulasi independen; ALL operasional LAYERING trial sendiri. Preregistrasi anggaran risiko setara, trial, biaya, benchmark, metrik, sampel, purging/embargo sesuai waktu hasil; Holm dan block bootstrap, DSR/PBO/SPA sesuai gate; G7 SEALED sekali setelah konfigurasi final dan izin. External PnL bukan PIN edge.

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

## FDC-04 · Acceptance & Traceability Matrix

Setiap baris adalah spesifikasi penerimaan, bukan klaim runtime lulus. D=review desain, S=synthetic model, M=MT5/broker, R=research. Semua M/R NOT VERIFIED. Cakupan Q1–57 termasuk subkeputusan Q4b, OD/RC/FIA/DLCA/FCA melalui rujukan; keberadaan 57 label Q telah dicek secara mekanis, bukan pembuktian lengkap setiap keputusan historis.

| AC | Sumber | Input / skenario | Hasil wajib | Tahap bukti |
| --- | --- | --- | --- | --- |
| 01 | Q1–6, MDR-03 | provider diganti A→B→A | 3 generasi, sinyal lama invalid, EA tidak recompile, tidak ada order dari provider | D/M |
| 02 | Q12–18 | PIN aktif 0 TF; 1–3 TF valid selaras; salah satu NA | invalid; arah sah; block | D/M |
| 03 | Q7–8,20–21,S2 | STATE N=0; N=3 age 2/3; EVENT N=0 | sah bila kondisi valid; pass/expire; reject EVENT | D/S/M |
| 04 | RC-19 | MTF cross real + baseline vs pulse-only | satu episode vs block; tanpa bar serempak | D/M |
| 05 | Q13–16,DLCA-01.1 | R1 BLOCK/NA; ALLOW pulih sehat | block entry, posisi managed tetap; revalidate hak sah tanpa episode baru | D/M |
| 06 | Q9–11,RC-15,FPC-02 | spread pulih sebelum/tepat deadline; veto K05 overlap | sesuai deadline eksklusif; satu evaluasi bar penuh; tanpa retry tambahan | D/M |
| 07 | Q19,22–23,RC-11 | X1 sinyal sebelum/sama/sesudah fill; veto OFF | hanya close sah sesudah fill; veto terpisah; X1 tak reverse | D/M |
| 08 | OD-Q10,DLCA-03 | STATE close biasa, masih pending/intent; lalu final+cooldown+bar penuh | belum eligible; maksimal satu RECONFIRM sah | D/M |
| 09 | OD-04.2 | reverse dengan veto, old side belum final | close sah dahulu; no open hingga seluruh syarat; expiry/restart membatalkan hak | D/M |
| 10 | Q24–25,53, MDR-30/27 | 21 kombinasi model/mode | tepat 10 sah, 11 reject | D/S/M |
| 11 | RC-14 | MARKET FIRST nol fill/partial/ambigu | cancel sisa/kelola fill+cancel sisa order/retain reservation tanpa resend | D/M |
| 12 | RC-12/13 | PYRAMIDING episode sama atau net individual=0 | reject; episode baru + proteksi + net>0 + gate baru boleh | D/M |
| 13 | Q27–33,RC-16,F04 | S\<L, budget habis, minimum lot di atas cap | block rencana; tidak menaikkan lot atau membagi ulang | D/M |
| 14 | DLCA-04.1,TC | feasible sizing dan breakpoint heterogen | kombinasi legal terbesar sepanjang skala sah; banding exhaustive referensi | D/S/M |
| 15 | Q34–35,RC-10 | ATR invalid, tick tie, jarak di luar batas | reject invalid; tie SL awal lebih jauh; no SL loosening | D/M |
| 16 | OD-Q2,F02,DLCA-05.1 | cap=100 risiko 99/100/101; floor=100 stress 99/100/101 | cap pass/pass/block; stress block/block/pass | D/S/M |
| 17 | TC-03,MDR-28 | profit currency≠account; s invalid; quote melewati stop | valuasi konservatif sekali; block invalid; stress sisi lebih buruk | D/M |
| 18 | F04,TC-02/04 | partial, cancel belum final, cap turun | aktual+sisa sekali; reservasi tahan; cancel priority terakhir | D/S/M |
| 19 | Q54–55,MDR-25/28 | trigger tepat expiry, disconnect, BROKER tanpa expiry/persistent stops | cancel, tidak resend, reject capability; late fill reconcile | D/S/M |
| 20 | MDR-28 | BUY LIMIT 100 Ask 99.8; BUY STOP 100 toleransi .2 Ask 100.2/100.3; SELL mirror | pass; pass/block; semua gate lain tetap | D/S/M |
| 21 | MDR-27,RC-04 | cap 200→198 via withdrawal; EAX 150 + eksternal100 cap200; harga saja | REDUCE EAX minimal legal bila aktual>cap; eksternal tidak disentuh; harga saja block | D/M |
| 22 | MDR-27 | cap breach tanpa target EAX sah, ambiguous reduce | block/alarm; tidak perluas mandat, reconcile | D/M |
| 23 | Q37,50–52,MDR-29 | BUY entry100 SL95, A2 L.5 D1; Bid110→112→109; SELL mirror | SL105→107→107; SELL95→93→93 | D/S/M |
| 24 | MDR-29 | partial close, BE biaya residual, SL lama hilang dan Bid melewati batas | R tetap; tidak subsidi dari realized lama; close sah | D/M |
| 25 | MDR-24/29 | trail ditolak dengan SL/TP lama valid; retry restore habis; ambigu | hold; close sah; reconcile tanpa duplicate | D/M |
| 26 | Q38,48–49,CI-04,AD | fill pertama seri, adopsi, partial | basis komit sekali; baseline ditarik sekali, net tidak ganda | D/M |
| 27 | RC-02.6 | flat alami+pending terkait; independen; seri tak terurut lengkap | lanjut bila menahan siklus; pisah jika final; seri lanjut | D/M |
| 28 | Q47,FIA-03.2/4,MDR-23 | activation tepat, peak naik, lock OFF, SL loosen, old TP tercapai | latch; floor monotonic; reject; close old TP | D/M |
| 29 | TC-01,F02 | lock buffer=10 floor150; netstress160/161 | block/pass gate; close tetap net≤150 | D/M |
| 30 | Q39–42,MDR-22/26 | equity daily floor±1; max breach lalu hari baru; withdrawal murni | close bila ≤; max HALT tetap; cash flow sah tidak membuat breach palsu | D/S/M |
| 31 | MDR-26 | credit/arus kas belum terklasifikasi; tighten/loosen aktif | block dan reconcile; guard sah tetap; tighten sah/loosen reject | D/M |
| 32 | Q49,F03 | WIN/LOSS/BE, correction setelah cooldown sebagian | reset/increment/retain; hanya sisa interval historis, no replay | D/M |
| 33 | Q44,RC-18,OD-Q6 | restart PAUSED/HALT/STOP; state hilang; episode konsumsi | tidak naik otoritas; protection, reconcile; no resurrection | D/M |
| 34 | MDR-11/16,AD-01–03 | ALL→EAX\_ONLY, target lama masih wajib; posisi HP baru di luar scope | reject narrowing bila meninggalkan kewajiban; posisi HP tidak disentuh setelah scope sah | D/M |
| 35 | OD-Q12,FH-C,MDR-25 | PAUSE/RESUME dengan virtual/broker pending; CLOSE PROFIT | cancel final, no resurrection; selektif terkait saja | D/M |
| 36 | Q43,56–57,RC-17 | news NA, overlapping windows, holiday/DST, rollover/weekend | block bila data wajib invalid; interval sah; close sesuai mandat, bukan asumsi jam | D/M |
| 37 | Q45–46,RC-20 | filter simbol/FULL→HIDDEN; durasi data hilang | risk/aksi sama; analytics subset; coverage/NA benar | D/M |
| 38 | RC-06/07,MDR-20 | T/H boundary, hak RECONFIRM belum final, missing | cutoff eksklusif; incomplete→inconclusive, no forced close/zero imputation | D/R |
| 39 | K39,RC-07 | Diagnostic vs Baseline/Full; ALL research vs operasional | opportunity denominator setara, trial terpisah, no leak, Full only candidate | D/R |
| 40 | Q6,G7 | izin belum ada, runtime belum verified | tidak membuat PRD/development/demo/live; G7 SEALED | D/R/M |

Trace index Q1–6→AC01/40; Q7–23→AC02–09; Q24–33→AC10–14,16,18,21–22; Q34–37→AC15,23–25; Q38–42→AC26–32; Q43–44→AC33,36; Q45–46→AC37; Q47–52→AC23–32; Q53–55→AC10–11,19–20,35; Q56–57→AC36. Riset AC38–40. Setiap AC harus memiliki test ID, fixture, command, expected/actual, environment/version, bukti dan status saat fase yang sah. Tidak menyatakan semua AC telah dieksekusi.

## Delivery work packages and verification

| WP | Deliverable | AC | Dependency / exit |
| --- | --- | --- | --- |
| WP01 | Inventory, physical PIN ABI/loader, profile schema, actual broker/data manifest | 01–04,15,17,19,36 | Legal PIN D05, local environment, no guessed buffers. Native controlled reload, real PIN prefix/repaint, MTF cutoff, tester dependencies; physical contract reviewed before product coding. |
| WP02 | Offline research specification and preregistration | 38–40 | Data audit, PIN evidence, costs, episode denominator; exact G0–G6 criteria from MDR/handoff. No G7 access. Diagnostic → Baseline → Full. |
| WP03 | Native signal/permission and opportunity lifecycle | 01–09,12 | WP01, applicable research gate and production authorization; invalid/stale BLOCK, no old generation replay. |
| WP04 | Shared risk/sizing and intent/execution | 10–22 | WP01/03; exhaustive sizing reference, broker specs, protection prerequisites; no order authority until appropriate test authorization. |
| WP05 | Individual, basket, account and recovery | 23–35 | WP04 contracts; monotonic protection, close latch, reservation finality, restart and manual scope. Safety components must be integrated before any trade-capable test. |
| WP06 | Dashboard, scheduling, operations | 35–37 | WP03–05; data parity, manual controls, coverage/NA, no second risk engine. |
| WP07 | Integrated QA, research parity, release evidence | 01–40 | WP01–06; compile/dependencies, negative/mutation tests, broker test when authorized, WF/OOS/stress, demo approval separately. |

Work packages are planning labels, not new product gates or created tickets. Exact dependency and gate order from MDR supersedes this grouping. No code writer reassignment: D01 Antigravity production, temporary Codex only non-trading proof, Claude independent review, ChatGPT specification/reconciliation. Owner merges.

## Nonfunctional and technical acceptance

Deterministic decision from same valid snapshot/config, fail-closed entry and persistent protection obligations. One evaluator, no duplicate risk computation. No arbitrary latency SLA; measure event handler duration, queue pressure and evaluation cost on actual target; optimize only evidenced bottlenecks. Versioned profiles, explicit supported schema, reject unknown/deprecated/conflicting fields atomically. Persist/reconcile identity, intent and obligations; never assume success from OrderSend. Audit trail links opportunity, reason, action and broker result; no credentials in logs. Native installation and rollback instructions, dependency manifest, profile example only with verified required values. No unsupported universal broker constants.

Test record: AC ID, requirement, commit/build, fixture/data hash, command, expected, actual, artifact, verdict. Quant-Pro single workflow; Superpowers test-first/root cause, 100x bounded invariants/negative controls when relevant, CLI-Anything optional automation, Exa primary technical sources, Wolfram math if available, Consensus literature when quota available. No runtime dependency on these tools. No repeated design audit unless material contradiction.

## Evidence and unresolved dependencies

Logical freeze approved. TPV fixture reload and broker snapshot supported, not product ABI or live behavior. Codex latest report (08:49 WIB) native timer fixture succeeds but zero bars/ticks processed; tick-stream and four startup quote failures not resolved. 74 bounded cases / 3 mutations reported, not full EA tests. ZIP member integrity reported, provenance/original artifacts incomplete. D05 legal production PIN unavailable. Physical schema, provider ABI, dynamic tester onboarding, real MTF/repaint, cost/schedule data, calibrated parameter values and statistical edge remain NOT VERIFIED. No numeric defaults inferred from examples. Consensus quota BLOCKED, Wolfram internal error; neither prevents PRD drafting.

## Release gates

PRD REVIEW CANDIDATE: requirements traced to frozen baseline, review for omissions and contradictions only. Technical specification resolves physical details without changing MDR; material changes require owner approval. Development requires explicit authorization and applicable research/technical gates. Demo requires separate verified readiness and authorization. G7 remains sealed until its existing conditions and owner authorization; live outside V1. Final acceptance is evidence-based, not completion percentage or design approval.

<b>LOGICAL DESIGN FROZEN · PRD DRAFT CREATED FOR REVIEW · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.</b>
</content>
</page>
