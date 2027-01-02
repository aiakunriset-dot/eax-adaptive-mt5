# EAX-D05-B Targeted Closure

**VERIFIED untuk fixture terisolasi, menunggu independent review. DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.**

Owner menyetujui delta R01–R04 dan koreksi bukti R05–R07, termasuk penggunaan ulang iRSI/iADX di fixture native MT5 non-trading. Acuan scope dan pemetaan terhadap matriks N01–N12 asli ada pada [rekonsiliasi D05-B](https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5).

SOP-EAX-20270101-01 ACK. Worktree `proof/wp01-targeted-closure` pada `e93606b4246f9cb6187226ef2091c39830563a7b`, cocok dengan main GitHub. Direktori delta berdiri sendiri. Native backend MetaEditor dan MT5 melalui runner proof yang sudah ada, dengan akun DEMO diverifikasi sebelum interaksi. Quant-Pro memandu alur, Superpowers TDD menentukan urutan RED/GREEN, 100x memandu pemeriksaan invarian dan mutasi, serta CLI-Anything memandu penggunaan backend native dan verifikasi artefak JSON. 100x lokal melaporkan 0.2.1. Tidak ada pipeline tambahan.

| Temuan | Bukti dan batas cakupan |
| --- | --- |
| R01 · Identitas binding | Key berisi simbol, provider, versi kontrak fixture dan build, argumen bertipe yang diberikan kepada constructor native, serta daftar TF aktif. RSI 14→21 dan M15→M30 terpisah menaikkan g1→g2→g3. Konfigurasi identik mempertahankan generasi, observasi dari g1 tetap BLOCK saat konfigurasi dipulihkan, dan pembacaan g3 mencatat nilai native RSI 21 termasuk M30. |
| R02 · F4 eligibility | Evaluator mewajibkan Connected, Synchronized, ValidCausalData dan attestation yang cocok dengan quote, epoch koneksi, dan generation masing-masing binding. Masukan native tanpa attestation dan kontrol dengan arah/izin yang memenuhi syarat keduanya BLOCK. Connected, sync, kausalitas, epoch, generation dan quote yang salah diuji secara terkontrol. Attestation dan skenario koneksi positif/negatif disuntikkan oleh fixture. Freshness broker operasional tetap OPEN. |
| R03 · Shared handle | Binding iMACD identik mengembalikan ID 10 pada build 6410. Guard WP01 C1 dilewati oleh mutant dan peer gagal baca. GREEN menjaga peer saat drop dan saat rollback setelah pembuatan TF1 lalu kegagalan TF2 yang disuntikkan. Total 21 referensi logis dibersihkan, 2 pelepasan API ditahan selama peer memakai handle, dan 19/19 pelepasan API terakui pada chart. Saldo logis akhir nol. Reclamation memori fisik tetap di luar bukti. |
| R04 · E1 × R1 | Evaluator memerlukan set TF aktif yang tepat, setiap frame unik, cutoff dan identitas binding yang sama, arah E1 bulat BUY/SELL dan seluruh R1 ALLOW. Uji 3×3 dan 2×1 memakai observasi native dengan state/permission yang disuntikkan untuk truth table. R1 BLOCK dan R1 invalid menahan eligibility. Kontrol recovery membaca ulang frame R1 secara native dan memberikan state ALLOW sintetis sebelum evaluasi ulang. |
| R05 · Coverage | Baseline D05-B memiliki 15 baris parity dengan 8 sampel native unik pada cutoff tetap. Delta membandingkan 13 baris dengan 10 sampel unik berdasarkan provider, argumen, TF dan source bar. Delta memperlihatkan native RSI M15 dan RSI periode 21 pada M1/M5/M30. Native RSI BUY/NONE dan native ADX ALLOW serentak pada 3 TF tidak tercapai pada cutoff ini. |
| R06 · Alignment | Medan `history_first`, `bars` dan `shift` dicatat. Untuk fixture intraday, hanya bar tertutup yang diharapkan pada grid setiap TF yang diterima. Kontrol gap mengganti M15 dengan satu bar lebih lama dan harus BLOCK. Untuk STATE ini hanya dibuktikan validitas bar saat evaluasi, tanpa episode/retry atau parameter umur baru. Histori awal berbeda antara chart dan tester. Uji terpotong independen, kalender broker, dan repaint umum tetap terbuka. |
| R07 · Readiness | Jalur GREEN menggunakan urutan CopyBuffer sebelum BarsCalculated dan mempertahankan exact-count dan warmup. Strategi Tester menyelesaikan rebind dengan urutan tersebut. Lazy calculation tetap hipotesis atas masalah sebelumnya. |

## RED, GREEN, dan kontrol negatif

| Run | Assertions | Pelanggaran |
| --- | ---: | ---: |
| D05DeltaRed2 chart | 34 | 19 |
| D05DeltaGreen chart | 39 | 0 |
| D05DeltaGreen tester | 39 | 0 |
| D05DeltaR01, bypass identitas fast path | 39 | 4 |
| D05DeltaR02, bypass F4 | 39 | 8 |
| D05DeltaR03, bypass peer guard | 39 | 3 |
| D05DeltaR04, bypass kelengkapan/keunikan TF | 39 | 3 |
| D05DeltaR06, bypass latest-closed grid | 39 | 1 |

Semua binary yang dijalankan dikompilasi dengan 0 error dan 0 warning. Percobaan compile RED pertama berhenti sebelum chart karena satu warning shadowing. Artefak tersebut dipertahankan. RED mempertahankan perilaku lama di balik adapter minimal untuk menjalankan uji terarah.

Tester run `7725799948364186203` menggunakan EURUSD M1 open prices, 2026-12-16–17 dengan cutoff server 2026-12-16 10:16. Bukti memakai 616 generated bars dan 2.438 generated ticks dengan 0 deal dan 0 trade. Deviasi absolut buffer maksimum chart/tester 5,40012479177676e-13, di bawah toleransi 1e-10. Chart proof ditutup sesuai ID masing-masing.

## Reproduksi dan review

Dari direktori ini, jalankan `python run_native.py D05DeltaRed2 chart` dan `python run_native.py D05DeltaGreen chart`, lalu `python run_native.py D05DeltaGreen tester` dan satu perintah `python run_native.py <fixture> chart` untuk setiap mutant di tabel. Runner memakai absolute paths MetaEditor, membuka chart EURUSD baru, dan melakukan cleanup per ID. Tujuan file dan log native menggunakan aturan no-overwrite. Untuk rerun gunakan salinan proof dengan nama fixture dan direktori output terpisah. Jalankan `python verify.py` untuk memeriksa set pelanggaran yang tepat, keseimbangan resource, ID tester, parity, alignment dan hashes.

`RED-to-GREEN.diff` membandingkan kedua source yang benar-benar dikompilasi. `verification.json` menyimpan hasil verifier, SHA-256 source, EX5 yang dicatat runner, dan SHA-256 artefak lokal. Jurnal native merupakan output MCP yang difilter berdasarkan tag fixture. Baseline source lokal `d05b/D05BProof.mq5` yang dipakai untuk RED memiliki SHA-256 `e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112`. Ulangi hanya delta yang perlu untuk review independen.
