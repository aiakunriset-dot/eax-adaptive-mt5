# WP02 Edge Dossier · Persiapan · MDR-20270101-02

Status PREPARATION ONLY. G0, registrasi dan run riset menunggu data dan otorisasi yang sah. Baseline metodologi RC-06/07 (MDR-20261230-48), DLCA-08.1 (MDR-20261231-10), finalitas (MDR-20261231-20), serta WP01 dan D05. Tidak ada trial, optimasi maupun klaim edge.

| Kandidat | Peran dan hipotesis yang akan diuji | Kelayakan teknis dan kontrol prasyarat |
| --- | --- | --- |
| MACD | E1 Directional STATE. Tanda Main−Signal pada closed bar. Baseline untuk membandingkan alternatif. | Satu iMACD per TF, dua buffer, inisialisasi historis dan warmup EMA perlu disejajarkan. Pertahankan NONE sah terpisah dari data invalid. Uji bukti D05 sebelum G0. |
| Donchian Breakout | Kandidat Directional. Close bar sinyal menembus kanal historis. Hipotesisnya trend capture setelah biaya, dengan risiko false breakout. | Eksklusi bar sinyal dari lookback kanal. Uji equality, boundary lookback, missing bars, mapping per TF dan apakah STATE atau event sesuai keputusan berikutnya. Window dan aturan pengulangan harus didaftarkan. |
| RSI | Kandidat Directional. Momentum atau mean reversion merupakan hipotesis terpisah yang harus didaftarkan sebelum pengujian. | Native iRSI layak dipertimbangkan. Tetapkan transform, price, warmup, batas equality dan arah secara eksplisit sebelum run. Periksa keputusan yang bertentangan antar-TF dan current-bar leakage. |
| Kaufman Efficiency Ratio | Kandidat Permission PIN, untuk menyaring kondisi arah yang berasal dari PIN Directional. Bandingkan dengan baseline tanpa permission. | Rasio perubahan absolut terhadap jumlah gerakan absolut pada closed bars. Missing history/penyebut nol harus memiliki kontrak eksplisit sebelum diterapkan. Periksa domain [0,1], dampak penurunan cakupan dan pemilihan ambang setelah melihat hasil. |

MACD adalah satu-satunya kandidat yang masuk proof teknis ini. Kandidat lain tetap pada tahap evaluasi desain. Prioritaskan alternatif hanya bila bukti development dan validation menunjukkan edge bersih yang lebih baik dengan batas risiko yang sama.

## Data dan registrasi

- Pisahkan data development dan validation kronologis. Sebelum G0, minta manifest development-only dengan pengecualian G7 eksplisit. Catat sumber dan legalitas data, instrumen/simbol/broker, bid/ask, zona waktu/gap/sesi, periode dan hash, deduplikasi, kualitas tick dan bar, warmup, mapping sinyal dan biaya. Jam server dan kualitas broker memerlukan ukuran sendiri. Bukti chart/tester teknis tidak menggantikan audit data. Report data production-like yang belum tersedia sebagai DATA NOT AVAILABLE.
- Daftarkan sebelum hasil terlihat. ID eksperimen dan parent, commit dan hash data/profil, hipotesis dan universe, definisi episode, T/H, benchmark, ruang kandidat/parameter, jumlah percobaan yang direncanakan, kalender, model fill/cancel/reject/partial, spread/slippage/komisi/swap, modal, batas risiko, fold, purge/embargo, aturan seleksi, biaya dan stress, metrik dan aturan keputusan. Bekukan konfigurasi sebelum tiap test. Parameter dan ambang yang belum disepakati tetap OPEN.
- Semua percobaan masuk ledger append-only, termasuk gagal, abort, perubahan seed dan konfigurasi. Satu baris per ID dengan run timestamp, artefak, outcome, alasan, link ke trial induk dan status. Hitung keluarga percobaan berkorelasi dalam penilaian seleksi. Data uji yang dipakai menyesuaikan model kembali menjadi data development.

## Opportunity-based expectancy dan metrik

