# Historical journal snapshots — batch 04

Raw source markup. Attachment references only. No authority change.

## 20261230 · ChatGPT · MDR-56 RC-18 APPROVED · Grill RC-19 OPEN · CROSS multi-timeframe

Source: https://app.notion.com/p/446fe767ef7a8149bf0fe49750fac2db

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a8149bf0fe49750fac2db as of 2026-12-30T13:45:38.542Z:
<page url="https://app.notion.com/p/446fe767ef7a8149bf0fe49750fac2db">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-56 RC-18 APPROVED · Grill RC-19 OPEN · CROSS multi-timeframe"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-56 · RC-18 APPROVED A — Selective Reload · RC-19 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Perubahan generasi per simbol dan slot efektif. Otorisasi, Account Guard dan basket dipulihkan terpisah. Tanpa parameter tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-19 · CROSS pada beberapa TF dalam satu PIN · PROPOSED

P1 · <mention url="https://app.notion.com/p/446fe767ef7a81b1a3d1f434ca4733b5">01 — Codex CLI Independent Audit</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan Q-A, Q-C, S2, S5, FPC-01, RC-11, RC-12, RC-14, RC-15 dan RC-18.<br />Pertanyaan pemilik · Jika H1 melintasi batas ke atas pukul 10.00 dan M5 baru melintasinya pukul 10.05, kapan E1 boleh melaporkan CROSS BUY? Keputusan ini mengatur TF internal satu provider. Aturan penggabungan E1–E3 di Dashboard tetap berlaku.

### Opsi A · CROSS saat arah seluruh TF baru selaras · rekomendasi

<b>19.1 · Arah per TF dan pemicu per PIN.</b> Provider menghitung arah dan bukti persilangan dari bar tertutup dengan predikat yang sama untuk semua TF aktif. Pada waktu evaluasi T, gunakan bar terakhir yang wajib sudah tertutup untuk masing-masing TF. TF yang belum menutup bar berikutnya boleh menyumbang arah terakhir yang masih sah. Jangan menyimpan event CROSS lama untuk melengkapi event baru. Hanya arah yang masih dapat dibuktikan dari data sah yang boleh dipakai. TF nonaktif dikeluarkan. Jika sumber hanya menyediakan pulsa tanpa arah yang bisa diverifikasi, jangan mengarang arah dari panah terakhir. Tolak konfigurasi CROSS multi-TF yang tidak memenuhi kontrak. EVENT dengan MaxAgeBars tetap tersedia untuk kebutuhan sinyal berjendela.<br /><b>19.2 · Satu konfirmasi baru.</b> Keluarkan CROSS arah D hanya bila semua TF aktif valid dan searah D, konsensus valid sebelumnya belum searah D, dan minimal satu TF yang baru menutup bar pada T benar-benar melintasi batas ke arah D menurut predikat provider. D adalah BUY atau SELL. TF mana pun boleh menjadi yang terakhir. Satu TF aktif mengikuti persilangannya sendiri. Bila beberapa bar tutup pada T yang sama, evaluasi satu kali setelah semua bar wajib siap. Jangan menghasilkan sinyal dari pembaruan sebagian, persetujuan yang bertahan, perubahan izin, data yang pulih atau baseline baru. Tanpa bukti sebelumnya yang sah, bentuk baseline tanpa entry. Tidak menunggu semua TF tutup serempak.<br /><b>19.3 · Waktu dan konsumsi.</b> Pakai waktu konfirmasi logis T ketika keselarasan baru terbentuk. Identitas satu event pada batas PIN menggunakan simbol, slot PIN, generasi aktif, arah, T dan referensi bar wajib setiap TF aktif. Gunakan identitas yang sudah ada. Waktu polling tidak mengubah event. Beberapa persilangan pada T yang sama menghasilkan satu event. Tidak ada MaxAgeBars, retry, atau konfirmasi mundur untuk CROSS. Gate gagal saat konfirmasi → peluang itu selesai. Peluang berikutnya memerlukan persilangan baru dan transisi sah. Tidak ada sinyal baru dari putus data, restart, pergantian profil atau pulihnya veto. X1 tetap mengikuti RC-11. PYRAMIDING tetap mengikuti RC-12/13.<br /><b>19.4 · Dashboard dan pending.</b> Provider mengirim satu hasil CROSS per PIN. Dashboard tidak menghitung ulang indikator atau merangkai persilangan lama dari beberapa PIN. Jika E1 dan E2 sama-sama CROSS, keduanya harus memenuhi syarat awal pada evaluasi yang sama. E2 berjenis STATE atau EVENT cukup masih sah dan searah pada T. Dalam rencana sah yang sudah terbentuk, ketiadaan CROSS ulang ketika arah tetap selaras menghasilkan NONE normal dan tidak membatalkan pending. Bedakan ini dari hilangnya arah wajib, ketidaksepakatan internal, sinyal lawan atau kerusakan data. Usulan untuk kasus tersebut adalah membatalkan sisa pending terkait sesuai RC-14 tanpa memicu reverse dari satu TF saja. Gunakan status dan alasan provider. Kontrak fisik harus terbukti dapat membedakan kasus ini sebelum implementasi. Jangan menambah parameter pengguna.

### Kasus pembeda

Contoh sintetis · E1 memakai H1 dan M5. SELL dan BUY pada kolom TF menyatakan sisi indikator pada bar tertutup. Semua data sehat.

- 09.55 · H1 SELL dan M5 SELL. Baseline tanpa entry.
- 10.00 · H1 baru CROSS BUY, M5 tetap SELL. Hasil E1 NONE karena belum sepakat.
- 10.05 · H1 tetap BUY dari bar 10.00, M5 baru CROSS BUY. E1 mengeluarkan satu CROSS BUY bertanda 10.05. Jika gate lain belum lolos, event tidak ditunda.
- 10.10 · Keduanya tetap BUY. Tidak ada event baru. Pending sah dari 10.05 tetap mengikuti expiry dan veto.
- Urutan sebaliknya juga sah. M5 sudah BUY dan H1 baru CROSS BUY menghasilkan event saat H1 melengkapi konsensus. Jika H1 dan M5 menyeberang searah bersamaan, hanya satu event.
- Jika H1 dan M5 itu berasal dari dua PIN CROSS terpisah pada 10.00 dan 10.05, tidak ada konsensus awal antar-PIN dari dua event tersebut.

### Opsi B · Persilangan serentak

Semua TF aktif harus benar-benar menyeberang searah pada waktu konfirmasi yang sama. Contoh 10.00 dan 10.05 menghasilkan nol event. Menambah ketergantungan pada kesamaan jadwal penutupan TF. Opsi A mempertahankan independensi TF tanpa menyimpan CROSS lama.

### Bukti terbatas

Pemeriksaan sintetis 18/18 kasus keluaran PIN sesuai harapan. Meliputi urutan H1/M5 terbalik, konfirmasi serempak, BUY dan SELL, satu sampai tiga TF, ketidakselarasan, arah tetap, netral tanpa persilangan, data tidak sah, baseline, duplikasi dan izin. Predikat arah dan bukti persilangan adalah input sintetis. Tidak ada pengujian indikator riil, broker, sinkronisasi MT5, order atau profitabilitas. RC-19 masih OPEN. Selanjutnya RC-20 tentang cakupan data analitik, dengan Custom Balance tetap dicabut sesuai MDR-46.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-57 RC-19 APPROVED · Grill RC-20 OPEN · Data Coverage dan Watermark

Source: https://app.notion.com/p/446fe767ef7a81ce8c57c87a9e4150f6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81ce8c57c87a9e4150f6 as of 2026-12-30T13:53:58.185Z:
<page url="https://app.notion.com/p/446fe767ef7a81ce8c57c87a9e4150f6">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-57 RC-19 APPROVED · Grill RC-20 OPEN · Data Coverage dan Watermark"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-57 · RC-19 APPROVED A — Asynchronous CROSS · RC-20 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Satu CROSS saat persilangan baru melengkapi keselarasan TF dalam satu PIN. Antar-PIN CROSS tetap wajib sepakat pada evaluasi awal yang sama. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-20 · Cakupan data analitik · PROPOSED

P1 · <mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan Q38, K29.2–3, K38, MDR-43, MDR-46, RC-06 dan RC-18.<br /><b>Yang sudah diputus.</b> Gunakan peluang sebelum percabangan sebagai penyebut riset sesuai RC-06. Custom Balance dihapus melalui MDR-46. PendingCustomBalance dan PENDING\_NEXT\_CYCLE untuk CB-01 tidak diterapkan. Capital Feasibility tetap memakai modal aktual. Batas harian dan mingguan mengikuti pasar broker dan tidak direset saat basket selesai. RC-20 hanya memperjelas bukti kelengkapan per metrik.

### Opsi A · Kelengkapan per metrik tanpa ambang toleransi baru

<b>20.1 · Ukur durasi yang seharusnya teramati.</b> Untuk satu posisi atau basket, potong interval eksposur di batas periode analitik dan waktu laporan. Hitung hanya waktu yang sudah berlalu saat ada eksposur dan pasar terkait dijadwalkan dapat dipantau. Keluarkan penutupan pasar yang terverifikasi dan waktu tanpa posisi. Putus koneksi, data stale atau status pasar yang tidak dapat dibuktikan tidak boleh dipakai sebagai alasan memperkecil penyebut. Jika durasi wajib tak dapat ditentukan, jangan mengarang persentase.<br />Pada basket, gabungkan interval aktif, hitung satu waktu sekali walau beberapa posisi serentak. Saat setidaknya satu pasar terkait buka, nilai basket membutuhkan valuasi yang sah atas semua komponennya pada waktu sama. Bila satu komponen tidak dapat dinilai, interval tersebut tidak lengkap untuk basket. Posisi lain yang datanya utuh tetap sah secara individual. Pisahkan basket dari statistik posisi. Interval duplikat dihitung sekali. Jika bukti bertentangan, rekonsiliasi atau keluarkan bagian yang belum pasti.<br /><b>20.2 · Time-Weighted Floating (TWF).</b> Cakupan = durasi valid teramati ÷ durasi wajib × 100%. TWF = jumlah (floating neto × durasi valid) ÷ total durasi valid. Gunakan interval berurutan dengan nilai yang sah pada interval itu, dalam mata uang akun. Jangan menyambung celah dengan nilai terakhir, interpolasi atau nol. Pisahkan nol yang terukur dari data yang hilang. Gabungkan periode dengan menjumlah pembilang dan durasi, bukan merata-ratakan rata-rata harian.

- COMPLETE · Seluruh durasi wajib positif tercakup dengan bukti sah menurut resolusi pencatatan. Bandingkan durasi mentah sebelum pembulatan tampilan. Kelengkapan tidak menjamin semua ekstrem intratick tertangkap.
- PARTIAL · Ada data sah namun ada bagian hilang, bermasalah atau cakupan penuh belum bisa dibuktikan. Tampilkan hasil teramati dan cakupan jika dapat dihitung. Jika persentase mendekati 100%, tampilkan kurang dari 100% atau durasi hilang agar tidak tampak lengkap.
- NA · Tidak ada durasi sah untuk rata-rata, termasuk ketika tidak ada eksposur. Tampilkan alasan. Tidak ada durasi sah selama waktu wajib positif memberi cakupan 0% dan TWF NA. Tanpa waktu wajib, cakupan dan TWF NA.<br /><b>20.3 · Watermark dan hasil transaksi.</b> Nilai status per metrik dan periode. MFE, MAE dan high/low terdampak hanya menunjukkan ekstrem teramati dengan label PARTIAL jika ada celah. Tanpa sampel valid gunakan NA. MFE dan MAE diatribusikan sekali ke periode penutupan akhir berdasarkan siklus penuh. Realized PnL mengikuti waktu realisasi dan dapat COMPLETE sendiri setelah deal serta biaya direkonsiliasi. Membaca riwayat deal tidak memulihkan lintasan floating yang hilang. Dashboard tetap mencatat Daily, Weekly, Monthly dan All Time. Penutupan siklus tidak mereset watermark periode. Floor proteksi dan HWM Account Guard tidak diubah oleh mutu analitik.<br /><b>20.4 · Dashboard dan kalibrasi.</b> Tampilkan nilai, status, durasi teramati/wajib, jumlah sampel lengkap dan jumlah yang dikecualikan per metrik. Periode berjalan dihitung sampai waktu laporan. Hanya sampel COMPLETE yang sudah final digunakan dalam kalibrasi utama metrik terkait. Pertahankan PARTIAL untuk diagnosis dan laporkan periode hilang agar pengecualian dapat diaudit. Jangan menghapus peluang dari penyebut RC-06 akibat TWF tidak lengkap. Pertahankan status risiko global meski analitik difilter. Kekurangan analitik saja tidak mengaktifkan close atau memblokir entry. Kegagalan bukti yang juga dibutuhkan proteksi tetap tunduk pada RC-18 dan OD-Q6.

### Contoh keputusan

Satu posisi terbuka 60 menit dalam sesi aktif. Floating +USD 10 selama 30 menit, putus data 10 menit, lalu −USD 5 selama 20 menit. Durasi valid 50 dari 60 menit. Cakupan 83,33%. TWF teramati = (10 × 30 − 5 × 20) ÷ 50 = +USD 4,00, PARTIAL. Jika tanpa bukti mengisi celah dengan nol, angka berubah menjadi +USD 3,33. Nilai selama 10 menit yang hilang tidak diketahui. Realized PnL yang tuntas direkonsiliasi tetap bisa dipakai.

### Alternatif B · Satu status gabungan per posisi atau siklus

Menandai seluruh metrik sampel sebagai tidak lengkap karena ada celah di salah satu metrik akan membuang hasil terealisasi yang sudah sah. Ini memerlukan revisi K29.3 dan tidak direkomendasikan. Tidak ada ambang 95% atau parameter pengguna tambahan pada opsi A.

### Pemeriksaan sintetis

10/10 kasus aritmetika TWF sesuai tabel harapan. Mencakup data utuh, celah, nol sah, seluruh data hilang, durasi nol, cakupan 99,999%, interval duplikat, potong batas periode, rata-rata nol pada data parsial dan konflik nilai. Belum menguji multi-simbol aktual, ketepatan pencatatan, recovery, broker, dashboard atau runtime MT5. RC-20 menunggu pemilik. Tahap sesudahnya RC-21 untuk rujukan historis. PRD dan development HOLD. G7 tetap tersegel.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-58 RC-20 APPROVED · Grill RC-21 OPEN · Konsistensi dokumentasi

Source: https://app.notion.com/p/446fe767ef7a81fa9abddcbdd15d81d7

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81fa9abddcbdd15d81d7 as of 2026-12-30T14:24:41.837Z:
<page url="https://app.notion.com/p/446fe767ef7a81fa9abddcbdd15d81d7">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-58 RC-20 APPROVED · Grill RC-21 OPEN · Konsistensi dokumentasi"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>RC-21 APPROVED · MDR-20261230-59</b> · Keputusan pemilik menggantikan status OPEN di bawah. <mention url="https://app.notion.com/p/446fe767ef7a81818e2cd326febded29">08 — Final Consistency & Closure Audit · MDR-59 · RC-01–21 · HOLD</mention>. Teks usulan sebelumnya dipertahankan sebagai riwayat.

<b>MDR-20261230-58 · RC-20 APPROVED A — Per-Metric Coverage · RC-21 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Kelengkapan dinilai per metrik dan periode. Hanya sampel final COMPLETE masuk kalibrasi utama metrik tersebut. Tanpa parameter tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-21 · Konsistensi rujukan · P2 · PROPOSED

<mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention><br />Pemeriksaan dokumen per MDR-58. Dua rujukan lama masih terlihat. Di Q54, kalimat akhir OD-03.4 menyebut OD-03.3 dan CANCEL sebagai default. Di awal Q54, FIA-G2 sudah mewajibkan CANCEL lalu NEW SIGNAL. Judul konsolidasi menyebut MDR-31 meskipun isi terus diperbarui. Kedua masalah ini dapat membuat pembaca memilih aturan lama.

### Opsi A · Koreksi rujukan di tempat

21.1 · Beri koreksi editorial tepat pada rujukan akhir OD-03.4 di Q54. Arahkan expiry ke FIA-G2, MDR-20261230-31. Wajib CANCEL → NEW SIGNAL. Durasi expiry tetap configurable. Pertahankan Q53.1 default MARKET untuk entry awal serta OD-03.4 default VIRTUAL dengan opsi BROKER untuk pending. Simpan keputusan OD-03.3 dengan label historis.<br />21.2 · Gunakan judul tetap “EAX · Konsolidasi keputusan desain aktif” pada halaman yang sama. Cantumkan revisi MDR dan status HOLD pada baris pertama. Pertahankan ID dan tautan serta judul arsip audit menurut revisi saat audit.<br />21.3 · Gunakan konsolidasi yang ada sebagai indeks topik menuju keputusan pemilik di MDR beserta amendemen yang relevan. Bila ada perbedaan, pakai keputusan pemilik terbaru yang secara eksplisit mengatur klausul tersebut. Usulan terbuka dan salinan historis tidak menggantikan keputusan. Tanpa register tambahan.<br />21.4 · Setelah disetujui, baca ulang rujukan aktif dan catat hasil pemeriksaan. Jaga referensi MDR-31 yang sah sebagai sumber FIA-G2. Jangan mengganti nomor secara massal. Pastikan tidak ada opsi PendingExpiryFallback aktif, termasuk di override atau ruang optimasi.

### Contoh penerimaan untuk pemeriksaan dokumen

- Trigger virtual sah sebelum expiry dapat mengirim MARKET bila seluruh syarat terpenuhi. Jika trigger tepat saat expiry, expiry menang. Sisa pending terkait dibatalkan tanpa fallback, retry atau RECONFIRM dari sinyal lama.
- Saat sudah terisi sebagian, kelola volume terisi dan tahan reservasi sisa sampai hasil broker final. Expiry sendiri tidak menutup volume terisi. Peluang independen tetap terpisah.
- Pembaca yang masuk dari indeks atau handoff menemukan revisi aktif yang sama. Keputusan lama tetap bisa ditelusuri sebagai riwayat.

### Batas persetujuan

RC-21 menunggu keputusan Ey. Koreksi ini hanya menyangkut dokumentasi, tanpa parameter baru atau perubahan perilaku trading. Pemeriksaan lintas RC dilakukan terpisah setelah persetujuan. PRD dan development HOLD. G7 SEALED. Runtime MT5 dan broker NOT VERIFIED.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-59 RC-21 APPROVED · Final Consistency & Closure Audit · HOLD

Source: https://app.notion.com/p/446fe767ef7a81868b83c1bc4ef4e026

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81868b83c1bc4ef4e026 as of 2026-12-30T14:24:20.726Z:
<page url="https://app.notion.com/p/446fe767ef7a81868b83c1bc4ef4e026">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-59 RC-21 APPROVED · Final Consistency & Closure Audit · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-59 · RC-21.1–21.4 APPROVED · A — Single Decision Register</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81818e2cd326febded29">08 — Final Consistency & Closure Audit · MDR-59 · RC-01–21 · HOLD</mention><br />21/21 kelompok terlacak. Penutupan FIA-02 tertahan di satu kasus P0 milik RC-02. Jika fill independen dan penutupan alami terakhir terjadi pada milidetik sama tanpa bukti urutan, usulan A mempertahankan siklus. Menunggu keputusan pemilik. Jangan menerapkannya sebagai aturan aktif. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.<br />Cakupan kerja hanya Notion dan evaluasi sintetis. Tidak ada perubahan repo. Bukti runtime belum tersedia.
</content>
</page>
---

