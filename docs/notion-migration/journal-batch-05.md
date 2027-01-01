# Historical journal snapshots — batch 05

Raw source markup. Attachment references only. No authority change.

## 20261230 · ChatGPT · MDR-43 · RC-02 Hybrid & Watermark · Grill RC-03 OPEN

Source: https://app.notion.com/p/446fe767ef7a81f88d6fda8f9d4e30d7

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81f88d6fda8f9d4e30d7 as of 2026-12-30T10:07:44.540Z:
<page url="https://app.notion.com/p/446fe767ef7a81f88d6fda8f9d4e30d7">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-43 · RC-02 Hybrid & Watermark · Grill RC-03 OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-43 · RC-02 APPROVED C — Hybrid · RC-03 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · 02.1–02.5 tetap tanpa parameter baru. Watermark Daily/Weekly mengikuti periode perdagangan broker dan melintasi pergantian basket. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Uji penerimaan RC-02 dan watermark

- Flat alami dan pending sah satu peluang → pertahankan siklus. Bila risiko tidak memadai, batalkan dan tunggu hasil final. Pending independen tanpa fill tidak menahan pengarsipan. Jika CLOSING sudah terpicu, jalankan mandat close terlebih dahulu.
- Contoh sintetis equity. Hari 1, basket pertama 1.000 → 1.080 → 1.040, basket berikutnya 980 → 1.020. Low/high harian 980/1.080. Hari 2, 1.050 → 1.090 → 1.010, low/high 1.010/1.090. Minggu berjalan 980/1.090. Tidak menginisialisasi ekstrem dengan nol. Arsipkan ekstrem dan waktu observasi. Jangan menyalin ekstrem kemarin ke hari baru.
- Penjabaran analitik yang diusulkan. Pisahkan level equity aktual dari hasil trading periode yang disesuaikan arus kas. Untuk akun, hasil periode(t) = Equity(t) − Equity(acuan awal periode) − arus kas eksternal neto sejak acuan, menggunakan klasifikasi kas yang sama dan cutoff konsisten. Untuk managed gunakan realized net periode + perubahan floating net sejak acuan. Jangan merangkai angka profit basket yang kembali nol. Arsipkan high/low seri masing-masing. Weekly dihitung pada basis minggu, jangan ambil maksimum return yang di-reset setiap hari.
- Per simbol gunakan sesi broker termasuk lintas malam. Untuk akun multisymbol dengan jam berbeda, usulan satu kalender hari perdagangan broker dengan rentang dari sesi pertama hingga akhir sesi terakhir instrumen dalam cakupan tetap, independen dari filter UI. Jeda teknis, pause dan restart tidak memotong periode. Cakupan tidak lengkap → PARTIAL, tanpa interpolasi. Hari libur tanpa observasi bukan nol. Jadwal harian Account Guard tetap terpisah.

## Final Owner Grill 03 · NetStress · PROPOSED

1. 03.1 · Satu snapshot dan mata uang akun. NS = realized net siklus + total PnL stress pada sisa posisi dari harga buka − risiko reservasi lain − risiko rencana kandidat. Masukkan swap bertanda dan biaya tersisa tepat sekali di komponen terkait. Tanpa arus kas eksternal. Valuasi instrumen sesuai kontrak. BUY gunakan harga lebih rendah antara Bid dan SL dikurangi slip stress, SELL harga lebih tinggi antara Ask dan SL ditambah slip stress. SL tidak sah atau input tidak terbukti → tahan risiko baru, jalankan proteksi.
2. 03.2 · Setiap porsi volume dihitung tepat sekali. Saat trigger ganti porsi reservasi sendiri dengan risiko kandidat yang dinilai ulang. Partial fill hanya memindahkan volume terisi ke posisi aktual. Sisa belum final tetap dicadangkan. Hitung semua kewajiban managed unik yang bisa menambah risiko siklus, termasuk pending independen yang bisa terisi saat siklus aktif. Ini tidak mengubah keanggotaan siklus RC-02.
3. 03.3 · Saat lock aktif, tambahan perlu AllowEntryOnLock ON, NS > ActiveFloor + LockRiskBuffer dan seluruh gate lain lolos. Kesamaan ditolak. Uji pada penempatan, trigger, perubahan eksposur dan kenaikan floor. Pending yang melanggar ditangani sesuai mandat pembatalan dan rekonsiliasi. Net aktual ≤ floor memicu CLOSING. NS rendah saja tidak memicu basket close. Effective Risk OD-Q2 dan Account Guard tetap independen.
4. 03.4 · Capital Feasibility, validator dan alasan Dashboard memakai perhitungan sama. Tidak ada parameter baru. Nilai slip, presisi broker dan gap tetap perlu bukti. Tidak ada jaminan harga fill.

## Bukti hitung ulang

- Realized 220, floating −20, PnL dari buka di SL −40, pending lain 15, kandidat 10. NS = 220−40−15−10 = 155. Cek silang 200−20−15−10 = 155. Floor 150 + buffer 10 = 160. Kandidat ditolak, net aktual 200 tidak memicu lock close.
- Pada cabang uji terpisah, risiko order 10 sudah dicadangkan secara sah sebelum perubahan kondisi. Jika 4 terisi dan 6 tersisa dengan valuasi sama, NS = 220−40−15−4−6 = 155. Jika sisa 6 dibuang, hasil semu 161. Bila cancel final nol fill tambahan, risiko sisa baru boleh dilepas. Hasil 161 sesudahnya tetap memerlukan semua gate.
- 30.060 kombinasi sintetis, nol selisih aritmetika pada asumsi risiko linear, valuasi dan biaya tetap. Replikasi dalam sen. Realized 22000/23000, rugi berjalan 0/1000/2000, rugi di SL 4000, reservasi lain 0/1500, anggaran 0/499/500/501/1000, porsi terisi dari 0 sampai anggaran per satu sen risiko. Bandingkan dari buka vs net saat ini, sisa risiko posisi dan pending. Ambang 160,00 memberi tolak/tolak/lolos pada 159,99/160,00/160,01. Ini simulasi pembukuan risiko, tanpa klaim uji broker atau MT5.<br />Acuan audit <mention url="https://app.notion.com/p/446fe767ef7a81cfa6d9ee9fb6caed73">07 — FIA-02 · Rekonsiliasi final lima reviewer & Final Owner Grill 01 · MDR-41 · HOLD</mention>. RC-03 menunggu owner.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-44 · RC-03 APPROVED · Grill RC-04 OPEN

Source: https://app.notion.com/p/446fe767ef7a8141b72cc379a5633a87

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a8141b72cc379a5633a87 as of 2026-12-30T10:37:22.147Z:
<page url="https://app.notion.com/p/446fe767ef7a8141b72cc379a5633a87">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-44 · RC-03 APPROVED · Grill RC-04 OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-44 · RC-03 Unified NetStress APPROVED · RC-04 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · 03.1–03.4 disetujui tanpa parameter baru. NetStress membatasi tambahan risiko saat lock aktif. Net aktual memicu proteksi basket. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill 04 · PROPOSED · REDUCE

MDR-30 tetap berlaku. Blokir tambahan risiko dan batalkan pending yang memperburuk pelanggaran. Pisahkan risiko aktual dan cadangan belum final. Jangan memperlebar SL. Seluruh aksi hanya managed sesuai wewenang. Proteksi lebih tinggi tetap didahulukan.

- 04.1 · REDUCE untuk pelampauan cap aktual yang terkonfirmasi akibat fill, termasuk partial dan late fill. Tepat pada cap tidak memicu. Perubahan pasar saja menahan tambahan risiko saat batas terlampaui dan memicu validasi ulang serta guard sesuai mandat, tanpa REDUCE otomatis setiap tick.
- 04.2 · Dahulukan penyebab terbaru sesuai kronologi broker yang terbukti. Jika seri tanpa urutan terbukti, pilih satu tindakan sah dalam kelompok penyebab yang memulihkan batas terkait dengan kelebihan pengurangan risiko terkecil. Bila satu tindakan tidak cukup, pilih pengurangan efektif terbesar pada kelompok tersebut. Jika seri lagi, gunakan ID posisi kanonik yang stabil. Urutan notifikasi tidak menentukan keputusan.
- 04.3 · Cari volume penutupan terkecil yang sah dan cukup dengan menghitung ulang proyeksi risiko. Validasi minimum dan langkah lot untuk volume tutup serta sisa. Jika tidak ada partial sah yang cukup, tutup posisi penyebab sesuai MDR-30. Tidak mengonversi selisih uang langsung menjadi lot.
- 04.4 · Satu aksi per langkah. Rekonsiliasi hasil dan hitung ulang sebelum berlanjut ke penyebab berikutnya. Berhenti setelah cap terpenuhi. Jika tidak ada target managed penyebab yang sah, pertahankan blokir dan beri alarm. Hasil ambigu direkonsiliasi tanpa pengiriman ulang buta.

## Bukti sintetis

Cap 40, risiko awal 30, fill seri A 0,04 risiko 8 dan B 0,01 risiko 8. A berkurang 0,03 → 40. B ditutup → 38. Jika urutan tidak terbukti pilih A. Jika B terbukti terakhir, ikuti B. Nilai mengasumsikan risiko linear tanpa perubahan harga dan biaya.<br />Uji aritmetika 73.760 kombinasi, nol perbedaan dari enumerasi ukuran legal. Minimum 1–5 unit langkah, volume minimum sampai 30 unit, risiko per unit 1/3/8/20, kelebihan integer 1 hingga risiko posisi. Uji ini hanya memeriksa ukuran pada satu posisi dengan risiko linear. Eksekusi broker, seri, kaskade dan drift belum diuji di MT5. Tidak ada perubahan keputusan RC-04.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-45 RC-04 APPROVED · Grill 05/08/09/16 OPEN

Source: https://app.notion.com/p/446fe767ef7a812a8b98fc0dbaa15c4d

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a812a8b98fc0dbaa15c4d as of 2026-12-30T11:06:11.036Z:
<page url="https://app.notion.com/p/446fe767ef7a812a8b98fc0dbaa15c4d">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-45 RC-04 APPROVED · Grill 05/08/09/16 OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-45 · RC-04 Hybrid Automatic Risk Reduction APPROVED · RC-05/08/09/16 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · 04.1–04.4 disetujui tanpa parameter baru. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill 05 · Modal dan alokasi risiko · PROPOSED

Empat pertanyaan terkait dalam satu alur. Hanya RC-04 yang disahkan pada giliran ini. Belum ada persetujuan untuk perubahan formula FH-B, kebijakan transisi atau gate modal di bawah.<br />Acuan · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention> · <mention url="https://app.notion.com/p/446fe767ef7a81c0ba94f9fb24a446ed">FPC · Final Pre-PRD Consistency & Closure Audit · MDR-38 · HOLD</mention> · CB-01, OD-Q2, OD-Q4, Q28, S4, FIA-G1, RC-01–04.

### RC-05 · Batas risiko aktual

Usul A. A = min(Balance aktual, Equity aktual) pada snapshot terverifikasi yang sama. Cap risiko internal berbasis persen untuk transaksi, simbol, cluster aktif dan portofolio memakai A. Yang nominal tetap nominal. A nonpositif atau data tidak valid menahan risiko baru. Jangan mengubah basis Account Guard MDR-42, mandat eksternal, margin atau CycleRiskBase yang terkunci. Setiap gate tetap diuji sesuai mandatnya.<br />CustomBalance positif tetap menjadi acuan anggaran awal dan nominal basket persen. Contoh Balance 10.000, Equity 9.500, manual 20.000. Target 1% manual = 200, cap transaksi 2% aktual = 190. Maksimum sebelum gate lain 190. Menghitung cap menjadi 400 akan melanggar pemisahan mandat.<br /><b>Kasus ekstrem untuk persetujuan.</b> Bila nominal Basket SL yang dikonversi sebelum siklus baru ≥ A, tolak penambahan risiko pembuka, tampilkan alasan dan jangan mengubah angka pemilik. Contoh A=1.000, acuan 100.000, Basket SL 5%=5.000. Ini pemeriksaan kelayakan minimum, bukan jaminan bahwa modal tersedia sampai SL. Tampilkan batas guard yang lebih dekat. Mandat yang lebih ketat tetap berlaku. Jika sudah ada fill, lindungi dan rekonsiliasi, jangan mengubah basis aktif retroaktif.