- Satu unit adalah episode sumber yang lahir dari konsensus PIN sebelum filter portofolio atau cabang metode, teramati pada sampel sebelum T eksklusif. Retry, partial, multi-leg dan RECONFIRM tetap melekat pada episode sumber. PnL equity per periode dilaporkan terpisah dari atribusi per episode, manual dan EA lain dipisah.
- Expectancy bersih per peluang = total hasil bersih episode dibagi seluruh episode sumber dalam cakupan. Gunakan PnL aktual setelah spread, slippage, komisi, swap dan biaya yang berlaku, hitung masing-masing sekali. Nol hanya bila episode teramati final tanpa fill dan tanpa biaya. Tanpa episode = NA. H eksklusif setelah T dan sama bagi metode yang dibandingkan. RECONFIRM yang masih memiliki hak aktif menunda finalitas. Hasil wajib belum final pada H membuat perbandingan terdampak INCONCLUSIVE dengan jumlah dan alasan.
- Laporkan expectancy per peluang, per filled trade, fill/reject/expiry/cancel/partial, slippage, cakupan dan distribusi hasil lintas fold. Profit Factor dari penjumlahan hasil bersih positif dibagi absolut hasil negatif dengan perlakuan denominator nol didaftarkan. Sharpe dan Sortino dari seri pengembalian waktu yang konsisten, dengan frekuensi, benchmark, annualisasi, downside target dan penanganan data hilang didaftarkan. Max Drawdown peak-to-trough equity setelah biaya dengan denominator dan jadwal marking eksplisit. Laporkan ketidakpastian dan sampel efektif. Tanpa satu skor berbobot universal.

## Walk-forward, pengujian seleksi dan stress

- Walk-forward berurutan. Fit pada train dan freeze sebelum test. Purge episode yang melintasi batas serta embargo sesuai horizon yang disepakati. Pertahankan state yang diwajibkan MDR dan dokumentasikan inisialisasi/snapshot tiap fold. Laporkan fold OOS individual dan gabungan, stabilitas lintas pasar dan rezim, serta trade-off cakupan dan risiko. Dataset validation untuk alternatif bersinyal berbeda harus sebanding dalam waktu, modal dan kondisi biaya.
- Ablation satu perubahan per pasangan pada data/biaya/aturan risiko yang sama. MACD dasar vs MACD+ER, Directional pengganti vs MACD, filter off sebagai diagnostik apabila diizinkan. Laporkan perubahan expectancy, jumlah peluang/yang terisi dan drawdown setiap pasangan.
- Robustness memakai neighborhood yang didaftarkan setelah izin, data/missing/gap, sesi, regimes, aset dan block resampling sesuai dependensi. Uji spread, komisi, slippage, delay, adverse gap, missed fills dan containment risiko. Jangan memilih skenario setelah melihat hasil.
- Terapkan PBO/DSR hanya bila metodologi, jumlah trial dan sampel memenuhi prasyarat yang disahkan. Untuk PBO, registrasikan skema pembagian/ranking dan bagaimana dependensi waktu dijaga. Untuk DSR registrasikan estimator Sharpe, non-normalitas, effective trials dan ketergantungan antarmodel. Jika tidak layak laporkan NA atau INCONCLUSIVE dengan alasan. Ambang dan toleransi statistik tetap menunggu persetujuan. G7 tetap SEALED dan terpisah dari seleksi.

Ledger trial kosong untuk tugas persiapan ini. Langkah berikut adalah akses manifest development-only, audit G0 serta otorisasi praregistrasi. DEVELOPMENT HOLD · NOT READY / DISARMED.

## Urutan seleksi

Objective menetapkan sasaran per peluang dan batas risiko. Edge menilai manfaat bersih setelah biaya dan ketidakpastian. Effectiveness menilai cakupan, kestabilan OOS dan kelayakan eksekusi. Simplicity memilih kandidat yang lebih sederhana bila bukti yang relevan setara. Semua aturan pembanding, termasuk definisi setara, dicatat sebelum melihat hasil.