## 20261231 · EAX · Uji konsistensi keputusan dan evaluasi lima metode · Review only · HOLD

Source: https://app.notion.com/p/446fe767ef7a8103a868eb8e38a03aac

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a8103a868eb8e38a03aac as of 2026-12-30T17:28:48.452Z:
<page url="https://app.notion.com/p/446fe767ef7a8103a868eb8e38a03aac">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261231 · EAX · Uji konsistensi keputusan dan evaluasi lima metode · Review only · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Review desain · 31 Desember 2026 WIB · PROPOSED · Tidak mengubah MDR</b><br />Dasar · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81088b21ec989f29d2aa">09 — FIA-02 · Penutupan desain · RC-02.6 Continuous Cycle · MDR-20261231-01</mention>. Keputusan tetap di MDR. PRD dan development HOLD. G7 SEALED. NOT READY / DISARMED.

## Tujuan keputusan

EAX harus bisa menentukan kewajiban terhadap eksposur yang ada, lalu menentukan apakah ada hak menambah risiko. Pisahkan kedua pertanyaan. Misalnya sinyal SELL menutup BUY sesuai mandat reversal, sedangkan news menolak pembukaan SELL. Satu status “BLOCK” untuk semua aksi akan salah.<br />Untuk perubahan strategi, bandingkan manfaat bersih setelah biaya terhadap alternatif paling sederhana. Untuk proteksi, minta contoh kesalahan yang dapat dicegah. Untuk performa, minta waktu pengambilan keputusan, usia data saat submit dan antrean terburuk. Tidak ada klaim percepatan sebelum pengukuran.

## 1. Tabel skenario untuk memeriksa integrasi

Baca per target dan sebelum setiap submit. Semua kewajiban yang tidak bertentangan tetap diproses. Gabungkan close untuk target sama. Tabel adalah contoh pengujian keputusan yang telah ada, tanpa opsi baru.

| Kondisi yang terbukti | Eksposur dan kewajiban | Hak entry |
| --- | --- | --- |
| Emergency Stop atau basket CLOSING | Jalankan cancel dan close sesuai mandat serta cakupan. Lanjutkan kewajiban yang sah bila pasar sempat tutup. | Tidak. Reset STOP tidak memberi hak entry. |
| Timeout, laporan hilang, cancel belum final | Tahan sisa reservasi yang mungkin terisi. Rekonsiliasi order, deal dan posisi. Tetap jalankan proteksi sah tanpa duplikasi. | Jangan ulangi permintaan ambigu. Jangan pakai kapasitas yang belum kembali. |
| Spread abnormal, news atau R1 BLOCK | Kelola posisi. Batalkan pending terdampak sesuai asal dan mandat. Veto sendiri tidak menutup posisi. | Tahan entry terdampak. Spread saja mengikuti retry RC-15. Filter yang memerlukan K05 menunggu bar penuh. CROSS lampau tidak diputar ulang. |
| BUY EAX, konsensus SELL sah, reversal aktif, news BLOCK | Tutup BUY sesuai mandat. Tunggu hasil final. X1 sendiri tidak memicu reverse. | SELL tertahan. OD-04.2 mengatur kelayakan setelah veto. |
| Expiry tepat saat trigger pending | Batalkan sisa kesempatan terkait. Kelola partial dan late fill. Pertahankan peluang independen. | Tunggu sinyal baru. Tidak ada fallback MARKET. |
| Pasar dinilai choppy tetapi R1 OFF | Tidak ada klasifikasi choppy kedua di Dashboard. | Ikuti PIN dan seluruh gate yang aktif. Tidak ada veto implisit. |
| R1 ALLOW dan konsensus aktif | Cek status posisi, pending dan anggaran aktual. | ALLOW tidak menciptakan peluang. Perlu episode eligible, otorisasi, semua gate dan reservasi sah. |
| Risiko tepat di cap atau NetStress tepat di floor + buffer | Cap inklusif. Saat lock aktif, syarat stress ketat. Net aktual ≤ floor memicu close. | Cap dapat lolos. Kesamaan pada batas stress gagal. Jangan mengubah keduanya menjadi satu operator. |

## 2. Lima kelompok usulan

1. <b>Eksekusi.</b> Pertahankan spesifikasi penerimaan independen dari model. Tulis sifat keselamatan, kondisi kemajuan dan asumsi broker sebelum menguji. Gunakan ENTRY, CLOSE, MODIFY sebagai tiga jenis tindakan atas siklus permintaan yang sama bila memungkinkan. Basket menyimpan kewajiban lintas posisi. Tidak perlu tiga antrean, tiga mekanisme retry atau dua solver sebagai syarat rutin. Identitas rencana dan order harus dibedakan supaya LAYERING legal dan beberapa deal partial tetap mungkin.
2. <b>Regime.</b> R1 tetap Permission dan default OFF. Bandingkan R1 OFF dengan Efficiency Ratio sederhana pada data yang sudah ditutup. Baru pertimbangkan BOCD jika ada kegagalan yang tidak dijelaskan ER, misalnya perubahan varians. ER mengukur efisiensi lintasan. Perubahan varians tidak selalu berarti pasar buruk untuk strategi tertentu. Veto perlu diuji terhadap keuntungan yang turut terlewat. Data tidak sah mengikuti kebijakan izin yang ada.
3. <b>Sinyal dan biaya.</b> E1–E3 masing-masing tetap Directional, Permission atau OFF. E1/E2 Directional dan E3 Permission cukup sebagai profil. X1 adalah Exit dengan veto terpisah. Triple-barrier boleh menjadi label diagnostik offline. Waktu berakhirnya label, umur sinyal, expiry pending dan close posisi memiliki konsekuensi berbeda. Jangan menambah time stop melalui interpretasi label. Position buffering untuk penyesuaian posisi menuju target kontinu belum punya fungsi tersendiri dalam model entry diskret ini.
4. <b>Risiko.</b> Pertahankan satu perhitungan untuk validator dan Capital Feasibility. RC-16 membatasi risiko per order, RC-10 memilih volume legal terbesar yang masih lolos, FIXED\_LOT ditolak jika gagal. OrderCalcProfit memberi estimasi mata uang akun untuk sisi dan volume yang diuji. Tambahkan hanya biaya dan stress yang belum tercakup. Verifikasi hasil aktual. ATR, pembatas risiko dan skala volatilitas tambahan dapat mengecilkan eksposur dua kali. EWMA gabungan dan Kelly tidak diaktifkan. Uji terpisah hanya jika ada tujuan risiko residual dan satu pembanding dengan risiko setara.
5. <b>Riset.</b> Pertahankan pembanding deterministik sederhana. Pencarian evolusioner boleh menjadi penantang offline bila ruang pencarian memerlukannya. Beri anggaran evaluasi setara. Catat semua kandidat, mutasi, penolakan dan pilihan adaptif. Jangan mengubah kebijakan keselamatan lewat pencarian. RC-07 mengatur walk-forward, pemisahan sampel, pengujian berganda dan G7. CSCV untuk PBO dan CPCV untuk lintasan validasi berbeda fungsi. Jangan mewajibkan keduanya hanya karena tersedia.

## 3. Hasil Z3 dan batas pembuktian

Z3 4.13.3.0, logika QF\_LIA. Audit terisolasi di memori. Tidak ada implementasi produk. Delapan pemeriksaan lokal berpasangan. Versi yang sengaja dilemahkan memberi SAT untuk pelanggaran. Setelah syarat terkait diterapkan, delapan query pelanggaran menghasilkan UNSAT. Ini pemeriksaan konsistensi predikat sederhana, belum pembuktian ketepatan seluruh transisi.

- Submit yang kehilangan balasan, pemulihan tanpa hak terdahulu, close SELL tanpa target, modify SELL memakai Bid saja, pembebasan reservasi sebelum final, veto menelan close, expiry menutup volume terisi, dan pengarsipan saat masih ada kewajiban cancel.
- Contoh sintetis. Cap 100, order berisiko 80, terisi 30 dan sisa 50 belum final. Kandidat risiko 21 menghasilkan 101. Hanya 20 tersedia sebelum batas lain. Contoh SELL pada grid tick Bid 1, Ask 2, SL lama 3. SL baru 2 melewati Bid tetapi sama dengan Ask. Uji sisi saja sudah gagal sebelum jarak minimum broker.
- Pemeriksaan transisi terbatas untuk satu order logis yang sama. Peristiwa yang dimodelkan meliputi submit, timeout, restart, stop, pemulihan otorisasi, kewajiban close, laporan fill dan langkah diam. Hak awal diizinkan, tidak ada hak baru untuk order yang sama. Pelanggaran yang dicari adalah jumlah submit ≥ 2. Uji pada kedalaman 2, 3, 4 dan 10 dengan langkah diam tersedia.
- Kunci dibuang ketika timeout → SAT sejak 3 langkah (submit, timeout, submit). Kunci hanya di memori → SAT sejak 4 langkah (submit, restart, pulih, submit). Kunci persisten yang dipulihkan → UNSAT hingga 10 langkah. Model mengasumsikan pencatatan berhasil sebelum efek eksternal. Jendela kegagalan antara penyimpanan dan pengiriman memerlukan uji crash terpisah. Satu permintaan sah dapat menghasilkan beberapa deal. Tidak ada klaim exactly-once di broker.
- Batas kemajuan. Jika broker tidak pernah memberi bukti final, tidak ada dasar aman untuk mengirim ulang secara buta. Pertahankan kewajiban, tampilkan alasan dan rekonsiliasi saat bukti baru tersedia. Uji juga bahwa hasil final yang sah benar-benar melepaskan reservasi dan bahwa sistem tidak sekadar menolak semua aksi.

## 4. Kontra-contoh kuantitatif

<b>BOCD.</b> Dalam Algoritma 1 Adams–MacKay langkah 4–7, bobot tiap hipotesis setelah prediksi adalah wᵣ. Untuk hazard konstan h dan indeks reset yang digunakan di situ, probabilitas reset tepat di nol = Σ(h × wᵣ) / Σwᵣ = h, jika penyebut positif dan sebelum pendekatan numerik. Dengan h = 0,02, bobot awal (0,25, 0,75) dan tiga pasangan likelihood (0,9 dan 0,6), (0,001 dan 10⁻⁸), (0,01 dan 0,98), semuanya menghasilkan 2%. Ambang langsung pada angka ini bisa menolak semua atau tidak satu pun. Hasil terbatas pada definisi tersebut. Alternatif riset berupa massa posterior umur pendek atau perubahan prediksi. Pemangkasan tetap adalah aproksimasi yang memerlukan pengukuran kesalahan. Tidak ada ambang produksi yang disetujui.<br /><b>Biaya.</b> Bandingkan satuan sama pada horizon sama. Jika mengikuti Carver, gunakan biaya ekspektasian sebagai pengurang Sharpe dengan penyebut volatilitas dan annualisasi yang sama. Contoh sederhana, rata-rata return bruto 6% setahun dengan excess return terhadap benchmark nol, volatilitas 12%, biaya 2% per tahun. Sharpe bruto 0,50 dan beban biaya 0,167 dalam unit Sharpe. Itu batas sepertiga, bukan alasan keuntungan pasti. Jangan bandingkan dolar langsung dengan Sharpe, menghitung spread yang sudah tercermin pada harga fill dua kali, atau memakai biaya tetap untuk semua simbol. Rasio ini bersifat diagnostik. Bila ekspektasi bruto tidak positif atau estimasinya lemah, rasio relatif tidak memberi dasar kelulusan.<br /><b>R1.</b> Contoh buatan pada 100 peluang sumber identik. OFF menghasilkan 50 fill dan net 100. R1 menghasilkan 20 fill dan net 80. Net per fill naik 2 → 4, tetapi net per peluang turun 1 → 0,8. Bila tujuan yang dideklarasikan adalah peningkatan expectancy, hasil ini gagal. Bila tujuan adalah perlindungan downside, ukur juga DD dan kerugian ekor terhadap batas yang telah dibekukan. Replay kedua jalur secara terpisah karena veto mengubah kapasitas dan jalur portofolio. Jangan menghapus peluang yang diveto dari penyebut.

## 5. Biaya waktu keputusan

Pisahkan frekuensi kerja sesuai perubahan informasi. Tinjau proteksi, perubahan eksposur, pending dan spread saat relevan. Hitung ulang fitur PIN hanya saat bar sumber yang diwajibkan berubah atau terjadi invalidasi. Periksa jadwal, freshness dan deadline walau tidak ada close bar. Periksa ulang quote, risiko, otorisasi dan status sebelum submit. Render UI dan analitik historis tidak boleh menunda proteksi. Saat pengujian diizinkan, bandingkan p95 dan p99 waktu event hingga keputusan, umur quote dan jumlah tindakan terlambat pada input sama dengan dashboard FULL dan HIDDEN. Belum ada benchmark latensi.

## 6. Rujukan yang diperiksa