### RC-08 · Anggaran awal

Usul A. AUTO (CustomBalance = 0) memakai A untuk sizing baru. MANUAL memakai nominal global positif yang berlaku. B = basis terpilih × RiskPercent efektif. CustomBalance tidak otomatis menjadi min(A, manual). Input invalid ditolak sesuai CB-01. Pembaruan A tidak mengubah posisi ataupun basis siklus aktif. Basket persen memakai snapshot pra-submit milik fill pembuka sesuai CB-01 dan CI-04. FIXED\_LOT per order dan parameter MONEY tidak diskalakan.<br />Balance 10.000, target 1%. AUTO saat equity 8.000 → 80, equity 12.000 → 100. MANUAL 2.000 → 20 pada kedua kondisi sebelum cap aktual. Floating profit saja tidak menaikkan budget AUTO.

### RC-09 · Pergantian acuan

Usul A. Pertahankan satu nilai berlaku dan satu nilai tertunda. Bila akun EAX bersih, terapkan perubahan valid melalui proses profil yang berlaku. Jika masih ada siklus, posisi, pending virtual atau broker, reservasi atau hasil ambigu, tahan peluang baru selama transisi. Selesaikan rencana lama menurut mandat lama dan validasi risiko aktual. Jangan membatalkan hanya karena perubahan nominal. Pending lama masih dapat terisi. Permintaan cancel belum final.<br />Late fill memakai snapshot lama. Restart memulihkan status transisi. Bila bukti kurang ikuti recovery. Komit sekali setelah siklus dan semua kewajiban lama tuntas. Tidak ada replay sinyal kedaluwarsa. Dashboard menampilkan Applied, Pending dan alasan menunggu. Tidak ada timeout buatan. Trade-off berupa jeda peluang baru agar rencana baru tidak memperpanjang masa tunggu tanpa batas. Alternatif B mempertahankan entry baru pada acuan lama sampai flat, dengan risiko pergantian terus tertunda.

### RC-16 · Pembagian risiko RISK\_PERCENT

Usul A memperjelas batas bersama sebelum sizing, sehingga mengubah hasil dibanding model yang hanya menolak sesudah sizing. Gunakan snapshot sebelum reservasi rencana ini. Hitung eksposur efektif OD-Q2 dan seluruh reservasi lain tepat sekali. R = sisa simbol, S = slot simbol bebas, C dan P = sisa risiko cluster aktif dan portofolio, T = batas transaksi, L = order dalam rencana yang dapat terisi bersama. Semua sisa risiko dalam mata uang akun. Bila guard cluster OFF abaikan suku C. Slot tidak cukup pada salah satu batas aktif atau kapasitas habis → tolak rencana. BE tetap memakai slot.<br /><b>Plafon tiap order = min(B/L, R/S, C/L, P/L, T).</b><br />R/S mempertahankan alokasi Dynamic Remaining. C dan P membatasi seluruh rencana. Jangan membaginya lagi dengan jumlah slot simbol. Jika L=1, C dan P tetap batas penuh rencana tunggal. Ukur risiko ke SL per order, bulatkan volume turun dan verifikasi ulang seluruh rencana termasuk biaya, margin, NetStress dan semua guard. Tidak membagi ulang sisa pembulatan ke order lain. Jika satu order tidak layak atau volume di bawah minimum, tolak rencana utuh sebelum submit. FIXED\_LOT diuji utuh tanpa diperkecil. Jika sudah terjadi fill ikuti rekonsiliasi, proteksi dan RC-04. Urutan kandidat mengikuti FIRST dan reservasi diperbarui setelah setiap keputusan.<br />Alternatif B mempertahankan min(B/L, R/S, T) lalu menolak seluruh rencana bila batas bersama gagal. Tidak menambah opsi runtime.

### Counterexample dan uji

- B=100, R=100, S=L=2, P=40 dan batas lain longgar. Usul A memberi 20 per order, total ≤40. Alternatif B menargetkan 50 per order, lalu menolak 100 jika realisasi sizing tepat 100.
- B=100, R=200, S=4, L=2, P=40. Usul A tetap 20 per order. Mengganti R dengan min(R,P) lalu membagi S memberi 10 per order. Selisih adalah kapasitas tersedia, bukan bukti peningkatan edge.
- Pada P=40 dan L=2 dengan risiko minimum salah satu order 22, usul A menolak seluruh rencana. FIXED\_LOT dengan risiko 25+25 ditolak. Jangan mengubah jumlah order. Capital Feasibility harus memberi hasil yang sama.
- Uji internal 43.200 kombinasi sintetis, 17.280 tidak cukup slot simbol. Untuk 25.920 sisanya, plafon dalam sen dibandingkan dengan enumerasi batas seragam terbesar yang memenuhi seluruh ketaksamaan, nol selisih. Pada model lot linear, 20.839 tidak mencapai satu langkah pada minimal satu order, termasuk kapasitas nol. 5.081 memenuhi aritmetika dan lot minimum simulasi, nol pelampauan cap yang disimulasikan.
- Grid sen. B = 500/2000/5501/10000/15000, T = 500/2000/5100, S = 0–4, L = 1–3, R = 0/1000/6000/10501, C = 0/3000/7000/OFF, P = 0/4000/8000/15000. Risiko per satu langkah volume per order diambil dari L elemen pertama vektor (99,110,70), (501,700,1200) atau (2100,1530,3300). Minimum satu langkah. Angka ini tidak mengukur frekuensi pasar, kelayakan margin, slippage, konversi FX atau profitabilitas. Tidak ada pengujian MT5 atau perubahan repo.<br /><b>Pertanyaan pemilik</b> · Setujui paket A untuk empat topik atau koreksi per ID. Tanpa input pengguna baru. Seluruh usulan di halaman ini tetap OPEN sampai dikonfirmasi.
</content>
</page>
---

## 20261230 · ChatGPT · Grill 05 revisi · Management Scope & Custom Balance · OPEN

Source: https://app.notion.com/p/446fe767ef7a81e6a849cc914b790a72

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81e6a849cc914b790a72 as of 2026-12-30T11:26:31.493Z:
<page url="https://app.notion.com/p/446fe767ef7a81e6a849cc914b790a72">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · Grill 05 revisi · Management Scope & Custom Balance · OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Grill 05 revisi · Tiga cakupan pengelolaan diminta · Rincian OPEN</b><br />Acuan tersahkan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>. Arahan terbaru Ey menggantikan pertanyaan paket A sebelumnya. Belum ada persetujuan blanket RC-05/08/09/16. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Arahan pemilik

“Jika custom balance menambah kompleksitas & overenginering tanpa edge nyata efektif fungsional maka hapus. Ganti dengan mode dashboard eax 3 rule” — Manage all trade (global termasuk manual), Manage EAX only, Manage by magic number. Tujuan pengendalian manual saja dan manual bersama EA.

## Rekomendasi perubahan V1 · PROPOSED

Keluarkan CustomBalance manual dari rancangan V1 yang diusulkan. Fungsinya menetapkan modal nominal tetap, terpisah dari pilihan target pengelolaan. Tidak ada data uji yang membuktikan tambahan edge. Contoh modal aktual 10.000, acuan manual 2.000, risiko 1% dan Basket SL 5%. Beralih ke AUTO mengubah target 20 → 100 dan ambang 100 → 500 sebelum cap. Jangan migrasikan profil lama diam-diam. Tolak field usang jika perubahan diratifikasi. FIXED\_LOT dan nominal MONEY tetap tersedia, keduanya tidak mereplikasi seluruh perilaku nominal tetap.

- Jika disetujui, hapus pemilihan AUTO/MANUAL, Applied/Pending CustomBalance dan transisi RC-09. RC-05/08 memakai min(Balance, Equity) aktual untuk sizing persen dan cap risiko internal. Basket persen tetap mengunci snapshot sekali pada fill pertama menurut CI-04. Account Guard equity MDR-42 dan mandat eksternal tetap mengikat. RC-16 tentang pembagian kapasitas bersama masih terbuka.
- Tiga mode global sesuai permintaan. EAX\_ONLY disarankan sebagai default untuk target EAX terverifikasi. ALL mencakup semua posisi dan pending akun yang aktif termasuk manual dan EA lain. BY\_MAGIC menggunakan daftar inklusi Magic serta pilihan khusus MANUAL dan EAX untuk kombinasi selektif. Daftar kosong ditolak. Tidak ada mode keempat.
- MANUAL memakai asal CLIENT/MOBILE/WEB. EXPERT mencakup skrip. Jangan menyamakan Magic 0 dengan manual. EAX membutuhkan identitas EAX yang terverifikasi. Jika dua EA berbagi angka Magic, angka saja tidak dapat membedakan mereka. Tampilkan pratinjau posisi, pending dan cakupan sebelum aktivasi. Jangan memperluas otoritas diam-diam saat restart.

## Batas kewenangan untuk konfirmasi

Usulan satu selektor untuk kontrol Dashboard, Basket Protection, CLOSE dan Emergency Stop sesuai scope. ALL mengizinkan tindakan seluruh akun, termasuk cancel pending serta penutupan trade manual dan EA lain. Ini mengamendemen larangan Close Entire Account OD-Q12. Account Guard selalu memantau seluruh akun. Memilih scope tidak mengaktifkan entry otomatis. EAX tidak membuka transaksi baru bila EAX dikecualikan. Jangan membiarkan dua pengelola mengubah SL/TP yang sama. Rekomendasi awal mempertahankan PIN exit/reverse, REDUCE dan modifikasi SL/TP otomatis per posisi hanya pada transaksi asli EAX. Pengambilalihan manajemen individual eksternal memerlukan keputusan khusus.<br />Bedakan sumber transaksi asli dan kewenangan mengelola. Profil menentukan siapa yang boleh disentuh. Filter tampilan tidak mengubah izin. Tidak bisa menjamin EA lain atau operator berhenti memasang order setelah Emergency Stop. Jangan mengarang snapshot pra-submit eksternal, opportunity\_id EAX atau riwayat profit sebelum adopsi. Tentukan titik awal basket saat menerima posisi eksternal, mandat saat proteksi hilang, penanganan pending eksternal dan konflik pengelola sebelum mengizinkan runtime. Usul nilai awal saat adopsi untuk analitik perubahan PnL, dengan risiko akun tetap memakai eksposur penuh.

## Verifikasi sintetis terbatas

