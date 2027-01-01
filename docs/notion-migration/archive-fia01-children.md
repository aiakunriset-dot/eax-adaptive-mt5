# FIA-01 nested original reports

## Codex CLI — Laporan Asli FIA-01 (MDR-20261230-29)

Source: https://app.notion.com/p/446fe767ef7a81e1a08fe71d133740d5

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81e1a08fe71d133740d5 as of 2026-12-30T03:23:19.990Z:
<page url="https://app.notion.com/p/446fe767ef7a81e1a08fe71d133740d5">
<ancestor-path></ancestor-path>
<properties>
{"title":"Codex CLI — Laporan Asli FIA-01 (MDR-20261230-29)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Provenansi Eksekusi Primer Codex CLI (Read-Only · Sesi Baru)</b> · <code>codex-cli 0.180.0</code> · Model: <code>gpt-6.3-astra</code> · Effort: <code>high</code> · Sandbox: <code>read-only</code> · Approval policy: <code>never</code> · Thread/Session ID: <code>01a2c4f4-acfe-7251-9f80-db9f4b81ab08</code> · Exit Code: <code>0</code> · Durasi: <code>2m56s</code> · Token: <code>in=309,851 (cached=280,627), out=6,063, reason=1,354</code> · Kata: <code>1,628</code> (batas ≤1700) · Bytes: <code>11,919</code> · SHA-256: <code>b33cc0f4bc14af885b7329564971898d0c322b01e5a13db5230345a9b33fb115</code> · Basis: <code>MDR-20261230-29</code> + <code>FH-02</code>. <i>Di bawah ini adalah teks laporan asli Codex CLI 100% verbatim.</i>

---

<b>Basis audit:</b> MDR-20261230-29 dan FH-02<br /><b>Tanggal:</b> 30 Desember 2026<br /><b>Status:</b> HOLD · NOT READY / DISARMED

## 1. Kesimpulan eksekutif

Audit menemukan <b>7 celah kontrak residual, terdiri dari 4 Critical dan 3 Major</b>. Amendemen 24–29 menyelesaikan sejumlah konflik arsitektur, tetapi belum sepenuhnya menentukan perilaku ketika beberapa aturan berlaku bersamaan.

Risiko terbesar berada pada finalitas bukti fill pertama, penghitungan posisi fisik akibat partial fill, mitigasi pelanggaran risiko aktual, serta pemulihan kewajiban proteksi.

Seluruh koreksi berikut berstatus <b>PROPOSED</b>, tanpa parameter baru. Tidak ada keputusan pemilik yang diubah.

## 2. Metode dan batas pemeriksaan

Kedua snapshot dibaca penuh. Keputusan terbaru diterapkan per topik. Pernyataan historis dan rekomendasi auditor sebelumnya dipisahkan dari keputusan eksplisit.

Pemeriksaan Python murni dalam memori mencakup 21 pasangan konfigurasi, 648 kombinasi alokasi risiko, 256 kombinasi kondisi fallback, enam permutasi bukti pembuka, serta enam permutasi laporan partial fill dan finalisasi dengan duplikasi.

Hasil tersebut merupakan pemeriksaan model sintetis. Implementasi EA, persistensi, broker dan profitabilitas belum diverifikasi.

## 3. Temuan kontrak residual

### FIA-01-01 — Critical \| CI-04 × CI-03 × CI-08

<b>Finalitas CycleRiskBase sebelum seluruh bukti tersedia</b>

<b>Dasar:</b> MDR-28, “Jangan memilih minimum dari data parsial.” OD-Q4, “Entry berikutnya tidak mengubah basis aktif.”

<b>Counterexample:</b> A dan B dilaporkan memiliki waktu eksekusi 100 ms dengan snapshot 950 dan 920. Urutan tidak terbukti. Sistem memilih 920. Setelah restart ditemukan C dengan waktu 99 ms dan snapshot 980.

<b>Dua hasil:</b> Basis tetap 920 menghasilkan SL 5% sebesar 46. Kronologi lengkap menghasilkan basis 980 dan SL 49. Pada net −47, keputusan close berbeda.

<b>Dampak:</b> Komit prematur dapat menghasilkan penutupan yang tidak dapat dibatalkan.

<b>Koreksi:</b> Definisikan bukti finalitas himpunan fill pembuka sebelum komit. Selama belum terbukti lengkap, gunakan OD-Q6. Bukti baru yang bertentangan dengan komit terverifikasi harus memicu rekonsiliasi insiden, tanpa penggantian basis diam-diam.

<b>Uji:</b> Enam permutasi A/B/C, restart pada setiap tahap, duplikasi dan snapshot rusak. Basis final 980 harus konsisten. Tanpa C, seri lengkap menghasilkan 920.

### FIA-01-02 — Critical \| CI-01 × CI-02 × CI-06

<b>Satu reservasi order dapat berkembang menjadi beberapa posisi fisik</b>

<b>Dasar:</b> OD-Q5, “Hitung posisi fisik termasuk BE” dan “Jangan hitung ganda saat partial fill.”

<b>Counterexample:</b> MaxPosPerSymbol = 2. Dua order A/B masing-masing memiliki reservasi satu slot. A terisi 0,4 menjadi P1. Saat pembatalan, sisa 0,6 menghasilkan P2 terpisah pada skenario hedging. B kemudian menghasilkan P3.

<b>Dua hasil:</b> Penghitungan berdasarkan order menghasilkan dua slot. Penghitungan fisik menghasilkan tiga posisi.

<b>Dampak:</b> Cap dapat terlampaui meskipun validasi awal berhasil.

<b>Koreksi:</b> Bedakan reservasi volume dari kapasitas posisi fisik. Hitung seluruh fragmen aktual dan potensi fragmen tambahan yang dapat dibuktikan. Jika eksklusivitas tidak terjamin, hentikan tambahan risiko dan rekonsiliasi.

<b>Uji:</b> Jalankan skenario fill dengan identitas posisi sama dan berbeda. Pastikan seluruh fragmen terlindungi, reservasi tidak hilang, dan pelampauan cap terdeteksi.

### FIA-01-03 — Critical \| CI-02 × CI-06 × CI-08

<b>Mitigasi risiko setelah seluruh order terisi belum deterministik</b>

<b>Dasar:</b> OD-03.2, “Jika batas risiko terlampaui, mitigasi sesuai aturan risiko.” MDR-25 menetapkan penolakan sebelum submit.

<b>Counterexample:</b> Cap simbol 40. Dua order masing-masing direncanakan berisiko 20. Setelah slippage, risiko efektif menjadi 20 dan 23. Semua order sudah final, proteksi valid, tanpa pending tersisa.

<b>Dua hasil:</b> Pertahankan eksposur 43 sambil memblokir tambahan, atau kurangi eksposur sampai maksimum 40.

<b>Dampak:</b> Pelanggaran dapat bertahan tanpa aturan tindakan yang seragam.

<b>Koreksi:</b> Tetapkan hierarki mitigasi setelah penghentian entry dan pembatalan sisa. Tentukan kewenangan pengurangan posisi ketika pelanggaran tetap terjadi.

<b>Uji:</b> Risiko 39, 40 dan 43, dengan serta tanpa pending. Verifikasi tindakan, prioritas target, biaya aktual dan pencegahan close ganda.

<b>Memerlukan pemilik:</b> Persetujuan tindakan pengurangan eksposur dan prioritas posisi apabila belum tercakup mandat proteksi.

### FIA-01-04 — Major \| CI-01 × CI-05

<b>Fallback MARKET pada LAYERING LIMIT\_STOP</b>

<b>Dasar:</b> MDR-27, “Tidak boleh menambah order di luar rencana.” OD-03.3 mengizinkan MARKET satu kali setelah expiry alami.

<b>Counterexample:</b> LAYERING LIMIT\_STOP, fallback MARKET aktif. Kedua pending kedaluwarsa alami, nol fill, seluruh gate valid.

<b>Dua hasil:</b> MARKET dikirim sebagai fallback terkonfigurasi, atau ditolak karena metode tersebut tidak termasuk rencana LIMIT\_STOP.

<b>Dampak:</b> Profil identik menghasilkan eksposur dan hasil riset berbeda.

<b>Koreksi:</b> Nyatakan apakah fallback merupakan cabang kontingensi yang wajib dicatat sebelum entry pertama. Sampai ruang lingkupnya dipastikan, jangan mengonversi metode secara implisit.

<b>Uji:</b> Ulangi untuk keempat kombinasi LAYERING, dengan nol fill, partial, veto, manual cancel dan expiry tidak serempak.

<b>Memerlukan pemilik:</b> Konfirmasi apakah MARKET kontingensi sah di luar metode primer yang dipilih.

### FIA-01-05 — Major \| CI-06 × CI-02

<b>Late fill yang menambah volume target selektif lama</b>

<b>Dasar:</b> MDR-29, “kelola posisi baru di luar target selektif.” OD-Q12 mewajibkan validasi ulang perubahan material.

<b>Counterexample:</b> CLOSE PROFIT mengonfirmasi P1 sebesar 0,4 lot. Permintaan close dikirim. Sebelum penyelesaian, late fill 0,6 memperbesar posisi beridentitas sama menjadi 1,0 lot.

<b>Dua hasil:</b> Menutup 0,4 sesuai volume konfirmasi atau seluruh 1,0 berdasarkan identitas posisi.

<b>Dampak:</b> Mandat selektif dapat meluas tanpa konfirmasi baru.

<b>Koreksi:</b> Simpan identitas dan volume target yang disetujui. Rekonsiliasi realisasi close secara kumulatif. Perubahan material sebelum pengiriman membatalkan konfirmasi lama. Volume tambahan mengikuti MANAGE sepanjang tidak ada kewajiban close lebih tinggi.

<b>Uji:</b> Late fill sebelum dan sesudah pengiriman close, identitas sama dan berbeda, duplikasi serta restart. Pastikan pending independen tetap utuh.

### FIA-01-06 — Major \| CI-07 × CI-10

<b>Batas waktu retry belum memiliki konvensi interval eksplisit</b>

<b>Dasar:</b> OD-Q3, “Batas maksimum satu bar TF Directional aktif tercepat.”

<b>Counterexample:</b> TF M5. Spread pertama kali memblokir pukul 10.02 dan normal kembali 10.06. Sinyal masih valid.

<b>Dua hasil:</b> Jendela berakhir pada penutupan bar 10.05, atau setelah durasi lima menit pada 10.07.

<b>Dampak:</b> Keputusan entry dan reproduksibilitas backtest berbeda.

<b>Koreksi:</b> Gunakan durasi satu TF sejak penolakan pertama untuk retry normal, dengan interval awal inklusif dan akhir eksklusif. Pertahankan aturan bar penuh K05 secara terpisah.

<b>Uji:</b> Evaluasi 10.04.59, 10.05, 10.06 dan 10.07. Ulangi dengan expiry sinyal lebih awal, reversal dan pergantian PIN.

### FIA-01-07 — Critical \| CI-03 × CI-08

<b>Kewajiban CLOSING dapat hilang di antara dua checkpoint</b>

<b>Dasar:</b> OD-Q8, “floor ... tidak boleh turun selama siklus.” OD-02.3, “Simpan setiap kenaikan floor dan perubahan kritis siklus.”

<b>Counterexample:</b> First Lock 30, Trail 100, peak 200, floor 100. Net menyentuh 100, kemudian proses berhenti sebelum kewajiban close tersimpan. Saat restart net sudah 140.

<b>Dua hasil:</b> Rekonstruksi dari peak dan net terkini melanjutkan pengelolaan. Riwayat lengkap mewajibkan CLOSING.

<b>Dampak:</b> Pemulihan numerik floor saja tidak menjamin kesinambungan kewajiban proteksi.

<b>Koreksi:</b> Persistensikan transisi CLOSING secara tahan restart sebelum efek eksternal. Jika integritas transisi tidak dapat dibuktikan, gunakan PROTECTION dan OD-Q6. Jangan mengarang observasi selama offline.

<b>Uji:</b> Sisipkan restart sebelum keputusan, setelah keputusan, setelah pengiriman close dan sebelum konfirmasi. Setelah kewajiban tercatat, rebound tidak boleh membatalkannya.

## 4. Cakupan seluruh interaksi

| CI | Hasil audit |
| --- | --- |
| CI-01 | Matriks sah. Temuan 02, 04. |
| CI-02 | Alokasi konsisten. Temuan 02, 03, 05. |
| CI-03 | Emergency persisten. Temuan 01, 07. |
| CI-04 | Tie-break sah. Temuan 01. |
| CI-05 | Veto mengalahkan expiry. Temuan 04. |
| CI-06 | MANAGE sah. Temuan 02, 03, 05. |
| CI-07 | Konfirmasi bar penuh konsisten. Temuan 06. |
| CI-08 | Kurva Continuous konsisten. Temuan 01, 03, 07. |
| CI-09 | Tidak ditemukan kontradiksi residual. |
| CI-10 | Generasi PIN konsisten secara prinsip. Temuan 06 lintas modul. |

### Matriks kompatibilitas terverifikasi

| Model | M | L | S | ML | MS | LS | ALL |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SINGLE | ✓ | ✓ | ✓ | × | × | × | × |
| LAYERING | × | × | × | ✓ | ✓ | ✓ | ✓ |
| PYRAMIDING | ✓ | ✓ | ✓ | × | × | × | × |

M = MARKET, L = LIMIT, S = STOP. <b>10 legal, 11 tidak kompatibel.</b>

## 5. Pemeriksaan lintas modul tanpa temuan tambahan

- <b>Risiko:</b> Seluruh 648 kasus memenuhi batas matematis <code>min(B/L,R/S,cap)</code> ketika <code>L ≤ S</code>. BE dengan risiko buka 0, stress 18 dan biaya 2 tetap menggunakan risiko 20. FIXED LOT tiga order 0,01 menghasilkan 0,03 lot. Risiko 21 per order menghasilkan 63 sehingga wajib ditolak terhadap cap 60.
- <b>Reservasi:</b> Order 1,0 dengan deal 0,4 dan 0,2 serta pembatalan 0,4 harus berakhir pada volume aktual 0,6. Pada setiap tahap laporan, pertahankan volume yang belum terselesaikan dan cegah duplikasi.
- <b>Fallback:</b> Hanya satu dari 256 kombinasi boolean model yang memenuhi seluruh syarat. Veto bersamaan expiry selalu menggugurkan fallback.
- <b>Emergency:</b> Restart dan AUTO\_RESUME tidak menghapus penguncian. Reset manual tidak menghapus kewajiban close tertunda. Posisi eksternal tetap di luar mandat.
- <b>Proteksi:</b> Activation 130, peak 200, floor 100. NetStress 100 dengan buffer nol menolak tambahan. Hard SL, TP dan trailing individual wajib aktif secara operasional.
- <b>Sinyal:</b> Blokir berakhir 10.01 dan cooldown 10.07 memerlukan bar M5 10.10–10.15 bila konfirmasi penuh berlaku. OD-Q9 membatalkan pending tidak valid. OD-Q10 tidak mengizinkan pemulihan izin menciptakan episode baru. Pergantian A→B→A memerlukan tiga generasi berbeda tanpa menghapus konsumsi atau kewajiban lama.
- <b>Riset:</b> K39 mempertahankan Diagnostic, Baseline dan Full System. K40 menghitung seluruh peluang. Profit neto 6 dari empat peluang dengan dua fill menghasilkan expectancy 1,5 per peluang dan 3 per transaksi terisi. ALL riset menjalankan tiga simulasi independen. ALL operasional memerlukan trial gabungan tersendiri. K41 mempertahankan holdout sekali pakai.

## 6. Konflik arsip dan kebutuhan bukti

<b>Ditutup:</b> Matriks lama, MULTI\_LEG, STEP, larangan Q25 terhadap LAYERING terencana, tie-break snapshot lengkap dan keputusan MANAGE selektif. Tidak ada dasar membuka kembali keputusan tersebut.

<b>Bukti runtime diperlukan:</b> Fragmentasi posisi broker, urutan transaksi, persistensi atomik, pemulihan setelah crash, efektivitas pembatalan dan kesetaraan keputusan FULL/HIDDEN.

<b>Keputusan pemilik yang diperlukan:</b> FIA-01-03 dan FIA-01-04. Koreksi lainnya merupakan usulan penajaman kontrak teknis yang tetap memerlukan pengesahan sesuai kewenangan.

## 7. Verdict

<b>FIA-01 — PARTIALLY VERIFIED · HOLD DIPERTAHANKAN.</b>

Arsitektur inti konsisten pada sejumlah besar aturan individual. Tujuh celah residual menghalangi pembekuan kontrak secara menyeluruh.

<b>PRD dan development HOLD. G7 tertutup. NOT READY / DISARMED.</b>

Verdict terbatas pada dua snapshot lokal. Tidak ada verifikasi runtime, persetujuan development, bukti edge, maupun otorisasi trading.
</content>
</page>
---

## AG — Audit Independen & Verifikasi FIA-01 (MDR-20261230-29)

Source: https://app.notion.com/p/446fe767ef7a81adbc5ced47c28b58cc

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81adbc5ced47c28b58cc as of 2026-12-30T03:23:20.006Z:
<page url="https://app.notion.com/p/446fe767ef7a81adbc5ced47c28b58cc">
<ancestor-path></ancestor-path>
<properties>
{"title":"AG — Audit Independen & Verifikasi FIA-01 (MDR-20261230-29)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Verifier:</b> Antigravity (AG) · 30 Desember 2026 WIB · Basis <code>MDR-20261230-29</code> + <code>FH-02</code> · Git <code>main</code> @ <code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code> (clean, 0 perubahan).<br /><b>Bukti Independensi:</b> Audit AG dibekukan pada <code>2026-12-30T03:19:26Z</code> (<code>codex_output_read: false</code>, <code>ag_independent_audit_frozen.md</code> SHA-256 <code>1e23b778abcc6ab52392d19ab7cf7bee1c96f24c0be2fe55efa2eca71435d906</code>, suite <code>CI-01..CI-10</code> <code>10/10 PASS</code> SHA-256 <code>c1d6cf7e632b0365835b53e4bdb1d4fdc2ef4752ac930753e6a4183fe3a9df6e</code>) — <b>1m48s sebelum Codex CLI selesai (</b><b><code>03:21:14Z</code></b><b>)</b>.<br /><i>Batas bukti: seluruh hasil Python bersifat simulasi model sintetis. Nol uji runtime MT5/broker, nol kode produk, nol tiket, G7 tersegel.</i>

## 1. Verdict AG

<b>PARTIALLY VERIFIED · HOLD DIPERTAHANKAN.</b>

- Temuan Codex CLI (<code>FIA-01-01..07</code>): <b>6 VALID, 1 PARTIAL (</b><b><code>FIA-01-05</code></b><b>), 0 REFUTED, 0 UNVERIFIED.</b>
- Catatan pembantahan metode: angka <code>648</code> kombinasi risiko Codex tidak mencetak definisi grid (<code>UNVERIFIED</code> untuk angka persis 648); namun uji independen AG (<code>480</code> kombinasi, <code>0</code> pelanggaran) dan bukti aljabar <code>L ≤ S ⇒ min(B/L,R/S,cap)×L ≤ min(B,R,L×cap)</code> mengonfirmasi kebenaran matematisnya.
- Temuan tambahan independen AG di luar cakupan Codex: <b>9 temuan (2 Critical, 6 Major, 1 Minor)</b>.

## 2. Reproduksi & Pembantahan Temuan Codex CLI (<code>FIA-01-01..07</code>)

| ID Codex | Severity | Verdict AG | Reproduksi & Kontrol Negatif AG | Pembantahan / Catatan Kritis | Kategori |
| --- | --- | --- | --- | --- | --- |
| <code>FIA-01-01</code> | Critical | <b>VALID</b> | 6 permutasi <code>{A(100,950), B(100,920), C(99,980)}</code>: komit 2-dari-3 memberi <code>{920:2, 980:4}</code>, lengkap 3-dari-3 memberi <code>{980:6}</code>. Kontrol negatif <code>{A,B}</code> = <code>920</code>. Net <code>-47</code>: tutup di <code>920</code> (SL <code>46</code>) vs tahan di <code>980</code> (SL <code>49</code>). | Konvergen dengan temuan beku AG (<code>AG-FIA-002</code>). Larang komit selama ada order saudara non-final. | Cacat kontrak nyata |
| <code>FIA-01-02</code> | Critical | <b>VALID</b> | <code>MaxPosPerSymbol=2</code>, <code>A</code> terisi <code>0,4+0,6</code> → bila split <code>P1, P2</code>  • <code>B→P3</code>: order <code>2</code>, fisik <code>3>2</code>. Kontrol negatif (1 ID sama): fisik <code>2</code>. | Sah secara kontrak (<code>OD-Q5</code>); frekuensi fragmentasi aktual broker butuh uji runtime. | Cacat kontrak + runtime |
| <code>FIA-01-03</code> | Critical | <b>VALID</b> | Cap <code>40</code>, rencana <code>20+20</code>, slippage → <code>20+23=43</code> (<code>+3</code>). Cek <code>39/40/43</code> → <code>[False, False, True]</code>. | Tak terbantah: <code>MDR-25</code> pra-submit saja, <code>OD-03.2</code> tak merinci trim vs tahan. | Keputusan pemilik |
| <code>FIA-01-04</code> | Major | <b>VALID</b> | <code>LAYERING LIMIT_STOP</code> melarang <i>order di luar rencana</i> (<code>MDR-27</code>) vs <code>OD-03.3</code> izin 1× <code>MARKET</code> fallback. | Konflik tekstual nyata antar-amendemen aktif. | Keputusan pemilik |
| <code>FIA-01-05</code> | Major | <b>PARTIAL</b> | Bila <code>P1</code> masih terbuka & broker menambah <code>0,6</code> ke ID sama (<code>0,4→1,0</code>): close <code>volume=0,4</code> sisakan <code>0,6</code> (<code>MANAGE</code>); close <i>position-all</i> tutup <code>1,0</code>. Kontrol negatif: bila late fill jadi <code>P2</code> baru, <code>P2</code> tetap aman. | <b>Pembantahan:</b> Codex memperlakukan pembesaran ID sama seolah baku di hedging MT5. Dokumentasi resmi <code>mql5.com</code> menunjukkan partial fill pending dapat membentuk ticket posisi baru bila posisi pertama tertutup/tergantung server. Tetap valid sebagai guard defensif (<code>volume+ID</code>). | Cacat kontrak + runtime |
| <code>FIA-01-06</code> | Major | <b>VALID</b> | <code>M5</code>, spread blokir <code>10:02</code>, pulih <code>10:06</code>. Rolling 5m <code>[10:02,10:07)</code> = <code>True</code>, batas bar <code>[10:02,10:05)</code> = <code>False</code>. Kontrol <code>10:04:59</code>: keduanya <code>True</code>; <code>10:07:00</code>: keduanya <code>False</code>. | Sah; konvensi <code>[start,end)</code> durasi 1 TF paling bersih tanpa param baru. | Cacat kontrak nyata |
| <code>FIA-01-07</code> | Critical | <b>VALID</b> | <code>First Lock=30, Trail=100 → Act=130, Peak=200 → Floor=100</code>. Net <code>100</code> (<code>True</code>), crash sebelum latch, restart <code>140</code> (<code>140<=100=False</code>). | Sah; durabilitas fisik latch tetap butuh uji crash-injection runtime. | Cacat kontrak + runtime |

## 3. Sembilan Temuan Tambahan Independen AG (Di Luar Codex CLI)

| ID AG | Severity | Kategori | Ringkasan & Counterexample | Koreksi Terkecil (PROPOSED) |
| --- | --- | --- | --- | --- |
| <code>AG-FIA-001</code> | Critical | Cacat kontrak nyata | <code>OD-03.1</code> tandai <code>consumed</code> sejak fill pertama vs <code>LAYERING</code> (<code>MDR-27</code>) izinkan leg 2/3 terisi saat leg 1 floating minus. Cek naif membunuh leg 2/3! | Pisahkan <code>plan_consumed</code> dari <code>leg_state</code> saudara rencana sama. |
| <code>AG-FIA-003</code> | Major | Konflik arsip inline | Badan <code>OD-Q5</code> (<code>MDR-15</code>) & <code>OD-Q7.1</code> (<code>MDR-14</code>) masih memuat teks <code>MULTI_LEG</code>/<code>FIRST_TRIGGER</code> terhapus. | Tandai <code>[SUPERSEDED BY MDR-20261230-24/27]</code>. |
| <code>AG-FIA-004</code> | Critical | Cacat kontrak nyata | <code>FH-02 CI-02</code> (cap <code>60</code>, <code>3×20</code>): Leg 1 jadi <code>11+12=23</code>  • <code>L2(20)+L3(20)=63>60</code>. Tak tegas: batal sisa Leg 1 saja (<code>51<=60</code>) atau batal <code>L2/L3</code> juga (<code>11</code>). | Batal sisa Leg 1 dulu → hitung ulang; batal saudara hanya jika masih <code>> B/R</code>. |
| <code>AG-FIA-005b</code> | Major | Cacat kontrak nyata | Late fill <code>A2</code> (<code>MANAGE</code>, <code>MDR-29</code>) menahan slot fisik <code>MaxPosPerSymbol=1</code> sehingga blokir re-entry <code>OD-Q10</code> & wajib eskalasi instan ke <code>CLOSE_MANDATORY</code> bila <code>CLOSE SYMBOL/EMERGENCY</code> masuk. | Aturan eskalasi prioritas + cek slot <code>OD-Q5</code> sebelum <code>OD-Q10</code>. |
| <code>AG-FIA-006</code> | Major | Keputusan pemilik | Payout <code>-$200</code> saat pending menunggu (<code>1000→800</code>): <code>OD-Q1</code> skala floor <code>0,8×</code>, namun <code>OD-Q4</code> tetap komit <code>1000</code> → Basket SL <code>5%=$50</code> = <b><code>6,25%</code></b> dari <code>$800</code> (+25%). | Konfirmasi pemilik apakah selisih <code>OD-Q1 × OD-Q4</code> disengaja. |
| <code>AG-FIA-007</code> | Major | Cacat kontrak nyata | Retry cepat spread (<code>OD-Q3</code>) tidak boleh menghidupkan sinyal yang sudah dimatikan <code>CLOSE SYMBOL</code> (<code>FH-C</code>). | Invalidasi cakupan <code>CLOSE SYMBOL/ALL</code> mengalahkan spread-retry. |
| <code>AG-FIA-008</code> | Minor | Konflik arsip ditutup | Rujukan <code>STEP</code> lama masih tersebar di badan MDR (sudah ditutup <code>MDR-18</code> Continuous only). | Arsipkan / tandai <code>[SUPERSEDED]</code>. |
| <code>AG-FIA-009</code> | Major | Cacat kontrak riset | <code>LAYERING × ALL</code> (<code>4 opp × 3 order = 12</code>, sum <code>24</code>): <code>2,4/opp</code>, <code>6,0/filled_opp</code>, <code>2,0/order</code> (tak sebanding <code>SINGLE</code>!). | Wajibkan denominator per <code>opportunity_id</code>  • trial terpisah. |
| <code>AG-FIA-010</code> | Major | Cacat kontrak akuntansi | <code>OD-Q1</code> <code>BalanceAfter/BalanceBefore</code> jika deposit <code>+$200</code> & loss <code>-$50</code> tercampur = <code>1,15</code> bukan <code>1,20</code> (floor <code>1035</code> vs <code>1080</code>, menyembunyikan loss!). | Hitung rasio tepat di kronologi deal arus kas terverifikasi: <code>(B_pre+Δ)/B_pre</code>. |

## 4. Cakupan Lengkap <code>CI-01..CI-10</code>

| CI | Suite AG (10/10 PASS) | Codex | AG Tambahan | Ringkasan |
| --- | --- | --- | --- | --- |
| <code>CI-01</code> | 21 pasang (10 legal/11 ilegal), <code>S&lt;L</code>, FIXED <code>0,03</code> OK / <code>0,09</code> tolak | 02, 04 | 001, 003 | Matriks sah; celah <code>consumed</code> & fallback |
| <code>CI-02</code> | <code>B=60,R=60,S=3,L=3→20</code>, overshoot <code>63</code>, <code>R=37</code> vs <code>17</code> | 02, 03, 05 | 004 | Alokasi sah; celah cancel scope & slippage |
| <code>CI-03</code> | Emergency lintas restart, eksternal aman, pasar tutup | 01, 07 | — | Persisten; butuh bukti runtime crash |
| <code>CI-04</code> | 6 permutasi <code>A,B,C</code>, seri <code>920</code>, <code>None→OD-Q6</code> | 01 | 002, 006 | Tie-break sah; komit prematur kritis |
| <code>CI-05</code> | 256 mask → hanya <code>176</code> lolos | 04 | — | Selaras; konfirmasi <code>LAYERING</code> fallback |
| <code>CI-06</code> | Selective <code>MANAGE</code>  • eskalasi <code>CLOSE_MANDATORY</code> | 02, 03, 05 | 005b | <code>MANAGE</code> sah; eskalasi, <code>vol+ID</code>, slot |
| <code>CI-07</code> | 3.600 pasang M5 (0 mismatch), <code>10:01 &amp; 10:07 → [10:10,10:15)</code> | 06 | 007 | K05 sah; tegaskan <code>OD-Q3 [start,end)</code> |
| <code>CI-08</code> | Continuous <code>[None,30,100,100,100]</code>, <code>OD-Q1 1,20</code> vs <code>1,15</code> | 01, 03, 07 | 006, 010 | Continuous sah; rasio <code>OD-Q1</code> & latch |
| <code>CI-09</code> | <code>LAYERING ALL 2,4/6,0/2,0</code> | — | 009 | Perlu aturan denominator per peluang |
| <code>CI-10</code> | Swap <code>A→B→A</code> jaga ownership/floor/emergency | 06 | — | Konsisten; paritas UI butuh runtime |

## 5. Batas & Status Akhir

<code>PRD HOLD · DEVELOPMENT HOLD · NO PRODUCTION CODE · NO TICKET · NO TRADING · G7 SEALED · NOT READY / DISARMED</code>
</content>
</page>
---

## FIA-01 · Rekonsiliasi ChatGPT × Codex CLI × AG · 12 topik · HOLD

Source: https://app.notion.com/p/446fe767ef7a81d1b6daf4cdd316a4bc

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a81d1b6daf4cdd316a4bc as of 2026-12-30T03:41:39.639Z:
<page url="https://app.notion.com/p/446fe767ef7a81d1b6daf4cdd316a4bc">
<ancestor-path>
<parent-page url="https://app.notion.com/p/446fe767ef7a8152b7a9fead0f3775d3" title="FIA-01 · Final Independent Adversarial Audit · CLOSED · MDR-31 · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/446fe767ef7a810b9a3dd3cc3cf6fe43" title="FH-02 · Pemeriksaan konsistensi akhir CI-01–CI-10 · MDR-26 · HOLD"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81ed84aed1f7a3bfded6" title="FH-01 · Final Architecture Hardening CI-01–10 · Multi-Leg Execution & Risk · HOLD"/>
<ancestor-4-page url="https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2" title="FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD"/>
<ancestor-5-page url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673" title="P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD"/>
<ancestor-6-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-7-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-8-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-9-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FIA-01 · Rekonsiliasi ChatGPT × Codex CLI × AG · 12 topik · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
30 Desember 2026 WIB · ChatGPT · PARTIALLY VERIFIED · REVIEW ONLY · HOLD<br />Sumber primer <mention url="https://app.notion.com/p/446fe767ef7a81e1a08fe71d133740d5">Codex CLI — Laporan Asli FIA-01 (MDR-20261230-29)</mention> dan <mention url="https://app.notion.com/p/446fe767ef7a81adbc5ced47c28b58cc">AG — Audit Independen & Verifikasi FIA-01 (MDR-20261230-29)</mention>. Acuan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sampai MDR-20261230-29 dan <mention url="https://app.notion.com/p/446fe767ef7a810b9a3dd3cc3cf6fe43">FH-02 · Pemeriksaan konsistensi akhir CI-01–CI-10 · MDR-26 · HOLD</mention>. Hasil ini tidak mengubah keputusan pemilik. DeepSeek belum termasuk.

## Putusan

Claude belum diperlukan. Pada FIA-01-05 kedua reviewer sependapat soal pembatasan volume. Yang belum terbukti ialah bentuk fill broker. Bukti yang dibutuhkan berupa riwayat order, deal dan posisi dari server target. Libatkan Claude hanya jika setelah bukti dan reproduksi sama, penafsiran P0/P1 masih menghasilkan tindakan berbeda. Kirim kasus minimal tanpa identitas reviewer.<br />Codex melaporkan tujuh temuan (4 Critical, 3 Major). AG menilai enam VALID dan satu PARTIAL, ditambah sembilan temuan tersendiri. Di bawah ini 16 baris sumber dikelompokkan menjadi 12 topik, dengan AG-FIA-002 sebagai padanan 01. Label C berarti FIA-01 dan A berarti AG-FIA. Prioritas di sini adalah urutan tindak lanjut. Tidak ada persetujuan baru.

## Dua keputusan perilaku yang perlu pemilik

1. <b>P0 · C03 + A004 · CI-02/06/08.</b> Pisahkan risiko yang masih dipesan dari posisi yang sudah terisi. Anggaran 60 dengan 11 aktual + 12 sisa belum final + 40 order lain menjadi 63. Angka 51 hanya sah setelah 12 benar-benar batal tanpa fill tambahan dan 40 tetap dicadangkan. Bila veto bersama OD-Q9 berlaku, batalkan seluruh sisa terkait. Jangan menunggu cancel pertama untuk menghentikan tambahan risiko. Bila semua sudah terisi 20 + 23 = 43 terhadap cap 40, pembatalan saja tidak menurunkan 43. Usulan untuk pemilik · bila pelanggaran aktual tetap terkonfirmasi setelah hitung ulang, kurangi eksposur managed penyebab terbaru sebatas kebutuhan dengan memperhatikan langkah lot, jika tidak layak pertimbangkan tutup posisi penyebab. Jangan mengirim ulang sebelum rekonsiliasi. Angka 3 adalah selisih risiko uang, bukan volume. Perlu persetujuan atas hak mengurangi posisi, prioritas target dan cakupan pembatalan. Uji 39/40/43, cancel belum final, fill baru, penolakan close dan posisi pihak lain.
2. <b>P1 · C04 · CI-01/05.</b> MDR-27 membatasi LAYERING ke rencana. OD-03.3 mengizinkan fallback MARKET. Usulan · pertahankan CANCEL sebagai default. MARKET hanya jika sudah dicantumkan sebagai cabang pengganti sebelum penempatan dan lolos anggaran awal. Sekali per peluang setelah seluruh pending terkait expiry alami final dengan total fill nol, tanpa veto, tanpa cancel manual atau status ambigu. Jangan menjumlah lot secara otomatis. Jika sudah ada MARKET pada rencana, tidak ada pengulangan MARKET. Uji empat kombinasi, expiry terpisah, satu partial dan veto tepat saat expiry. Pemilik perlu menentukan apakah cabang ini sah untuk LIMIT\_STOP dan berapa batas volume penggantinya jika aktif.

## Sepuluh topik lain dan disposisi

3. <b>P0 · C01 + A002 · CI-03/04/08.</b> Benar ada celah kapan kumpulan bukti pembuka lengkap. Jangan mensyaratkan semua pending saudara berakhir. Pending masa depan yang terbukti belum terisi pada cutoff awal tidak mengubah siapa yang pertama. Periksa global lintas simbol dan seluruh permintaan yang mungkin telah terisi sebelum atau pada waktu kandidat pertama. Rekonsiliasi sebelum komit. Riwayat yang belum pasti mengikuti PROTECTION dan OD-Q6. MDR-28 hanya untuk seri paling awal yang lengkap. Bukti bertentangan setelah komit memicu pemeriksaan insiden. Kriteria kelengkapan harus diuji pada broker target.
4. <b>P0 · C02 · CI-01/02/06.</b> Risiko slot valid secara bersyarat. Dua order dengan dua ID posisi berbeda untuk A dan satu untuk B bisa menjadi tiga posisi. Dua deal A pada satu ID aktif tetap satu posisi. Hitung posisi fisik aktif dan kapasitas tambahan yang mungkin terisi tanpa menghitung dua kali. Lindungi semua fragmen, blokir tambahan saat cap habis. Pembentukan fragmen di server target belum terbukti.
5. <b>P0 · C05 PARTIAL + A005b · CI-02/06.</b> Codex mengajukan skenario ID sama, tidak menetapkannya sebagai perilaku universal. Simpan identitas, volume konfirmasi dan volume close yang sudah terealisasi. Jika target berubah material sebelum pengiriman, validasi ulang sesuai OD-Q12. Setelah submit, perintah selektif 0,4 tidak otomatis meluas menjadi 1,0. Sisa 0,6 di luar mandat mengikuti MANAGE bila sah. Close prioritas lebih tinggi tetap menang. Slot fisik tetap dihitung sebelum re-entry. Uji ID sama dan berbeda, replay dan restart. Tidak perlu arbitrase model untuk fakta broker.
6. <b>P1 · C06 + A007 · CI-05/07/10.</b> OD-Q3 mulai pada penolakan pertama. Usulan interval durasi satu TF \[mulai, akhir). M5 pukul 10.02 mengizinkan 10.06 dan menolak 10.07 bila semua syarat lain sama. Expiry lebih awal, CLOSE SYMBOL/ALL sesuai scope dan generasi baru memutus retry. Jangan terapkan pada reversal. Tetap usulan konvensi batas waktu.
7. <b>P0 · C07 · CI-03/08.</b> Peak 200, floor 100, net 100 lalu restart pada 140. Rekam kewajiban CLOSING tahan restart sebelum efek eksternal. Pemulihan peak saja tidak cukup. Crash sebelum rekaman pertama yang tahan restart menyisakan periode tanpa bukti. Jangan menjanjikan bisa merekonstruksi sentuhan yang tidak tercatat atau otomatis menutup hanya karena disconnect. Uji crash di kedua sisi penulisan dan sebelum atau setelah close.
8. <b>P0 · A001 · CI-01.</b> Fill pertama memakai sinyal agar tidak lahir rencana kedua. Sisa partial order yang sama dibatalkan. Order lain yang sudah dianggarkan tidak otomatis gugur akibat konsumsi sinyal. Tetap tunduk pada sinyal, izin, risiko dan mandat cancel. Penajaman identitas peluang dan order tanpa mode baru.
9. <b>Dokumentasi · A003 + A008.</b> MDR-24/27 menggantikan matriks lama, MDR-18 memakai Continuous saja. Pertahankan riwayat dan tandai rujukan lama saat konsolidasi diizinkan. Tidak ada alasan menghidupkan kembali MULTI\_LEG atau STEP.
10. <b>A006 · CI-04/08.</b> Handoff AG meminta keputusan ketiga. OD-Q4 sudah eksplisit mempertahankan snapshot sebelum penempatan BROKER saat modal berubah dan mengikatnya pada fill pertama. OD-Q1 meminta validasi ulang pending dan risiko terkini. Jika pending 1.000 tetap sah setelah payout ke 800, SL basket 5% dari 1.000 = 50 atau 6,25% dari 800. Guard dan cap aktual tetap mengikat. VIRTUAL mengambil snapshot ketika trigger. Bila order dibatalkan final nol fill, tidak ada komit. Tidak perlu grill ulang kecuali pemilik ingin mengubah basis persentase.
11. <b>A009 · CI-09.</b> K40 sudah mewajibkan seluruh peluang. Dengan laba 24, empat peluang dan 12 order, rata-rata 6 per peluang dan 2 per order. Nilai 2,4 per peluang memerlukan 10 peluang total termasuk enam tanpa fill jika empat terisi. Laporan AG tidak menyebut 10 secara eksplisit. Minta numerator, jumlah peluang unik sebelum seleksi, peluang terisi dan order. Jangan pakai 2,4 sebagai hasil terverifikasi.
12. <b>A010 · CI-08.</b> OD-Q1 sudah memisahkan PnL dari arus kas. Hitung faktor tepat pada event kas. Saldo 1.000, floor 900, deposit 200 dahulu memberi floor 1.080. Loss 50 setelahnya tidak masuk pembilang. Jika loss dahulu, floor sebelum deposit tetap 900 dalam contoh ini, hasil 900 × 1.150 / 950 = 1.089,47. Faktor agregat 1,15 menghasilkan 1.035 yang salah pada keduanya. Uji urutan dan duplikasi. Jangan menebak kronologi.

## Verifikasi independen ChatGPT

- Enam permutasi A(100,950), B(100,920), C(99,980) dengan pasangan waktu dan snapshot. Komit dua laporan memberi 920 dua kali dan 980 empat kali. Data lengkap memberi 980 enam kali. Net −47 memicu close terhadap batas 46 tetapi tidak terhadap 49. Ini mendukung C01 tanpa mengubah tie-break.
- Grid JavaScript terpisah 900 kombinasi. B ∈ \{0,1,20,60,121\}, R ∈ \{0,1,37,60,120\}, S 1–4, L 1–min(3,S), cap ∈ \{1,20,50,200\}. Nol pelanggaran untuk L × floor(min(B/L,R/S,cap)) ≤ min(B,R,L×cap). Uji aritmetika unit bulat, tidak membuktikan sizing broker atau pembulatan lot aktual. Grid asli 648 Codex tidak dilampirkan. AG melaporkan 480 kasus. Jangan menjumlah ketiga suite.
- Pemeriksaan hitung ulang eksposur, denominator dan arus kas di atas. Tidak menjalankan ulang suite Python asli atau memverifikasi hash berkas lokal, Git, broker maupun terminal. Independensi dan waktu pembekuan AG sesuai laporan AG. Status 10/10 suite sintetis tidak menutup temuan desain.
- Referensi resmi [urutan transaksi](https://www.mql5.com/en/docs/event_handlers/ontradetransaction), [keterkaitan deal](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties), [identitas posisi](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties). Urutan callback tidak dijamin. Identitas posisi dan tiket dapat berbeda. Dokumen ini tidak memastikan pola fragmentasi server target.

## Urutan lanjut

Dahulukan C03/A004, lalu C04. Pertahankan rekomendasi sebagai PROPOSED. Tidak mengubah MDR, repo, PRD atau tiket. Development HOLD · G7 tetap tersegel · NOT READY / DISARMED.
</content>
</page>
---

## FIA-01 · ChatGPT × Codex CLI × AG × DeepSeek · Rekonsiliasi empat arah · HOLD

Source: https://app.notion.com/p/446fe767ef7a813eaf89c4569caf3200

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/446fe767ef7a813eaf89c4569caf3200 as of 2026-12-30T04:53:26.367Z:
<page url="https://app.notion.com/p/446fe767ef7a813eaf89c4569caf3200">
<ancestor-path>
<parent-page url="https://app.notion.com/p/446fe767ef7a8152b7a9fead0f3775d3" title="FIA-01 · Final Independent Adversarial Audit · CLOSED · MDR-31 · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/446fe767ef7a810b9a3dd3cc3cf6fe43" title="FH-02 · Pemeriksaan konsistensi akhir CI-01–CI-10 · MDR-26 · HOLD"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81ed84aed1f7a3bfded6" title="FH-01 · Final Architecture Hardening CI-01–10 · Multi-Leg Execution & Risk · HOLD"/>
<ancestor-4-page url="https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2" title="FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD"/>
<ancestor-5-page url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673" title="P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD"/>
<ancestor-6-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-7-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-8-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-9-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FIA-01 · ChatGPT × Codex CLI × AG × DeepSeek · Rekonsiliasi empat arah · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>FIA-01 CLOSED · Keputusan desain selesai · 0 keputusan pemilik tersisa dalam audit ini</b><br />FIA-G1 REDUCE disetujui melalui MDR-20261230-30. FIA-G2 disetujui melalui MDR-20261230-31. Pernyataan OPEN terdahulu untuk keduanya bersifat historis. Status bukti PARTIALLY VERIFIED. Uji runtime MT5, broker, restart dan paritas masih tertunda. Penutupan audit tidak mengesahkan usulan lain secara otomatis. Finalisasi PRD dan development HOLD · G7 tersegel · NOT READY / DISARMED.<br /><mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/446fe767ef7a8152b7a9fead0f3775d3">FIA-01 · Final Independent Adversarial Audit · CLOSED · MDR-31 · HOLD</mention><br />FIA-G2 · EXPIRE → CANCEL → NEW SIGNAL bagi semua pending entry managed. PendingExpiryFallback dihapus. Tidak ada konversi MARKET atau penggunaan ulang sinyal lama. Durasi expiry tetap configurable. Pertahankan reservasi sampai hasil final dan kelola fill aktual.

<b>30 Desember 2026 WIB · FIA-01 · Rekonsiliasi empat arah · PARTIALLY VERIFIED · HOLD</b><br />Basis <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sampai MDR-20261230-29. Lanjutan <mention url="https://app.notion.com/p/446fe767ef7a81d1b6daf4cdd316a4bc">FIA-01 · Rekonsiliasi ChatGPT × Codex CLI × AG · 12 topik · HOLD</mention>. Sumber tambahan berupa laporan DeepSeek yang ditempel pemilik, tanpa akses Notion oleh DeepSeek. Ini sintesis ChatGPT, bukan salinan verbatim. DeepSeek menyatakan integritas salinan tunggal tidak diverifikasi karena tidak ada manifest. Salinan Library [EAX-FIA01-DeepSeek.md](http://EAX-FIA01-DeepSeek.md) diperiksa untuk CI-02. Tidak ada klaim kesamaan hash dengan salinan yang diproses DeepSeek.

## Putusan

Dua temuan DeepSeek masuk ke topik yang sudah ditinjau, tanpa tambahan keputusan pemilik. Satu memperjelas siapa yang berhak memulai siklus, satu menguji urutan reservasi. Catatan CI-08 menghasilkan usulan validasi input. Ketiadaan temuan pada CI lain di laporan DeepSeek tidak membatalkan counterexample Codex atau AG. Claude tetap standby. Gunakan hanya bila reproduksi dengan input dan bukti yang sama menghasilkan dua mandat P0/P1 berbeda setelah sumber primer ditelusuri.

## FIA01-CI04-A1 · P0 · Valid sebagai penajaman cakupan C01/A002

OD-Q12 membatasi kewenangan pada posisi managed dan memantau risiko seluruh akun. OD-Q4 serta MDR-28 perlu dibaca dalam lingkup basket global EAX. Usulan eksplisit · tentukan dahulu seluruh fill entry positif yang kepemilikannya terverifikasi untuk siklus pembuka EAX, lintas simbol dan opportunity\_id. Jangan membatasi pada satu peluang. Keluarkan transaksi eksternal, arus kas dan deal penutupan dari kandidat. Jika kepemilikan suatu kandidat belum pasti, terapkan OD-Q6. Jangan menyamakannya dengan eksternal terverifikasi. Periksa kelengkapan bukti, urutkan menurut eksekusi broker, lalu gunakan tie-break MDR-28 hanya untuk seri pertama yang tidak bisa diurutkan dan seluruh snapshot terkait valid.<br />Contoh · jika pending BROKER A tetap sah setelah validasi ulang, snapshot A 900 memberi SL 5% sebesar 45 meskipun B eksternal terisi lebih dahulu. Angka 1.000 untuk B hanya ilustrasi. EAX tidak boleh mengarang snapshot pra-submit eksternal. Posisi eksternal tetap masuk Account Guard. Uji pembanding · jika B justru entry managed lain pada siklus yang sama dengan snapshot sah 1.000 dan terbukti lebih awal, basisnya 1.000. Tie-break tidak menggantikan uji kelengkapan C01.

## FIA01-CI02-A1 · P1 · Risiko implementasi, sudah tercakup FH-02

Bagian [02-FH.md](http://02-FH.md) CI-02 dalam berkas tunggal sudah menyebut “Satu snapshot sebelum rencana” dan “Sisa reservasi sendiri tidak dikurangkan dua kali.” MDR-25 mengikat keduanya. Ambil R dan S setelah posisi serta reservasi lain, sebelum rencana sendiri. Validasi L ≤ S, hitung volume sekali, lalu cadangkan sekali. Pada validasi ulang uji eksposur aktual dan sisa yang mungkin terisi tanpa menghitung dua kali, pertahankan alokasi awal sebagai batas. Dashboard dan validator harus memakai dasar hitung sama.<br />Contoh · B=60, R=100, S=L=3, cap transaksi tidak mengikat, plafon 20 per order atau 60 total sebelum pembulatan. Hasil 40 mencampur R sesudah reservasi dan S sebelumnya. Jika seluruh tiga slot sudah dipesan dan dihitung kembali, S=0 dan rencana salah ditolak. Jangan membagi dengan nol. Uji perubahan volume partial, cancel belum final dan reservasi lain yang masuk di antara pemeriksaan.

## CI-08 · Catatan tambahan, PROPOSED

OD-Q8 · ketika modul aktif usulkan First Lock ≥ 0 dan Trail > 0 pada presisi efektif dan satuan sama. Jika Trail nol, floor = peak sehingga net ≤ floor sejak aktivasi. Bila First Lock nol dan Trail 100, aktivasi 100 menghasilkan floor 0 tanpa close pada net 100. Floor nol adalah ambang net basket, bukan jaminan hasil realisasi. Jangan menafsirkan angka nol sebagai pengganti status OFF. Tidak ada parameter baru. Belum menjadi keputusan pemilik.

## Bukti dan antrean

Hitung ulang sintetis ChatGPT · basis 900, ambang 45, plafon 60 versus contoh salah 40. Empat pasangan (First Lock, Trail) pada net = peak = aktivasi memberi (0,100) tahan, (30,0) close, (0,0) close, (30,100) tahan. Belum menguji implementasi, broker atau terminal.

1. FIA-G1 · C03/A004 · hak dan urutan mitigasi jika risiko aktual tetap melebihi cap setelah fill.
2. FIA-G2 · C04 · apakah fallback MARKET diperbolehkan dalam LAYERING LIMIT\_STOP saat seluruh pending kedaluwarsa alami tanpa fill, termasuk batas volume.<br />Tidak ada perubahan MDR, repo, tiket atau izin pengembangan. PRD dan development HOLD. G7 tersegel. NOT READY / DISARMED.
</content>
</page>