- [AlphaProof Code dan spesifikasi pembanding](https://deepmind.google/documents/36/Formal_Verification_of_Signal_6_1.pdf) · [TestMu](https://www.testmuai.com/learning-hub/formal-verification/) · [NautilusTrader](https://nautilustrader.io/docs/nightly/concepts/execution/reconciliation_runtime/).
- [OrderSend](https://www.mql5.com/en/docs/trading/ordersend) · [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction) · [MqlTradeRequest](https://www.mql5.com/en/docs/constants/structures/mqltraderequest) · [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit).
- [AlphaGeometry](https://deepmind.google/blog/alphageometry-an-olympiad-level-ai-system-for-geometry/) · [BOCD, Algoritma 1](https://arxiv.org/pdf/0710.3742) · [Efficiency Ratio](https://chartschool.stockcharts.com/table-of-contents/technical-indicators-and-overlays/technical-overlays/kaufmans-adaptive-moving-average-kama).
- [Triple-barrier, catatan sekunder](https://reasonabledeviations.com/notes/adv_fin_ml/) · [Carver, sumber penulis](https://qoppac.blogspot.com/2023/02/fast-but-not-furious-do-fast-trading.html) · [Ringkasan GitHub](https://github.com/8W9aG/open-familyoffice/blob/main/docs/literature/advanced-futures-trading-strategies.md) · [Kelly, sumber sekunder](https://the7circles.uk/systematic-trading-4-volatility-targeting-and-position-sizing/).
- [MuZero](https://deepmind.google/blog/muzero-mastering-go-chess-shogi-and-atari-without-rules/) · [AlphaEvolve](https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/) · [FunSearch](https://deepmind.google/blog/funsearch-making-new-discoveries-in-mathematical-sciences-using-large-language-models/) · [PBO dan CSCV](https://www.davidhbailey.com/dhbpapers/backtest-prob.pdf) · [Deflated Sharpe Ratio](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=2460551).<br />Hasil penerapan pada EAX di atas merupakan analisis desain. Sumber metode tidak membuktikan profitabilitas EAX.
</content>
</page>
---

## 20261231 · ChatGPT · DLCA-01 — Decision Logic & Complexity Audit · MDR-20261231-02 · HOLD

Source: https://app.notion.com/p/446fe767ef7a81d1a56ee610871fce3b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81d1a56ee610871fce3b as of 2026-12-30T20:46:20.992Z:
<page url="https://app.notion.com/p/446fe767ef7a81d1a56ee610871fce3b">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · DLCA-01 — Decision Logic & Complexity Audit · MDR-20261231-02 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>31 Desember 2026 WIB · ChatGPT · Audit desain selesai · PARTIALLY VERIFIED</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8103a868eb8e38a03aac">20261231 · EAX · Uji konsistensi keputusan dan evaluasi lima metode · Review only · HOLD</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81088b21ec989f29d2aa">09 — FIA-02 · Penutupan desain · RC-02.6 Continuous Cycle · MDR-20261231-01</mention><br />Ey menyetujui EAX Simplification Principle. Delapan prinsip dikunci di MDR-20261231-02. Hanya MDR yang menetapkan keputusan. Audit ini menelusuri aturan aktif sampai RC-21 dan RC-02.6. Klarifikasi waktu R1 ditutup melalui MDR-20261231-03. Uji lanjutan <mention url="https://app.notion.com/p/446fe767ef7a81c285a4c34f4cfd232a">20261231 · ChatGPT · DLCA-02 — Audit PIN, keselarasan MTF dan pemulihan R1 · MDR-20261231-03 · HOLD</mention>. Tidak ada parameter, fitur atau perubahan mandat yang disahkan lewat laporan ini.

## 1. Inti keputusan

Untuk setiap simbol, bedakan <b>apa yang wajib dilakukan atas eksposur lama</b> dan <b>apakah EAX boleh menambah risiko sekarang</b>. Evaluasi berdasarkan fakta yang sama. Hitung hak per target, arah dan asal transaksi. Catat seluruh sebab yang berlaku. Satu penyebab utama cukup untuk tampilan.

- Rekonsiliasi perubahan posisi, deal, order dan kewajiban berjalan. Saat status belum pasti, pertahankan kewajiban dan kapasitas terkait. Proteksi sah pada target lain tetap berjalan.
- Tentukan target close, sisa yang dibatalkan dan proteksi yang perlu diperbaiki. Gabungkan alasan untuk target sama. Close dan cancel pada target berbeda dapat sama-sama wajib. Jangan terbitkan dua instruksi yang bertentangan untuk satu target. Bila instruksi lama ambigu, pertahankan kewajiban close dan segera rekonsiliasi.
- Nilai penambahan risiko hanya jika masih ada peluang sah. Gunakan syarat efektif, prioritas FIRST, kapasitas aktual dan konfirmasi server. Segarkan fakta yang berubah sebelum submit serta sebelum kandidat berikutnya. Jika tidak ada aksi sah, cukup tunggu peristiwa relevan.

## 2. Kondisi → tindakan

Berlaku sepanjang otorisasi, cakupan dan identitas target terbukti. Kewajiban yang eksekusinya tertunda tetap dicatat.

| Kondisi | Posisi dan pending | Risiko baru |
| --- | --- | --- |
| Emergency Stop atau basket CLOSING | Close dan cancel sesuai mandat. Late fill terkait ikut ditangani. STOP bertahan melewati restart sampai reset manual. | Blokir. Reset tidak memberi hak entry. |
| BUY EAX, reversal aktif, konsensus SELL sah, news aktif | Tutup BUY. Batalkan pending terdampak. News sendiri tidak memerintahkan close. | Tahan SELL. OD-04.2 sesudah sisi lama final dan semua veto relevan berakhir. |
| R1 BLOCK atau PIN wajib tidak sehat | Lindungi posisi, hentikan pending EAX terdampak sesuai OD-Q9. Jangan hasilkan exit dari pembacaan rusak. | Tahan. Pemulihan izin tidak menciptakan episode. |
| X1 aktif dan sehat | Hanya close posisi asal EAX dengan konfirmasi exit yang sah sesudah fill. Timestamp sama tidak cukup. | ExitVeto hanya mengatur veto arah. OFF tetap mempertahankan close sah. |
| CROSS telah lewat, arah dasar tetap selaras | NONE normal tidak mematikan pending sah yang sudah direncanakan. Arah wajib hilang, veto atau expiry membatalkan sisa terkait. | Tidak ada MARKET kedua. Trigger bersamaan expiry kalah. Tunggu sinyal baru. |
| LAYERING dengan MARKET | Pending menyusul hanya sesudah fill positif, sisa MARKET final, proteksi terverifikasi dan validasi ulang lulus. Nol fill final mengakhiri sisa. | Satu anggaran dan satu rencana. Tidak mengganti harga, volume atau expiry. |
| Partial fill, timeout atau cancel belum final | Akui bagian terbukti, lindungi fill, batalkan sisa order parsial. Tahan sisa reservasi sampai final. | Tidak mengejar selisih atau mengulang permintaan ambigu. |
| Restart atau pergantian PIN | Pulihkan hak sebelumnya sebatas bukti. Fallback PROTECTION mengikuti OD-02.2. Reload selektif mempertahankan kewajiban, konsumsi, floor dan STOP. | Tidak ada entry historis, eskalasi wewenang atau revival pending batal. |
| Semua syarat sah | Tetap tangani kewajiban yang tidak bertentangan. | FIRST mengurutkan kandidat, lalu validasi kapasitas dan reservasi per rencana. |

## 3. Penyederhanaan dan batasnya

| Area dan rujukan | Yang dapat dihilangkan | Yang wajib dipertahankan |
| --- | --- | --- |
| S5, RC-19, Q-A | Penilaian choppy kedua di Dashboard dan tunggu TF kompak | AND Directional, seluruh izin aktif, TF independen, STATE, EVENT, CROSS, freshness dan generasi |
| RC-05, AD-01, RC-11 | Keputusan ownership berulang di setiap modul | Pisahkan asal transaksi, cakupan pengelolaan dan hak aksi. ALL tidak menjadikan order manual sebagai keluaran PIN. |
| S3, FPC-02, RC-15 | Timer tunggu duplikat dan pengulangan akibat filter | Retry pra-submit, satu evaluasi K05 dan kewajiban reversal memiliki pemicu berbeda. Pakai waktu bar server yang sama. |
| RC-12–14, FIA-G2 | Jalur fallback setelah expiry dan rencana kedua dari episode sama | SINGLE, LAYERING, PYRAMIDING dan 10 kombinasi sah. Bedakan peluang, order, percobaan, deal dan posisi. |
| RC-04, RC-10, RC-16 | Perhitungan lot terpisah untuk Dashboard dan validator, potongan reservasi sendiri dua kali | Satu hasil per snapshot untuk semua cap, ukuran, risiko pasca-fill dan Capital Feasibility. Harga atau eksposur berubah berarti hitung ulang bagian terkait. |
| OD-02, OD-03, OD-Q6 | Penanganan timeout berbeda untuk ENTRY, CLOSE, MODIFY | Satu cara melacak permintaan belum final. Tiap aksi tetap punya syarat selesai berbeda. Cocokkan posisi atau deal, sisa volume dan SL/TP aktual. |
| RC-02.6, RC-20 | Reset statistik pasar saat basket berganti dan pengisian celah dengan nol | Pisahkan siklus basket, watermark hari/minggu pasar dan kelengkapan per metrik. Risiko global tetap sama saat filter UI berubah. |
| K39–41, RC-21 | Riset di jalur keputusan dan salinan register normatif | MQL5 tetap otoritas. Riset membandingkan hasil bersih per seluruh peluang, biaya sekali dan risiko ekor. G7 tetap tersegel. |
| Tidak ada pengurangan pilihan profil global, cluster atau simbol yang sudah sah. Tidak ada tambahan model adaptif, aturan sizing, mode lock atau ambang optimasi. Penghapusan di atas menyasar duplikasi rancangan. Kode produksi tidak disentuh. |  |  |

## 4. Tiga batas yang tidak boleh digabung

- RC-10 dan RC-16. Misal cap 100, risiko lain 70, porsi lama 25. Jika porsi terbaru 25, total 95. Menambah lama dan baru menghasilkan 120 dan penolakan keliru. Jika porsi terbaru 31, total 101 wajib ditolak. Ganti porsi identik dalam proyeksi. Jangan lepas reservasi broker yang masih bisa terisi. Batas nominal mengizinkan kesamaan selama syarat lain lulus.
- Profit Lock CONTINUOUS aktif. Misal Net 200, floor 150, buffer 10 dan NetStress 160. Entry gagal karena stress harus lebih besar dari 160. Belum ada close dari lock. Saat Net aktual mencapai 150, mulai CLOSING. Proteksi lain tetap berlaku independen.
- RC-15. Penolakan awal 10.02 pada M5 berakhir eksklusif 10.07. News mulai 10.06 lalu berakhir 10.11. Bar penuh 10.15–10.20 memberi satu evaluasi pada 10.20 bila STATE atau EVENT asli masih sah. Bila expiry tepat 10.20, tolak. Bila news baru mulai 10.07, tidak ada pemulihan retry. Gunakan jadwal bar aktual saat ada jeda.

## 5. Bukti uji sintetis

<b>Hasil model terbatas.</b> Pemeriksaan dilakukan terpisah. Jumlah kasus tidak dijumlahkan menjadi ukuran cakupan produksi.

- PIN · 1.372 kombinasi. E1–E3 masing-masing OFF, BUY, SELL, NONE, ALLOW, BLOCK atau NA. R1 OFF, ALLOW, BLOCK atau NA. Bandingkan dua cara, yaitu menguji masing-masing arah terhadap semua slot atau memeriksa satu arah unik dengan seluruh izin valid. Selisih 0. Ada 76 kombinasi lolos lapisan arah dan izin, 1.296 tertahan. Angka ini tidak memperkirakan frekuensi trading.
- Z3 · Python terisolasi, 37 input Boolean pada satu simbol dengan satu posisi dan satu pending dalam mandat yang diverifikasi. Bandingkan tiga rumus langsung dengan bentuk berbagi syarat untuk kewajiban close, cancel dan kelayakan awal entry. Tiga pencarian perbedaan dan 12 pelanggaran keselamatan menghasilkan UNSAT. Delapan skenario sah menghasilkan SAT, termasuk close sambil veto entry, close dan cancel sekaligus, proteksi saat izin tertahan dan kelanjutan rencana CROSS. Kesehatan, waktu, mandat dan hasil broker diberikan sebagai fakta abstrak.
- Z3 · Risiko dalam unit uang bulat. Enam pencarian pelanggaran UNSAT dan tiga contoh sah SAT. Termasuk kesetaraan risiko lain + porsi baru ≤ cap dengan selisih porsi ≤ kapasitas tersisa, pembagian fill pada valuasi sama, serta batas stress dan close. Tidak menguji pembulatan broker. Total dua kelompok Z3 mencapai 21 UNSAT dan 11 SAT sesuai harapan.
- Waktu · 48 kasus sintetis M5. Retry berakhir 10.07, awal veto pada menit 06/07/08, akhir 10/11, batas validitas contoh 15/16/20/21, EVENT dibanding CROSS yang telah berlalu. Empat kasus lolos hak evaluasi khusus. Varian yang mengizinkan kesamaan pada tenggat dan expiry meloloskan delapan kasus tambahan yang keliru. Menghitung lima menit dari akhir veto tanpa memeriksa pembukaan bar meloloskan satu kasus tambahan yang keliru. CROSS tidak mendapat MaxAgeBars.
- Penelusuran graf terpisah · Satu order dua unit, fill satu unit, cancel diminta/final, restart, pemulihan terbatas, STOP tanpa reset manual, MODIFY, CLOSE per unit, timeout, resolusi dan arsip. Dari kondisi awal kosong diperoleh 49 keadaan dan 183 transisi termasuk pengulangan. Tidak ditemukan pelanggaran invarian yang diuji. Semua 26 keadaan dengan STOP memiliki jalur ke arsip bila respons yang diperlukan tersedia. Broker yang diam tetap dapat menunda penyelesaian.
- Invarian graf · Volume dikirim = terisi + sisa dicadangkan + batal final. Terisi = terbuka + ditutup. Tidak ada pengiriman ganda terkait, hilangnya STOP ketika restart, pelepasan kewajiban karena timeout atau arsip prematur. Model menyederhanakan urutan broker dan hanya memuat satu siklus. Sisa pending dalam graf merupakan kewajiban terkait STOP. Pending independen saat flat alami tetap mengikuti RC-02.6.

### Uji sensitivitas model

Lima perubahan yang sengaja merusak aturan menghasilkan lima pelanggaran terdeteksi. Jejak di bawah adalah contoh uji, bukan kejadian di akun.

| Aturan yang dilemahkan | Jejak pelanggaran |
| --- | --- |
| Hilangkan STOP ketika restart | STOP → restart |
| Lepas reservasi saat permintaan cancel | Submit → STOP → minta cancel |
| Izinkan close ganda | Submit → STOP → fill → kirim close → kirim close lagi |
| Anggap timeout menyelesaikan modify | Submit → fill → kirim modify → timeout |
| Anggap posisi kosong cukup untuk arsip | Submit → STOP → arsip saat sisa masih bisa terisi |

## 6. Beban keputusan

Usulan teknis untuk dibuktikan kemudian. Hitung ulang indikator pada perubahan bar relevan atau perubahan data yang memengaruhinya. Periksa kesehatan, umur, batas sesi, news, risiko, spread, pemicu virtual, proteksi dan kejadian broker pada pemicunya sendiri. Jangan menyimpan persetujuan order untuk dipakai sesudah keadaan berubah.<br />Ilustrasi satu jam penuh tanpa gangguan. M3, M10 dan M30 menghasilkan 20 + 6 + 2 = 28 pembaruan sumber pada 24 waktu penutupan unik. Menghitung semua sumber setiap menit akan menghasilkan 180 kalkulasi. Ini perbandingan jumlah kalkulasi hipotetis. Kecepatan aktual belum diukur.<br />Kriteria verifikasi berikutnya setelah diizinkan · Dengan masukan sama, urutan niat, target, volume dan alasan bisnis harus sama pada FULL dan HIDDEN. Bandingkan latensi keputusan p95/p99, usia data ketika submit dan antrean terburuk. Uji restart ketika transaksi broker menyusul, target ganda dan valuasi lintas simbol. Jangan mengorbankan waktu respons proteksi demi mengurangi jumlah kalkulasi.

## 7. Klarifikasi pemilik · DLCA-01.1 A APPROVED · MDR-20261231-03

<b>R1 pulih sendiri dari BLOCK menjadi ALLOW pada penutupan bar yang sah.</b> S3.2 mengarahkan ke aturan izin. K05 dan RC-15 menentukan bar penuh jika diwajibkan. Belum ditemukan syarat eksplisit tambahan satu bar Directional untuk pemulihan R1 saja.<br />Contoh · R1 M3 mengonfirmasi ALLOW pada 10.06. Directional M5 tetap BUY. Peluang awal STATE atau EVENT masih sah, belum dikonsumsi dan belum disubmit. Tidak ada veto lain, retry, kewajiban pascapenutupan atau cooldown.

- <b>A · Rekomendasi</b> Periksa ulang seluruh syarat pada 10.06. Jika semua lulus, peluang asli dapat diproses saat itu. Tidak menambah masa tunggu.
- <b>B</b> Wajib menunggu bar M5 penuh 10.10–10.15. Periksa kembali pada 10.15. Peluang bisa kedaluwarsa sebelum itu.<br />Keduanya tidak membuat episode baru, mengulang CROSS, menghidupkan pending batal, memperpanjang umur atau menghapus K05 jika sumber lain mewajibkannya. Data rusak atau hilang tidak disamakan dengan BLOCK sehat. Reversal mengikuti OD-04.2. Ey menyetujui opsi A sebagai aturan internal tetap tanpa parameter tambahan. B merupakan alternatif historis.

## 8. Serah terima

Prinsip disetujui. Audit selesai dalam cakupan desain dan model sintetis. FIA-01 dan FIA-02 tetap ditutup di tingkat desain. Tidak ada uji terminal MT5, broker, Strategy Tester, paritas implementasi, performa atau profitabilitas. Tidak ada perubahan repo, PRD, tiket, kode EA atau izin eksekusi. Klarifikasi §7 sudah ditutup. Tidak perlu parameter baru.<br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>
</content>
</page>
---

## 20261231 · ChatGPT · DLCA-02 — Audit PIN, keselarasan MTF dan pemulihan R1 · MDR-20261231-03 · HOLD

Source: https://app.notion.com/p/446fe767ef7a81c285a4c34f4cfd232a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81c285a4c34f4cfd232a as of 2026-12-30T20:46:52.511Z:
<page url="https://app.notion.com/p/446fe767ef7a81c285a4c34f4cfd232a">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · DLCA-02 — Audit PIN, keselarasan MTF dan pemulihan R1 · MDR-20261231-03 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> 03.46 WIB · ChatGPT · PARTIALLY VERIFIED · Audit desain dan uji sintetis</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b><br />Keputusan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · MDR-20261231-03. Acuan baca <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention>. Tindak lanjut §7 <mention url="https://app.notion.com/p/446fe767ef7a81d1a56ee610871fce3b">20261231 · ChatGPT · DLCA-01 — Decision Logic & Complexity Audit · MDR-20261231-02 · HOLD</mention>. Ey menyetujui DLCA-01.1 A dan memperjelas konfigurasi TF. Cakupan DLCA-02 dipilih berdasarkan catatan tersebut. Hasil audit tidak mengubah mandat atau menambah parameter.

## 1. Hasil utama

<b>Setiap PIN aktif memilih 1–3 TF. Setiap PIN Directional menghasilkan satu arah.</b> Baca satu hasil lengkap untuk setiap PIN yang diperlukan per simbol dan waktu evaluasi T. Terapkan AND pada hasil Directional aktif. Izin, hak entry, kewajiban close dan hasil eksekusi tetap terpisah.

<b>Risiko utama terletak pada pencampuran pembacaan lama dan baru.</b> Ketika beberapa PIN menunggu penutupan M5 yang sama, penilaian setelah pembacaan pertama dapat mengubah dua keadaan yang sama-sama tidak selaras menjadi BUY sesaat. Cegah sebelum tahap FIRST. Jangan biarkan pembacaan antara membuat episode, waktu prioritas, reservasi, pembatalan atau pembalikan palsu. Tetap tangani kewajiban proteksi independen.

## 2. Contoh pemilik

Contoh STATE pada 10.06 waktu server, dengan riwayat sehat tanpa jeda. Waktu pada tabel adalah waktu tutup bar terakhir. Pemetaan aktual mengikuti sesi dan data broker. Tidak ada perubahan preset.

| PIN | TF1 | TF2 | TF3 | Keluaran |
| --- | --- | --- | --- | --- |
| E1 | H1 ↑ 10.00 | M15 ↑ 10.00 | M5 ↑ 10.05 | ↑ BUY |
| E2 | M30 ↑ 10.00 | M5 ↑ 10.05 | OFF | ↑ BUY |
| E3 | M5 ↑ 10.05 | OFF | OFF | ↑ BUY |
| R1 bila dipasang | M3 ALLOW 10.06 | OFF | OFF | Izin |
| X1 bila OFF | OFF | OFF | OFF | Tidak ikut |

Tiga hasil Directional selaras ↑. Bila hanya R1 yang semula BLOCK, periksa ulang pada 10.06. Waktu FIRST paling awal untuk kesempatan ini adalah 10.06 jika seluruh syarat individual baru lengkap ketika itu. Periksa kapasitas bersama sebelum submit. Jangan menunggu 10.15 atau memberi prioritas dari 10.05. Jika R1 tetap BLOCK, arah dapat tetap ↑ dengan status entry tertahan. Posisi lama tetap dikelola.

- E2 M30 ↓ dan M5 ↑ menghasilkan NONE karena tidak sepakat. Dashboard tidak memberi arah komposit meski lima dari enam TF mengarah ↑.
- Jika M30 yang wajib rusak, tahan entry dan tampilkan alasan data. Jangan mengubah E2 menjadi satu TF aktif. Bedakan dari M30 OFF yang dipilih pemilik.
- PIN aktif tanpa TF ditolak. PIN OFF dikeluarkan dari AND. Sekurangnya satu Directional wajib untuk auto entry. E yang dipilih sebagai Permission dan R1 menyumbang izin. X1 memiliki fungsi exit dan veto sesuai RC-11.
- M5 yang muncul tiga kali bisa memakai data harga sumber sama. Tiap PIN memiliki predikat, generasi, arah, umur dan bukti sendiri. Tidak ada satu sinyal M5 global. Slot OFF di posisi mana pun diabaikan.
- Saat panah masih sama, satu episode yang terpakai tetap terpakai. Pada CROSS, bedakan arah dasar dengan kejadian baru. NONE normal sesudah pulsa tidak otomatis membatalkan pending yang masih sah. Rincian S2, RC-12, RC-14, RC-18 dan RC-19 tetap mengikat.

## 3. Uji pembaruan campuran

Misal H1, M15 dan M30 masih BUY. Pada 10.10 ketiga sumber M5 jatuh tempo. E1 berganti ↓ ke ↑, E2 berganti ↑ ke ↓, E3 tetap ↑.

| Keadaan | E1 | E2 | E3 | AND |
| --- | --- | --- | --- | --- |
| Sebelum 10.10 | NONE | ↑ | ↑ | NONE |
| E1 baru, E2 lama | ↑ | ↑ lama | ↑ | Tidak boleh dipakai |
| Hasil lengkap 10.10 | ↑ | NONE | ↑ | NONE |

Tiga dari enam urutan pembacaan pada contoh ini menghasilkan BUY palsu bila sistem memutuskan setiap kali satu PIN selesai. Aturan minimum dari Q-A, Q-E dan RC-19 berlaku sebagai berikut.

1. Pada T, pastikan referensi bar wajib, generasi dan waktu setiap input aktif sesuai. Gunakan bar lebih lambat yang masih sah. Jangan meminta semua TF menutup bar baru.
2. Bila ada hasil yang belum siap untuk T, tahan evaluasi yang memerlukannya sesuai batas sinkronisasi yang sudah ada. Jangan mengganti bar wajib dengan bar usang. Jika batas lewat, tolak evaluasi itu tanpa entry susulan. Kegagalan yang sudah pasti tetap mengikuti aturan invalidasi dan pending.
3. Putuskan dengan kumpulan hasil yang lengkap. Pengulangan baca tidak melahirkan kesempatan kedua. Perubahan izin, risiko atau harga tetap dapat memicu pemeriksaan tersendiri. Tidak perlu timer baru, voting atau konfirmasi satu bar tambahan.

## 4. Pemeriksaan yang dijalankan

Enumerasi logika independen dari MT5. Setiap hitungan adalah jumlah kombinasi buatan, tanpa bobot probabilitas pasar.

| Uji | Domain dan hasil |
| --- | --- |
| Konfigurasi dan arah | 3 PIN Directional aktif × 3 slot. Tiap slot OFF, BUY, SELL, NONE atau data gagal. Seluruh 5⁹ = 1.953.125 susunan diuji. Hasil dua tahap per PIN lalu AND sama dengan acuan langsung atas semua slot sah, 0 selisih. Hanya menguji arah STATE dan status. |
| Validitas | 7 pilihan penempatan slot aktif per PIN, sehingga 343 susunan mask sah. 46.501 susunan nilai invalid karena sedikitnya satu PIN aktif kosong. Sisanya 1.656.577 data gagal, 249.361 netral atau tidak selaras, 343 BUY dan 343 SELL. Urutan klasifikasi konfigurasi, data, lalu arah. |
| Contoh 3/2/1 | 4⁶ = 4.096 susunan nilai pada enam slot aktif. Masing-masing satu konsensus BUY dan SELL, 727 netral, 3.367 gagal data. Bila semua sinyal M5 ditimpa nilai E3, 30 hasil arah palsu. Bila slot gagal dikeluarkan selama tiap PIN masih punya satu nilai, 40 hasil arah palsu. Kedua mutasi diuji terpisah. |
| Urutan pembacaan | 2 arah TF lambat yang seragam × 8 kombinasi M5 lama × 8 baru × 6 urutan baca = 768. Pada 60 urutan muncul arah sesaat walau awal dan akhir tidak selaras. Evaluasi lengkap menghasilkan 0 selisih terhadap keadaan akhir. |
| CROSS satu PIN | 1–3 TF, dua arah, baseline sehat. Tiap TF bisa tidak jatuh tempo dan mempertahankan arah, atau jatuh tempo dengan salah satu arah. Asumsi perubahan tanda selalu crossing nyata. 6 + 36 + 216 = 258 transisi abstrak. 50 event sah, 0 selisih dengan acuan transisi ke konsensus. Menuntut semua TF tutup serempak menghilangkan 28 event. Mengirim setiap kali bar tutup dan arah tetap kompak menambah 22 event palsu. Tidak mewakili frekuensi atau kalender broker. |
| R1 | 18/18 kasus terarah sesuai hasil yang ditetapkan. Empat layak lanjut evaluasi dan 14 tertahan. Lihat §5. |

Acuan langsung atas enam slot hanya dipakai sebagai pembanding sintetis. Dashboard tetap membaca keluaran provider. Ia tidak mengambil alih interpretasi indikator. Untuk beberapa PIN CROSS terpisah, event masing-masing tetap harus sah pada evaluasi awal yang sama sesuai RC-19.4. Perubahan arah satu TF tidak memicu reverse sendiri.

## 5. Kriteria penerimaan R1

- Empat kasus positif · STATE tanpa batas masih sah, EVENT berumur 1 dengan N = 2, syarat waktu lain telah selesai tepat ketika dinilai kembali, atau tenggat retry normal yang sudah berjalan masih terbuka. Seluruh syarat lain lulus. Lolos berarti bisa dipertimbangkan, bukan jaminan order.
- Empat belas kasus negatif · EVENT tepat N, STATE berbatas tepat N, CROSS lama, pending dibatalkan, episode dikonsumsi, submit ambigu, kewajiban tunggu lain belum selesai, data rusak, veto lain, R1 tetap BLOCK, arah tidak selaras, risiko gagal, otorisasi tidak ada atau retry biasa tepat berakhir tanpa hak khusus FPC-02.
- Jangan menghapus masa tunggu wajib dari sumber lain atau membuat masa tunggu tambahan dari R1 sendiri. Jangan menghidupkan prioritas lama. Reversal mengikuti OD-04.2. Periksa ulang izin pada saat submit.

## 6. Batas dan serah terima

Tidak ditemukan kebutuhan keputusan pemilik tambahan untuk contoh ini. Tidak ada perubahan konfigurasi trading, repo, PRD, tiket, kode, terminal atau G7. Model tidak membuktikan timing CopyBuffer, interaksi Strategy Tester, pemulihan koneksi, latensi atau edge.<br />Uji integrasi kelak perlu mengacak urutan respons E1/E2/E3 pada T sama, menunda satu M5 sampai batas sinkronisasi, mengganti generasi satu PIN, dan membandingkan hasil FULL dengan HIDDEN. Yang harus identik adalah arah, alasan, episode, waktu FIRST, reservasi dan niat order. Pantau juga kewajiban close dan proteksi selama menunggu.<br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>
</content>
</page>
---

## 20261231 · ChatGPT · DLCA-03 — Entry Decision, Execution & Opportunity Lifecycle · DLCA-03.1 OPEN · HOLD

Source: https://app.notion.com/p/446fe767ef7a8165a408fd57823edefa

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a8165a408fd57823edefa as of 2026-12-30T21:09:07.502Z:
<page url="https://app.notion.com/p/446fe767ef7a8165a408fd57823edefa">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · DLCA-03 — Entry Decision, Execution & Opportunity Lifecycle · DLCA-03.1 OPEN · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> 03.59 WIB · ChatGPT · PARTIALLY VERIFIED</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b><br />Mandat Ey · Audit keputusan entry, eksekusi dan siklus peluang dengan fleksibilitas serta proteksi tetap utuh. Sumber keputusan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sampai MDR-20261231-03. Baca bersama <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a81c285a4c34f4cfd232a">20261231 · ChatGPT · DLCA-02 — Audit PIN, keselarasan MTF dan pemulihan R1 · MDR-20261231-03 · HOLD</mention>. Status terbaru · <mention url="https://app.notion.com/p/446fe767ef7a81d38f18d6e7cb6a2ca7">20261231 · ChatGPT · MDR-20261231-04 · DLCA-03.1 A APPROVED · Rencana aktif dan RECONFIRM · HOLD</mention> · MDR-20261231-04 menutup §1. Judul arsip memakai status pada saat audit dibuat.

## 1. Hasil dan pertanyaan pemilik

<b>DLCA-03.1 · A APPROVED · CLOSED pada tingkat desain</b>. Ketika posisi sudah kosong tetapi satu pending dari rencana yang sama masih sah, apakah RECONFIRM boleh membuat rencana baru? RC-02.1 mempertahankan siklus basket, RC-14.4 melindungi sisa rencana dan OD-Q10 memberi hak terbatas untuk konfirmasi ulang sesudah penutupan. Ketiganya perlu dibaca bersama. MDR-20261231-04 menegaskan bahwa sisa aktif terkait menahan RECONFIRM. Tidak ada bukti kesalahan pada EA produksi.

### Contoh pembeda

- 10.00 · STATE BUY, LAYERING MARKET\_LIMIT, FIXED\_LOT 0,10 per order. MaxPosPerSymbol = 3 untuk contoh. Seluruh cap lain diasumsikan cukup. MARKET terisi dan terlindungi, LIMIT 0,10 aktif. Keduanya dalam satu rencana.
- 10.02 · MARKET ditutup alami oleh TP. Tidak ada perintah basket atau manual. LIMIT tetap sah, belum terisi dan belum expired. RC-02.1 mempertahankan siklus. Satu slot tetap dicadangkan.
- 10.10 · Penutupan sudah direkonsiliasi, cooldown selesai dan bar penuh M5 tersedia. Arah tidak berubah. Jika pemeriksaan hanya melihat posisi kosong, RECONFIRM dapat membuat MARKET\_LIMIT kedua. Total potensi volume baru menjadi 0,30 termasuk LIMIT lama, walau yang masih tersisa di rencana awal hanya 0,10. Semua cap contoh bisa lolos. Celah ada pada hak membuat rencana, terpisah dari validasi modal.
- Dengan default NEW SIGNAL, BUY lama tidak memberi hak ini. Contoh tidak mengubah default SINGLE, MARKET dan satu posisi per simbol.

<b>A · Disetujui tanpa parameter tambahan.</b> Pertahankan hanya sisa rencana terkait yang masih sah. Selama posisi terkait masih terbuka, pending masih dapat terisi atau hasil request terkait belum final, jangan buat rencana RECONFIRM pengganti dari episode itu. Tidak ada antrean hak tertunda. Setelah kewajiban terkait selesai, periksa penyebab akhirnya. Jika penutupan biasa masih memenuhi OD-Q10, mulai dari rekonsiliasi akhir terkait dan akhir cooldown yang lebih lambat, lalu satu bar penuh Directional tercepat dan validasi ulang. Gunakan identitas yang sudah ada. Tidak perlu menunggu seluruh akun atau basket kosong.

- LIMIT terisi → kelola fill dalam rencana lama. Jangan tambah rencana hanya karena posisi MARKET sebelumnya sudah tutup.
- LIMIT expired → FIA-G2 menang. CANCEL lalu NEW SIGNAL. Tidak ada RECONFIRM atau fallback dari episode itu.
- CLOSE ALL atau SYMBOL, STOP, penolakan final, veto, pergantian generasi dan perintah selektif mengikuti aturan sebab masing-masing. Pembatalan sendiri tidak menciptakan hak baru. Cancel belum final tetap dicadangkan. Late fill wajib direkonsiliasi.
- Pending independen tetap masuk slot dan risiko. Ia tidak dibatalkan atau dijadikan penghalang mutlak atas dasar hubungan yang tidak ada. Komitmen proteksi dan pemeriksaan akun tetap berlaku.

<b>B · Alternatif yang mengubah perilaku.</b> Batalkan sisa saat posisi terkait terakhir tutup untuk mengejar RECONFIRM. Hal ini memotong rencana sah dan memerlukan perubahan RC-02.1 serta penanganan fill saat cancel. Tidak direkomendasikan. Menjalankan dua rencana terkait sekaligus juga tidak direkomendasikan.

## 2. Penyederhanaan keputusan

Gunakan pertanyaan yang sama saat evaluasi. Ini urutan baca aturan, bukan usulan mesin status atau parameter tambahan.

| Pemeriksaan | Tindakan minimum |
| --- | --- |
| Apa yang sudah terjadi di broker? | Cocokkan deal, order, sisa dan posisi. Jangan kirim ulang request ambigu. Lindungi setiap fill yang terbukti, termasuk saat hak entry telah berakhir. |
| Apa yang wajib dihentikan atau dilindungi? | Dahulukan STOP, CLOSING, proteksi dan close yang sah. Veto entry tidak menghapus close. Expiry mengalahkan trigger. Batalkan hanya cakupan yang diwajibkan. |
| Apakah ini kelanjutan rencana? | Cari order terencana berdasarkan identitas. Jangan membentuk rencana kedua dari polling, restart, fill parsial atau pemulihan R1. Validasi ulang sebelum aksi berikutnya. |
| Jika peluang baru, apakah berhak sekarang? | Periksa konsensus lengkap, generasi, umur, mode sinyal, izin, otorisasi dan waktu. S4 FIRST dimulai ketika syarat individual lengkap. Tidak ada waktu prioritas surut. |
| Apakah rencana utuh masih muat? | Urutkan FIRST, prioritas efektif, ID simbol. Gunakan kapasitas terbaru. Cadangkan sekali. Bila kandidat pertama gagal, nilai kandidat berikutnya. Jangan memotong rencana agar lolos. |
| Apa bukti selesai? | Transaksi dan volume final cocok. Hasil ambigu menahan porsi terkait. Jangan menghentikan proteksi target lain. |

<b>Tiga pengulangan yang dapat dihapus</b>. Satu validator kelayakan untuk evaluasi dan pemeriksaan sebelum submit, dengan fakta terbaru. Satu perhitungan porsi risiko untuk reservasi dan pemicu. Satu rekonsiliasi order untuk respons langsung, notifikasi dan pemulihan. Jangan menghapus pemeriksaan ulang ketika data berubah. Jangan menghitung indikator kembali hanya karena hasil order diterima.

### Identitas dan jumlah peluang

RC-06.1 · Satu episode sumber untuk riset sebelum percabangan metode. OD-Q10 · RECONFIRM yang sah mempunyai kesempatan operasional tersendiri. RC-14 · Satu rencana dapat memiliki beberapa order yang telah disetujui, dan satu order dapat memiliki beberapa deal. Bedakan identitas yang ada pada keempat tingkat itu. Kalimat ringkas “satu kesempatan per episode” dalam konsolidasi §4 perlu dibaca dengan pengecualian OD-Q10 ini. Jangan memblokir RECONFIRM sah atau memperbesar penyebut statistik.

Contoh sintetis · Dua episode sumber. Episode pertama menyumbang +12 dan −4 dari dua order, lalu +2 dari RECONFIRM sah setelah seluruh kewajiban selesai. Episode kedua berakhir tanpa fill dan tanpa biaya. Hasil bersih per episode = 10/2 = 5. Membaginya dengan tiga transaksi menghasilkan 3,33 per transaksi. Kedua ukuran memiliki penyebut berbeda. Data belum final tidak diberi nol.

## 3. Batas antarmode

| Keadaan | Hasil yang dipertahankan |
| --- | --- |
| SINGLE | MARKET, LIMIT atau STOP. Satu order per kesempatan. VIRTUAL default untuk pending, BROKER tetap tersedia. |
| LAYERING | MARKET\_LIMIT, MARKET\_STOP, LIMIT\_STOP atau ALL. Satu anggaran dan reservasi utuh. Bila ada MARKET, tunggu fill positif, sisa final, proteksi dan semua gate sebelum menempatkan pending. LIMIT\_STOP tanpa syarat MARKET. |
| PYRAMIDING | MARKET, LIMIT atau STOP. Episode baru setelah fill terdahulu, semua acuan yang masih terbuka harus terlindungi dan profit neto individual positif. BE tidak cukup. Satu slot default mencegah tambahan. |
| Timeout atau respons ambigu | Tahan porsi dan langkah terkait. Jika kemudian terkonfirmasi, lanjut hanya langkah asli yang masih legal. MARKET ditolak final nol fill mengakhiri kesempatan sesuai RC-14.3. |
| Partial | Lindungi volume terisi. Batalkan sisa order itu. Pertahankan saudara yang masih sah. Jangan memindahkan volume. Jika veto atau expiry muncul, hentikan seluruh sisa terkait. |
| Reversal | Tutup sisi lama ketika diwajibkan. Pembukaan balik harus lolos OD-04.2 sesudah sisi lama final. Tanpa menumpuk retry normal. |
| STATE atau EVENT | Spread saja dapat pulih sebelum tenggat eksklusif. R1 saja pulih → revalidasi segera. K05 dari sumber lain tetap berlaku. Tidak ada hak baru dari izin yang pulih. |
| CROSS | Hanya evaluasi awal. Pending sah tetap berjalan ketika pulsa hilang normal dan arah dasar tetap valid. Tanpa pemutaran ulang atau MARKET kedua. |

Profil global, cluster dan simbol tetap sesuai kewenangan tiap parameter. ALL riset membandingkan tiga jalur terpisah. ALL operasional memerlukan uji gabungan LAYERING tersendiri. Tidak ada klaim edge.

## 4. Bukti uji sintetis

Pemeriksaan terpisah dalam memori. Angka berikut menghitung kasus rancangan. Tidak menggambarkan frekuensi, peluang gagal di broker atau latensi nyata.

<b>Matriks mode · 21 pasangan</b>. Tiga model × tujuh mode. Cocokkan daftar eksplisit CI-01 dengan jumlah order yang direncanakan. Sepuluh pasangan sah dan sebelas ditolak. Nol perbedaan. Untuk sepuluh pasangan sah, 4 nilai slot bebas (0–3) × 3 waktu relatif terhadap batas peluang (sebelum, tepat, sesudah) × 32 kombinasi kondisi biner (sinyal, izin, otorisasi, risiko, bebas konflik). Dari 3.840 kasus, 25 meloloskan lapisan ini dan nol perbedaan dari tabel acuan. Lima kasus memiliki ruang untuk sebagian rencana saja. Rencana utuh tetap ditolak. Batas contoh bukan TTL baru untuk MARKET.

<b>FIRST · 62.208 kasus</b>. Tiga simbol dengan masing-masing dua waktu kelayakan, dua prioritas dan kebutuhan 1–3 unit. Enam kapasitas bersama dan enam urutan baca. Bandingkan pengurangan kapasitas berurutan dengan pemilihan himpunan layak yang mendahulukan kandidat terawal secara leksikografis. Kebutuhan tetap dan satu cap pada model. Nol selisih. Uji negatif terpisah menghasilkan temuan berikut.

- Menggunakan kapasitas awal berulang dapat melampaui batas pada 38.400 kasus.
- Mengikuti urutan pemindaian mengubah anggota terpilih pada 22.208 kasus.
- Berhenti setelah kandidat pertama tidak muat melewatkan kandidat berikut yang muat pada 6.912 kasus. Contoh kapasitas 2, A butuh 3, B butuh 2. Lewati A tanpa memecahnya dan periksa B. Tidak ada penambahan skor.

<b>MARKET FIRST · 34.596 urutan dan 237.708 tahap baca</b>. Satu MARKET 10 unit, satu kelanjutan terencana VIRTUAL atau BROKER. Tiga kondisi hak selama penilaian (tetap valid, expiry, veto). Variasikan urutan pengetahuan bukti melalui setiap permutasi berikut.

- Nol fill · timeout, restart dan bukti volume final 0.
- Partial · tiga masukan tadi dengan bukti final 4, deal A 4, duplikat A dan bukti proteksi terkait.
- Full · pola partial dengan bukti final 10 dan deal B 6. Duplikat dapat terlihat sebelum salinan lain. Gunakan identitas deal yang sama. Restart mengasumsikan pemulihan bukti dan kewenangan sah, tanpa penghapusan riwayat.
- Pembanding · Saring deal unik dan cocokkan total terhadap bukti final. Sisa yang masih mungkin terisi tetap dicadangkan. Periksa konservasi 10 = terisi + dicadangkan + batal final. Bandingkan hak aktivasi dengan kelengkapan kumpulan bukti yang diperlukan. Nol pelanggaran konservasi, aktivasi dini, ganda atau terlewat dalam model. Ada 11.520 urutan dengan kelanjutan sah.
- Jika status final saja melepas cadangan sebelum bukti deal cocok, 19.080 urutan menunjukkan pelepasan dini. Jika fill positif saja mengaktifkan pending ketika hak masih berlaku, 11.280 urutan menunjukkan aktivasi dini. Ini pengujian varian salah. Urutan kedatangan bukti tidak sama dengan urutan kejadian di broker.
- Batas model · Hanya duplikasi identik, tanpa perubahan atau penghapusan deal, kegagalan media simpan atau simulasi pasar. Uji restart tersebut tidak membuktikan ketahanan crash. Notifikasi broker aktual masih harus diuji.

<b>Siklus kesempatan · 12 skenario terarah</b>. Dua belas hasil sesuai ekspektasi model. Spread kembali sebelum atau tepat di batas. CROSS terblokir atau diulang. Timeout, hasil final nol, fill terkonfirmasi, expiry serentak trigger, pemulihan izin setelah pending dibatalkan, R1 sendiri pulih, R1 pulih dengan news masih aktif, dan arah wajib hilang. Hanya pemicu CROSS asli, spread pulih sebelum batas dan pemulihan R1 sendiri yang membuka penilaian awal dalam contoh. Model memakai kondisi veto dan waktu sebagai input, tanpa membuktikan kalender broker.

<b>DLCA-03.1 · 576 skenario pembeda kebijakan</b>. Dua jenis pending × tiga keadaan (kosong, satu pending terkait, satu independen yang tetap dihitung) × kapasitas 2/3/4 slot × 32 kombinasi RECONFIRM aktif, STATE sah, posisi tutup terkonfirmasi, cooldown dan bar terpenuhi, gate lain lulus. Rencana baru perlu dua slot. Sisa aktif mengambil satu slot. Seluruh contoh ini memakai posisi flat.

- Melihat posisi kosong dan kapasitas saja setelah syarat lain lulus mengizinkan 14 kasus. Empat di antaranya bertumpang tindih dengan rencana terkait.
- Membatasi hanya sisa terkait sesuai opsi A mengizinkan 10 kasus.
- Menunggu semua pending hilang mengizinkan 6 kasus. Empat kasus independen yang sah ikut tertahan. Angka membedakan dampak aturan, tidak membuktikan profitabilitas opsi A.

## 5. Referensi dan batas bukti

- [Forex Station · Banzai #11 · ADX](https://forex-station.com/post1295588287.html#p1295588287) · Teks menyebut tampilan nilai untuk pemeriksaan dan navigasi simbol serta TF. Lampiran XAUUSDM15.png teridentifikasi. Gambar tidak berhasil diverifikasi langsung karena pemeriksaan Cloudflare. Tidak ada pemasangan atau eksekusi indikator forum. Pertahankan tampilan 1–3 TF aktif per PIN, satu arah per Directional, izin dan alasan penahanan terpisah. Tidak ada kewajiban mengaktifkan seluruh TF, memakai ADX atau mengganti sinyal lewat klik tampilan.
- [MQL5 · OrderSend](https://www.mql5.com/en/docs/trading/ordersend) dan [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction) · Hasil true saja tidak membuktikan fill. Satu request dapat menghasilkan beberapa transaksi dengan urutan kedatangan yang tidak dijamin. Bukti ekonomi harus cocok sebelum menambah risiko.
- Keputusan yang ditelusuri · OD-Q10 <mention url="https://app.notion.com/p/445fe767ef7a81569f9cd7487af86d34">20261230 · ChatGPT · MDR-20261230-20 · OD-Q10 Re-entry · HOLD</mention>, RC-02 <mention url="https://app.notion.com/p/446fe767ef7a81f88d6fda8f9d4e30d7">20261230 · ChatGPT · MDR-43 · RC-02 Hybrid & Watermark · Grill RC-03 OPEN</mention>, RC-14 melalui MDR-53, S2–S5, RC-03–06, RC-11–16, RC-18–19, OD-03, OD-04, FIA-G2 dan MDR-20261231-01 sampai -03. Jurnal lama berfungsi sebagai riwayat. MDR tetap satu register.

## 6. Status

DLCA-03 selesai sebagai audit desain. <b>DLCA-03.1 disetujui melalui MDR-20261231-04.</b> Tidak ada parameter baru atau perubahan PRD, tiket, repo, EA maupun otorisasi trading. Belum ada uji MT5, Strategy Tester, broker, harga aktual, paritas atau profitabilitas. Pengujian selanjutnya bila kelak diizinkan perlu mencakup fill saat cancel, koreksi deal, restart di sela submit dan respons, serta pembaruan risiko saat beberapa simbol bersaing.<br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>
</content>
</page>
---

## 20261231 · ChatGPT · MDR-20261231-04 · DLCA-03.1 A APPROVED · Rencana aktif dan RECONFIRM · HOLD

Source: https://app.notion.com/p/446fe767ef7a81d38f18d6e7cb6a2ca7

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81d38f18d6e7cb6a2ca7 as of 2026-12-30T21:08:49.012Z:
<page url="https://app.notion.com/p/446fe767ef7a81d38f18d6e7cb6a2ca7">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · MDR-20261231-04 · DLCA-03.1 A APPROVED · Rencana aktif dan RECONFIRM · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<date start="2026-12-31" /> 04.08 WIB · ChatGPT · Dasar MDR-20261231-03 · Ey menyetujui opsi A pada DLCA-03.1. Aturan tercatat di <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sebagai MDR-20261231-04. Acuan <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> · Audit <mention url="https://app.notion.com/p/446fe767ef7a8165a408fd57823edefa">20261231 · ChatGPT · DLCA-03 — Entry Decision, Execution & Opportunity Lifecycle · DLCA-03.1 OPEN · HOLD</mention>. Judul arsip audit mempertahankan status saat dibuat sesuai RC-21.

<b>DLCA-03.1 CLOSED · Desain disetujui</b>. RECONFIRM menunggu finalitas rencana terkait. Pending independen tetap menggunakan kapasitas yang relevan. Expiry selalu memerlukan sinyal baru. Tidak ada parameter tambahan. Keputusan ini menyelesaikan ambiguitas OD-Q10 saat posisi sudah kosong tetapi sisa rencana LAYERING masih aktif.

<b>Pemeriksaan sintetis</b>. Uji ulang 576 kombinasi di §4 laporan memberi hasil yang sama. Dari 14 kasus yang lolos dengan pemeriksaan posisi kosong, 4 bertumpang tindih dengan pending terkait. Opsi A meloloskan 10, termasuk 4 kasus sah dengan pending independen yang akan tertahan bila semua pending harus hilang.<br />Uji terarah tambahan 12/12 sesuai ekspektasi. Contoh STATE tetap valid dengan rencana baru dua slot, kapasitas tiga, rekonsiliasi terakhir 10.06 dan cooldown berakhir 10.10. Bar M5 penuh 10.10–10.15 memberi evaluasi paling awal 10.15 bila semua syarat lain sah. Jika cooldown baru berakhir 10.11, waktu evaluasi paling awal bergeser ke 10.20 pada sesi normal tanpa jeda. Periksa bar server nyata. Cakupan juga meliputi pending aktif, fill baru, cancel belum final, expiry, slot independen cukup atau tidak, mode default, konfirmasi terpakai dan veto.

<b>Batas</b>. Uji logika abstrak saja. Belum ada pembuktian MT5, broker, profitabilitas atau paritas implementasi. Tidak ada perubahan repo atau PRD. Bukti lanjutan saat diizinkan mencakup late fill dan restart saat cancel belum final. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.
</content>
</page>
---

## 20261231 · ChatGPT · DLCA-04 — Risk Engine, Position Sizing & Capital Efficiency · HOLD

Source: https://app.notion.com/p/446fe767ef7a81168ceefb54e27f0ce1

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81168ceefb54e27f0ce1 as of 2026-12-31T04:06:59.445Z:
<page url="https://app.notion.com/p/446fe767ef7a81168ceefb54e27f0ce1">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · DLCA-04 — Risk Engine, Position Sizing & Capital Efficiency · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> 05.21 WIB · ChatGPT · PARTIALLY VERIFIED</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b><br />Mandat Ey · Audit Risk Engine, Position Sizing dan Capital Efficiency. Acuan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sampai MDR-20261231-04, <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a8165a408fd57823edefa">20261231 · ChatGPT · DLCA-03 — Entry Decision, Execution & Opportunity Lifecycle · DLCA-03.1 OPEN · HOLD</mention>. Tidak ada keputusan baru yang disahkan melalui laporan ini.

## 1. DLCA-04.1 · A APPROVED · MDR-20261231-05 · Pemilihan ukuran awal

RC-10.4 meminta volume legal terbesar dalam anggaran. RC-16 menguji tiap order lalu rencana utuh. RC-03 mensyaratkan NetStress di atas floor ditambah buffer saat lock aktif. Ketiga batas dapat dipenuhi dengan ukuran lebih kecil meski ukuran maksimum per order gagal. Yang perlu dipastikan adalah kapan pemilihan volume dianggap selesai.

<b>Contoh sintetis.</b> Satu order RISK\_PERCENT. Anggaran 1,00. Minimum dan langkah 0,01 lot. Tiap langkah menambah risiko stres 0,30 termasuk biaya tersisa. Lock aktif dan tambahan diizinkan. Net aktual di atas floor. NetStress awal 30,65, floor 30,00, buffer nol. Gate lain diasumsikan lolos.

| Lot | Risiko | NetStress akhir | Hasil |
| --- | --- | --- | --- |
| 0,04 | 1,20 | 29,45 | Melampaui plafon uang |
| 0,03 | 0,90 | 29,75 | Lolos uang, gagal lock |
| 0,02 | 0,60 | 30,05 | Terbesar yang lolos keduanya |
| 0,01 | 0,30 | 30,35 | Masih layak |

<b>A · Disetujui.</b> Saat menyusun rencana RISK\_PERCENT baru, tentukan ukuran awal dari semua batas yang dapat dihitung dengan aman sebelum reservasi pertama. Contoh menghasilkan 0,02 lot. Tetap lakukan pemeriksaan akhir. Tanpa parameter tambahan.<br /><b>B · Alternatif historis.</b> Ambil maksimum per order dan tolak seluruh rencana jika kombinasi awal gagal. Contoh menghasilkan tidak ada entry. Menghemat satu perhitungan saat ukuran awal gagal, tetapi bisa melewatkan rencana yang sah.

### Batas tegas opsi A

- Gugurkan lebih dulu kegagalan izin, data, proteksi, waktu dan slot. Jika satu ukuran minimum melebihi plafon atau kombinasi minimum sudah tidak layak pada batas monoton, tolak utuh. Jangan menaikkan lot, menggeser SL atau menghapus order.
- SINGLE dan tambahan PYRAMIDING yang telah memenuhi RC-12/13 memakai volume legal terbesar yang memenuhi semua batas yang terbukti. BE tetap memakai slot.
- LAYERING mempertahankan jumlah dan jenis order. Periksa maksimum dahulu. Jika gagal hanya akibat ukuran, kecilkan serentak ruang lot di atas minimum. Bila ada nᵢ langkah hingga maksimum RC-16, volume i = minimum sah + floor(λ × nᵢ) × langkah. Pilih kombinasi legal tertinggi pada jalur bersama untuk 0 ≤ λ ≤ 1. λ hanya alat hitung internal. Jangan membagi ulang sisa risiko antarorder.
- Pada jalur yang terbukti monoton, cari perubahan langkah lot tanpa enumerasi semua alokasi. Batas volume searah dan ruang stres linear bisa dihitung langsung. Jangan mengasumsikan margin gabungan selalu linear. Jika kelayakan tidak dapat dibuktikan atau pemeriksaan akhir gagal, tolak utuh. Tidak ada pengiriman percobaan, retry baru atau pencarian berulang ke broker.
- FIXED\_LOT tetap sesuai volume yang diminta per order atau tolak. MONEY tetap mengikuti profil. Klarifikasi MDR-20261231-15 · Satuan nominal memakai mata uang aktual akun. Sizing tetap RISK\_PERCENT atau FIXED\_LOT. Jangan ubah rencana yang telah direservasi lewat mekanisme ini. Pending, expiry, RC-04 pascafill, kewenangan pengelolaan dan DLCA-03.1 tetap berlaku.
- Skala bersama menyederhanakan pencarian dengan konsekuensi bobot akhir dapat berbeda setelah pembulatan. Jika masing-masing maksimum 3 dan 2 unit dengan risiko per langkah 2 dan 3, batas volume total 4 dan risiko gabungan kurang dari 10, skala bersama memberi (2,1) dengan risiko 7. Alokasi asimetris (3,1) juga lolos dengan risiko 9. Memakai lebih banyak anggaran belum terbukti menambah edge.

## 2. Satu jalur perhitungan untuk keputusan dan Dashboard

| Tahap | Hitung pada keadaan data yang sama | Tindakan |
| --- | --- | --- |
| Kelayakan dasar | Izin entry, data, waktu, simbol, jumlah order dan slot | Hentikan sizing kandidat yang pasti gagal. Proteksi dan close tetap berjalan. |
| Eksposur | Posisi termasuk BE, eksposur eksternal relevan, sisa reservasi dan biaya belum dibukukan | Tiap porsi dihitung sekali per batas terkait. Risiko tak terukur tidak boleh dianggap nol. |
| Harga | Entry, ATR tertutup, SL pada tick sah, TP dari jarak akhir, Bid/Ask, stop dan freeze broker | Bedakan tick harga, point, digit tampilan dan langkah lot. |
| Ukuran | RiskCapital aktual dan plafon per order | Pertahankan presisi asli, lalu bulatkan volume ke bawah pada kisi legal. |
| Rencana utuh | Volume searah, seluruh cap, margin, basket, Account Guard dan NetStress | Periksa ulang, reservasi sekali. FIRST menggunakan kapasitas terbaru untuk kandidat berikut. |
| Eksekusi | Konfirmasi server, deal, posisi, SL/TP, volume dan harga aktual | Gantikan porsi terisi dengan risiko aktual, nilai ulang sisanya sampai final. Validasi lagi sebelum submit atau trigger. |

Capital Feasibility memakai hasil validator yang sama termasuk alasan penghambat. Filter tampilan tidak memengaruhi risiko akun. Hapus perhitungan sizing duplikat di UI dari rancangan. Jangan menyimpan hasil kelayakan lama sebagai izin eksekusi.

## 3. Batas yang dipertahankan

- RC-05 · RiskCapital = min(Balance, Equity) aktual untuk sizing persen dan cap internal. CycleRiskBase mengikuti fill pertama yang sah dalam siklus. Account Guard tetap memantau seluruh akun. Custom Balance tetap dihapus.
- OD-Q2 · Risiko posisi = max(OpenToSLRisk, EquityToSLStressRisk) + RemainingCosts. Contoh BE dengan risiko dari buka 0, penurunan equity ke SL stres 10 dan biaya tersisa 1 memberi risiko efektif 11.
- RC-16 · Sebelum reservasi sendiri, S adalah slot simbol bebas dan L jumlah order yang bisa terisi bersama. Wajib S ≥ L ≥ 1. B anggaran peluang, R/C/P sisa risiko simbol/cluster/portofolio, T batas transaksi. Plafon RISK\_PERCENT per order H = min(B/L, R/S, C/L, P/L, T). Hilangkan hanya C/L jika Cluster Guard OFF. Tampilkan kapasitas negatif sebagai pelanggaran.
- Contoh B=60, R=90, S=3, L=2, C=50, P=80, T=40. H=25 saat cluster ON dan 30 saat OFF. Jangan membagi H lagi. Satu slot tidak cukup untuk dua order berapa pun saldonya.
- RC-03 · Risiko uang ≤ cap sah untuk uji tersebut. Saat lock aktif, tambahan membutuhkan AllowEntryOnLock ON dan NetStress > floor + buffer. Tepat sama menahan entry. Net aktual ≤ floor memicu CLOSING. Ketiga perbandingan ini memiliki tindakan berbeda.
- RC-04 · Pisahkan kelebihan aktual akibat fill dari potensi kelebihan sisa pending. Hentikan tambahan dan batalkan sisa yang memperburuk pelanggaran. REDUCE tetap tunduk pada sebab, bukti dan mandat. Hitung ulang setelah tindakan. Posisi di luar mandat tetap masuk pengukuran akun.
- Partial fill · Cap 100, risiko lain 70, reservasi 25. Porsi 10 terisi dengan risiko aktual 12. Sisa 15 belum final berarti penggunaan 97 dan ruang 3. Permintaan cancel belum membebaskan risiko. Setelah batal final tanpa fill tambahan, penggunaan 82 dan ruang 18. Menagih reservasi penuh sekaligus aktual menghasilkan 107 dan penolakan keliru.

## 4. Capital Feasibility untuk akun kecil

Akun 100 dengan anggaran 1%. Jika risiko minimum beserta stres dan biaya 0,80 atau 1,00, keduanya lolos uji uang. Risiko 1,004 tetap gagal meski tampilan membulatkan ke 1,00.

Untuk estimasi bersyarat RISK\_PERCENT, d adalah risiko minimum terbesar di antara order wajib. Karena plafon H sama, syarat dasarnya B ≥ Ld, R ≥ Sd, C ≥ Ld bila aktif, P ≥ Ld dan T ≥ d. Untuk cap proporsional dengan fraksi positif b, s, c, p, t terhadap RiskCapital dan beban E yang sudah berjalan, ambil <b>maksimum</b> batas bawah yang berlaku.

| Komponen | Batas bawah RiskCapital |
| --- | --- |
| Peluang | Ld/b |
| Simbol | (E simbol + Sd)/s |
| Cluster aktif | (E cluster + Ld)/c |
| Portofolio | (E portofolio + Ld)/p |
| Transaksi | d/t |

Gunakan hanya komponen yang benar-benar proporsional terhadap basis tersebut. Periksa batas nominal, slot, margin, stop-out, floor, data dan kewenangan terpisah. Ini estimasi pada keadaan tetap. Tidak ada jaminan fill atau rekomendasi setoran.<br />Contoh d=0,80, L=1, S=3, b=1%, s=2%, E simbol=0. Anggaran peluang memerlukan 80 tetapi batas simbol memerlukan 120. Pada RiskCapital 100, hambatan sebenarnya R/S=2/3. Jangan mengubah jumlah slot otomatis atau menyarankan tambahan modal jika penyebabnya batas nominal.

## 5. Bukti uji sintetis

Penghitungan terpisah di memori. Seluruh angka adalah hitungan kasus dalam kisi buatan. Frekuensi ini tidak mengukur peluang pasar, imbal hasil, latency atau risiko broker riil.

| Jumlah order | Kasus | Maksimum langsung lolos | Tambahan layak dengan A | Tak ada rencana layak | A masih menyisakan kapasitas |
| --- | --- | --- | --- | --- | --- |
| 1 | 1.188 | 672 | 327 | 189 | 0 |
| 2 | 3.564 | 769 | 1.327 | 1.468 | 297 |
| 3 | 10.692 | 825 | 3.193 | 6.674 | 949 |
| Total | 15.444 | 2.266 | 4.847 | 8.331 | 1.246 |

A menerima 7.113 rencana, B menerima 2.266. Dibandingkan dengan enumerasi seluruh alokasi legal, A tidak meloloskan pelanggaran atau melewatkan keberadaan rencana layak dalam kisi ini. Pada 1.246 dari 7.113 kasus, setidaknya satu order bisa diperbesar tanpa mengecilkan yang lain melalui alokasi asimetris. Kolom ini bagian dari hasil A. Tidak ada kesimpulan optimalitas universal. Kelayakan minimum pada batas monoton menjelaskan mengapa kedua metode pencarian dapat menemukan keberadaan rencana.

<b>Cara mengulang</b> · Untuk L=1,2,3 ambil semua urutan risiko per unit dari \{2,3,5\}. Tiap order 1 hingga 5 unit, H dari \{4,6,9,12\}. Jumlah volume ≤ salah satu dari \{1,2,3,4,5,6,8,10,15\}. Risiko total harus kurang dari salah satu dari \{3,5,7,9,10,12,13,16,19,25,37\}. Bandingkan semua kombinasi dengan jalur skala bersama. Untuk kisi kecil ini, λ=k/12 dengan k=0 hingga 12 mencakup semua titik perubahan dari 0 hingga 4 langkah. Angka 12 hanya berlaku untuk uji ini. Tidak memodelkan margin broker.

### Pemeriksaan silang dan kesalahan yang sengaja disisipkan

- <b>567.000 kasus RC-16.</b> Pembagian dibanding perkalian silang. Nol selisih. 79.911 lolos lapisan ini, termasuk 7.914 yang tepat pada batas. Mengabaikan cluster aktif meloloskan 21.524 kasus keliru, mengganti R/S dengan R/L meloloskan 12.291, pembulatan H ke bilangan terdekat meloloskan 684. Membagi H sekali lagi dengan L menolak 24.978 kasus sah. Tiap variasi diuji terpisah.
- Domain · L=1–3, S=0–4, B=\{0,50,99,100,101,200,300\}, R=\{0,70,100,154,299,500\}, C=\{OFF,0,80,149,250\}, P=\{0,90,150,200,301\}, T=\{25,50,99,150\}, risiko u=\{1,24,25,26,33,34,50,51,100\}. Pembanding memeriksa S ≥ L, Lu ≤ B,C aktif,P, Su ≤ R dan u ≤ T.
- <b>17.280 kasus BUY/SELL.</b> Pada biaya linear, hasil ukuran maksimum cocok dengan enumerasi. Ada 78 kasus tepat pada plafon uang yang lolos dan 62 kasus tepat pada batas stres yang gagal walau memenuhi plafon uang. Di 4.834 kasus, FIXED\_LOT tetap ditolak meski volume lebih kecil memungkinkan.
- Domain · Dua arah, volume permintaan 1–4 unit, jarak SL \{1,2,4,7,10\} tick, stres tambahan \{0,1,2\}, nilai tick \{5,10,15\}, biaya per unit \{0,3\}, cap \{25,50,99,100,101,200\}, ruang stres ketat \{50,100,150,201\}. Risiko per unit = (jarak + stres) × nilai tick + biaya.
- <b>60.120 kasus reservasi.</b> Pembaruan selisih dan rekonstruksi penggunaan memberi hasil sama. Melepas sisa terlalu dini dapat meloloskan 8.709 tambahan keliru. Menahan seluruh reservasi awal di samping eksposur partial yang baru dapat menolak 7.516 tambahan sah.
- Domain · Cap 50,70,100. Beban lain dari 0 hingga cap, reservasi h dari 5 hingga sisa, porsi terisi q dari 0 hingga h dengan langkah 5. Risiko aktual nol bila q nol, selebihnya max(0,q+δ) untuk δ dalam \{−5,0,5,15\}. Sisa h−q masih mungkin terisi atau batal final, tanpa status pending ketika habis. Risiko berikut 5,10,20.
- <b>2.916 kasus batas modal.</b> Uji pada sen minimum yang dibulatkan ke atas dan satu sen di bawahnya sesuai dengan batas persentase. Hanya memakai d/b meremehkan kebutuhan di 2.274 kasus.
- Domain · b,s,c,p,t berturut-turut 1%,3%,5%,8%,2%. d=\{25,70,80,100,125,201\} sen. L=1–3, S=L hingga 4. E simbol=\{0,30,100\}, E cluster=E simbol + \{0,10,50\}, E portofolio=E cluster + \{0,25,200\}. Cluster ON/OFF. Eksposur lain dianggap tetap.

## 6. Batas verifikasi dan acuan resmi

- [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit) memberi estimasi dalam mata uang akun. Gunakan sisi dan harga yang benar. Pisahkan biaya yang masih harus ditanggung dari biaya yang sudah dibukukan.
- [Spesifikasi simbol](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants) membedakan minimum, step, maksimum per transaksi dan batas volume agregat searah. Hindari mengurangi lagi porsi yang sudah tercatat broker. Volume berlawanan tidak menghapus pemakaian batas searah.
- [OrderCalcMargin](https://www.mql5.com/en/docs/trading/ordercalcmargin) mengabaikan posisi dan pending yang sudah ada. Hasil satu order tidak membuktikan kecukupan margin seluruh rencana. Baca [mode stop-out akun](https://www.mql5.com/en/docs/constants/environment_state/accountinformation) sesuai satuannya. [OrderCheck](https://www.mql5.com/en/docs/trading/ordercheck) tidak menjamin eksekusi.
- Bukti yang tetap dibutuhkan saat pengujian diizinkan mencakup simbol dan spesifikasi broker aktual, konversi mata uang, margin agregat dan hedging, perubahan harga antar-submit, partial fill dan late fill, restart, SL/TP server, kesetaraan validator dengan Dashboard FULL/HIDDEN dan pengukuran waktu. Belum ada uji runtime pada audit ini.

## 7. Status dan kelanjutan

DLCA-04.1 CLOSED · Automatic Feasible Sizing disetujui Ey sebagai aturan internal tetap tanpa parameter tambahan. Lihat MDR-20261231-05 di <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>. Hasil sintetis tetap terbatas pada model audit.<br /><b>PARTIALLY VERIFIED · PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>
</content>
</page>
---

## 20261231 · ChatGPT · MDR-20261231-05 · DLCA-04.1 A APPROVED · DLCA-05 — Proteksi Posisi, Basket, Account Guard & Money Management · HOLD

Source: https://app.notion.com/p/446fe767ef7a8180bc36e343b9ac6176

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a8180bc36e343b9ac6176 as of 2026-12-31T04:07:07.479Z:
<page url="https://app.notion.com/p/446fe767ef7a8180bc36e343b9ac6176">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · MDR-20261231-05 · DLCA-04.1 A APPROVED · DLCA-05 — Proteksi Posisi, Basket, Account Guard & Money Management · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · ChatGPT · Audit desain DLCA-05 · PARTIALLY VERIFIED</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b><br />Mandat Ey · Catat DLCA-04.1 A dan lanjutkan audit penyederhanaan DLCA-05. Acuan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> per MDR-20261231-05, <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> §§3–6 dan <mention url="https://app.notion.com/p/446fe767ef7a81168ceefb54e27f0ce1">20261231 · ChatGPT · DLCA-04 — Risk Engine, Position Sizing & Capital Efficiency · HOLD</mention>. Bukti keputusan tetap di MDR. MDR-20261231-06 menutup DLCA-05.1 A di tingkat desain. DLCA-05.2 A disetujui melalui MDR-20261231-07. Rincian di <mention url="https://app.notion.com/p/446fe767ef7a81f39708ec6866b579e8">20261231 · ChatGPT · MDR-20261231-06 · DLCA-05.1 A APPROVED · Grill DLCA-05.2 — Budget-First Planned Layering · HOLD</mention>.

## 1. Kesimpulan dan batas audit

<b>DLCA-04.1 A CLOSED.</b> Ey menyetujui Automatic Feasible Sizing sebelum reservasi pertama. Aturan internal tetap tanpa parameter baru. Ambil ukuran legal yang layak, pertahankan rencana utuh dan harga proteksi. FIXED\_LOT tetap sesuai profil atau tolak. Tidak ada perubahan pada ukuran rencana aktif.

<b>DLCA-05</b> mencakup proteksi posisi, basket, akun dan kaitannya dengan enam metode pengelolaan modal. Gunakan satu valuasi kerugian per porsi eksposur. Pakai hasilnya untuk menguji batas yang masing-masing memiliki mandat berbeda. Tidak perlu enam mesin sizing.

<b>Dua perkara memengaruhi perilaku.</b> Pertama, bagaimana menguji ruang risiko akun setelah seluruh posisi dan pending diperhitungkan. Kedua, apakah pengecualian LAYERING terdahulu tetap boleh menambah posisi rugi. Keduanya dipisah agar persetujuan satu keputusan tidak memperluas yang lain.

## 2. DLCA-05.1 · A APPROVED · MDR-20261231-06 · Ruang risiko akun sebelum menambah eksposur

Anggaran per peluang, cap portofolio dan RC-03 sudah berlaku. Rumus RC-03 menggunakan PnL siklus managed. Account Guard memantau equity seluruh akun. Di sumber yang diperiksa, rumus pengujian proyeksi equity seluruh akun terhadap floor sebelum entry belum setegas RC-03.

<b>Contoh pembeda dalam mata uang akun.</b> Equity 1.000, floor equity akun 950. Penurunan dari harga sekarang ke SL tertekan untuk posisi EAX 18, posisi eksternal 12, sisa pending lain 8. Semua termasuk biaya tersisa yang relevan. Ruang sebelum kandidat = 1.000 − 950 − 18 − 12 − 8 = 12. Misalkan batas RC-16 masih mengizinkan 15, lock basket lolos, 0,01 lot menambah risiko 5 dan syarat lain terpenuhi.

| Skenario | Equity stres | Keputusan yang diusulkan |
| --- | --- | --- |
| Kandidat 0,03 lot berisiko 15 | 947 | Gagal batas akun |
| Kandidat terpisah berisiko tepat 12 | 950 | Tidak ada ruang tersisa, tolak ukuran ini |
| Kandidat 0,02 lot berisiko 10 | 952 | Lolos uji ini. Tetap periksa seluruh syarat lain |
| Kandidat FIXED\_LOT 0,03 | 947 | Tolak utuh, jangan mengecilkan lot tetap |

<b>A · Disetujui.</b> Saat ada floor equity aktif yang sah, syarat tambahan risiko EAX adalah EquityStress setelah rencana > floor equity akun yang paling ketat dan sebanding. Tanpa parameter, multiplier CPPI atau persentase cushion baru. Masukkan batas ini ke DLCA-04.1. Uji juga untuk FIXED\_LOT sebagai izin atau penolakan. Jika keharusan ini telah diterapkan oleh validator, cukup satu pemeriksaan.

- EquityStress = equity aktual − penurunan tambahan seluruh posisi ke harga stres − kerugian pending lain yang masih mungkin terisi − kerugian kandidat utuh − biaya tersisa yang belum tercakup. Kerugian posisi diukur dari harga valuasi equity saat ini, minimum nol per posisi. Gunakan sisi harga keluar dan stres merugikan. Jangan hitung ulang floating yang sudah masuk equity atau mengkreditkan keuntungan masa depan.
- Contoh posisi yang sudah floating −8. Kerugian dari buka sampai SL tertekan 20, penurunan tambahan terhadap equity 12. Gunakan 12 di sini. Effective Risk OD-Q2 tetap memakai nilai terbesar sesuai mandatnya untuk cap eksposur. Keduanya tidak dijumlahkan sebagai satu kerugian.
- Hitung per porsi sekali. Ketika pending terpicu, ganti cadangan sendiri dengan penilaian terkini. Cadangan lain tetap sampai final. Partial memindahkan porsi terisi ke posisi. Timeout atau permintaan cancel belum membebaskan kapasitas. Satu pengukuran harga dan biaya untuk Dashboard dan validator.
- Gunakan hanya floor aktif yang sudah dinyatakan dalam mata uang dan basis equity yang sama. Batas harian atau eksternal berbasis balance, persentase berbeda, margin dan mandat lain wajib diuji sesuai definisinya. Jangan membandingkan floor PnL basket langsung dengan equity akun. Saat tidak ada floor equity aktif, lewati hanya pembanding tersebut. Saat floor wajib tak terbukti, tahan tambahan dan rekonsiliasi.
- Uji saat penyusunan rencana, sebelum pengiriman atau trigger dan saat kapasitas berubah. Untuk sisa rencana aktif, gunakan aturan validasi dan pembatalan yang ada. Tidak ada ukuran ulang otomatis pascareservasi. Proyeksi rendah menahan tambahan, tidak memicu likuidasi baru. Breach aktual, RC-04 dan proteksi tetap bekerja sesuai mandat. Tidak ada jaminan terhadap gap, slippage atau perpindahan floor di masa depan.

<b>B · Alternatif historis.</b> Pertahankan batas aktif tanpa menambahkan pembanding equity proyeksi eksplisit. Jika seluruh batas lain lolos, contoh berisiko 15 dapat lolos walaupun proyeksi equity 947. Ey memilih A.

## 3. DLCA-05.2 · A APPROVED · MDR-20261231-07 · LAYERING dan averaging down

MDR-27 dan RC-14 mengizinkan tambahan terencana dalam satu anggaran saat posisi pertama rugi. Referensi terbaru membatasi MM pada skenario tanpa averaging down. Kedua batas tidak identik. BUY pertama 100 lalu BUY LIMIT 98 dalam jumlah sama menghasilkan harga rata-rata 99 dan menggandakan volume jika terisi saat rugi. Membekukan anggaran tidak mengubah fakta tersebut. SELL 100 lalu SELL LIMIT 102 simetris.

<b>Pembahasan awal sebelum persetujuan 05.2 A.</b> Pisahkan larangan mengejar kerugian di luar rencana yang sudah berlaku dari larangan mutlak menambah posisi rugi. Jika pemilik memilih larangan mutlak, uji setiap tambahan pada posisi EAX searah yang masih hidup dalam simbol tersebut, termasuk trigger VIRTUAL. Bila suatu order BROKER bisa mengisi saat syarat itu tidak dapat dijamin, jangan nyatakan kompatibel hanya karena auto-cancel tersedia. Petakan kembali pasangan mode yang terdampak sebelum mengubah MDR. Pertahankan tujuh EntryMode di register sampai ada putusan. Tidak ada martingale, grid, perubahan profil atau aktivasi perdagangan melalui audit ini.

## 4. Tindakan untuk kondisi pasar dan akun

| Kondisi | Respons | Kesalahan yang dicegah |
| --- | --- | --- |
| Hard SL/TP atau trailing EAX belum terverifikasi | Tahan tambahan, pulihkan proteksi sesuai mandat dan hasil server. BUY tidak menurunkan SL, SELL tidak menaikkannya. SL nol tidak sah | Menganggap status kirim sebagai proteksi |
| Net aktual basket menyentuh floor saat lock aktif | CLOSING sesuai mandat, tangani pending dan rekonsiliasi sampai final | Menunda close karena filter entry atau menghitung siklus baru terlalu dini |
| Hanya NetStress ≤ floor + buffer | Tahan tambahan dan validasi pending sesuai RC-03. Jangan close karena proyeksi semata | Buffer menggeser ambang likuidasi |
| Hanya ruang stres akun tidak cukup | Bila A disetujui, cari ukuran awal layak atau tolak. Jangan sentuh posisi eksternal semata karena ikut dihitung | Memperluas otoritas pengelolaan |
| Harga bergerak dan risiko aktual meningkat | Tahan tambahan, jalankan guard, tanpa REDUCE otomatis per tick | Menjual berulang saat volatilitas naik |
| Fill aktual terbukti menyebabkan pelanggaran | RC-04, satu tindakan sah lalu rekonsiliasi. Jangan menutup lagi volume yang sudah ditangani oleh mandat close | Duplikasi close atau pengurangan tanpa bukti |
| Deposit, penarikan, restart, reset periode | Pisahkan arus kas dari trading. Terapkan RC-01 sekali, pulihkan basis dan floor sah, pertahankan stop dan kewenangan. Watermark periode tidak direset per basket | Menambah kapasitas dari PnL semu atau menghapus kerugian |
| Scope EAX\_ONLY, ALL, BY\_MAGIC | Guard membaca seluruh akun. Pengelolaan mengikuti adopsi terverifikasi. Basket Management Only tidak menimpa SL/TP. REDUCE eksternal belum disahkan | Mencampur pengukuran dengan izin tindakan |

<b>Continuous Trailing</b> tetap satu-satunya mode lock aktif. First Lock ≥ 0, Trail > 0, aktivasi = First Lock + Trail. Contoh 30 dan 100 memberi aktivasi 130. Peak 170 memberi floor 70. Bila buffer 5 dan Net aktual 74, tidak ada close dari lock. Saat NetStress 75, tambahan tetap ditolak. Net aktual 70 memicu CLOSING. Beberapa alasan close untuk target sama menghasilkan satu kewajiban sesuai prioritas, dengan semua sebab tetap dicatat.

## 5. Enam model MM dan manfaat tambahannya

| Metode | Penilaian DLCA-05 | Tindakan |
| --- | --- | --- |
| Fixed Fractional dan ATR | RiskCapital = min(Balance, Equity). Besaran risiko ditentukan profil. Jarak SL legal berbasis ATR memengaruhi volume | RISK\_PERCENT default atau FIXED\_LOT per order. MONEY adalah satuan mata uang aktual akun sesuai MDR-20261231-15 |
| Fractional Kelly | Rumus biner memerlukan estimasi peluang dan payoff yang dapat dipercaya. Pecahan tertentu tidak menjamin batas drawdown | Pembanding offline bila diperlukan. Tidak menetapkan Quarter atau Eighth Kelly sebagai plafon aktif |
| CPPI dan TIPP | Dalam CPPI, multiplier × cushion mengatur eksposur aset berisiko. Besaran itu tidak sama dengan uang yang hilang di SL. Floor trailing EAX sudah tersedia | Ambil manfaat pembatasan ruang riil lewat usulan 05.1. Tidak menambahkan multiplier atau rebalancing |
| Volatility Targeting | Dalam pendekatan linear, SL dua kali lebih jauh sudah membuat lot berbasis risiko kira-kira separuh. Pengali inverse vol kedua yang ikut turun separuh menghasilkan seperempat lot. Korelasi dan mata uang tetap berpengaruh | Jangan menumpuk. Uji sebagai alternatif offline hanya jika memberi perbaikan yang terukur |
| Drawdown Brake dan Recovery Ratchet | Guard dan batas proyeksi dapat menahan risiko dekat floor. Rem bertingkat memberi keputusan berbeda lebih dini dan perlu kalibrasi | Tidak mengusulkan tingkat tambahan sampai terbukti bermanfaat di luar sampel |
| Optimal f | Maksimum pertumbuhan historis bergantung pada jalur dan sampel. Tidak menetapkan toleransi risiko pemilik | Jangan masukkan ke jalur eksekusi |

Metode riset tidak otomatis menjadi keputusan desain. Bila kelak diuji, gunakan peluang identik dan simulasi portofolio utuh termasuk penolakan, biaya, gap, eksposur bersamaan, durasi recovery, drawdown, frekuensi breach dan hasil bersih per peluang. Estimasikan parameter di data pelatihan. Evaluasi ke depan tanpa memilih ulang berdasarkan holdout. G7 tetap disegel. Tidak ada klaim korelasi antar-instrumen tanpa data broker yang selaras.

### Konversi anggaran menjadi volume

- Satu konversi di validator native. Gunakan tipe BUY atau SELL sesuai arah posisi, harga masuk dan SL awal pada tick yang sah sesuai RC-10. Untuk BUY awal, SL di bawah entry. Untuk SELL awal, SL di atas entry. Validasi tanda rugi sebelum mengambil besarannya. Nilai absolut tanpa validasi arah dapat menyembunyikan SL terbalik. Bedakan posisi lama dengan SL yang sudah mengunci laba.
- Gunakan OrderCalcProfit untuk estimasi dalam mata uang akun. Pilih volume acuan yang valid untuk instrumen. Jangan mensyaratkan 1,00 lot untuk semua simbol. Hasil gagal, tidak finit, nol yang tidak dapat dijelaskan atau tanda berlawanan menahan sizing. Gunakan rasio hanya untuk perkiraan awal bila linearitas sah. Verifikasi kembali kerugian pada volume legal akhir dengan stres dan biaya yang belum tercakup satu kali. Jangan menghitung kembali komisi yang telah dibukukan.
- Gunakan batas minimum, langkah, maksimum dan volume agregat searah yang berlaku. Lakukan pembulatan turun pada kisi sah, tanpa menaikkan lot di bawah minimum. Periksa margin gabungan, otorisasi dan hasil server. OrderCalcMargin sendiri mengabaikan pending dan posisi yang sudah ada. OrderCheck tidak menjamin fill.

## 6. Bukti terukur dan batas inferensi

### 6.1. Proyeksi akun

Uji 32.256 kombinasi diskret satu kandidat. Bandingkan enumerasi volume 1–5 unit dengan batas analitik dalam satuan uang bulat. Ruang A adalah equity dikurangi floor sebelum menghitung risiko terbuka. O dan X adalah kerugian tambahan posisi internal dan eksternal, P adalah pending lain. D = A − O − X − P. H adalah cap per order yang sudah tersedia. K adalah ruang stres basket setelah buffer apabila lock aktif. Satu unit berisiko u. Kriteria n × u ≤ H, n × u \< D dan jika aktif n × u \< K. Untuk uang bulat saja, batas ketat memakai (D−1) atau (K−1) sebelum pembagian bulat. Jangan mengurangi satu unit mata uang secara universal di MT5.

| Hasil perbandingan | Jumlah |
| --- | --- |
| Sudah tidak layak dari cap atau basket | 10.656 |
| Lolos dengan ukuran sama setelah batas akun | 7.395 |
| Tetap layak dengan ukuran lebih kecil | 1.233 |
| Tidak ada ukuran sah setelah batas akun | 12.972 |
| Ketidakcocokan rumus dengan enumerasi | 0 |

Pada 336 kasus, proyeksi ukuran awal tepat menyentuh floor akun. Mengabaikan posisi eksternal memungkinkan volume berlebihan pada 2.853 kasus. Mengurangi pending dua kali menghapus setidaknya satu ukuran sah pada 1.361 kasus. Ini variasi salah yang sengaja diuji secara terpisah. Proporsi kisi tidak mengestimasi frekuensi kejadian pasar. Pembanding awal hanya menguji H dan K, tanpa asumsi bahwa EA produksi akan mengizinkannya.<br />Domain lengkap · A=\{1,3,5,8,13,21,34,55\}, O=\{0,3,7,13\}, X=\{0,5,10\}, P=\{0,2,7\}, K=\{OFF,1,4,7,13,20,32\}, H=\{1,5,10,20\}, u=\{1,2,3,5\}. Model linear, harga tetap, tanpa margin broker.

### 6.2. Continuous Trailing

43.218 lintasan sintetis empat observasi. Setiap observasi Net berasal dari \{−5,0,5,10,15,20,30\}. Gunakan First Lock=\{0,5,10\}, Trail=\{5,10,15\}, buffer=\{0,5\}. Hentikan lintasan ketika Net ≤ floor aktif. Dalam 140.112 observasi sebelum atau saat close, pembaruan floor dari peak sama dengan maksimum semua floor sah sejak aktivasi. Nol perbedaan. Ada 5.914 sentuhan persis. Menambahkan buffer ke ambang close akan mengeluarkan perintah terlalu awal pada 11.594 observasi. Hitungan observasi tidak mewakili jumlah transaksi unik. Tidak mencakup restart, perubahan cakupan atau slippage.

### 6.3. Uji sensitivitas Kelly

Sumber QuantInsti melaporkan median drawdown maksimum sekitar 93% pada 10.000 lintasan sintetis masing-masing 100 trade. Angka tersebut bukan rekam jejak EAX. Uji terpisah memakai peluang menang 60%, payoff menang 68/39 dari contoh sumber dan rugi 1. Fraksi Kelly biner sekitar 37,06%. Modal awal 1, risiko proporsional terhadap modal berjalan. Gunakan urutan hasil yang sama untuk semua fraksi. Generator uji LCG32, seed 42, x berikut = (1664525 × x + 1013904223) mod 2³². Menang jika x berikut / 2³² \< 0,60. Lanjutkan generator antarlintasan. Drawdown diukur dari peak berjalan termasuk modal awal.

| Fraksi risiko uji | Median maksimum DD | Lintasan DD ≥ 50% dari 10.000 |
| --- | --- | --- |
| 2% | 9,61% | 0 |
| 1/8 Kelly | 21,11% | 2 |
| 1/4 Kelly | 38,50% | 1.134 |
| 1/2 Kelly | 64,11% | 8.976 |
| Full Kelly | 92,83% | 10.000 |

Simulasi menggunakan dua hasil tetap tanpa biaya, perubahan regime, gap, batas portofolio atau aturan EAX. Tidak ada fraksi yang direkomendasikan untuk akun nyata dari contoh ini. Uji ini tidak mengukur edge.

## 7. Rujukan dan tindak lanjut

- [QuantInsti · Position Sizing](https://blog.quantinsti.com/position-sizing/) untuk contoh Kelly, Optimal f, CPPI dan TIPP. [Quantpedia · Introduction to CPPI](https://quantpedia.com/introduction-to-cppi-constant-proportion-portfolio-insurance/) untuk eksposur cushion dan risiko gap.
- [MQL5 · Kelly Position Sizing](https://www.mql5.com/en/articles/24147) dan [MQL5 · Building a Position Sizing Engine](https://www.mql5.com/en/articles/23583) sebagai referensi teknik. [S&P DJI · Indexing Risk Parity Strategies](https://www.spglobal.com/spdji/en/documents/research/research-indexing-risk-parity-strategies.pdf) untuk kontribusi risiko dan korelasi.
- Dokumentasi MetaQuotes · [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit), [volume dan tick](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants), [OrderCalcMargin](https://www.mql5.com/en/docs/trading/ordercalcmargin), [OrderCheck](https://www.mql5.com/en/docs/trading/ordercheck).
- DLCA-05.1 A disetujui di MDR-20261231-06, tanpa parameter tambahan. DLCA-05.2 A disetujui di MDR-20261231-07. Validasi MT5, profil broker aktual, stress margin, pemicu pending saat gap, paritas dashboard, latensi dan performa tetap NOT VERIFIED. Tidak ada perubahan repo atau tiket.<br /><b>PARTIALLY VERIFIED · PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>

## 8. Telaah ulang referensi pemilik · Tiga skenario MM

<date start="2026-12-31" /> WIB · Review tambahan atas 18 tautan. <b>Status saat telaah awal, sebelum MDR-20261231-06 · DLCA-05.1 dan DLCA-05.2 saat itu OPEN.</b> Seluruh angka berikut contoh analitik atau simulasi rujukan. Belum ada pengujian broker, biaya aktual atau bukti edge EAX. MDR-20261231-05 tidak berubah.

### 8.1. SINGLE dan portofolio

- Pertahankan satu anggaran awal dan satu konversi berdasarkan kerugian ke SL legal dalam mata uang akun. [MQL5 23583](https://www.mql5.com/en/articles/23583) mengukur dengan volume minimum tetapi NormalizeLots memakai pembulatan terdekat dan membatasi ke minimum. [MQL5 23638](https://www.mql5.com/en/articles/23638) juga memberi contoh pembulatan terdekat. Risiko 0,016 lot dengan langkah 0,01 akan membesar 25% bila dibulatkan menjadi 0,02 pada model linear. Untuk EAX, jika 0,016 batas maksimum, ambil 0,01 bila sah. Bila maksimum 0,009 dan minimum 0,01, tolak. Uji ulang harga, tanda rugi, stres dan biaya tersisa sekali melalui validator. Cek [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit).
- [Quantpedia CPPI](https://quantpedia.com/introduction-to-cppi-constant-proportion-portfolio-insurance/) menyatakan multiplier mengatur eksposur aset berisiko. Contoh cushion 50 dan M=3 memberi eksposur 150. Pergerakan buruk 40% dari eksposur itu menghasilkan rugi 60 sebelum biaya. Menggunakan 150 sebagai anggaran kerugian ke SL keliru. Pertahankan 05.1 A sebagai usulan pembatas kerugian tambahan dari equity saat ini. Batas itu tidak mereplikasi rebalancing CPPI/TIPP. EquityStress diuji ulang terhadap floor yang berlaku. Kenaikan floor atau gap sesudah submit tetap mungkin.
- [MQL5 24147](https://www.mql5.com/en/articles/24147) dan [QuantInsti](https://blog.quantinsti.com/position-sizing/) menunjukkan sensitivitas terhadap estimasi. Pada W=60% dan R=1,74, seperempat Kelly ≈9,25%. Jika anggaran contoh sudah 1%, plafon ini tidak berpengaruh. Jika hanya memakai Quarter-Kelly, risikonya bisa jauh lebih besar dari cap. Angka 93% dan 10% adalah median drawdown maksimum pada contoh simulasi. Lihat uji terpisah §6.3. Belum ada distribusi return bersih EAX yang mendukung plafon Kelly.
- [AlgoAdvantage](https://algoadvantage.substack.com/p/introduction-to-position-sizing-for), [ulasan 7 Circles](https://the7circles.uk/systematic-trading-4-volatility-targeting-and-position-sizing/) dan [pysystemtrade](https://github.com/pst-group/pysystemtrade) membahas alokasi portofolio. [defaults.yaml](https://github.com/pst-group/pysystemtrade/blob/develop/sysdata/config/defaults.yaml) pada blob c19078e4546814a5c03a8af41d3ca4b52343470e memuat dm\_max 2,5, buffer\_method forecast, buffer\_size 0,10 dan instrument\_div\_multiplier 1,0. Batas estimator tidak berarti setiap lot dikali 2,5. Buffer mengikuti metode strategi. Jangan menerapkannya ke close, REDUCE, perubahan SL atau pemeriksaan risiko. XAUUSD dan XAGUSD dapat diuji dengan cluster logam yang sudah tersedia. Korelasi empiris dan struktur optimal belum ditetapkan.

### 8.2. PYRAMIDING saat profit

<b>Perbedaan penyebut.</b> Uraian [MQL5 23448](https://www.mql5.com/en/articles/23448) memakai satu N, sedangkan CalcUnitLots membagi anggaran dengan dua kali nilai N untuk stop 2N. [Original Turtle Rules](https://www.newtraderu.com/wp-content/uploads/2013/06/turtlerules.pdf) membedakan volatilitas 1% per N dari risiko 2% ke stop 2N. Misal anggaran 100, nilai satu N untuk satu lot 50, stop 2N. Membagi 100 dengan 50 memberi 2 lot dan risiko 200. Membagi dengan kerugian 100 per lot memberi 1 lot sebelum stres, biaya dan pembulatan.

<b>Uji pembantah.</b> BUY, N=2, tambah tiap 0,5N, stop bersama 2N di bawah entry terakhir. Tiap unit volume bergerak satu unit uang per poin. Semua stop diasumsikan sudah berhasil diubah. Tanpa biaya. Ukuran pertama sama untuk mengisolasi dampak tambahan. Ini contoh pembanding, bukan jalur entry yang diizinkan RC-12/13.

| Harga terbaru | Stop bersama | Rugi sejak buka, unit sama | Turun dari equity kini, unit sama | Turun dari equity kini, 1 / 0,75 / 0,50 / 0,25 |
| --- | --- | --- | --- | --- |
| 100 | 96 | 4 | 4 | 4 |
| 101 | 97 | 7 | 8 | 7 |
| 102 | 98 | 9 | 12 | 9 |
| 103 | 99 | 10 | 16 | 10 |

Pada 103, empat unit sama mencatat floating +6. Stop 99 memberi net −10. Penurunan dari equity adalah 16. Stop 99 masih di bawah entry awal 100. Pengecilan lot saja juga tidak menjamin risiko turun. [MQL5 22187](https://www.mql5.com/en/articles/22187) mensyaratkan kemajuan stop memadai dan modifikasi berhasil. Jangan mengkreditkan perbaikan SL sebelum bukti server. Selalu pertahankan SL individual yang lebih kuat. Bila proteksi atau episode Directional baru tidak sah, jarak 0,5N tidak memberi hak tambahan. Untuk SELL berlaku simetri. [MQL5 22277](https://www.mql5.com/en/articles/22277) berguna untuk membedakan state internal dan data server. Rekonsiliasi tetap wajib sebelum memulihkan hak.

[TraderFaculty](https://www.traderfaculty.com/guides/turtle-trading-strategy) dan [Bitsgap](https://bitsgap.com/academy/strategies/turtle-trading) merangkum batas Turtle. Naskah asli memuat 4/6/10 dan 12 unit untuk satu arah. Pengurangan modal nosional contoh terjadi pada penurunan kumulatif 10% kemudian 18% dari basis awal. Angka tersebut belum tervalidasi untuk EAX. Tidak ada dasar menambah opsi batas unit, pemotongan modal virtual, atau trail gabungan wajib.

### 8.3. LAYERING saat harga melawan posisi

<b>Uji anggaran sama.</b> Harga BUY 100,99,98,97. Porsi masing-masing diskalakan agar kerugian di harga exit 96 tepat 100. Rumus skala = 100 / Σ bobot × jarak masing-masing ke 96, dengan seluruh jumlah sebagai penyebut. Asumsi harga linear, semua order terisi, volume kontinu, tanpa biaya. Angka positif di kolom rugi menunjukkan besarnya kerugian. Ini pembanding hipotetis empat lapis, di luar matriks order EAX yang aktif.

| Bobot | Harga rata-rata | Total volume | PnL bila kembali 99 | Rugi bila exit 95 |
| --- | --- | --- | --- | --- |
| SINGLE di 100 | 100,00 | 25,00 | −25,00 | 125,00 |
| 1/1/1/1 | 98,50 | 40,00 | +20,00 | 140,00 |
| 1/2/3/4 | 98,00 | 50,00 | +50,00 | 150,00 |
| Geometris 1,3× | 98,18 | 45,91 | +37,72 | 145,91 |
| 1/2/4/8 | 97,73 | 57,69 | +73,08 | 157,69 |

Dalam contoh ini, linear lebih tahan gap dibanding penggandaan, tetapi kalah dari bobot sama dan 1,3×. Setiap satu poin tambahan melewati stop menambah kerugian sebesar total volume. Uji kedua memakai jarak 1 / 1,35 / 1,70 ATR, ATR=1, harga 100 / 99 / 97,65 / 95,95, stop 94, exit 93 dan anggaran sama 100. Rugi berturut-turut 116,67 / 124,10 / 128,78 / 126,96 / 132,47. Grid melebar mengubah ukuran dan lintasan pengisian, tetap menyisakan risiko gap. Perbandingan ini tidak mengukur probabilitas fill, pemulihan, leverage riil maupun expectancy.

[Studi XUL10](https://www.researchgate.net/publication/399524561_COMPARATIVE_PRODUCTIVITY_ANALYSIS_OF_MARTINGALE_AND_LINEAR_AVERAGING_STRATEGIES_IN_LOCO_LONDON_GOLD_ROLLING_CONTRACTS_XUL10_WITHIN_INDONESIA'S_ALTERNATIVE_TRADING_SYSTEM) menggunakan modal awal USD 200.000, data XAU/USD TradingView pada sebagian 2024 dan semester pertama 2025, target 30/40/50 poin serta dua akun pembanding. Temuan ketahanan linear bersifat relatif terhadap martingale pada rancangan tersebut. Modal awal sama tidak membuktikan kerugian stres tiap strategi sama. [MQL5 8390](https://www.mql5.com/en/articles/8390), [MQL5 18038](https://www.mql5.com/en/articles/18038), [MQL5 22677](https://www.mql5.com/en/articles/22677) dan [Discipline AI](https://www.disciplineaiapp.com/blog/martingale-strategy-risk) membantu menelusuri akumulasi eksposur dan siklus yang gagal selesai. Tidak ada validasi di sini untuk risiko 3–5%, pengali 1,2–1,4 atau 4–5 layer sebagai default EAX.

### 8.4. Dampak pada keputusan terbuka

- <b>05.1</b> · Rekomendasi A tetap relevan. Gunakan satu proyeksi kerugian tambahan seluruh akun dan pembanding basket terpisah. Hindari menumpuk multiplier atau menjadikan harga pemicu Basket SL sebagai jaminan harga fill. Pertahankan hard SL/TP broker per posisi EAX.
- <b>05.2</b> · Satu anggaran tetap membatasi rencana, tetapi tidak menghapus sifat averaging down jika pembelian berikutnya menambah posisi yang rugi. Contoh BUY 100 dan LIMIT 98. Bedakan persetujuan rencana saat harga masih 100 dengan syarat saat order kedua benar-benar bisa terisi. Pending broker dapat terisi sebelum pembatalan terkonfirmasi. Jika larangan mutlak diperlukan, pembatasan kompatibilitas harus dibahas tersendiri. R1 hanya memberi izin dan tak dapat menggantikan arah PIN.
- Bila riset kelak diizinkan, bandingkan SINGLE, PYRAMIDING terlindungi dan LAYERING terencana pada peluang serta anggaran stres yang sama. Sertakan tidak terisi, partial, seluruh siklus terbuka di akhir data, gap dan biaya. Ukur PnL bersih per peluang, kerugian ekor, drawdown, waktu pemulihan dan pelanggaran floor. Uji tiap perubahan satu per satu di data pengembangan. Tidak membuka G7.

<b>TELAAH HISTORIS · Status terkini 05.1 dan 05.2 A APPROVED · PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>
</content>
</page>
---

## 20261231 · ChatGPT · MDR-20261231-06 · DLCA-05.1 A APPROVED · Grill DLCA-05.2 — Budget-First Planned Layering · HOLD

Source: https://app.notion.com/p/446fe767ef7a81f39708ec6866b579e8

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81f39708ec6866b579e8 as of 2026-12-30T22:58:28.171Z:
<page url="https://app.notion.com/p/446fe767ef7a81f39708ec6866b579e8">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · MDR-20261231-06 · DLCA-05.1 A APPROVED · Grill DLCA-05.2 — Budget-First Planned Layering · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · ChatGPT · DLCA-05.1 A CLOSED · DLCA-05.2 A APPROVED · MDR-20261231-07</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b><br />Ey menyetujui Integrated Headroom Protection tanpa parameter tambahan. Keputusan resmi di <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> MDR-20261231-06. Telaah sebelumnya <mention url="https://app.notion.com/p/446fe767ef7a8180bc36e343b9ac6176">20261231 · ChatGPT · MDR-20261231-05 · DLCA-04.1 A APPROVED · DLCA-05 — Proteksi Posisi, Basket, Account Guard & Money Management · HOLD</mention> §§2–3 dan 8.4. Ey menyetujui opsi A beserta 05.2.1–05.2.4 sebagai aturan internal tetap tanpa parameter tambahan.

## 1. Pertanyaan pemilik

<b>Jika posisi pertama sedang rugi dan semua syarat lain lolos, bolehkah EAX menjalankan tambahan searah yang sudah dicadangkan dalam rencana asal?</b>

| Pilihan | Tindakan ketika BUY 100 turun ke BUY LIMIT 98 | Dampak |
| --- | --- | --- |
| A · Budget-First Planned Layering · APPROVED | Pertahankan hak order 98 yang sah. Tidak ada hak membuat order baru saat rugi. | Memperjelas pengecualian MDR-27 yang sudah ada. Risiko tetap dibatasi. Bila terisi, secara ekonomi ini averaging down terencana. |
| B · Larang tambahan saat rugi | Tolak tambahan dalam contoh. Jangan membiarkan pending yang dapat melewati larangan. | Mengubah MDR-27. Perlu membatasi kombinasi dan jenis pending yang tidak dapat menjamin syarat. |

Tidak ada sakelar baru. Pemilik memilih A. Opsi ini diprioritaskan karena menjaga fungsi rencana terpisah dari PYRAMIDING dengan satu anggaran bersama. B tetap sebagai alternatif historis. Menamai strategi sebagai rencana tidak menghapus sifat ekonominya.

## 2. Cakupan opsi A · 05.2.1–05.2.4

1. <b>Satu rencana.</b> Satu peluang sah menghasilkan rencana sebelum submit pertama. MARKET\_LIMIT, MARKET\_STOP dan LIMIT\_STOP masing-masing dua order. ALL operasional maksimal tiga order, satu per metode. Hitung seluruh order yang bisa terisi bersama. Wajib cukup slot per simbol, cluster aktif dan portofolio. Default SINGLE MARKET satu posisi tetap. Jangan mengurangi jumlah order untuk meloloskan satu slot.
2. <b>Satu anggaran.</b> Tentukan harga, volume, SL/TP, expiry dan risiko setiap order sebelum reservasi. RC-16 dan DLCA-04.1 berlaku. Reservasi sekali untuk keseluruhan. Dilarang menaikkan anggaran, memperbesar volume karena rugi, memperlebar SL, menambah level, memindah harga, membagi ulang sisa anggaran atau membuat pengganti. Tidak ada grid berulang, martingale atau recovery order. FIXED\_LOT tetap per order dan wajib lulus gabungan.
3. <b>Kerugian tidak memicu order.</b> Hanya order asli yang belum selesai yang boleh menambah eksposur. Pengecualian terhadap syarat profit berlaku khusus pada rencana LAYERING yang sama. Hard SL/TP, trailing dan proteksi terverifikasi tetap wajib. PYRAMIDING tetap memerlukan episode baru, semua acuan searah terkait profit neto positif dan terproteksi sesuai RC-12/13. Izin R1 sendiri tidak memberi arah. Ikuti RC-14 untuk CROSS, termasuk NONE normal setelah pemicu sah.
4. <b>Periksa kapasitas setiap kali relevan.</b> Sebelum aksi yang dikuasai EA serta ketika eksposur, harga, floor atau izin berubah, validasi ulang sisa utuh. Gunakan risiko baru sebagai pengganti cadangan porsi yang sama. Periksa RC-16, margin, NetStress basket, EquityStress akun dan seluruh veto. Bila gagal, hentikan tambahan dan batalkan sisa terkait sesuai RC-14. Jangan mengecilkan ulang rencana aktif atau menutup posisi hanya karena proyeksi gagal. Siklus dan penutupan tetap mengikuti mandat sebelumnya.

## 3. Apa yang dapat dikendalikan EAX

- Bila rencana memuat MARKET, tunggu fill positif terbukti, sisa MARKET final, proteksi terverifikasi dan semua gate kembali lulus sebelum mengaktifkan pending. Requote final nol fill mengakhiri kesempatan. LIMIT\_STOP tidak menunggu MARKET. Urutan fill tidak ditentukan oleh nama metode. Jangan anggap dua order saling membatalkan otomatis.
- VIRTUAL default. EA dapat menolak pengiriman saat trigger. Harga eksekusi akhir tetap bergantung pada server. Untuk BROKER, periksa sebelum penempatan, awasi dan kirim cancel saat syarat hilang. Tidak ada janji bahwa cancel mendahului fill. Jika opsi B dipilih, cegah sejak awal konfigurasi yang tidak dapat menegakkan batas pilihan pemilik. Tidak mengalihkan metode otomatis.
- Partial saja membatalkan sisa volume order itu. Sisa saudara mengikuti validasi rencana. Expiry menang atas trigger dan membatalkan seluruh sisa peluang yang sama. Tunggu sinyal baru. Cancel diminta atau timeout belum membebaskan cadangan. Rekonsiliasi hasil ambigu tanpa kirim ulang. Late fill mengikuti OD-03.2, RC-04 dan mandat close yang berlaku.
- Sumber resmi [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction) dan [OrderSend](https://www.mql5.com/en/docs/trading/ordersend). Urutan pemberitahuan tidak dijamin. Sukses pengiriman sendiri belum membuktikan fill.

## 4. Contoh batas uang dan equity

Asumsi sintetis dalam unit uang akun. Dua order dengan volume yang sama bernilai 5 per poin per order. Anggaran risiko 40. BUY 100 dengan SL 96 dan BUY LIMIT 98 dengan SL 94. Kedua order masing-masing berisiko 20 dari harga buka. Asumsikan SL legal, pending VIRTUAL, tidak ada spread, gap, biaya tambahan atau posisi lain, serta slot dan gate lain lolos. Floor equity 955 dan equity awal 1.000.

| Tahap | Equity | Kerugian tambahan posisi | Risiko order tersisa | EquityStress |
| --- | --- | --- | --- | --- |
| Sebelum submit rencana | 1.000 | 0 | 40 | 960 |
| BUY 100 terisi, harga 98 | 990 | 10 | 20 | 960 |
| Dua dari lima unit kedua terisi di 98, cancel sisa belum final | 990 | 10 + 8 | 12 | 960 |
| Sisa batal final tanpa fill lain | 990 | 10 + 8 | 0 | 972 |

Pada 98, floating −10 sudah masuk equity. Kurangi hanya 10 lagi untuk perjalanan ke SL 96. Jika order kedua terisi penuh di 98, rata-rata menjadi 99 dan sensitivitas per poin naik dari 5 ke 10. Bila floor naik menjadi 960 sebelum trigger, kesamaan gagal. Bila ada penurunan tambahan dari eksposur eksternal 6, proyeksi 954 juga gagal. Untuk SELL gunakan 100, 102 dan SL masing-masing 104, 106. Anggaran 40 adalah batas model pada harga asumsi. Gap dan slippage dapat menghasilkan kerugian lebih besar.

## 5. Pemeriksaan silang sintetis

10.530 kombinasi BUY/SELL. Volume v dari 1 sampai 10 unit setiap order, nilai satu per poin per unit. Harga pertama 100, kedua bergerak merugikan 1, 2 atau 3 poin. Stop individual 4 poin dari masing-masing harga buka. Volume kedua yang terisi f dari 0 sampai v, sisa belum final. Biaya tersisa total 0, 1 atau 2. Floor dari \{915, 920, 939, 950, 955, 960, 975, 990, 995\}. Gunakan equity awal 1.000 dan valuasi saat harga kedua. Ini uji identitas perhitungan termasuk keadaan yang seharusnya tidak lolos entry.

- Hasil proyeksi dari equity terkini, kedua posisi dan sisa pending cocok dengan 1.000 − 8v − biaya pada seluruh kombinasi. Nol selisih. 180 kasus tepat di floor gagal. 3.966 kasus melewati pembanding akun.
- Simulasi kesalahan terpisah menghasilkan 1.188 penolakan keliru jika reservasi terisi ikut dihitung lagi, serta 1.560 kelulusan keliru jika sisa yang masih dapat terisi dilepas terlalu dini.
- Batas uji hanya identitas aritmetika dan perbandingan. Tanpa klaim probabilitas pasar, kelayakan margin, realisasi harga broker, paritas MT5 atau keuntungan. Tidak ada pengujian terminal atau perubahan repo.

<b>DLCA-05.2 CLOSED · A APPROVED.</b> MDR-20261231-07 · Keputusan desain saja.
</content>
</page>
---

## 20261231 · ChatGPT · MDR-20261231-07 · DLCA-05.2 A APPROVED · DLCA-06 — Recovery, Trading Authority & Emergency Stop · HOLD

Source: https://app.notion.com/p/446fe767ef7a81e48018e234a05fa410

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81e48018e234a05fa410 as of 2026-12-30T23:04:54.367Z:
<page url="https://app.notion.com/p/446fe767ef7a81e48018e234a05fa410">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · ChatGPT · MDR-20261231-07 · DLCA-05.2 A APPROVED · DLCA-06 — Recovery, Trading Authority & Emergency Stop · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · ChatGPT · DLCA-06 · PARTIALLY VERIFIED</b><br /><b>PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>

Ey mengesahkan DLCA-05.2 A beserta 05.2.1–05.2.4 di MDR-20261231-07. Satu rencana, satu anggaran. Hanya sisa order asli yang masih sah dapat terisi ketika posisi rugi. Tidak ada order pemulihan. Bukti di <mention url="https://app.notion.com/p/446fe767ef7a81f39708ec6866b579e8">20261231 · ChatGPT · MDR-20261231-06 · DLCA-05.1 A APPROVED · Grill DLCA-05.2 — Budget-First Planned Layering · HOLD</mention>. Keputusan otoritatif di <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>. Audit berikut memakai §6 <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> tentang recovery dan kontrol manual, termasuk pengaruhnya pada rencana LAYERING.

## 1. DLCA-06.1 · A APPROVED · MDR-20261231-08 · Transaksi baru selama Emergency Stop

<b>Contoh.</b> Cakupan ALL telah diotorisasi. Pukul 10.00 operator mengaktifkan Emergency Stop. Pukul 10.01 semua target lama selesai. Pukul 10.02 operator membuka posisi manual dari ponsel. Identitas, urutan, mandat dan asal transaksi terbukti. STOP belum direset. Posisi ini independen dari order lama.

RC-05 menentukan cakupan. AD-01 mengadopsi otomatis transaksi baru yang cocok. OD-Q12 dan RC-18 mempertahankan kunci STOP. Ey menyetujui Continuous Emergency Protection beserta 06.1.1–06.1.4 sebagai aturan internal tetap tanpa parameter tambahan. Lihat MDR-20261231-08 di <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>. Perbedaannya bisa menghasilkan order penutupan posisi manual.

| Pilihan | Hasil pada 10.02 | Konsekuensi |
| --- | --- | --- |
| <b>A · Mandat berlanjut selama STOP aktif · APPROVED</b> | Tutup posisi baru yang terbukti masuk cakupan STOP. Batalkan pending baru yang masuk cakupan. | Mencegah eksposur managed tumbuh kembali setelah akun sempat flat. Bila sumber lain terus membuka transaksi, biaya dapat berulang. |
| B · Target saat STOP ditekan · historis | Biarkan posisi baru tetap dikelola dengan proteksi normal, kecuali ada mandat close lain. | Kunci menahan entry EAX, tetapi akun masih bisa memiliki posisi baru dalam cakupan selama STOP aktif. |

<b>Batas perbedaan.</b> Kedua opsi tetap menyelesaikan kewajiban lama dan late fill terkait. Keduanya menolak entry EAX selama STOP. CLOSE ALL biasa tidak diubah menjadi STOP. Keputusan A menegaskan perlakuan terhadap transaksi baru yang independen.

### Keputusan A · 06.1.1–06.1.4 · APPROVED

1. Selama STOP terbukti aktif, terapkan mandat pada target baru yang sudah terverifikasi dan sah diadopsi dalam cakupan yang diotorisasi. EAX\_ONLY tidak menyentuh manual atau EA lain. BY\_MAGIC hanya sesuai pilihan efektif termasuk MANUAL bila dipilih. ALL mencakup manual dan EA lain. Magic nol saja tidak cukup. Tidak menambah parameter atau memperluas mandat akibat restart.
2. Pending yang masih aktif diminta batal. Posisi terbuka ditutup sesuai wewenang. Jika pasar tutup, simpan kewajiban untuk dilanjutkan saat memungkinkan. Jika hasil ambigu, cocokkan identitas dan volume terlebih dahulu. Tidak ada close ganda untuk target sama. Jangan membatalkan SL/TP posisi sebagai pending entry.
3. Pisahkan saat kejadian dari saat notifikasi. Order yang terkena mandat selama STOP tetap harus diselesaikan bila kemudian terisi atau baru teridentifikasi sesudah reset. Target independen yang terbukti lahir setelah reset sah tidak ditutup karena STOP lama. Jika urutan, identitas atau wewenang tidak terbukti, karantina target terkait, tahan entry dan rekonsiliasi. Jangan menebak urutan.
4. Reset manual sah melepaskan kunci, tidak menghapus kewajiban lama dan tidak menyalakan AUTO dengan sendirinya. Tampilkan status STOP, cakupan dan alasan tindakan lewat panel yang ada. Peringatkan jika sumber eksternal terus membuka transaksi. EAX tidak dapat menghentikan EA lain atau mencegah order dikirim dari ponsel. Biaya dapat berulang apabila sumber eksternal terus membuka posisi.

## 2. Penyederhanaan recovery berdasarkan aturan aktif

<b>Satu jalur rekonsiliasi.</b> Periksa identitas dan hak → cocokkan fakta broker → tuntaskan kewajiban sah → periksa kelayakan tambahan risiko. Jangan menunggu seluruh sistem sehat untuk melanjutkan proteksi yang sudah terotorisasi. Pisahkan hak entry, hak menutup target tertentu dan kepastian hasil permintaan.

| Keadaan | Tindakan minimum |
| --- | --- |
| Akun atau server berbeda | DISARMED. Jangan jalankan mandat akun lama pada akun baru. |
| Otorisasi terbaru belum terbukti | Tahan entry. Salinan AUTO lama tidak memberi izin. Jangan menciptakan mandat likuidasi dari ketidakpastian. |
| STOP terbukti, profil ditolak atau data basket rusak | Pertahankan STOP. Lanjutkan cancel dan close pada target dengan mandat sah. Karantina target ambigu. |
| Gangguan sementara atau satu checkpoint rusak | Coba sumber sah lainnya dan rekonsiliasi. Bila pemulihan belum lengkap, fallback PROTECTION sesuai hak. Jangan close semata karena disconnect. |
| Fallback PROTECTION | AUTO\_CANCEL OD-02.2 untuk sisa pending entry EAX yang terverifikasi. Nonaktifkan VIRTUAL. Jangan membatalkan order eksternal hanya karena fallback. Mandat STOP atau close terpisah tetap berlaku. |
| Bukti proteksi basket wajib terbukti hilang permanen | OD-Q6, CLOSING sesuai mandat atas target sah. Jangan memutuskan permanen hanya berdasarkan durasi offline. Jangan mereset floor akun. |
| Statistik saja hilang | RC-20, tandai cakupan metrik terdampak. Jangan menghambat operasi karena grafik yang hilang. |
| Restart bersih, tanpa fallback | Validasi ulang pending asli, harga, volume, waktu, generasi, proteksi, anggaran dan izin. Jangan mengejar trigger yang lewat atau mengirim ulang permintaan ambigu. |
| Rekonsiliasi tuntas | Pulihkan otomatis paling tinggi hak sebelumnya jika sah. PAUSED, HALT, PROTECTION eksplisit dan STOP dipertahankan sampai syarat masing-masing terpenuhi. Tidak ada arming manual rutin untuk AUTO\_RESUME yang sah. |

Tidak perlu mesin recovery baru per simbol atau jalur keputusan khusus tampilan. Pertahankan tiga kelompok bukti RC-18.3 yang dapat dipulihkan terpisah, yaitu otorisasi, Account Guard dan basket. Pulihkan peak dan floor yang terbukti untuk siklus yang sama. Jangan mengarang peak offline. Perubahan statistik tidak mengubah kewenangan. Identitas posisi stabil dipadankan dengan ticket terbaru sebelum tindakan.

## 3. Uji kritis LAYERING setelah restart

<b>Kasus MARKET\_LIMIT.</b> MARKET sudah terisi dan terlindungi. LIMIT sejumlah 10 unit sedang dibatalkan. Setelah restart ada laporan final order dengan 4 unit dibatalkan, dua deal berbeda sebesar 4 dan 2, serta satu laporan ulang deal 4. Hasil yang konsisten adalah 6 terisi dan 4 batal. Pertahankan reservasi yang belum jelas hingga bukti cocok. Ambil risiko aktual setiap fill sekali dan verifikasi proteksi segera. Jangan menunggu finalitas seluruh order untuk menjaga posisi yang sudah ada.

- Bila pemicu hanya veto entry, ikuti OD-03.2 dan RC-04. Lindungi volume terisi. Jangan membuka pengganti.
- Bila target terkena STOP, CLOSE ALL atau basket CLOSING, pertahankan kewajiban close hingga sisa posisi benar-benar selesai. Perbarui volume aktual satu target setelah rekonsiliasi. Satu kewajiban dapat memerlukan lebih dari satu tindakan bila ada fill tambahan. Jangan mengirim permintaan kedua saat hasil pertama belum jelas.
- Saat hasil MARKET belum pasti, jangan mulai order saudara. Bila hasil kemudian sah, lanjutkan RC-14 hanya jika rencana belum berakhir atau dibatalkan dan seluruh gate masih lulus. Fallback yang sudah membatalkan sisa rencana, expiry, veto atau STOP tidak dapat dipulihkan menjadi entry oleh AUTO\_RESUME.
- Revalidasi RC-16, NetStress dan EquityStress memakai snapshot terkini. Reservasi yang berpindah ke posisi tidak dihitung ganda. Restart tidak memulai siklus kedua, mengubah basis, menambah order atau mengatur ulang expiry.

## 4. Bukti uji sintetis

<b>Urutan notifikasi.</b> Model menggunakan enam masukan D1, D1 duplikat, D2, laporan final, reset manual sah dan salinan AUTO lama. STOP dan kewajiban lama sudah tercatat sebelum uji. Dua deal milik satu posisi. Ada 360 urutan unik dan tujuh titik pemuatan ulang salinan data utuh pada setiap urutan. Model tidak menerima konfirmasi close posisi.

| Hasil | Jumlah |
| --- | --- |
| Urutan × titik pemulihan | 2.520 |
| Laporan final muncul sebelum kedua deal unik lengkap | 1.470 |
| Selisih volume atau finalitas terhadap pembanding tiap tahap | 0 |
| Jalur yang kehilangan kewajiban sebelum close terkonfirmasi | 0 |
| Salah hitung jika D1 duplikat dijumlahkan sebagai fill baru | 2.520 |

Uji ini memeriksa deduplikasi dan konsistensi satu kewajiban. Reset di sini tidak membuktikan hak entry. Salinan AUTO lama diabaikan sesuai desain. Pemuatan ulang data utuh tidak menguji penyimpanan atomik, checkpoint rusak atau perilaku server.

<b>Cakupan STOP.</b> 1.728 kombinasi sintetis. Tiga scope, tiga asal eksternal (manual, EA dengan Magic terpilih, EA di luar daftar), tiga kelompok target (kewajiban lama, late fill terkait, independen baru), enam status biner (akun cocok, identitas dan mandat terbukti, STOP aktif, pending atau posisi, profil sah, data basket sehat). BY\_MAGIC pada uji ini hanya memilih Magic EA terkait. Untuk target baru, status STOP dinilai saat kejadian. Asumsi tidak ada mandat lain.

- Opsi A dan B berbeda pada 32 kombinasi, seluruhnya transaksi independen baru dalam cakupan saat STOP aktif dan bukti lengkap. Tidak ada aksi pada identitas yang tidak terbukti dalam model.
- Jika semua tindakan menunggu profil dan basket sama-sama sehat, 120 kewajiban pada model A terlewat. Jika semua order eksternal ditindak hanya karena STOP aktif tanpa memeriksa scope, 120 target di luar mandat berisiko ikut disentuh. Angka adalah hitungan kisi, bukan peluang kejadian pasar.

## 5. Bukti dan status

Notion · <mention url="https://app.notion.com/p/446fe767ef7a81e6a849cc914b790a72">20261230 · ChatGPT · Grill 05 revisi · Management Scope & Custom Balance · OPEN</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81a4b414ffeb25df436b">20261230 · ChatGPT · MDR-46 · Hybrid Management · Adopsi & RC-16 OPEN</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81528254f35e3c722474">20261230 · ChatGPT · MDR-55 RC-17 APPROVED · Grill RC-18 OPEN · Reload dan Emergency Stop</mention>. Keputusan terbaru di MDR mengendalikan rujukan historis.<br />MetaQuotes · [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction) menjelaskan urutan pemberitahuan yang tidak dijamin. [OrderSend](https://www.mql5.com/en/docs/trading/ordersend) membedakan penerimaan permintaan dan eksekusi. [HistorySelect](https://www.mql5.com/en/docs/trading/historyselect) serta [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties) menjadi rujukan pencocokan riwayat dan identitas.<br />Masih NOT VERIFIED · MT5, transaksi riil, restart VPS, persistensi saat crash, validasi ticket di broker, otorisasi lintas instans, urutan eksekusi aktual dan latensi. Tidak ada tindakan di repo, tiket, terminal atau trading.<br /><b>DLCA-06.1 CLOSED · PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED</b>
</content>
</page>