Delapan contoh posisi. EAX 101 terverifikasi, tiga manual desktop/mobile/web, skrip 0, EA 202, EA 303, EA lain 101. Seleksi ALL 8, EAX\_ONLY 1, MANUAL 3, MANUAL+EAX 4, MANUAL+202 4, 202 saja 1. Uji pemilihan data sintetis, tanpa order atau uji MT5. Angka 101 akan cocok dengan dua entitas bila dipilih mentah.<br />Referensi MT5 · [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties) · [Order Properties](https://www.mql5.com/en/docs/constants/tradingconstants/orderproperties) · [Deal Properties](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties).<br />Belum ada perubahan efektif atas MDR-38, OD-Q12, RC-04 atau hak trading hingga putusan pemilik terkait amendemen ini.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-46 · Hybrid Management · Adopsi & RC-16 OPEN

Source: https://app.notion.com/p/446fe767ef7a81a4b414ffeb25df436b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81a4b414ffeb25df436b as of 2026-12-30T11:42:27.108Z:
<page url="https://app.notion.com/p/446fe767ef7a81a4b414ffeb25df436b">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-46 · Hybrid Management · Adopsi & RC-16 OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-46 · RC-05.1–05.6 C APPROVED · Adopsi dan RC-16 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Custom Balance dihapus. RiskCapital = min(Balance, Equity). ManagementScope default EAX\_ONLY, pilihan ALL dan BY\_MAGIC. Manual default Full Management, EA lain default Basket Management Only dalam cakupan. Auto Entry OFF dapat tanpa PIN. RC-08 terjawab, RC-09 gugur. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Grill adopsi · Opsi A yang direkomendasikan · PROPOSED

Batas otoritas dan pemilihan target harus ditetapkan sebelum perhitungan PnL. Auto Entry OFF tidak sama dengan izin mengubah posisi. Scope tidak menggantikan otorisasi. Pratinjau cakupan sebelum aktivasi dan konfirmasi ulang jika target berubah material. Jangan menerapkan persetujuan desain ke akun.

### AD-01 · Posisi lama dan sumber transaksi

- Saat aktivasi awal atau perluasan scope, konfirmasi sekali daftar target lama, volume, SL/TP, PnL awal, pending dan cakupan CLOSE. Setelah mandat aktif, ambil otomatis transaksi baru yang cocok, termasuk manual dari ponsel. Tidak perlu konfirmasi setiap order. Jika posisi sudah dikelola, pulihkan basis lama saat restart. Jangan mengadopsi ulang.
- Identitas mengikuti akun, server dan POSITION\_IDENTIFIER serta deal terkait. Gunakan ticket terkini sebelum aksi. EAX memerlukan bukti asal tersendiri. Manual berasal dari CLIENT/MOBILE/WEB. Jangan gunakan Magic 0 sebagai bukti tunggal. BY\_MAGIC dengan ID yang dipakai beberapa EA menyeleksi semua yang cocok. Tampilkan benturan sebelum aktivasi. Target ambigu tidak boleh dimodifikasi. Pending eksternal belum terisi hanya memakai reservasi risiko, tanpa PnL atau sinyal EAX. Jangan mengarang opportunity\_id bersama.
- Pending dalam cakupan mengikuti pembatalan global yang diotorisasi. CLOSE PROFIT/LOSS selektif tidak membatalkan pending eksternal tanpa bukti hubungan. Tidak ada auto-reverse, retry entry, pyramiding atau REDUCE otomatis pada posisi eksternal berdasarkan adopsi saja.

### AD-02 · Titik awal pengukuran

- Satu basket global. Untuk posisi lama, simpan floating net yang teramati saat adopsi per identitas sebagai offset bertanda. PnL kontribusi = realized net sejak adopsi + floating net sisa saat ini − offset awal. Gunakan komponen biaya dan swap konsisten. Porsi yang sudah dibukukan tidak dihitung dua kali. Biarkan offset utuh sampai finalisasi termasuk saat volume menjadi nol. Untuk NetStress ganti floating saat ini dengan proyeksi pada SL tertekan dan kurangi biaya tersisa sekali memakai offset sama.
- Untuk order eksternal baru setelah mandat aktif, gunakan hasil sejak fill termasuk biaya masuk. Jangan menetralkan kerugian yang muncul dari fill sampai EAX membacanya. Untuk adopsi pertama yang memulai siklus gunakan snapshot min(Balance, Equity) terverifikasi saat adopsi. Untuk fill pembuka eksternal baru tanpa snapshot EAX gunakan snapshot valid pertama saat rekonsiliasi fill, tandai waktunya. Jangan mengarang snapshot pra-submit. Jika siklus sudah aktif, jangan ubah basis, peak, floor atau streak. Pertahankan net aktual akun, risiko penuh dan data historis asli. Jangan memasukkan PnL manual sebagai edge strategi PIN.
- Contoh posisi lama +120 → +90 menyumbang −30. Posisi lama −80 → −50 menyumbang +30. Dashboard tetap memperlihatkan nilai aktual. Contoh partial close: awal +120, realized +50, floating +40 → −30 sebelum biaya. Jika floating proyeksi sisa di SL +10, kontribusi stress = 50+10−120 = −60 sebelum biaya. Jika rugi awal −80 dan posisi pulih +30, hasil basket positif sejak adopsi walau posisi masih rugi. Ini konsekuensi pilihan titik awal.
- Sintetis 3.030 kombinasi, nol selisih pada harga tetap, risiko linear dan biaya total tetap. Dalam sen, offset −12000/0/8000, PnL kotor kini −20000/−5000/0/5000/15000, biaya 0/100, 101 proporsi penutupan 0–100%. Uji realized + floating − offset = PnL kotor − biaya − offset. Belum menguji server.

### AD-03 · Proteksi dan recovery

- Full Management mempertahankan SL yang lebih ketat dan TP valid. Lengkapi proteksi wajib yang hilang dengan aturan ATR profil yang valid, jangan memperlebar SL. Jika gagal, tahan entry, alarm dan ikuti recovery proteksi sesuai mandat. Tidak menganggap posisi aman hanya karena masuk daftar. Basket Management Only tidak menimpa SL/TP milik EA lain. Jika eksposur relevan tidak dapat dibatasi atau dihitung, jangan anggap nol. Blokir risiko EAX baru sampai terverifikasi. EAX tidak dapat mencegah manual atau EA lain mengirim transaksi.
- Jika basis adopsi atau identitas tidak terbukti, terapkan recovery sesuai MDR. Jangan menetapkan ulang titik nol setelah restart. Perubahan scope tidak boleh menghapus kewajiban close, reservasi, emergency latch atau memindahkan posisi diam-diam.

### RC-16 · Integrasi kapasitas

- Setiap posisi fisik dan pending yang masih bisa menambah eksposur dihitung dalam cap serta slot yang relevan meskipun di luar izin modifikasi. Dedup volume terbuka dan reservasi sisa. Satu posisi manual memakai slot dan risiko sekali meskipun tampil di beberapa panel. Default satu posisi per simbol berarti posisi manual pada simbol itu menahan entry EAX berikutnya. Slot simbol lain tetap tunduk pada batas portofolio/cluster. Dana tak terukur tidak dianggap kapasitas bebas.
- S ≥ L dan seluruh kapasitas aktif cukup. B = anggaran satu peluang EAX, L = order EAX yang bisa terisi bersama, R = sisa risiko simbol, S = slot simbol bebas, C/P = sisa risiko cluster/portofolio, T = batas transaksi. Plafon RISK\_PERCENT per order = min(B/L, R/S, C/L, P/L, T). Hilangkan C/L bila cluster OFF. Volume dibulatkan turun, periksa ulang rencana lengkap termasuk margin, biaya dan NetStress. FIXED\_LOT tidak diperkecil. Tolak seluruh rencana sebelum submit jika ada bagian tak layak. RC-16 tidak mengubah volume manual yang sudah terisi.
- Contoh P awal 60 setelah eksposur lain, satu posisi manual berisiko 20 di simbol lain memberi P=40. Dengan S=L=2, B=100, R=100, C=80, T=100, hasil 20 per order. Variasi risiko manual 0/10/20/40/60 → 30/25/20/10/0 per order sebelum gate lain. Hasil nol ditolak. Saat scope berubah EAX\_ONLY → ALL, P tetap 40 jika eksposur tidak berubah. Hanya otoritas pengelolaan dan keanggotaan basket yang berubah.<br />Referensi teknis · [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties) dan [Deal Properties](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties). <mention url="https://app.notion.com/p/446fe767ef7a812a8b98fc0dbaa15c4d">20261230 · ChatGPT · MDR-45 RC-04 APPROVED · Grill 05/08/09/16 OPEN</mention> hanya untuk bukti aritmetika. Rekomendasi modal manual sebelumnya dicabut. Tidak menjalankan MT5 atau mengubah repo.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-47 APPROVED · Grill RC-06 dan RC-07 OPEN

Source: https://app.notion.com/p/446fe767ef7a815dbf28de8bbbefb168

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a815dbf28de8bbbefb168 as of 2026-12-30T11:55:40.176Z:
<page url="https://app.notion.com/p/446fe767ef7a815dbf28de8bbbefb168">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-47 APPROVED · Grill RC-06 dan RC-07 OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-47 · AD-01/02/03 dan RC-16 APPROVED A · RC-06/07 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Adopsi, atribusi sejak adopsi, proteksi dan batas bersama disahkan sebagai aturan internal tanpa input tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill · RC-06 dan RC-07 · PROPOSED

Dasar keputusan · K39 Layered Evaluation, K40 Opportunity-Based Evaluation, K41 Single-Use Holdout, OD-Q7, FH-A dan FIA-G2. <mention url="https://app.notion.com/p/446fe767ef7a81cfa6d9ee9fb6caed73">07 — FIA-02 · Rekonsiliasi final lima reviewer & Final Owner Grill 01 · MDR-41 · HOLD</mention>. RC-06 menyangkut unit pembanding. RC-07 menyangkut validitas bukti. Belum ada bukti kebocoran aktual. Tidak ada eksperimen pasar atau akses holdout.

## RC-06 · Opsi A — Peluang sumber dan simulasi berpasangan

1. <b>06.1 · Satu peluang sumber.</b> Bandingkan metode entry pada PIN, TF, interpretasi, data, periode dan risiko awal yang setara. Bentuk ID episode ketika konsensus PIN valid muncul, sebelum kondisi yang dipengaruhi cabang seperti posisi aktif, cooldown, lock dan kapasitas. STATE searah yang bertahan tidak dihitung setiap bar. Ikuti definisi CROSS dan EVENT yang berlaku. RECONFIRM atas episode yang sama, retry, pecahan fill dan beberapa order satu rencana ditautkan ke sumber yang sama. Pisahkan ID analitik ini dari identitas transaksi operasional. Jangan mendahului keputusan RC-19.
2. <b>06.2 · Penyebut dan cakupan.</b> Dalam perbandingan mekanisme, gunakan episode sumber identik. Expectancy per peluang = jumlah PnL neto seluruh episode dibagi jumlah episode yang sah. Laporkan juga selisih berpasangan dari MARKET pada risiko sebanding, fill rate, biaya, slippage dan expectancy per transaksi terisi dengan unit konsisten. Tolak, blokir, batal dan expiry tetap dicatat. Nol hanya jika tidak ada fill dan biaya. Partial mengikuti volume aktual. Data hilang atau hasil yang belum final ditandai, laporkan cakupan, jangan memilih pemenang dari pasangan yang tidak sebanding. Nol episode berarti tidak dapat dinilai.
3. <b>06.3 · Pisahkan tujuan.</b> Diagnostic tetap PIN + hard SL/TP. Baseline menambahkan BE dan trailing. Full System menjalankan seluruh jalur portofolio per cabang secara independen termasuk RC-16. ALL riset menjalankan MARKET, LIMIT dan STOP terpisah. Kombinasi operasional seperti LAYERING × ALL memerlukan trial sendiri. Pada universe PIN/TF berbeda, bandingkan jalur portofolio pada waktu dan modal sebanding. Jangan memaksakan pasangan episode palsu.
4. <b>06.4 · Pilihan akhir.</b> Selisih per peluang mengukur mekanisme entry. Jika penyebut sama, ranking rata-rata sama dengan ranking total neto. Wajib periksa drawdown, waktu terekspos, stabilitas antarfold, turnover dan biaya. PnL manual dan EA lain dikeluarkan dari bukti edge PIN. Bila menguji skenario campuran, laporkan dampaknya terhadap kapasitas dan proteksi terpisah.

### Uji hitung sintetis

| Empat episode sebanding | E1 | E2 | E3 | E4 | Net | Per terisi | Per peluang |
| --- | --- | --- | --- | --- | --- | --- | --- |
| MARKET | +12 | −4 | +8 | −4 | +12 | +3 | +3 |
| LIMIT | +10 | 0 | 0 | 0 | +10 | +10 | +2,50 |
| LIMIT hanya terisi sekali. Tiga nol adalah kejadian teramati tanpa biaya. MARKET unggul 0,50 per peluang pada fixture ini. Tidak membuktikan keunggulan umum. Jika LIMIT E3 kehilangan data, hasil lengkap empat pasangan tidak tersedia. Jika E1 dipecah menjadi beberapa fill total sama, jumlah peluang tetap empat. |  |  |  |  |  |  |  |

## RC-07 · Opsi A — Walk-forward kronologis dan koreksi seleksi

1. <b>07.1 · Bekukan protokol.</b> Sebelum evaluasi, catat universe, data, biaya, jadwal fold, waktu keputusan, batas informasi, aturan untuk posisi lintas batas, benchmark, metrik primer, ambang, keluarga hipotesis dan aturan seleksi. Tuning hanya di bagian latih. Bekukan konfigurasi sebelum setiap fold uji. Jika nilai uji dipakai untuk menyetel ulang, catat sebagai data pengembangan. Jangan menyebutnya validasi independen.
2. <b>07.2 · Cegah kebocoran.</b> Pakai waktu ketersediaan informasi. Saat membentuk model, semua fitur, label hasil, biaya final dan transformasi yang dipelajari wajib tersedia sebelum cutoff. Keluarkan sampel latih yang hasilnya belum tersedia atau melintasi periode uji. Warmup dari histori sah boleh digunakan secara kausal. Jeda tambahan hanya jika ada tumpang tindih atau ketidakpastian waktu yang belum ditangani. Tidak ada konstanta jumlah bar tanpa dasar. Dalam walk-forward maju murni, data masa depan tidak menjadi data latih fold yang sama.
3. <b>07.3 · Posisi lintas batas.</b> Untuk simulasi operasional berkelanjutan, bawa posisi, pending, reservasi, floor dan kewajiban sesuai mandat asal. Nilai perubahan equity neto mulai batas uji, arus kas dipisahkan. Jangan mengulang PnL sebelum cutoff, membuka ulang posisi, mereset guard atau mencatat episode lama sebagai peluang baru. Bedakan atribusi episode yang dimulai sebelum fold dari PnL kalender fold. Tanggal uji yang tumpang tindih tidak boleh dihitung dua kali dalam kurva gabungan.
4. <b>07.4 · Seleksi berganda.</b> Simpan seluruh trial termasuk kandidat gagal dan percobaan yang memengaruhi pemilihan. Satu keluarga mencakup hipotesis yang bersaing untuk klaim sama. Untuk perbandingan konfirmatori yang dipraregistrasi, gunakan selisih hasil neto berpasangan terhadap benchmark dengan ketergantungan waktu ditangani, misalnya bootstrap blok waktu yang sama untuk seluruh cabang. Usulan satu koreksi Holm pada p-value yang valid per keluarga. Catatan trial tetap utuh. Jangan menyamakan pengulangan teknis, fold atau replikasi bootstrap dengan hipotesis independen. Koreksi tidak memperbaiki pencarian adaptif di data uji atau data cacat. Bukti kurang → INCONCLUSIVE. Tidak ada ambang baru yang disahkan dan tidak ada pencabutan gate terdahulu.
5. <b>07.5 · Uji akhir.</b> Hanya satu kandidat Full System dan satu konfigurasi final terbekukan. G7 tetap tertutup sampai otorisasi eksplisit terpisah. Gagal → tidak lanjut demo dan tidak menguji kandidat cadangan pada holdout yang sama. Perubahan pasca-unseal memerlukan data independen baru.

### Uji logika sintetis

- Cutoff 00.00. Label final pukul 23.59 layak bila semua input sah. Label tersedia 00.00, 00.15 atau belum diketahui tidak masuk pelatihan pada cutoff itu. Entry 23.55 yang selesai 00.15 tetap tercatat operasional. Uji tambahan yang disyaratkan adalah mengubah data setelah cutoff dan memastikan keputusan sebelumnya tidak berubah.
- Ilustrasi semua hipotesis nol benar, uji independen dan tingkat kesalahan 5% per uji. Peluang minimal satu positif palsu = 1 − 0,95\^m. Untuk 10 uji sekitar 40,13%, untuk 100 sekitar 99,41%. Bukan estimasi EAX. Contoh tiga p-value 0,008 / 0,022 / 0,044 memberi nilai Holm 0,024 / 0,044 / 0,044.<br />Referensi metode · [TimeSeriesSplit](https://scikit-learn.org/stable/modules/generated/sklearn.model_selection.TimeSeriesSplit.html) untuk validasi berurutan dan [R stats p.adjust](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html) untuk Holm. Formula dan kebijakan EAX di atas menunggu keputusan pemilik. Tidak menambah parameter EA.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-48 RC-06/07 APPROVED · Grill RC-10 OPEN

Source: https://app.notion.com/p/446fe767ef7a81658a38f2ef3de799e6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81658a38f2ef3de799e6 as of 2026-12-30T12:17:54.627Z:
<page url="https://app.notion.com/p/446fe767ef7a81658a38f2ef3de799e6">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-48 RC-06/07 APPROVED · Grill RC-10 OPEN"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-48 · RC-06 dan RC-07 APPROVED · RC-10 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Metodologi riset internal 06.1–06.4 dan 07.1–07.5 disahkan tanpa parameter EA tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-10 · Opsi A · PROPOSED

Acuan Q34–35, Q50–52, MDR-44/45/47 dan <mention url="https://app.notion.com/p/446fe767ef7a81b1a3d1f434ca4733b5">01 — Codex CLI Independent Audit</mention>. ATR\_RR tetap default. Batas minimum dan maksimum tetap default REJECT. Usul ini tidak menentukan periode ATR, multiplier atau RR. Konfigurasi tetap diwariskan global → cluster → simbol.

### 10.1 · Satuan dan referensi

Gunakan ATR bar tertutup valid dalam satuan harga. Validasi metadata dan quote per simbol. Gunakan tick size untuk harga legal, point untuk konversi batas broker yang dinyatakan dalam points, volume step untuk lot. Digits untuk tampilan. Entry acuan MARKET berupa estimasi Ask untuk BUY dan Bid untuk SELL. Pending memakai harga entry rencana legal. Harga aktual setelah fill diperiksa kembali. Data tidak valid menahan tambahan risiko.

### 10.2 · Stop awal

Pada kebijakan REJECT, tolak jika jarak SL teoritis di luar MinSL–MaxSL. Untuk jarak dalam batas inklusif, periksa dua tick pengapit harga SL teoretis. Singkirkan harga di sisi salah atau di luar batas strategi. Pilih yang terdekat dari target. Jika keduanya sama dekat, pilih jarak lebih jauh dari entry agar tidak mempersempit stop teoritis pada kasus seri. Gunakan perbandingan unit diskrit agar noise representasi desimal tidak memutus seri. Tidak ada tick valid → REJECT. Jangan menggeser SL untuk memaksa lolos persyaratan broker. Aturan ini berlaku saat menyusun order baru. Dilarang memperlebar SL posisi berjalan.

### 10.3 · Target dan broker

Pada ATR\_RR gunakan jarak SL final terhadap entry rencana untuk menghitung TP. Bulatkan TP ke tick berikut menjauhi entry jika perlu agar RR jarak harga minimal terjaga. RR neto aktual bisa berbeda setelah biaya, gap dan slippage. Validasi batas stops dan freeze sesuai jenis tindakan. Pada posisi BUY gunakan Bid, pada SELL gunakan Ask untuk jarak proteksi terhadap pasar. Periksa aturan pending terhadap harga entry rencana serta sisi pemicu yang sesuai. Jangan memakai jarak ke harga masuk untuk membuktikan kelayakan broker. Jika gagal, tolak entry atau pertahankan proteksi lama yang sah dan ikuti recovery.

### 10.4 · Risiko dan eksekusi

Tetapkan SL dan TP legal sebelum sizing. Valuasi dari harga legal menggunakan spesifikasi simbol dan mata uang akun, termasuk biaya dan stress satu kali. Terapkan RC-16, volume turun ke langkah legal, cek ulang rencana, margin, NetStress dan seluruh gate. FIXED\_LOT tidak diubah. Periksa hasil server dan proteksi setelah fill. Jika risiko pascafill melewati cap, terapkan RC-04. Jangan menganggap precheck menjamin fill.

### Contoh dan hasil uji sintetis

Entry 100, tick 0,05, target jarak 0,125. Dengan rentang 0,12–0,14, kedua kandidat 0,10 dan 0,15 ditolak. Dengan 0,10–0,15 keduanya sah, pilih 0,15 saat seri. Dengan 0,10–0,14 pilih 0,10. Pada BUY dengan SL 99,85 dan Bid 99,95, jarak broker hanya 0,10 walau jarak strategi 0,15. Batas stop broker sintetis 0,12 akan menolak entry.<br />Uji hitung ulang pada entry 100, harga dalam seperseribu unit, tick 1/5/10/25/50, MinSL 10/50/100/120/150, MaxSL 140/150/200/300, hanya MinSL ≤ MaxSL, jarak 1–305 dan kedua arah. Bandingkan dua kandidat dengan enumerasi penuh tick valid. 57.950 kasus, 22.548 lolos tahap harga strategi, 35.402 ditolak. Pada 1.020 kasus hanya satu kandidat pengapit sah. Nol selisih terhadap enumerasi dan nol pelanggaran arah/grid atau RR harga minimal uji 1,5 pada kasus yang lolos. Angka ini bukan bukti kelayakan server. Belum menguji broker, biaya, runtime MQL5 atau Strategy Tester.<br />Referensi · [Spesifikasi simbol MT5](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants), [jarak proteksi dan freeze](https://www.mql5.com/en/book/automation/symbols/symbols_spreads_levels), [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit).<br />RC-10 masih menunggu persetujuan pemilik. Tidak ada perubahan repo atau izin menjalankan eksperimen.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-49 RC-10 APPROVED · Grill RC-11 OPEN · Mandat AG instrumen

Source: https://app.notion.com/p/446fe767ef7a81acbed1cda795ba704b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81acbed1cda795ba704b as of 2026-12-30T12:31:46.825Z:
<page url="https://app.notion.com/p/446fe767ef7a81acbed1cda795ba704b">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-49 RC-10 APPROVED · Grill RC-11 OPEN · Mandat AG instrumen"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-49 · RC-10 APPROVED · RC-11 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Aturan internal RC-10.1–10.4 tanpa parameter baru. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## RC-10 · Batas akun kecil

Contoh sintetis dalam USD. Balance dan equity 100, anggaran 1%, L = S = 1, cap efektif 1,00. Volume minimum dan langkah 0,01 lot. Misalkan biaya dan stress telah dihitung sekali dan gate lain lolos.

- Risiko 0,01 lot = 0,80 dan 0,02 lot = 1,60 → gunakan 0,01 lot.
- Risiko 0,01 lot = 1,00 → lolos batas risiko.
- Risiko 0,01 lot = 1,01 → tolak. Jangan mempersempit SL demi lot minimum. FIXED\_LOT 0,02 dengan risiko 1,60 juga ditolak.<br />Capital Feasibility menampilkan lot minimum, risiko pada SL legal, plafon efektif dan penyebab penolakan. Persamaan pada plafon risiko tidak mengubah syarat ketat NetStress saat lock aktif. Contoh tidak menjamin besaran rugi setelah gap.

## Final Owner Grill RC-11 · PROPOSED · Opsi A

Acuan Q19, Q22–23, OD-04.3, OD-Q9, FIA-G2, MDR-39, MDR-46/47 dan <mention url="https://app.notion.com/p/446fe767ef7a81b1a3d1f434ca4733b5">01 — Codex CLI Independent Audit</mention>. Tanpa parameter tambahan. Pisahkan pemeriksaan arah kandidat dari syarat waktu per posisi.

### 11.1 · Veto entry

X1 default OFF, tidak memveto dan tidak menutup. Jika ON, default OPPOSITE. ExitVeto default ON, tetap configurable. Uji sinyal X1 yang masih sah terhadap arah calon entry pada cutoff yang sama, meski belum ada posisi. Bila X1 akan meminta exit atas arah itu, veto berlaku selama sinyal sah. Searah atau NONE valid lolos pemeriksaan arah dalam OPPOSITE. Sinyal yang kedaluwarsa tidak diperpanjang. X1 aktif gagal dibaca, stale atau konflik menahan risiko baru karena kesehatan data, termasuk saat ExitVeto OFF. Tidak ada close berdasarkan data rusak. ExitVeto OFF mematikan hanya veto arah.

### 11.2 · Close posisi

Usul batas mandat khusus X1 hanya posisi EAX terverifikasi dalam cakupan. Full Management eksternal tetap mengikuti AD-03. Syarat close X1 adalah sinyal exit sah dan konfirmasi baru sesudah fill aktual posisi terkait. Bandingkan pada basis waktu sama. Waktu sama, lebih awal atau urutan tidak terbukti tidak mengizinkan close X1. Membaca ulang STATE, pergantian bar dengan arah tetap atau restart tidak memperbarui waktu konfirmasi. X1 tidak membuka atau membalik posisi. Sinyal exit sah tetap dapat menutup ketika ExitVeto OFF.

### 11.3 · Pending dan pembukaan baru

Veto menahan pembukaan biasa, tambahan, re-entry dan sisi pembukaan reverse yang terdampak. Nonaktifkan pending VIRTUAL EAX terkait, minta pembatalan sisa BROKER EAX terkait. Tahan reservasi sampai final, rekonsiliasi late fill dan proteksi. Tanpa fallback MARKET atau menghidupkan pending batal. Berakhirnya veto tidak menciptakan sinyal baru. Ikuti lifecycle asli dan K05 bila berlaku. Pending eksternal tidak dibatalkan oleh X1.

### 11.4 · Prioritas dan uji penerimaan

Kewajiban close terotorisasi tetap berjalan saat entry diblokir. Gabungkan alasan close target sama, satu tindakan. Pertahankan prioritas darurat, guard, basket, proteksi individual dan kontrol manual. Selama close atau rekonsiliasi target belum final, tahan pembukaan yang terkait. X1 sendiri tidak memicu reverse. Untuk reverse terpisah gunakan OD-04.2.

- SELL X1 valid sejak 09.55, BUY baru 10.00, tanpa posisi → veto. BUY terisi 10.00 sebelum sinyal itu terbaca → tidak ditutup oleh X1 lama. BUY terisi 09.54 → dapat ditutup oleh konfirmasi 09.55. Fill tepat 09.55 → tidak.
- BUY terisi 10.00, SELL baru dikonfirmasi 10.01 → tutup posisi EAX yang memenuhi syarat meski ExitVeto OFF. Dalam skenario sama transaksi manual tidak ditutup oleh X1 menurut usul ini.
- Uji sintetis logika OPPOSITE pada 540 kombinasi arah calon (2), posisi (3), asal (3), X1 (5), veto (2) dan urutan waktu (3). Dua rumusan setara pada 540/540 kombinasi termasuk variasi yang tidak relevan saat flat. Hanya dua predikat arah dan waktu. Belum menguji eksekusi, konkurensi broker atau runtime.

## AG · Permintaan data instrumen RC-10 · PENDING

AG diminta membaca melalui MCP MT5 yang tersedia. Mulai dengan get\_trading\_account\_info. Lanjut hanya bila akun demo dan mcp\_trade\_allowed=false terverifikasi. Jika gagal, laporkan hambatan. Jangan ubah konfigurasi, Market Watch atau chart. Tanpa order, kompilasi, skrip, tester, perubahan repo, PRD atau akses G7. Samarkan identitas akun.

1. Periksa NAS100, XAUUSD, XAGUSD, JP225/JPN225 dan WTIUSD/XTIUSD. Buktikan nama simbol broker aktual, waktu server, mata uang akun, mata uang profit, Bid/Ask, point, tick size, tick value loss/profit, contract size, volume min/step/max/limit, stops dan freeze.
2. Untuk BUY dan SELL tampilkan contoh harga acuan, SL legal serta jarak dan asumsi secara eksplisit. Bila fungsi baca tersedia, estimasi kerugian pada volume minimum dan langkah berikut dalam mata uang akun. Bedakan estimasi kotor, biaya dan stress yang diketahui. Jangan mengarang ATR atau angka yang tak tersedia. Tunjukkan syarat risiko ≤ cap dengan contoh akun kecil hipotetis terpisah. Tanpa bukti lengkap beri label NOT VERIFIED.
3. Tulis hasil sebagai subhalaman jurnal baru dengan referensi MDR-49, metode, waktu, keterbatasan dan bukti yang disamarkan. Jangan ubah keputusan. [Metadata simbol](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants) · [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit).
</content>
</page>
---

## 20261230 · ChatGPT · MDR-50 RC-11 APPROVED · Grill RC-12 OPEN · PYRAMIDING

Source: https://app.notion.com/p/446fe767ef7a81faae8ff654e96ec3c5

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81faae8ff654e96ec3c5 as of 2026-12-30T12:41:23.944Z:
<page url="https://app.notion.com/p/446fe767ef7a81faae8ff654e96ec3c5">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-50 RC-11 APPROVED · Grill RC-12 OPEN · PYRAMIDING"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-50 · RC-11 APPROVED A — Hybrid · RC-12 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · X1 hanya menutup posisi asal EAX terverifikasi sesuai 11.2. ExitVeto tetap configurable, default ON. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-12 · PYRAMIDING · PROPOSED

Pertanyaan pemilik · Saat posisi sudah profit dan terlindungi, apakah bar berikutnya dengan STATE yang sama cukup untuk menambah posisi?<br />Acuan <mention url="https://app.notion.com/p/446fe767ef7a81b1a3d1f434ca4733b5">01 — Codex CLI Independent Audit</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Q8, Q20, Q24–25, CI-01, OD-Q10, S2–S4, RC-06, RC-11 dan RC-16. Usulan di bawah belum mengubah register.

### Opsi A · Satu kesempatan per episode baru · rekomendasi

- 12.1 · Identifikasi episode pada konsensus Directional valid per simbol sebelum filter dan risiko. Untuk STATE persisten, BUY yang terus bertahan berasal dari satu episode. Setelah BUY pertama terisi, perlu putusnya konsensus yang terbukti oleh data Directional valid lalu konfirmasi BUY baru sesudah fill terdahulu. Contoh BUY → NONE valid → BUY. Aturan simetris untuk SELL. Arah lawan mengikuti kebijakan reversal. Gunakan identitas episode yang ada. Jangan membuat kunci baru setiap bar.
- 12.2 · Bar baru, profit baru tercapai, SL menjadi terlindungi, spread pulih, Permission/R1 kembali ALLOW, veto dicabut, data pulih, restart atau reload tidak menciptakan konfirmasi baru. NA, stale atau pembacaan gagal tidak disamakan dengan NONE valid. Untuk EVENT atau CROSS yang sudah terpakai, wajib kejadian baru yang sah dan konsensus selaras. Ikuti umur eksklusif S2 dan FPC-01. RECONFIRM pascapenutupan OD-Q10 tidak memberi hak menambah posisi yang masih terbuka.
- 12.3 · Maksimum satu rencana tambahan per episode baru. Gunakan hanya posisi acuan EAX searah yang terverifikasi, masih profit dan terproteksi. Periksa kapasitas posisi, reservasi, risiko tersisa aktual, izin, ExitVeto, margin, basket dan guard sebelum menambah. Syarat yang baru terpenuhi hanya bisa meloloskan episode yang masih sah dan belum dipakai. Waktu prioritas mengikuti S4. MaxPosPerSymbol default 1 tetap menghalangi tambahan. Tanpa perubahan sizing atau parameter.
- 12.4 · Satu rencana MARKET, LIMIT atau STOP. Jangan membuat rencana kedua selama request ambigu atau masih ada sisa belum final untuk rencana itu. Fill positif pertama termasuk partial mengonsumsi kesempatan. Kelola sisa menurut rekonsiliasi dan reservasi. Retry yang sudah sah tetap memakai kesempatan sama. Expiry mengakhiri kesempatan, tanpa fallback atau penggunaan ulang. Hitung episode riset sekali sesuai RC-06.

### Opsi B · Konfirmasi per bar · tidak direkomendasikan

Setiap penutupan bar yang searah dapat memicu tambahan jika seluruh gate lolos. Ini mengaitkan laju penambahan eksposur dengan timeframe dan memerlukan amendemen aturan satu kesempatan per episode. Tidak ada bukti edge tambahan.

### Kasus pembeda

Asumsi desain untuk contoh M5 · PYRAMIDING aktif, MaxAgeBars = 0 untuk STATE, kapasitas tiga posisi, order MARKET terisi langsung dan seluruh gate lain lolos.

- 10.00 BUY awal terisi. 10.05 dan 10.10 tetap BUY, posisi sudah profit dan terlindungi. A tetap satu posisi, B dapat mencapai tiga.
- 10.15 NONE valid, 10.20 BUY baru. A memberi paling banyak satu kesempatan tambahan. Bila hanya ada gap data atau pemulihan izin selama BUY yang sama, tambahan nol.
- Dua notifikasi fill untuk satu rencana tidak melahirkan dua kesempatan. Bila maksimal satu posisi, tambahan nol sekalipun episode baru sah.

### Bukti dan batas

Uji sintetis identitas episode STATE satu arah setelah BUY dikonsumsi. Enumerasi 6⁶ = 46.656 urutan panjang enam dari BUY, NONE valid, putus data, izin kembali, restart dengan state pulih dan profit tercapai. Jumlah transisi NONE valid ke BUY menurut pencatatan berurutan cocok dengan hitungan kelompok NONE yang diikuti BUY setelah mengabaikan kejadian nonarah, 0 selisih. Uji ini hanya memeriksa definisi episode. Tidak membuktikan perilaku broker, recovery aktual, PnL, jumlah fill maupun edge.<br />RC-13 tetap terpisah untuk kelayakan harga pending PYRAMIDING saat fill. RC-12 tidak memberikan pengecualian Q25. Tidak ada perubahan PRD, kode, terminal atau G7.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-51 RC-12 APPROVED · Grill RC-13 OPEN · PYRAMIDING LIMIT

Source: https://app.notion.com/p/446fe767ef7a814ea43cc05a10187efd

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a814ea43cc05a10187efd as of 2026-12-30T12:47:51.909Z:
<page url="https://app.notion.com/p/446fe767ef7a814ea43cc05a10187efd">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-51 RC-12 APPROVED · Grill RC-13 OPEN · PYRAMIDING LIMIT"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-51 · RC-12 APPROVED A — New Signal Episode · RC-13 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Satu kesempatan tambahan PYRAMIDING per episode baru. Tanpa parameter tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-13 · PYRAMIDING dan pending LIMIT · PROPOSED

Temuan P1 <mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan Q25, CI-01, OD-03.2/03.4, OD-Q9, FIA-G2, RC-04, RC-10, RC-11, RC-12 dan RC-16. Aturan satu episode sudah diputus. Bagian berikut menguji kelayakan harga dan belum mengubah MDR.

### Kasus pembeda

BUY di 1,1000, SL sah 1,0950, pasar 1,1050. BUY LIMIT tambahan 1,0980 bisa terisi saat posisi lama sudah rugi. Kasus lebih halus pada BUY LIMIT 1,1002 dengan spread 0,0003. Jika Ask tepat 1,1002 maka Bid bernilai 1,0999, sehingga posisi BUY lama sudah rugi satu pip sebelum biaya meski target berada di atas harga masuk.

### Opsi A · Validasi harga dan profit · rekomendasi

Aturan tetap tanpa input baru. VIRTUAL tetap default, BROKER opsional sesuai mandat. Yang dijamin adalah pemeriksaan sebelum otorisasi setiap tindakan EA. Harga fill aktual tetap memerlukan rekonsiliasi.

- 13.1 · Gunakan semua posisi EAX terverifikasi yang masih terbuka pada simbol, arah dan rangkaian PYRAMIDING yang sama sebelum tambahan. Setiap posisi acuan harus tetap profit neto positif dan terproteksi. Jangan menutupi rugi satu posisi dengan profit posisi lain. Posisi manual dan EA lain tidak menjadi acuan. Acuan hilang, cakupan berubah atau status tidak terbukti menahan tambahan terkait. Jangan mengubah pending tambahan menjadi entry awal.
- 13.2 · Uji quote aktual dan proyeksi pada harga pemicu legal. Untuk simbol dengan pemicu Ask/Bid, BUY memakai Bid proyeksi = target Ask dikurangi spread, SELL memakai Ask proyeksi = target Bid ditambah spread. Saat menyusun pending, gunakan batas spread efektif yang berlaku jika tersedia. Jika tidak tersedia, VIRTUAL dapat memakai spread aktual untuk simulasi awal dan wajib validasi langsung saat trigger. Untuk BROKER, tolak rencana jika proyeksi konservatif tidak dapat dibuat. Jangan membuat batas baru atau mengganti metode diam-diam. Periksa aturan instrumen. Harga penutupan acuan harus di sisi untung dari entry, belum menyentuh SL/TP lama, dan estimasi neto tiap acuan dalam mata uang akun harus > 0 setelah biaya relevan dihitung sekali. BE tepat gagal. Risiko order baru tetap mengikuti plafon inklusif RC-10.
- 13.3 · Ulangi validasi kondisi saat quote, proteksi, eksposur atau izin berubah. MARKET dan trigger VIRTUAL wajib lolos lagi tepat sebelum submit. Jika syarat hilang, hentikan VIRTUAL atau minta cancel sisa BROKER. Jangan memperlebar SL, mengejar harga, memulihkan pending batal atau memakai fallback MARKET. Pertahankan reservasi hingga hasil final.
- 13.4 · Order server dapat terisi saat gap, disconnect atau proses cancel. Rekonsiliasi posisi, deal dan volume termasuk partial. Verifikasi SL/TP, batalkan sisa terkait, tahan tambahan yang tidak lagi memenuhi syarat dan terapkan OD-03.2 serta RC-04. Kewajiban close lebih tinggi tetap menang. Jangan memicu REDUCE atau close hanya karena harga setelah fill turun. Bedakan bukti pada waktu fill dari quote saat notifikasi. Bila urutan tak terbukti, tandai untuk rekonsiliasi. Tidak ada retry atau kesempatan kedua dari episode lama.

### Opsi B · Hanya VIRTUAL untuk LIMIT tambahan PYRAMIDING

Tolak konfigurasi BROKER LIMIT khusus tambahan PYRAMIDING sejak validasi profil. Tetap jalankan pemeriksaan opsi A. Ini menghindari pending LIMIT tambahan yang masih hidup di server ketika terminal putus. Trigger VIRTUAL dapat terlewat saat offline dan tetap memiliki risiko perubahan harga selama pengiriman. Tidak mengubah SINGLE atau LAYERING.

### Kriteria uji desain

1. BUY lama 1,1000 dan target 1,0980 → tolak. Target 1,1002 dengan spread 0,0003 → tolak. SELL lama 1,1000 dan target 1,0998 dengan spread sama → Ask 1,1001, tolak.
2. BUY lama 1,1000, spread dua pip, biaya sintetis setara satu pip. Target 1,1003 → BE neto, tolak. Target 1,1004 → positif satu pip, lolos pemeriksaan profit jika proteksi tetap sah. Gate lain tetap wajib.
3. Dua BUY lama 1,1000 dan 1,1030 dengan Bid proyeksi 1,1020 → tolak meski laba gabungan positif. Acuan tertutup sebelum trigger → tidak ada tambahan. Cancel belum final → reservasi tetap. Fill terlambat → satu rekonsiliasi per volume unik.
4. Pemeriksaan aritmetika sintetis 11.808 kombinasi · BUY/SELL, selisih target −20 sampai +20, spread 0–5, biaya 0–3 dan SL terkunci 0–5 dalam unit harga diskrit. Predikat tanda arah dan rumus ambang BUY/SELL setara di seluruh kasus. Sebanyak 1.560 kasus lolos jika hanya membandingkan target dengan entry tetapi gagal setelah spread, biaya atau SL diperiksa. Grid mencakup kondisi batas, tanpa pembobotan pasar. Tidak menguji TP, nilai tick broker, konversi aktual, eksekusi atau profitabilitas.<br />[Aturan order MT5](https://www.metatrader5.com/en/terminal/help/trading/general_concept) · [Estimasi dalam mata uang akun](https://www.mql5.com/en/docs/trading/ordercalcprofit) · [Urutan transaksi](https://www.mql5.com/en/docs/event_handlers/ontradetransaction)<br />RC-13 menunggu pemilik. Runtime MT5 dan spesifikasi broker belum diverifikasi dalam pemeriksaan ini.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-52 RC-13 APPROVED · Grill RC-14 OPEN · CROSS dan LAYERING

Source: https://app.notion.com/p/446fe767ef7a81bba198e3da0ebe2e6a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81bba198e3da0ebe2e6a as of 2026-12-30T13:10:35.845Z:
<page url="https://app.notion.com/p/446fe767ef7a81bba198e3da0ebe2e6a">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-52 RC-13 APPROVED · Grill RC-14 OPEN · CROSS dan LAYERING"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-52 · RC-13 APPROVED A — Hybrid Validation · RC-14 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Tambahan PYRAMIDING memerlukan setiap acuan tetap profit neto positif dan terproteksi. VIRTUAL default, BROKER opsional sesuai 13.2. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-14 · CROSS dan LAYERING · PROPOSED

P1 · <mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan MDR-27, MDR-31, MDR-39, OD-03.1/03.2, S2, S4, RC-04, RC-11 dan RC-16. Usulan ini belum disahkan. RC-12/13 mengatur tambahan PYRAMIDING. Pada LAYERING, order lanjutan sudah termasuk dalam satu rencana dan anggaran awal.

### Opsi A · MARKET terlebih dahulu bila ada · rekomendasi

<b>14.1 · CROSS memicu satu kesempatan.</b> Pada evaluasi awal, seluruh syarat Directional wajib selaras sesuai S2 dan FPC-01. Catat semua sumber CROSS yang sah sebagai pemicu rencana. Setelah itu, NONE normal pada satu atau beberapa pemicu CROSS tersebut berarti tidak ada persilangan baru. Pending dalam rencana yang sama tetap dapat berlangsung. Pengecualian NONE tidak berlaku untuk STATE, EVENT yang kehilangan validitas, izin, data hilang, stale, konflik atau sinyal berlawanan. Jangan menyimpan CROSS yang sudah lewat untuk membentuk konsensus awal kemudian. Tidak ada perpanjangan, retry CROSS atau kesempatan kedua.<br /><b>14.2 · Validasi seluruh rencana dan cadangkan sekali.</b> Pada MARKET\_LIMIT, MARKET\_STOP dan ALL operasional, kirim MARKET terlebih dahulu. LIMIT/STOP sudah ditentukan pada kesempatan awal, namun jangan aktifkan VIRTUAL atau kirim pending BROKER sebelum fill positif MARKET terbukti, sisa order itu final, proteksi terverifikasi dan semua gate lolos kembali. Gunakan harga, volume dan expiry asli. Jangan mengejar trigger yang terlewat. LIMIT\_STOP tidak memerlukan fill MARKET. Kedua pending dapat diproses dalam rencana semula. Satu pending gagal ditempatkan secara final → hentikan pemasangan dan batalkan sisa rencana terkait agar komposisi tidak berubah diam-diam. Kelola setiap volume yang telah terisi.<br /><b>14.3 · Bedakan penolakan dari ketidakpastian.</b> MARKET ditolak final tanpa fill, termasuk requote tanpa eksekusi yang sudah terbukti → akhiri kesempatan, batalkan seluruh sisa terkait dan tunggu sinyal baru. Tanpa fallback. Respons hilang, timeout lokal atau urutan transaksi meragukan → tahan langkah baru dan reservasi terkait, rekonsiliasi, jangan kirim ulang. Bila terbukti fill positif, lanjutkan 14.2 hanya bila kesempatan masih aktif. Veto atau expiry selama menunggu mengakhiri hak entry walau kemudian ditemukan fill. Lindungi fill tersebut menurut OD-03.2. Tidak ada pembukaan ulang sesudah cancel.<br /><b>14.4 · Batas pembatalan.</b> Partial positif mengonsumsi kesempatan untuk rencana baru. Batalkan hanya sisa volume dari order yang terisi sebagian. Lindungi fill segera, pertahankan reservasi sisa sampai hasil final. Order lain yang sudah direncanakan tetap bisa berjalan sesuai 14.2. Jangan membesarkan volume, mengalihkan anggaran tidak terpakai, membuat pengganti atau mengejar kekurangan. Jika ada veto tingkat kesempatan, arah berbalik, syarat wajib hilang, risiko gagal atau expiry, batalkan seluruh sisa kesempatan yang sama. Expiry menang atas trigger. Jangan menutup posisi terisi hanya karena expiry. Hormati kewajiban close dan proteksi yang lebih tinggi.

### Alternatif B · Order independen

Izinkan LIMIT atau STOP yang sudah terencana berjalan meski MARKET gagal final nol fill jika semua gate tetap lolos. Memungkinkan perubahan MARKET\_LIMIT menjadi eksposur LIMIT saja. Perlu memisahkan hasil strategi yang kehilangan salah satu order. Tidak direkomendasikan. Tidak ada parameter runtime tambahan pada opsi A.

### Contoh keputusan

10.00 · E1 CROSS M5 dan E2 CROSS M1 BUY valid. Rencana MARKET\_LIMIT menyisihkan dua porsi. 10.01 · E2 NONE normal. Rencana tetap sah jika seluruh syarat lain terpenuhi. Jika MARKET 0,10 lot hanya terisi 0,04, verifikasi SL/TP dan batalkan sisa 0,06. Setelah final dan gate kembali lolos, LIMIT 0,10 yang direncanakan tetap berukuran 0,10. Volume total maksimum contoh 0,14 jika tidak ada fill tambahan saat cancel. Jika news mulai 10.02, sisa pending dibatalkan. Jika belum ada veto dan trigger tepat saat expiry 10.05, expiry tetap menang.

### Pemeriksaan sintetis · opsi A

12/12 kasus klasifikasi sesuai hasil yang diharapkan pada tabel keputusan sederhana. Setiap kasus terpisah dan mengasumsikan prasyarat lain sah. Lanjut berarti izin memeriksa langkah berikutnya. Tunggu tidak mengizinkan submit. Akhiri hanya mengakhiri hak menambah risiko pada kesempatan itu. Kepastian volume, reservasi dan proteksi tetap wajib.

- Lanjut · CROSS kembali NONE, CROSS tetap searah, partial dengan sisa final dan proteksi sah, LIMIT\_STOP tanpa MARKET.
- Tunggu · hasil MARKET ambigu, partial dengan sisa belum final.
- Akhiri · CROSS berlawanan, data wajib invalid, penolakan final nol fill, expiry saat trigger, veto saat menunggu, veto pulih sesudah pembatalan.<br />Batas bukti · Pemeriksaan ini belum menguji MT5, eksekusi broker, duplikasi notifikasi, pemasangan pending kedua yang gagal atau restart. Status runtime NOT VERIFIED. [OrderSend](https://www.mql5.com/en/docs/trading/ordersend) · [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction) · [Kode hasil server](https://www.mql5.com/en/docs/constants/errorswarnings/enum_trade_return_codes).<br />RC-14 menunggu pemilik. PRD dan development HOLD. G7 tetap tersegel.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-53 RC-14 APPROVED · Grill RC-15 OPEN · Retry dan konfirmasi ulang

Source: https://app.notion.com/p/446fe767ef7a817cbdb0d4c3947a304f

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a817cbdb0d4c3947a304f as of 2026-12-30T13:18:48.647Z:
<page url="https://app.notion.com/p/446fe767ef7a817cbdb0d4c3947a304f">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-53 RC-14 APPROVED · Grill RC-15 OPEN · Retry dan konfirmasi ulang"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-53 · RC-14 APPROVED A — MARKET FIRST · RC-15 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Bila MARKET termasuk dalam rencana LAYERING, proses dahulu. LIMIT\_STOP tetap tanpa MARKET. Tanpa parameter tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-15 · Waktu retry dan konfirmasi ulang · PROPOSED

P1 · <mention url="https://app.notion.com/p/446fe767ef7a81b1a3d1f434ca4733b5">01 — Codex CLI Independent Audit</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan S2, S3.1–3.4, K05, FPC-02, OD-Q3, OD-04.2 dan FIA-G2. Dua hal perlu ditegaskan. Kapan bar penuh pertama selesai jika veto berakhir di tengah bar? Apakah satu evaluasi FPC-02 tetap berlaku saat retry habis setelah veto berakhir tetapi sebelum bar itu tutup?

### Opsi A · Satu bar penuh dan satu evaluasi · rekomendasi

<b>15.1 · Spread saja.</b> Untuk entry normal pra-submit yang terhambat sementara, tenggat eksklusif tetap waktu penolakan pertama ditambah satu periode TF Directional aktif tercepat. Bila hanya spread yang menghambat, periksa kembali segera setelah normal sebelum tenggat. Jangan menunggu bar berikutnya atau memulai ulang waktu. Tepat pada tenggat, retry biasa sudah berakhir.<br /><b>15.2 · Filter yang mewajibkan K05.</b> Gunakan TF tercepat dari slot aktif PIN entry Directional aktif per simbol. Setelah veto relevan terakhir selesai, gunakan bar valid pertama yang waktu bukanya sama dengan atau sesudah waktu bebas veto. Evaluasi ketika penutupan bar itu terkonfirmasi. Jika veto berakhir tepat saat bar dibuka dan kondisi bebas veto terbukti sejak pembukaan, bar itu dihitung. Jika berakhir di tengah bar, abaikan bar yang sedang berjalan. Gunakan batas bar aktual simbol menurut waktu server. Tidak perlu menunggu TF lain tutup serempak. Filter saja tidak memulai retry.<br /><b>15.3 · Filter muncul ketika retry masih aktif.</b> Jika veto K05 mulai sebelum tenggat retry, pertahankan hak satu evaluasi FPC-02 sampai penutupan bar penuh pertama bebas veto, termasuk bila retry habis selama menunggu bar tersebut. Tenggat retry awal tidak bergeser. Bila veto K05 lain muncul sebelum evaluasi, hitung bar penuh dari berakhirnya veto terakhir dengan hak yang sama. Tidak menumpuk evaluasi. Veto yang baru mulai tepat pada atau sesudah tenggat tidak menghidupkan kembali kesempatan yang sudah berakhir.<br /><b>15.4 · Validasi dan akhir kesempatan.</b> Evaluasi khusus FPC-02 sekali untuk STATE atau EVENT asli yang masih sah, selaras, belum dikonsumsi dan belum disubmit. Periksa umur pada TF sumber, izin, data, spread, risiko dan proteksi aktual. Expiry menang termasuk saat waktunya sama. Jika evaluasi gagal, akhiri kesempatan tanpa retry berikutnya. Tidak ada pemulihan CROSS lampau, pending batal atau request ambigu. Hasil broker yang meragukan tetap direkonsiliasi. Reversal mengikuti OD-04.2 secara terpisah. Tidak ada parameter baru.

### Kasus pembeda · M5 waktu server

Penolakan karena spread pukul 10.02 memberi tenggat 10.07 eksklusif. Angka berikut adalah contoh waktu efektif filter, bukan perubahan durasi news.

- Hanya spread dan normal 10.06.59 → evaluasi segera jika syarat lain lolos. Normal tepat 10.07 → selesai.
- Veto aktif 10.04–10.06. Retry biasa habis 10.07 saat menunggu K05. Bar penuh 10.10–10.15. STATE sah → satu evaluasi 10.15. EVENT berakhir tepat 10.15 → tidak ada entry. Spread masih buruk 10.15 → selesai tanpa retry.
- Izin kembali tepat 10.05 → konfirmasi 10.10. Izin kembali 10.05.01 → konfirmasi 10.15. Izin baru kembali 10.30 → konfirmasi 10.35 seperti contoh MDR-40.
- Jika saat menunggu ada veto berikutnya yang baru berakhir 10.11, evaluasi paling awal 10.20. Umur sinyal asli tetap berjalan. Tidak ada evaluasi susulan pada bar yang terlewat.

### Alternatif B · Tunggu durasi berjalan

Menghitung lima menit dari 10.06 memberi 10.11. Pada saat itu bar 10.10–10.15 masih berjalan. Alternatif ini mengubah syarat satu bar penuh K05 dan tidak direkomendasikan.

### Bukti terbatas

Uji aritmetika sintetis pada M1, M3, M5, M10, M15 dan M30 dengan grid bar beraturan. Untuk setiap detik dalam satu jam per TF, pemilihan bar dari daftar waktu bukanya sesuai dengan hasil pembulatan waktu ke awal bar berikut yang memenuhi syarat lalu ditambah satu periode. 21.600 perbandingan, 0 selisih. Dua belas kasus terpisah mengenai tenggat, jenis sinyal, veto dan expiry sesuai hasil yang diharapkan. Pemeriksaan tidak menguji sesi terputus, DST, keterlambatan data, MT5, broker atau implementasi produksi. RC-15 menunggu persetujuan. RC-16 sudah tercatat pada MDR-47. Pembahasan berikutnya RC-17.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-54 RC-15 APPROVED · Grill RC-17 OPEN · Libur, DST dan kalender

Source: https://app.notion.com/p/446fe767ef7a81f9bb1ddb650a9e375a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81f9bb1ddb650a9e375a as of 2026-12-30T13:24:33.401Z:
<page url="https://app.notion.com/p/446fe767ef7a81f9bb1ddb650a9e375a">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-54 RC-15 APPROVED · Grill RC-17 OPEN · Libur, DST dan kalender"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-54 · RC-15 APPROVED A — Full Closed Bar · RC-17 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Spread saja dievaluasi segera saat normal sebelum tenggat. K05 memakai bar penuh pertama setelah veto terakhir. Satu evaluasi khusus FPC-02, tanpa parameter tambahan. RC-16 sudah disahkan dalam MDR-47. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-17 · Libur, sesi pendek, DST dan kalender berita · PROPOSED

P1 · <mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a81b1a3d1f434ca4733b5">01 — Codex CLI Independent Audit</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan S1, S5.3, FPC-06, RC-05, RC-11, RC-14 dan RC-15. Keputusan yang diminta adalah tindakan sebelum penutupan khusus dan aturan waktu yang konsisten tanpa menambah parameter.

### 17.1 · Jadwal perdagangan dan kewenangan

Gunakan jadwal sesi per simbol broker dan pengecualian bertanggal yang dapat diverifikasi untuk server dan instrumen terkait. Jadwal khusus yang sah mengoreksi jam mingguan pada tanggal itu saja. WIB hanya tampilan. Catat asal jadwal, cakupan tanggal, pembaruan dan status validasi. Hari libur kalender ekonomi, pasar sepi atau koneksi terputus tidak membuktikan penutupan broker. Bila jam wajib tidak dapat dipercaya, tahan entry terdampak, batalkan pending entry terkait sesuai mandat, berikan peringatan dan periksa ulang otomatis. Jangan menciptakan CLOSE ALL dari ketidakpastian data. Mandat proteksi atau close yang sudah sah tetap mengikat.

### 17.2 · Opsi A · Gunakan dua kebijakan yang sudah ada

- Libur penuh terkonfirmasi menghapus setidaknya satu hari perdagangan normal simbol di antara penutupan dan pembukaan berikutnya. Gunakan aksi dan waktu pengaman Weekend efektif. Default CLOSE ALL hanya posisi managed simbol terdampak. Acuan adalah penutupan terakhir sebelum libur dan pembukaan riil terjadwal berikutnya. Tidak ada ambang 24 jam buatan.
- Early close yang hanya memendekkan hari perdagangan dan tidak bersambung dengan libur penuh atau akhir pekan mengikuti kebijakan Rollover efektif pada jam tutup dan buka yang disesuaikan. Default MANAGE ONLY. Jangan menganggap maintenance intraday sebagai early close.
- Early close yang bersambung dengan libur penuh atau weekend mengikuti satu interval panjang dari penutupan yang dimajukan. Gabungkan veto aktif, jangan menjumlahkan durasi. CLOSE ALL terotorisasi menang atas MANAGE ONLY. Batalkan pending terkait dan tahan reservasi hingga final. Penutupan yang belum terlaksana karena pasar tutup tetap menjadi kewajiban saat eksekusi memungkinkan. Jangan mengirim permintaan ganda. Jangan menutup simbol lain hanya karena libur lokal.
- Sebelum membuka kembali entry, tunggu pasar benar-benar buka, jadwal dan feed valid, rekonsiliasi tuntas serta veto berakhir. Terapkan K05 dan RC-15 untuk jadwal khusus ini. Tidak ada pengaktifan ulang pending batal.<br /><b>Alternatif B</b> · Gunakan kebijakan Rollover untuk libur tengah minggu termasuk libur penuh, kecuali jika bersambung dengan weekend. Default MANAGE ONLY mempertahankan posisi selama libur penuh dengan risiko gap saat buka. Opsi A direkomendasikan untuk menghindari penahanan lintas hari libur secara default. Keduanya memakai konfigurasi yang sudah ada.

### 17.3 · Jam berulang dan jam hilang saat DST

Jadwal ditentukan dengan waktu server. Petakan setiap jendela bertanggal ke waktu absolut menggunakan offset broker yang berlaku pada setiap instan. Gunakan interval awal inklusif, akhir eksklusif. Pada jam berulang, pertahankan kedua bagian yang nyata bila didukung jadwal broker. Pada jam hilang, abaikan menit yang tidak pernah terjadi. Jangan geser otomatis ke jam lain. Gabungkan hanya interval yang tumpang tindih atau bersambung setelah dipetakan. Proses aksi akhir sekali per interval gabungan, termasuk saat restart. Jika urutan atau offset tidak terbukti, blokir entry terkait. Jam lokal VPS tidak menentukan jadwal. Ketentuan ini tidak membuka perdagangan di luar hari atau sesi yang diizinkan.

### 17.4 · Session Filter ON tanpa window

Pertahankan S1.2. Setelah pewarisan global → cluster → simbol, bila filter ON tetapi tidak ada window aktif, blokir entry simbol terkait. Beri peringatan jelas saat validasi profil dan tampilkan NO WINDOW pada Dashboard. Jangan otomatis mengubah filter menjadi OFF atau menutup posisi hanya karena window kosong. OFF mengikuti sesi broker dengan filter dan proteksi lain tetap berlaku.

### 17.5 · Kalender berita

Saat filter berita aktif, bedakan CLEAR, BLOCK dan NA sesuai bukti. CLEAR hanya bila permintaan sukses, lengkap, masih berlaku, waktu dan pemetaan simbol benar serta tidak ada event yang memblokir. Periksa juga event yang sudah lewat tetapi periode sesudahnya masih aktif. BLOCK bila ada event relevan dalam interval larangan, default HIGH 30 menit sebelum dan sesudah. NA bila bukti valid tidak tersedia, termasuk timeout tanpa cakupan cadangan sah, respons parsial, data kedaluwarsa atau pemetaan tidak terbukti. NA menahan entry terdampak. Jangan menghapus veto yang diketahui karena pembaruan gagal. Tampilkan alasan, sumber dan waktu terakhir berhasil. Tautan cadangan informatif saja, tanpa bypass otomatis. Kalender berita dan jadwal sesi broker memiliki fungsi terpisah.

### Contoh dan kriteria penerimaan

- Waktu server sintetis · Tutup Senin 23.50, Selasa libur penuh, buka Rabu 00.00. Dengan default 90 menit di kedua sisi, blokir sejak Senin 22.20 sampai Rabu 01.30 eksklusif. Mulai close terotorisasi pada 22.20 menurut A. Jika bebas veto tepat 01.30 dan bar M5 valid, evaluasi paling awal 01.35. Simbol lain mengikuti jadwal masing-masing.
- Tutup lebih awal Rabu 18.00, buka Kamis 00.00 tanpa melewatkan satu hari perdagangan. Default MANAGE ONLY mulai 16.30 hingga 01.30. Jika hari berikutnya libur penuh, gunakan kebijakan libur panjang.
- Window 02.15–02.45, offset turun dari UTC+3 ke UTC+2 pukul 00.00 UTC. Dua interval terpisah, 23.15–23.45 UTC hari sebelumnya dan 00.15–00.45 UTC. Kenaikan kebalikan pada saat yang sama menghilangkan window itu. Tidak ada aksi akhir untuk window yang tidak pernah terjadi.
- Kalender sukses kosong dan cakupan terbukti → lolos gate berita saja. Kegagalan tanpa data cadangan valid → NA. Filter ON tanpa window → NO WINDOW. Gangguan koneksi saja tidak memicu CLOSE ALL.<br />Uji sintetis · 8/8 titik batas waktu libur dan 4/4 kasus proyeksi DST sesuai hasil yang diharapkan, termasuk dua window yang melintasi perubahan offset. Baru aritmetika interval. Kalender broker aktual, ketersediaan offset bertanggal, reliabilitas feed, restart, eksekusi dan Strategy Tester masih NOT VERIFIED.

### Referensi teknis

[SymbolInfoSessionTrade](https://www.mql5.com/en/docs/marketinformation/symbolinfosessiontrade) menerima hari dalam minggu. Pembuktian pengecualian bertanggal memerlukan bukti tambahan dari broker. [CalendarValueHistory](https://www.mql5.com/en/docs/calendar/calendarvaluehistory) membedakan jumlah data yang tersedia, galat dan data tidak lengkap. [TimeDaylightSavings](https://www.mql5.com/en/docs/dateandtime/timedaylightsavings) mengikuti pengaturan komputer.<br />RC-17 masih menunggu keputusan. Tidak mengubah kewenangan trading atau membuka G7.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-55 RC-17 APPROVED · Grill RC-18 OPEN · Reload dan Emergency Stop

Source: https://app.notion.com/p/446fe767ef7a81528254f35e3c722474

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81528254f35e3c722474 as of 2026-12-30T13:33:24.825Z:
<page url="https://app.notion.com/p/446fe767ef7a81528254f35e3c722474">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-55 RC-17 APPROVED · Grill RC-18 OPEN · Reload dan Emergency Stop"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-55 · RC-17 APPROVED A — Hybrid Calendar · RC-18 OPEN</b><br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · Libur penuh mengikuti Weekend. Early close tersendiri mengikuti Rollover. Tanpa parameter tambahan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## Final Owner Grill RC-18 · Reload profil, pemulihan dan Emergency Stop · PROPOSED

P1 · <mention url="https://app.notion.com/p/446fe767ef7a81e2b890ed5c877294e7">02 — Antigravity Independent Initial Review</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a8110a871ef03e8424620">04 — Final Reconciliation & Readiness Verdict</mention>. Acuan S5.1–5.4, OD-02.1–02.4, OD-Q6, OD-Q12, RC-05, AD-01–03, RC-11–15 dan RC-17. Dua pertanyaan tersisa menyangkut cakupan perubahan generation\_id dan independensi kunci darurat ketika profil atau data basket rusak.

### Opsi A · Perubahan selektif dan kunci darurat independen

<b>18.1 · Bedakan profil dan sumber sinyal.</b> Validasi seluruh profil sebelum aktivasi. Catat revisi profil untuk audit. Bandingkan konfigurasi efektif sesudah pewarisan untuk setiap pasangan simbol dan slot E1–E3, R1, X1. Ubah generation\_id hanya jika provider, versi, parameter, peran, aktivasi, aturan interpretasi, mode sinyal, umur atau slot TF efektif berubah. Satu perubahan TF memperbarui generasi PIN terkait. A → B → A tetap tiga generasi berbeda. Profil ditolak tidak mengubah generasi yang sah. Jika identitas tidak terbukti, tahan entry terkait sampai validasi dan baseline selesai. Satu jalur controlled reload, tanpa hot-swap.<br /><b>18.2 · Batasi dampak perubahan.</b> Batalkan hak sinyal lama dan sisa pending EAX yang bergantung pada PIN yang berubah, termasuk perubahan susunan PIN atau izin. Bentuk baseline baru tanpa menciptakan entry historis atau close X1 dari sinyal lama. Slot dan simbol lain mempertahankan riwayat. Perubahan tampilan saja tidak memicu order, pembatalan atau episode baru. Edit risiko, sesi, spread atau aturan order tidak mereset PIN. Uji ulang setiap rencana terdampak menurut konfigurasi baru. Pertahankan hanya bila masih sesuai dan haknya terbukti, tanpa mengubah harga, lot atau expiry. Jika tidak, batalkan sisa terkait dan tahan reservasi hingga final. Jangan memperbarui umur, cooldown, kesempatan atau hak retry. Batas risiko yang diperketat tanpa fill baru tidak dengan sendirinya memicu REDUCE. Perubahan scope tetap mengikuti otorisasi AD-01. Saat restart, prioritas pemulihan dan AUTO\_CANCEL selama fallback tetap berlaku.<br /><b>18.3 · Lindungi otorisasi terpisah.</b> Gunakan satu mekanisme simpan dan validasi untuk tiga kelompok data kritis yang dapat dipulihkan sendiri-sendiri. Otorisasi mencakup Emergency Stop, PAUSED, HALT dan batas hak sebelumnya. Account Guard memuat batas dan floor akun. Basket memuat siklus, peak, floor serta kewajiban CLOSING. Jangan menaruh status Emergency Stop hanya di profil atau basket. Kaitkan bukti dengan akun, server dan identitas instans yang stabil lintas reload. Catat urutan dan periksa integritas serta konsistensi antarkelompok sebelum memperbolehkan entry. Skema fisik dan ketahanan tulis saat crash perlu pembuktian tersendiri.<br />Saat Emergency Stop diaktifkan, segera blokir entry, simpan kunci secara independen dan jalankan pembatalan serta close sesuai mandat. Kegagalan menyimpan memicu alarm dan tetap memblokir entry. Bukti STOP tidak boleh dikalahkan oleh salinan lama yang menyatakan AUTO. Hanya reset manual yang lebih baru dan terverifikasi dapat melepas STOP. Reset tidak menghapus kewajiban close atau otomatis memberi hak entry. Status otorisasi yang tidak dapat dibuktikan menahan entry tanpa menciptakan perintah likuidasi baru.<br /><b>18.4 · Pulihkan dengan hak minimum yang terbukti.</b> Periksa identitas dan kunci sebelum mengizinkan entry, termasuk bila validasi profil gagal. Akun atau server berbeda → DISARMED, tanpa tindakan berdasarkan mandat akun lama. STOP terbukti aktif → pertahankan kunci dan tuntaskan tindakan pada target terverifikasi meski profil baru ditolak atau basket rusak. Hindari close ganda. Jika cakupan tidak terbukti, karantina target ambigu. Profil invalid menahan entry dan mempertahankan kewajiban proteksi lama yang terbukti. Gangguan sementara → PROTECTION sesuai kewenangan, AUTO\_CANCEL, rekonsiliasi otomatis. Hilangnya bukti proteksi basket wajib secara permanen → OD-Q6 untuk target managed terverifikasi. Statistik rusak saja → PARTIAL. Pulihkan AUTO\_RESUME hanya jika seluruh bukti dan gate bersih serta sebelumnya diizinkan. Jangan menghapus PAUSED, HALT atau PROTECTION eksplisit. Tidak ada parameter baru.

### Kasus penentu

- XAUUSD E1 berubah dari M5 ke M15. Baseline E1 dan pending yang bergantung padanya diperbarui sesuai aturan. NAS100 tidak kehilangan episode karena perubahan itu.
- Profil hanya mengubah Dashboard FULL ke HIDDEN. Tidak timbul sinyal baru. Menurunkan cap risiko mengharuskan validasi pending walaupun generasi PIN tidak berubah.
- Operator menekan Emergency Stop, VPS restart, profil baru REJECT dan data basket rusak. Jika identitas, kunci dan mandat target terbukti, STOP tetap aktif, pending managed dibatalkan dan close dilanjutkan sesuai kewenangan. Pemulihan profil dan basket tidak melepas kunci.
- Jika arsip otorisasi terbaru hilang dan salinan lama AUTO tidak terbukti mutakhir, tahan entry serta rekonsiliasi. Jangan menebak STOP aktif atau menganggap AUTO aman. Jika tidak ada bukti yang bisa dipulihkan, perlu konfirmasi manual sebelum entry dapat dipertimbangkan.

### Pemeriksaan desain

12/12 skenario sintetis klasifikasi status utama cocok dengan tabel harapan. Cakupan meliputi STOP dengan data sehat atau rusak, beda akun, otorisasi meragukan, profil invalid, guard usang, basket hilang sementara atau permanen, AUTO sah, PAUSED, PROTECTION dan HALT. Pengujian belum mencakup berkas nyata, crash di tengah penulisan, kegagalan penyimpanan, notifikasi broker atau paritas MT5. Seluruhnya NOT VERIFIED di runtime.<br /><b>Alternatif B</b> · Reset semua PIN setiap perubahan profil operasional. Lebih sederhana dalam pemilihan cakupan tetapi dapat membatalkan pending simbol lain yang masih sah. Isolasi otorisasi tetap diperlukan. Opsi A direkomendasikan untuk menjaga kontinuitas tanpa memberi hak baru.<br />RC-18 menunggu persetujuan pemilik. RC-19 berikutnya membahas CROSS pada beberapa TF internal satu PIN. PRD dan development HOLD. G7 tetap tersegel.
</content>
</page>