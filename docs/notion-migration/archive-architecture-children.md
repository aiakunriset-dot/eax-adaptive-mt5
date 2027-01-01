# Historical nested architecture reviews

Original source markup. Historical evidence only. Attachment references are not payloads.

## 20261231 · FIA-03-C · Claude · Independent Review · MDR-20261231-15 · HOLD

Source: https://app.notion.com/p/447fe767ef7a8192a80af029d8a89e26

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a8192a80af029d8a89e26 as of 2026-12-31T04:19:57.392Z:
<page url="https://app.notion.com/p/447fe767ef7a8192a80af029d8a89e26">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261231 · FIA-03-C · Claude · Independent Review · MDR-20261231-15 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>DESIGN REVIEW ONLY · PROPOSED · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED</b>

<b>Verdict:</b> tidak ada pelanggaran mandat yang terbukti. Ada dua ambiguitas kontrak (P1): dua implementasi yang patuh dapat bertindak berbeda.

## 1. Penyempitan scope saat STOP aktif

<b>Sumber:</b> MDR-20261231-08 (06.1.1, 06.1.4), -09 (07.1.2–3), -11 (F01.1–F01.4).

<b>Awal:</b> scope ALL, STOP aktif, flat, tanpa pending.

<b>Urutan:</b> aktifkan EAX\_ONLY, lalu posisi manual dibuka.

- Tafsir A: F01.1 lolos karena tak ada kewajiban tertinggal; pilihan efektif EAX\_ONLY mengecualikan manual. Posisi dibiarkan.
- Tafsir B: mandat STOP atas ALL hanya dilepas reset manual. Posisi ditutup.

<b>Dampak:</b> edit konfigurasi dapat melonggarkan STOP tanpa reset.

<b>Pembantah:</b> F01.4 mempertahankan Emergency Stop, tetapi tidak menyebut cakupannya.

<b>Gugur:</b> varian cancel belum final, karena F01.1–F01.2 menolak profil. Late fill lama tetap ditutup, juga setelah restart atau pasar buka (06.1.3, 07.1.2). Posisi independen baru dalam scope efektif ditutup karena STOP, bukan Weekend (07.1.3).

<b>Koreksi:</b> selama STOP aktif, tolak penyempitan ManagementScope (S5.3).

<b>Uji:</b> ALL→EAX\_ONLY ditolak; manual baru ditutup; setelah reset sah, pengajuan ulang diterima.

## 2. Late fill setelah cap mengetat

<b>Sumber:</b> F02.1–F02.4, F04.3–F04.4, F05.3, MDR-45 (04.1–04.4), MDR-56 (18.2).

<b>Awal</b> (uang akun; Net aktual −15; Basket SL 100; cap simbol 100): MARKET 60 terisi. LIMIT 40: 20 terisi, 20 cancel belum final.

<b>Urutan:</b> NetStress tepat −100, cap menjadi 50, lalu late fill 20.

<b>Sudah pasti:</b>

- Kesamaan menolak tambahan dan membatalkan sisa; Net −15 tidak memicu close (F02.1–2).
- Cadangan 20 dipertahankan sampai final (F02.4, F04.4).
- Late fill memindahkan 20 ke aktual. NetStress tetap −100, bukan −120.
- Pengetatan tanpa fill tidak memicu REDUCE (18.2).

<b>Celah:</b> "penyebab" REDUCE tidak didefinisikan.

- Tafsir A: kurangi sampai cap; tutup 50, termasuk 30 eksposur lama.
- Tafsir B: hanya fill baru penyebabnya; tutup 20, sisa 80 diblokir dan alarm.

<b>Pembantah:</b> 04.4 (berhenti setelah cap terpenuhi) mendukung A. Perlindungan 18.2 atas eksposur lama mendukung B.

<b>Koreksi:</b> setelah pengetatan cap, REDUCE hanya memotong fill yang dieksekusi broker sesudah pengetatan. Kelebihan lama: blokir dan alarm.

<b>Uji:</b> tutup tepat 20; duplikat atau restart tidak menambah; tanpa perubahan cap, RC-04 tidak berubah.

## Keputusan pemilik

1. STOP aktif: tolak penyempitan scope (rekomendasi), atau izinkan dan lepaskan target yang keluar?
2. Setelah pengetatan: potong hanya fill baru (rekomendasi, selaras 18.2), atau sampai cap (eksposur lebih kecil, posisi lama ikut ditutup)?

## Cakupan dan batas

- Dibaca: mandat, MDR entri terbaru sampai sekitar MDR-33 (bagian lama terpotong), Konsolidasi §1–10.
- Hasil A/B dan laporan ChatGPT tidak dibuka; cek duplikasi belum dilakukan. Laporan reviewer FIA-02 pernah dibaca dalam sesi ini.
- Contoh bersifat sintetis; risiko cap diasumsikan sama dengan proyeksi stres. Tidak ada uji runtime. Urutan cancel/fill dan waktu eksekusi broker perlu bukti runtime.
</content>
</page>
---

## FIA-03-A — Codex CLI Independent Final Architecture Review (MDR-20261231-15)

Source: https://app.notion.com/p/447fe767ef7a8132847cc7e7fef5a39b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a8132847cc7e7fef5a39b as of 2026-12-31T04:48:20.355Z:
<page url="https://app.notion.com/p/447fe767ef7a8132847cc7e7fef5a39b">
<ancestor-path></ancestor-path>
<properties>
{"title":"FIA-03-A — Codex CLI Independent Final Architecture Review (MDR-20261231-15)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<quote color="gray_bg">
<b>STATUS:</b> <code>DESIGN REVIEW ONLY | PRD: HOLD | DEVELOPMENT: HOLD | PRODUCTION: NOT READY / DISARMED | G7: SEALED</code><br /><br /><b>AUDITOR:</b> Codex CLI Asli (<code>codex-cli 0.180.0</code> · <code>gpt-6.3-astra</code> · effort <code>high</code> · thread <code>01a2ca55-86a8-7bd2-9cba-ec92d9ea0318</code> · read-only). <b>Murni hasil Codex CLI tanpa campuran evaluasi AG.</b><br /><br /><b>VERDICT FIA-03-A:</b> <b>C. DESIGN BLOCKED</b> · <b>8 temuan</b> (5 P0, 2 P1, 1 P2 · 0 parameter baru diperlukan).
</quote>

## 1. Bukti Eksekusi Aktual (Forensic Execution Metadata)

| Field | Nilai |
| --- | --- |
| CLI Executable & Version | <code>codex-cli 0.180.0</code> |
| Model Reported (session log) | <code>gpt-6.3-astra</code> |
| Reasoning Effort | <code>high</code> |
| Thread / Session ID | <code>01a2ca55-86a8-7bd2-9cba-ec92d9ea0318</code> |
| Session Log File | <code>rollout-2026-12-31T11-22-13-01a2ca55-86a8-7bd2-9cba-ec92d9ea0318.jsonl</code> |
| Exit Code & Duration | <code>0</code> (<code>turn_completed: true</code>, <code>14m57s</code>) |
| Events JSONL Count & SHA-256 | <code>71</code> · <code>8d573a98de0df64d14bff0999ba00de29adcff12f43372e1ed2f12aeda69b0da</code> |
| Raw Output Size | <code>96.026</code> bytes · <code>2.729</code> baris · <code>14.515</code> kata |
| Raw Output SHA-256 | <code>48e2a855e80075a485c452031ec2daa920f0052f54c86ddc63f859902c8295f4</code> |
| Tokens (in / cached / out / reasoning) | <code>1.733.940 / 1.657.126 / 34.013 / 3.061</code> |
| Stderr Note | <code>461</code> bytes (non-fatal background <code>models_manager</code> refresh timeout; exit <code>0</code>) |
| Sanitized Command | <code>$prompt \| codex exec -C "<ws>\sources" --skip-git-repo-check --sandbox read-only --no-read-memories --no-subagents --config 'approval_policy="never"' --effort high --json -o "<ws>\logs\codex_fia03_raw.md" -</code> |
| Input <code>00-Brief.md</code> | <code>5.925</code> B · <code>59</code> baris · <code>SHA-256: 5d500bea1b6a2249055b834ecbf67150e099b5be18b92227052ec607b7724b1e</code> |
| Input <code>01-MDR.md</code> (<code>MDR-20261231-15</code>) | <code>167.395</code> B · <code>573</code> baris · <code>SHA-256: ce514e0aac6be7491b92b63f28506bf48ca31718876039369bcd3335d9b164d4</code> |
| Input <code>02-Konsolidasi.md</code> | <code>49.089</code> B · <code>132</code> baris · <code>SHA-256: aa5ce235b55dd934dc3cdd55bda521eab8f56b3a5ef1a6b23d277afe692d3e95</code> |
| Integrity Check | Penutup <code></content></code> dan <code></page></code> lengkap; tidak ada truncation atau version shift |
| Local Verbatim File | <code>FIA-03-A-CODEX-CLI.md</code> (<code>100.835</code> B · <code>2.755</code> baris · <code>SHA-256: 772e24a8e11a8d6ed7884a5ecd69a5d723448f39ce9b18fa08a5c3e2b6939dba</code>) |

## 2. Executive Summary Codex CLI (<code>FIA-03-A</code>)

Arsitektur sampai <code>MDR-20261231-15</code> jauh lebih konsisten setelah penyelesaian <code>DLCA-01–08</code> dan <code>F01–F05</code>:

- <code>F01</code> mencegah penyempitan cakupan yang meninggalkan posisi, pending, hasil ambigu, dan kewajiban belum selesai.
- <code>F02</code> membedakan ambang close aktual (<code><=</code>) dari izin penambahan risiko (<code>></code>).
- <code>F03</code> menghilangkan pengulangan cooldown untuk siklus dengan waktu akhir yang sudah pasti.
- <code>F04</code> mencegah pembagian ulang anggaran rencana aktif dan double-counting reservasi sendiri.
- <code>F05</code> mengikat <code>MONEY</code> ke mata uang aktual akun dan mempertahankan penghapusan <code>CustomBalance</code>.
- <code>DLCA-06.1</code> dan <code>DLCA-07.1</code> menangani transaksi eksternal baru dan late fill setelah restart/reopen.
- <code>DLCA-08.1</code> memisahkan cutoff kelahiran episode <code>T</code> dari horizon bukti <code>H</code>.

<b>Dasar Verdict </b><b><code>C. DESIGN BLOCKED</code></b><b>:</b> Masih ditemukan <b>5 batas kontrak P0 dan 2 batas P1</b> (+1 redundansi P2) di mana keadaan ekonomi dan bukti yang sama masih mengizinkan dua tindakan berbeda (menutup vs mempertahankan posisi, mempersempit vs mempertahankan mandat <code>STOP</code>, melakukan vs tidak melakukan <code>REDUCE</code>, mengaktifkan vs tidak mengaktifkan lock, serta final vs <code>INCONCLUSIVE</code> di <code>H</code>).

## 3. Daftar Lengkap 8 Temuan Codex CLI (<code>FIA03A-001</code> s/d <code>FIA03A-008</code>)

### <code>FIA03A-001</code> (<code>P0</code> · <code>CONTRACT AMBIGUITY</code>) — Penyempitan Scope Ketika <code>Emergency Stop</code> Aktif dan Akun Sudah Flat

- <b>Klausul:</b> <code>MDR-20261231-11</code> (<code>F01.1–F01.4</code>, <code>M:57–62</code>), <code>MDR-20261231-08</code> (<code>DLCA-06.1.1–06.1.4</code>, <code>M:84–89</code>), <code>RC-18.2–18.4</code> (<code>M:181–184</code>), <code>RC-05.3–05.5</code> (<code>M:261–263</code>), <code>AD-01/03</code> (<code>M:251–254</code>), <code>OD-Q12</code> (<code>M:462</code>).
- <b>Kondisi Awal:</b> USD <code>10.000</code>, <code>ManagementScope = ALL</code>, <code>Emergency Stop = ACTIVE</code>, posisi = <code>0</code>, pending = <code>0</code>, cancel/reservasi = <code>0</code>, kandidat profil baru = <code>EAX_ONLY</code>.
- <b>Dua Urutan Kejadian:</b>
  - <b>Ordering A (Profil dahulu):</b> <code>10:00:00.000</code> ajukan <code>ALL → EAX_ONLY</code> saat akun flat (<code>0</code> target fisik keluar) → profil aktif (<code>STOP</code> tetap <code>ACTIVE</code> namun berscope <code>EAX_ONLY</code>) → <code>10:00:00.003</code> manual BUY <code>EURUSD 0,20 lot</code> (<code>USD 80</code> risiko) masuk dan <b>dibiarkan terbuka</b> di luar mandat!
  - <b>Ordering B (Order manual dahulu):</b> <code>10:00:00.000</code> manual BUY <code>0,20 lot</code> masuk saat scope <code>ALL</code> → <code>STOP</code> memperoleh kewajiban close → <code>10:00:00.002</code> ajukan <code>ALL → EAX_ONLY</code> <b>DITOLAK </b><b><code>F01.1</code></b> dan posisi wajib <b>DITUTUP</b>!
- <b>Hasil Wajib vs Hasil Keliru yang Diizinkan Teks:</b> <code>F01.1</code> memeriksa sasaran fisik yang dikeluarkan, belum menetapkan apakah mandat prospektif berkelanjutan <code>STOP</code> sendiri merupakan kewajiban penghalang saat akun flat. Dampaknya <code>3 × 80 = 240 USD</code> eksposur manual dapat lolos selama <code>STOP</code> aktif.
- <b>Disproof Check:</b> <code>F01.4</code> mempertahankan <code>STOP</code> tetapi tidak mengunci versi scopenya; <code>DLCA-06.1.4</code> mewajibkan reset manual untuk melepas kunci tetapi penyempitan scope mengikis efek kunci tanpa mengubah boolean latch.
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Selama <code>STOP</code> aktif, perlakukan penyempitan scope yang mengurangi mandat <code>STOP</code> sebagai perubahan yang meninggalkan kewajiban berkelanjutan → <b>REJECT</b> melalui <code>F01.2</code> sampai reset manual sah (<code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-002</code> (<code>P0</code> · <code>CONTRACT AMBIGUITY</code>) — Perubahan Kurva <code>Continuous Lock</code> Dapat Memicu Close pada Siklus Aktif

- <b>Klausul:</b> <code>F01.3–F01.4</code> (<code>M:61–62</code>), <code>F02.1–F02.3</code> (<code>M:50–52</code>), <code>S6.1–S6.5</code> (<code>M:327–331</code>), <code>RC-18.2–18.4</code> (<code>M:181–184</code>), <code>OD-Q8</code> (<code>M:529</code>), <code>OD-02.3</code> (<code>M:551</code>).
- <b>Kondisi Awal:</b> Akun <code>EUR</code>, <code>CycleRiskBase = 10.000</code>, <code>1</code> posisi managed <code>0,50 lot</code>, <code>FirstLock = 30 EUR</code>, <code>Trail lama = 100 EUR</code> (<code>Activation = 130</code>), <code>PeakProfit = 400 EUR</code>, <code>ActiveFloor = 300 EUR</code>, <code>Net aktual = 350 EUR</code> (aman <code>+50 EUR</code>), reload profil baru dengan <code>Trail baru = 40 EUR</code>.
- <b>Dua Urutan Kejadian:</b>
  - <b>Ordering A (Reload lalu Restart):</b> <code>10:00:00.001</code> reload <code>Trail = 40</code> (menahan floor <code>300</code> menurut <code>F01.4</code>) → <code>10:00:00.003</code> restart pada harga tetap → <code>OD-02.3</code> menghitung <code>RecoveredPeak = max(400, 350) = 400</code>, <code>CalculatedFloor = 400 - 40 = 360</code>, <code>RecoveredFloor = max(300, 360) = 360</code> → <code>Net 350 <= 360</code> memicu <b><code>CLOSING</code></b>!
  - <b>Ordering B (Restart lalu Reload):</b> Restart dengan <code>Trail = 100</code> (<code>RecoveredFloor = 300</code>) → reload <code>Trail = 40</code> → <code>F01.4</code> melarang close hanya karena konfigurasi → posisi <b>tetap terbuka</b>!
- <b>Hasil Wajib vs Hasil Keliru:</b> Pergeseran floor <code>+60 EUR</code> mengubah headroom <code>+50 EUR</code> menjadi breach <code>-10 EUR</code> tanpa perubahan harga. <code>F02.3</code> mengunci <code>CycleRiskBase</code>, tetapi belum mengunci <code>FirstLock</code> dan <code>Trail</code> untuk siklus berjalan.
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Kunci parameter kurva <code>Continuous Lock</code> efektif per siklus aktif; perubahan kurva berlaku pada siklus berikutnya (<code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-003</code> (<code>P1</code> · <code>CONTRACT AMBIGUITY</code>) — Pengetatan Cap Bersama Belum Menentukan Prioritas Reservasi Aktif

- <b>Klausul:</b> <code>F04.1–F04.4</code> (<code>M:32–35</code>), <code>DLCA-05.2.2–05.2.4</code> (<code>M:96–98</code>), <code>DLCA-05.1</code> (<code>M:104–107</code>), <code>S4.1–S4.4</code> (<code>M:347–350</code>), <code>RC-16</code> (<code>M:255</code>), <code>RC-14.4</code> (<code>M:206</code>), <code>RC-18.2</code> (<code>M:181</code>).
- <b>Kondisi Awal:</b> Tiga peluang independen simbol berbeda: <code>C</code> (partial <code>BROKER</code>, aktual <code>12</code> + cancel berjalan <code>8</code> = <code>20</code>), <code>A</code> (<code>VIRTUAL</code>, <code>FIRST 09:59:00</code>, reservasi <code>20</code>), <code>B</code> (<code>VIRTUAL</code>, <code>FIRST 09:59:30</code>, reservasi <code>20</code>). Total <code>60 USD</code>. Reload menurunkan cap portofolio <code>60 → 40 USD</code>.
- <b>Tiga Urutan Pemrosesan:</b>
  - <b>Ordering A (</b><b><code>A → B</code></b><b>):</b> <code>A</code> melihat <code>60 > 40</code> (batal, sisa <code>40</code>) → <code>B</code> melihat <code>40 <= 40</code> (<b><code>B</code></b><b> bertahan</b>).
  - <b>Ordering B (</b><b><code>B → A</code></b><b>):</b> <code>B</code> batal → <b><code>A</code></b><b> bertahan</b>.
  - <b>Ordering C (Snapshot awal serentak):</b> <code>A</code> dan <code>B</code> sama-sama melihat <code>60 > 40</code> → <b>keduanya batal</b> (sisa <code>20</code> menganggur).
- <b>Disproof Check:</b> <code>S4</code> dan <code>F04.1</code> hanya mengatur alokasi rencana <i>baru</i>, sedangkan <code>RC-14.4</code> hanya dalam satu peluang.
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Gunakan urutan <code>FIRST</code> untuk retensi rencana aktif saat cap bersama mengetat (batalkan prioritas terendah/terbaru dahulu, evaluasi ulang setelah pelepasan terbukti final; reservasi <code>BROKER</code> belum final tetap dihitung; <code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-004</code> (<code>P0</code> · <code>CONTRACT AMBIGUITY</code>) — Konversi FX pada Harga Stress dan Risiko Pascafill Belum Menentukan Skenario Valuasi yang Sama

- <b>Klausul:</b> <code>F05.1–F05.4</code> (<code>M:23–26</code>), <code>F04.3–F04.4</code> (<code>M:34–35</code>), <code>DLCA-05.1</code> (<code>M:104–107</code>), <code>RC-10.1–10.4</code> (<code>M:231–235</code>), <code>RC-03.1</code> (<code>M:275</code>), <code>RC-04.1–04.4</code> (<code>M:268–271</code>), <code>OD-Q2</code> (<code>M:474</code>).
- <b>Kondisi Awal:</b> Akun <code>EUR</code> (<code>10.000 EUR</code>), BUY <code>EURUSD 0,10 lot</code> di <code>1,1000</code>, <code>SL stress = 1,0900</code> (kerugian bruto <code>100 USD</code>), <code>Cap transaksi = 91 EUR</code>.
- <b>Boundary Traces:</b>
  - <b>Trace A (Rate snapshot </b><b><code>1,1000</code></b><b>):</b> <code>100 / 1,1000 = 90,9091 EUR <= 91</code> → <b><code>0,10 lot</code></b><b> DITERIMA</b> (<code>FIXED_LOT = 0,10</code> lolos).
  - <b>Trace B (Rate konsisten harga keluar SL </b><b><code>1,0900</code></b><b>):</b> <code>100 / 1,0900 = 91,7431 EUR > 91</code> → <b><code>0,10 lot</code></b><b> DITOLAK</b> (<code>RISK_PERCENT</code> memilih <code>0,09 lot = 82,57 EUR</code>; <code>FIXED_LOT</code> <code>REJECT</code>).
  - <b>Trace C (</b><b><code>REDUCE</code></b><b> pascafill pada </b><b><code>Cap = 92 EUR</code></b><b>, fill </b><b><code>1,1001</code></b><b>, rugi </b><b><code>101 USD</code></b><b>):</b> Trace A = <code>101 / 1,1001 = 91,81 EUR <= 92</code> (<b>tanpa </b><b><code>REDUCE</code></b>) vs Trace B = <code>101 / 1,0900 = 92,66 EUR > 92</code> (<b>memicu </b><b><code>REDUCE</code></b><b> ke </b><b><code>0,09 lot</code></b>!).
- <b>Disproof Check:</b> <code>F05.1</code> melarang konversi ulang nominal yang sudah dalam mata uang akun, tetapi di sini yang dikonversi satu kali adalah PnL <code>USD → EUR</code> dan pilihan kurs (<code>spot</code> vs <code>SL exit</code>) belum ditetapkan.
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Bekukan satu kebijakan valuasi di seluruh validator/sizer/<code>REDUCE</code>: konversi PnL mata uang instrumen tepat sekali menggunakan kurs yang konsisten dengan skenario harga keluar untuk pasangan langsung, dan basis konversi konservatif terverifikasi pada cutoff untuk pasangan independen (<code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-005</code> (<code>P0</code> · <code>CONTRACT AMBIGUITY</code>) — Koreksi Retroaktif pada Siklus Aktif Dapat Menghasilkan Dua Floor Proteksi

- <b>Klausul:</b> <code>F03.1–F03.4</code> (<code>M:41–44</code>), <code>F02.1–F02.2</code> (<code>M:50–51</code>), <code>S6.1–S6.5</code> (<code>M:327–331</code>), <code>RC-02.1–02.5</code> (<code>M:282–286</code>), <code>RC-20.3–20.4</code> (<code>M:168–169</code>), <code>OD-02.3/OD-Q6</code> (<code>M:551</code>), <code>OD-Q1</code> (<code>M:524</code>).
- <b>Kondisi Awal:</b> Akun <code>GBP</code>, siklus aktif <code>1</code> posisi, <code>FirstLock = 30 GBP</code>, <code>Trail = 100 GBP</code> (<code>Activation = 130 GBP</code>), <code>Peak tercatat = 120 GBP</code> (lock <code>OFF</code>), <code>Net aktual = 15 GBP</code>, masuk pengembalian biaya broker terverifikasi <code>+20 GBP</code> dengan waktu ekonomi sebelum peak <code>120</code>.
- <b>Dua Urutan / Interpretasi:</b>
  - <b>Rekonstruksi Retroaktif (atau diketahui sebelum peak):</b> <code>RevisedPeak = 120 + 20 = 140 >= 130</code> → <code>Floor = 40 GBP</code> → <code>Net sekarang = 15 + 20 = 35 <= 40</code> → <b><code>CLOSING</code></b>!
  - <b>Pembaruan Prospektif Saat Diketahui (</b><b><code>10:05:00.001</code></b><b>):</b> <code>Net = 35</code>, <code>Peak = max(120, 35) = 120 < 130</code> → lock tetap <code>OFF</code>, posisi <b><code>MANAGE</code></b>!
- <b>Disproof Check:</b> <code>F03.2</code> hanya mengatur rekalkulasi streak dan cooldown siklus terdampak, tidak mengatur lintasan <code>Peak</code> siklus aktif (dan koreksi negatif retroaktif berisiko menekan floor yang sudah dikunci).
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Gunakan waktu diketahui untuk proteksi operasional: perbarui <code>Net</code> sekali, lalu <code>Peak_new = max(Peak_verified, Net_corrected_current)</code> sambil mempertahankan floor aktif yang sudah sah (<code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-006</code> (<code>P1</code> · <code>CONTRACT AMBIGUITY</code>) — Waktu Akhir Siklus untuk Cooldown Belum Dibedakan dari Waktu Rekonsiliasi

- <b>Klausul:</b> <code>F03.2–F03.3</code> (<code>M:42–43</code>), <code>RC-02.6</code> (<code>M:153–155</code>), <code>RC-02.1–02.5</code> (<code>M:282–286</code>), <code>DLCA-03.1</code> (<code>M:123–127</code>), <code>OD-05.1/OD-Q11</code> (<code>M:563</code>).
- <b>Kondisi Awal:</b> <code>Streak = 1</code>, <code>Threshold = 2</code>, <code>Cooldown = 60m</code>, <code>Net siklus = -10 USD</code>. Posisi terakhir tutup <code>09:58:00</code>, sisa pending <code>BROKER</code> saudara menahan siklus (<code>RC-02.1</code>) dengan expiry <code>10:00:00</code>.
- <b>Dua Urutan:</b>
  - <b>Ordering A (Online):</b> Expiry nol-fill terkonfirmasi <code>10:00:00</code> → <code>CooldownEnd = 11:00:00</code>.
  - <b>Ordering B (Disconnect </b><b><code>09:59:59.900</code></b><b>, restart & rekonsiliasi pertama </b><b><code>10:07:00</code></b><b>):</b> Belum pernah ada timer tersimpan sebelum disconnect. Basis waktu ekonomi broker memberi <code>CooldownEnd = 11:00:00</code>, sedangkan basis waktu pengarsipan/rekonsiliasi pertama memberi <code>11:07:00</code> (selisih <code>7 menit</code>).
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Definisikan <code>EffectiveCycleEnd</code> sebagai timestamp efektif terakhir yang terbukti saat seluruh kewajiban penahan siklus tuntas (<code>CooldownEnd = EffectiveCycleEnd + HistoricalDuration</code>, pisahkan dari waktu ditemukannya bukti; <code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-007</code> (<code>P0</code> · <code>CONTRACT AMBIGUITY</code>) — Finalitas Episode Riset dengan Hak <code>RECONFIRM</code> yang Melintasi <code>H</code>

- <b>Klausul:</b> <code>DLCA-08.1.1–08.1.4</code> (<code>M:68–71</code>), <code>DLCA-03.1</code> (<code>M:123–127</code>), <code>RC-06.1–06.4</code> & <code>RC-07.1–07.5</code> (<code>M:239–247</code>), <code>OD-Q10</code> (<code>M:460</code>), <code>K40/K41</code> (<code>M:535</code>), <code>K:58, 97–98</code>.
- <b>Kondisi Awal:</b> <code>T = 10:00:00</code>, <code>H = 11:00:00</code>, <code>TF = M5</code>, episode <code>E-01</code> lahir <code>09:55:00</code>, <code>STATE BUY MaxAgeBars=0</code> tetap valid, <code>RECONFIRM</code> aktif, posisi = <code>0</code>, pending = <code>0</code>, realized pertama = <code>+10 USD</code>.
- <b>Tiga Boundary:</b>
  - <b>Boundary A (Tutup </b><b><code>10:49:59.999</code></b><b>):</b> <code>RECONFIRM</code> dievaluasi <code>10:55</code>, rugi <code>-15</code>, final <code>10:59</code> → hasil episode <code>10 - 15 = -5 USD</code> (penyebut <code>1</code>).
  - <b>Boundary B (Tutup </b><b><code>10:54:59.999</code></b><b>):</b> Evaluasi <code>RECONFIRM</code> jatuh tepat pada <code>11:00:00 == H</code> (posisi <code>0</code>, pending <code>0</code> menjelang <code>H</code>).
  - <b>Boundary C (Tutup </b><b><code>10:55:00.001</code></b><b>):</b> Evaluasi <code>RECONFIRM</code> jatuh <code>11:05:00 > H</code>.
- <b>Hasil Divergen:</b> Interpretasi A menilai <code>E-01</code> <b>FINAL </b><b><code>+10 USD</code></b> (karena <code>0</code> posisi & <code>0</code> pending broker; membuat <code>MARKET +10</code> mengalahkan <code>LIMIT +5</code> padahal lanjutan sebenarnya bisa <code>-5</code>!). Interpretasi B menilai <code>E-01</code> <b>belum final → </b><b><code>INCONCLUSIVE</code></b> karena hak <code>RECONFIRM</code> terkait episode asal sudah lahir namun belum jatuh tempo pada <code>H</code>.
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>) & Uji Penerimaan:</b> Kategorikan hak <code>RECONFIRM</code> yang sudah lahir dari penutupan terkait dan masih menunggu bar wajib pada <code>H</code> sebagai kelanjutan episode belum final (<code>INCONCLUSIVE</code>), sedangkan <code>STATE</code> persisten tanpa hak evaluasi aktif pada <code>NEW SIGNAL</code> tetap final (<code>0</code> parameter baru). <b>Owner Decision: </b><b><code>YES</code></b>.

---

### <code>FIA03A-008</code> (<code>P2</code> · <code>REDUNDANCY / OVERENGINEERING</code>) — Pengulangan Aturan Substitusi Risiko pada Beberapa Modul

- <b>Klausul:</b> <code>MDR-20261231-02</code> (<code>M:140–149</code>), <code>DLCA-05.1</code> (<code>M:105–106</code>), <code>DLCA-05.2.4</code> (<code>M:98</code>), <code>F02.4</code> (<code>M:53</code>), <code>F04.3–F04.4</code> (<code>M:34–35</code>), <code>F05.3</code> (<code>M:25</code>), <code>RC-03.2–03.4</code> (<code>M:276–278</code>), <code>RC-16</code> (<code>M:255</code>).
- <b>Temuan:</b> Kedua urutan (<code>30+30+10 → 68</code> dan <code>42+26 = 68</code>) konsisten secara normatif, tetapi aturan substitusi reservasi yang sama diulang di 6 keputusan berbeda sehingga berisiko drift saat implementasi.
- <b>Koreksi Minimum (</b><b><code>PROPOSED</code></b><b>):</b> Jadikan <code>F04.3</code> satu-satunya sumber invarian <code>ExposureSet = ActualPortions ∪ UnfinalizedReservedPortions</code> dan <code>ProjectedSet = ExposureSet - OwnReservedPortion + CurrentProjectedPortion</code>, sementara <code>Effective Risk</code>, <code>EquityStress</code>, dan <code>NetStress</code> tetap tiga fungsi valuasi terpisah di atas <code>ProjectedSet</code> (<code>0</code> parameter baru). <b>Owner Decision: </b><b><code>NO</code></b>.

## 4. Ringkasan Cakupan Klausul yang Bertahan (<code>CLEAN</code> terhadap Falsifikasi Codex) & Backlog Runtime

- <b>17 Kelompok Uji Falsifikasi Bertahan (</b><b><code>§4.1–§4.17</code></b><b>):</b> <code>F01</code> dengan target fisik (<code>CLEAN</code>), <code>DLCA-06/07</code> reopen & late fill (<code>CLEAN</code>), <code>CLOSE PROFIT/LOSS</code> vs <code>CLOSE SYMBOL</code> partial (<code>CLEAN</code>), <code>RC-16/F04</code> single-plan <code>LAYERING</code> (<code>CLEAN</code>), <code>DLCA-04.1</code> discrete common scale (<code>CLEAN</code>), <code>F02</code> inclusive close vs strict entry (<code>CLEAN</code>), <code>RC-04</code> <code>REDUCE</code> dasar (<code>CLEAN</code>), <code>F05</code> <code>EUR/JPY/GBP</code> & reject <code>CustomBalance = 0</code> (<code>CLEAN</code>), <code>RC-01</code> equity-adjusted cash flow <code>9%</code> DD konstan (<code>CLEAN</code>), <code>F03</code> post-archive remaining cooldown & overlap (<code>CLEAN</code>), <code>DLCA-01/02</code> same-cutoff MTF readiness (<code>CLEAN</code>), <code>RC-19</code> asynchronous <code>CROSS</code> (<code>CLEAN</code>), <code>RC-12/13</code> <code>PYRAMIDING</code> episode & spread-adjusted <code>LIMIT</code> BE reject (<code>CLEAN</code>), <code>DLCA-03.1</code> <code>RECONFIRM</code> blocked by unfinalized sibling (<code>CLEAN</code>), <code>RC-02.6/CI-04</code> ms tie (<code>CLEAN</code>), <code>RC-06/07/DLCA-08</code> <code>T/H</code> denominator (<code>CLEAN</code> di luar <code>007</code>), <code>RC-20</code> <code>1 ms</code> gap → <code>99,99997% PARTIAL</code> (<code>CLEAN</code>).
- <b>20 Kelompok Bukti Runtime (</b><b><code>RV-01..RV-20</code></b><b>, </b><b><code>NOT VERIFIED</code></b><b>):</b> Dipisahkan tegas dari cacat desain (kontrak buffer fisik, reload <code>A→B→A</code>, MTF cutoff, kronologi broker, first-fill commit, fragmentasi posisi, selective close, crash reservasi, persistensi <code>STOP</code>, recovery basket, <code>REDUCE</code> broker, FX valuation live, koreksi broker, kalender bertanggal/DST, <code>Account Guard</code> offline, margin non-linear, paritas <code>FULL/HIDDEN</code>, paritas riset, akurasi coverage, adopsi posisi).
- <b>Batas Sumber Primer:</b> <code>CI-03, CI-05, CI-07–10</code>, <code>FPC-03–05</code>, detail <code>Q40</code>, huruf <code>Q49.2–49.3</code>, daftar <code>Q51</code> tidak diasumsikan.

<i>Seluruh 2.729 baris verbatim laporan asli Codex CLI tersimpan utuh di </i><i><code>FIA-03-A-CODEX-CLI.md</code></i><i> (</i><i><code>SHA-256: 772e24a8e11a8d6ed7884a5ecd69a5d723448f39ce9b18fa08a5c3e2b6939dba</code></i><i>).</i>
</content>
</page>
---

## FIA-03-R · Rekonsiliasi ChatGPT × Codex CLI × AG × Claude · MDR-20261231-15 · HOLD

Source: https://app.notion.com/p/447fe767ef7a816dba99ff8736ed4edd

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a816dba99ff8736ed4edd as of 2026-12-31T08:33:55.505Z:
<page url="https://app.notion.com/p/447fe767ef7a816dba99ff8736ed4edd">
<ancestor-path>
<parent-page url="https://app.notion.com/p/447fe767ef7a81978fb6fa477f4f961b" title="20261231 · FIA-03 · Independent Final Architecture Review · MDR-20261231-15 · Mandat · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FIA-03-R · Rekonsiliasi ChatGPT × Codex CLI × AG × Claude · MDR-20261231-15 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · Rekonsiliasi selesai · FIA-03 CLOSED (desain) · Pembekuan spesifikasi HOLD</b><br />PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED. <mention url="https://app.notion.com/p/447fe767ef7a8177983bf42942b4783a">FIA-03-FC · Final Closure & Technical Corrections · MDR-20261231-21 · CLOSED (desain) · PRD HOLD</mention> · FIA-03 CLOSED pada tingkat desain · 03.1–03.5 selesai · TC-01–TC-04 APPROVED melalui MDR-20261231-21. Tidak ada perubahan profil, repo, tiket atau izin trading.

## Putusan

Acuan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> sampai MDR-20261231-15, <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> §1–10, <mention url="https://app.notion.com/p/447fe767ef7a81f3bc98c00fe8ccbe1d">20261231 · ChatGPT · MDR-20261231-15 · F05 A APPROVED · Final DLCA Closure & Architecture Consistency Check · HOLD</mention>. Penutupan F01–F05 tetap sah untuk lingkup yang diputuskan. FIA-03 menemukan kondisi tambahan saat beberapa aturan berlaku bersamaan. Rekomendasi tanpa parameter pengguna baru.

- <mention url="https://app.notion.com/p/447fe767ef7a8132847cc7e7fef5a39b">FIA-03-A — Codex CLI Independent Final Architecture Review (MDR-20261231-15)</mention> · 8 temuan. Halaman Notion memuat ringkasan dan metadata eksekusi. Angka exit 0 berasal dari laporan.
- <mention url="https://app.notion.com/p/447fe767ef7a81f3a35ed2c28972a182">FIA-03-B — Antigravity Independent Review & Verification of Codex CLI (MDR-20261231-15)</mention> · 9 temuan awal. AG melaporkan 8/8 reproduksi alternatif atas A. <mention url="https://app.notion.com/p/447fe767ef7a81f0bd01f5adb90b7608">20261231 · Codex CLI × AG · FIA-03-A & FIA-03-B Independent Final Architecture Review · MDR-20261231-15 · HOLD</mention> mencatat 16 kelompok A/B setelah penggabungan. B009 memuat lebih dari satu isu. Jumlah kelompok tidak sama dengan jumlah cacat terbukti.
- <mention url="https://app.notion.com/p/447fe767ef7a8192a80af029d8a89e26">20261231 · FIA-03-C · Claude · Independent Review · MDR-20261231-15 · HOLD</mention> · Dua skenario. A001 dan C1 beririsan. C2 melengkapi B003 dengan pengetatan cap. Claude menyatakan bagian lama MDR terpotong. Klausul terkait diperiksa kembali di MDR Notion.
- ChatGPT memeriksa halaman sumber, menguji ulang batas secara sintetis dan membedakan kebijakan dari risiko implementasi. Berkas mentah lokal, hash, urutan pembekuan reviewer, MT5, broker, paritas MQL5 dan edge tidak diverifikasi di sesi ini.

## Lima pertanyaan kebijakan yang diprioritaskan

Urutan menurut dampak langsung terhadap mandat dan eksposur. Pertanyaan dibahas satu per satu. Tidak ada perubahan MDR otomatis.

### 03.1 · Mandat Emergency Stop saat akun kosong · CLOSED

<b>Keputusan Ey · MDR-20261231-16</b> · Opsi A ditolak. Transaksi independen baru mengikuti cakupan sah saat kejadian. Jika EAX\_ONLY sudah aktif, posisi manual baru dari HP berada di luar pengelolaan EAX. STOP tetap mengunci entry EAX. F01 dan kewajiban lama tetap berlaku. Account Guard memantau seluruh akun.

### Arsip analisis A001 + C1 · alternatif dan uji di bawah tidak berlaku sebagai aturan

F01.1–4, DLCA-06.1, DLCA-07.1, RC-05.3 dan RC-18.4. Pada ALL dengan STOP aktif dan tanpa posisi, perubahan ke EAX\_ONLY sebelum transaksi manual dapat mengeluarkan transaksi itu dari mandat. Jika transaksi masuk dahulu, F01 menahan perubahan sampai kewajiban selesai. Yang kosong adalah daftar target fisik. Mandat prospektif STOP masih ada.

- <b>A · REJECTED.</b> Selama STOP aktif, tolak utuh profil yang menghilangkan bagian mana pun dari cakupan terotorisasi efektif, meskipun akun flat. Pertahankan profil sah, kunci dan kewajiban lama. Bandingkan sasaran yang diizinkan, termasuk MANUAL, EAX dan tiap Magic. Penggantian daftar berukuran sama yang menghapus satu Magic juga ditolak. Cakupan sama atau lebih luas tetap tunduk pada validasi, otorisasi dan AD-01 sebelum aktivasi. Tidak ada perluasan otomatis.
- <b>B · Alternatif.</b> Bekukan semua perubahan cakupan selama STOP. Lebih sederhana tetapi menutup perluasan yang sah saat perlindungan dibutuhkan.
- Setelah reset manual sah, ajukan ulang perubahan. Reset tidak mengaktifkan AUTO, tidak mengesahkan profil tertolak dan tidak menghapus kewajiban lama. Jika urutan atau hak tidak terbukti, karantina target terkait dan rekonsiliasi. Transaksi independen setelah reset tidak ditutup oleh STOP lama.
- <b>Uji</b> · ALL → EAX\_ONLY saat flat ditolak. Transaksi manual baru yang terverifikasi tetap ditangani STOP. EAX\_ONLY sejak awal tidak berhak menyentuh manual. Cancel belum final tetap menghalangi penyempitan. Late fill lama sesudah buka atau restart tetap mengikuti mandat asal. Tiga kelas contoh, tujuh himpunan tidak kosong, 49 transisi, 30 menghilangkan target termasuk 18 yang sekaligus menambah. Dalam 168 variasi urutan target lama masuk sebelum/sesudah perubahan, opsi A kehilangan 0 mandat. Simulasi mengasumsikan otorisasi dan asal terbukti serta STOP tetap aktif.

### 03.2 · Immediate Apply · A002 · CLOSED

S6.1–5, F01.4, F02 dan OD-02.3. Peak 400, Trail 100, Net 350 memberi floor 300. Memakai Trail baru 40 pada peak lama mengubah floor menjadi 360 dan memicu close tanpa perubahan pasar. MDR-20261231-17 · Ey menyetujui penerapan langsung. Usulan menunda perubahan kurva hingga siklus berikutnya tidak berlaku. Pertahankan peak dan floor lama sebagai batas minimum untuk masing-masing. Untuk lock aktif, floor efektif = max(floor sebelumnya, peak − Trail baru). Saat Net aktual ≤ floor efektif, jalankan CLOSING sesuai mandat. Jangan menunda pengetatan cap risiko atau menonaktifkan proteksi yang telah mengikat. Uji peak 20, First Lock 1, Trail lama dan baru 1–10, Net bulat di atas floor lama sampai peak. Dari 550 kombinasi, 165 memicu close bila kurva baru diterapkan pada peak lama, 0 bila kurva asal dipakai. Uji aritmetika ulang 550 kasus dengan data identik dan lock aktif memberi 0 penurunan floor serta 0 selisih floor akhir antara reload lalu restart dan restart lalu reload. Hasil ini terbatas pada model sintetis.

### 03.3 · Strict Risk Enforcement · B003 + C2 · B APPROVED · CLOSED

RC-04, AD-01, RC-18.2, F02 dan F04. Pisahkan eksposur aktual, reservasi dan NetStress. Sebelum fill, risiko aktual 80 dan cadangan 20. Cap turun ke 50. Cancel diminta, cadangan tetap 20. Late fill 20 terverifikasi memindahkan 20 ke aktual, sehingga total 100, bukan 120. Dengan asumsi valuasi tetap, NetStress −100 tepat pada SL 100 menahan tambahan. Net aktual −15 tidak memicu close basket.

<b>Keputusan Ey · MDR-20261231-18</b> · Cap sah yang diperketat berlaku segera terhadap risiko aktual. Batalkan pending penambah pelanggaran sesuai mandat dan pertahankan cadangan sampai final. Kurangi posisi EAX yang sah mulai dari penyebab terbaru, lalu lanjutkan bila perlu hingga cap terpenuhi. Rekonsiliasi dan hitung ulang setiap kali. Tanpa target sah, blokir entry dan alarm. Kelebihan 30 sebelum fill, 50 bila fill terjadi sebelum pengurangan, atau 20 bila fill terjadi setelah pengurangan awal sebesar 30 terkonfirmasi. Jangan mengurangi 30 lalu 50 untuk kejadian yang sama.

<b>Arsip opsi A dan uji pembanding · tidak berlaku sebagai aturan</b>

- Usulan terdahulu · Batasi REDUCE pada porsi EAX penyebab tambahan pelanggaran. Bekukan pembanding sesaat sebelum dan sesudah fill dengan cap serta valuasi yang sama. Dalam contoh risiko aditif, tambahan pelanggaran = max(0, sesudah − cap) − max(0, sebelum − cap) = 20. Kelebihan sebelumnya 30 tetap memblokir entry dan memicu alarm. Jangan menjual 50 risiko dengan memotong posisi lama tanpa mandat. Ukuran uang tidak menentukan lot secara langsung.
- Pemicu eksternal sendiri tidak memerintahkan REDUCE atas EAX lama. EAX lama 60 + manual 50 lalu EAX baru 30, cap 100 → setelah melepas penyebab baru tersisa 110, blokir dan alarm. Mandat close yang lebih tinggi tetap berlaku. Jika penyebab, pemisahan volume, urutan broker atau langkah legal belum terbukti, jangan mengarang volume. Rekonsiliasi sesuai RC-04. Satu aksi lalu verifikasi.
- Uji batas skalar · Risiko awal 0–100, cap 5–100, tambahan 0–40 dengan langkah 5. Pada 3.780 kombinasi, tambahan pelanggaran sama dengan minimum dari fill dan pelanggaran akhir. Pada 1.520 kasus sudah ada kelebihan sebelum fill positif. Bukan bukti untuk margin nonlinier atau eksekusi broker.

### 03.4 · Current Net Revaluation · A005 · A APPROVED · CLOSED

F03, S6, OD-02.3. Koreksi +20 diketahui sesudah peak 120, Net 15, Activation 130, Trail 100. Koreksi Net menjadi 35. Mengangkat peak historis menjadi 140 membentuk floor 40 dan memicu close. Keputusan operasional memakai waktu bukti sah diketahui, peak = max(120,35) = 120. Pertahankan floor sah yang telah tercapai meski koreksi negatif. Ambang aktual yang benar-benar tersentuh tetap berlaku. Riwayat dan statistik dikoreksi terpisah. Koreksi biaya tidak diperlakukan sebagai arus kas eksternal.

<b>MDR-20261231-19 · 03.4 A APPROVED</b> · Berlaku sejak bukti sah tersedia, tanpa rekonstruksi peak operasional retroaktif atau parameter tambahan.

1. 03.4.1 · Cocokkan revisi dengan transaksi dan siklus asal. Gunakan Net aktual hasil rekonsiliasi. Hitung selisih sekali, tanpa menambah lagi jika sudah tercermin.
2. 03.4.2 · Peak operasional = max(peak sah tersimpan, Net terkoreksi saat ini). Koreksi statistik historis terpisah mengikuti F03 dan batas H.
3. 03.4.3 · Terapkan Activation dan floor sesuai S6 dan 03.2. Jangan menurunkan floor atau membatalkan kewajiban CLOSING yang sudah sah.
4. 03.4.4 · Uji ulang ambang aktual, seluruh proteksi serta pending terkait. Net aktual ≤ floor aktif memicu CLOSING. Koreksi saja tidak mengulang transaksi atau menciptakan hak entry.

Contoh terpisah · First Lock 30, Trail 100. Peak 140, floor 40, Net 65 dikoreksi −25 menjadi 40 → CLOSING. Peak 120, Net 115 dikoreksi +20 menjadi 135 → aktivasi dan floor 35. Uji sintetis, tanpa data broker.

### 03.5 · Finalitas RECONFIRM di H · A007 + B009 · A APPROVED · CLOSED

<b>Keputusan MDR-20261231-20 · Ya</b> · Apakah episode yang sudah flat tetapi masih memiliki hak RECONFIRM terjadwal dianggap belum final untuk riset?

- <b>A · APPROVED · Episode Finality.</b> Hanya hasil episode yang tuntas sebelum H dapat dipakai untuk menyimpulkan perbandingan per peluang. Selaras dengan DLCA-03.1, RC-06/07 dan DLCA-08.1. Tanpa parameter tambahan.
- <b>B · Alternatif · Hasil sampai H.</b> Bekukan hasil yang sudah tercatat sebelum H walaupun hak masih aktif. Sah untuk laporan periode. Memakainya sebagai hasil akhir episode mengubah definisi metrik dan dapat menguntungkan metode yang belum menuntaskan risiko.

<b>03.5.1–03.5.4 · Opsi A · APPROVED</b>

1. <b>03.5.1</b> · T adalah batas eksklusif penerimaan episode sumber. H adalah batas eksklusif ketersediaan bukti. Tetapkan T sebelum H dan keduanya sebelum hasil dilihat. RECONFIRM terkait tetap milik episode asal meski evaluasinya setelah T. Jangan menggandakan penyebut.
2. <b>03.5.2</b> · Bila hak RECONFIRM telah lahir dan masih menunggu bar wajib pada batas H, episode belum final meskipun tidak ada posisi atau pending. STATE yang sekadar berlanjut tanpa hak aktif tidak menahan finalitas. Jika hak gugur atau evaluasi gagal secara final sebelum H, hasil dapat final setelah seluruh kewajiban, biaya dan bukti lain tuntas.
3. <b>03.5.3</b> · Jika ada hasil wajib belum final, tandai perbandingan per peluang terkait INCONCLUSIVE. Laporkan jumlah dan alasan. Jangan mengisi nol, menghapus sampel, memilih pemenang dari subset atau menggeser H setelah melihat hasil. Laporan periode dan perbandingan independen tetap berjalan.
4. <b>03.5.4</b> · Penilaian riset tidak mengubah operasi. Jangan paksa close, batalkan hak atau buat entry karena cutoff. Koreksi yang baru diketahui sejak H mengikuti F03 dan 03.4. G7 tetap tersegel.

<b>Uji batas sintetis</b> · Episode sebelum T, hasil pertama +10, H pukul 11.00 eksklusif, bar M5 utuh tanpa jeda. Waktu acuan = yang lebih akhir antara rekonsiliasi final terkait dan akhir cooldown. Anggap hak RECONFIRM sah dan tidak gugur lebih awal.

- Acuan 10.50.00,000 → evaluasi paling awal 10.55. Jika tidak jadi entry dan seluruh bukti final sebelum H, hasil +10 final. Jika terjadi lanjutan −15 yang juga tuntas sebelum H, hasil satu episode −5.
- Acuan 10.50.00,001 atau 10.55.00,000 → evaluasi paling awal 11.00. Acuan 10.55.00,001 → 11.05. Ketiganya di luar bukti yang sah. +10 tetap tercatat pada laporan periode dan belum final untuk episode.
- NEW SIGNAL dengan seluruh kewajiban tuntas dan tanpa hak aktif → +10 final. Tidak diperlukan akses ke data pada atau setelah H.

## Klarifikasi dan koreksi lain

Catatan analisis awal. Lihat FIA-03-FC §3 untuk TC-01–TC-04 yang disahkan melalui MDR-20261231-21.

- <b>B001 · Validasi kritis.</b> OD-01.2 sudah mewajibkan satuan sama dan menyebut buffer positif, S6.5 memuat default nol. Belum ada pemeriksaan eksplisit rentang dan nilai finit untuk buffer. Tolak profil jika LockRiskBuffer tidak finit, negatif atau satuannya tidak sah. Normalisasi sekali dalam mata uang akun sesuai skema sah. Floor 150, NetStress 90 dan buffer −120 bisa salah lolos terhadap 30. Buffer nol menolak 90. Jangan menurunkan pemicu close aktual.
- <b>A003 · Retensi.</b> Saat cap bersama turun dari 60 ke 40, beban tetap 20 dan dua reservasi virtual A/B masing-masing 20 memungkinkan tiga subset aman. Usulkan mempertahankan FIRST terdahulu, melepas prioritas terendah lebih dulu pada cakupan yang melanggar. Gunakan prioritas saat alokasi yang terbukti, termasuk pemecah seri S4. Jangan menganggap permintaan cancel broker sudah membebaskan ruang. Validasi ulang setelah hasil final. Ini usulan urutan retensi, bukan mandat FIRST yang sudah disetujui untuk alokasi awal.
- <b>A004 · Valuasi FX.</b> Kerugian 100 USD di akun EUR menghasilkan 90,9091 pada kurs 1,1000 atau 91,7431 pada 1,0900. Cap 91 membedakan keputusan. Pascafill 101 USD memberi 91,8098 atau 92,6606 pada kurs 1,1001 dan 1,0900. Ini perbandingan hipotesis. [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit) mendokumentasikan estimasi kondisi pasar kini dalam mata uang akun. Tidak membuktikan angka persis yang diklaim AG pada kurs SL. Samakan waktu, sisi, jalur konversi dan skenario stres antarvalidator. Jangan konversi ulang hasil akun. Tahan tambahan bila valuasi wajib belum dapat dibuktikan. Butuh bukti broker dan paritas sebelum pembekuan kontrak FX.
- <b>A006 + B007 · Waktu.</b> Gunakan waktu efektif terakhir kewajiban penahan siklus yang terbukti. Expiry final 10.00 dan bukti diterima 10.07 dengan durasi 60 menit memberi akhir 11.00, sisa 53 menit. Jangan menyamakan expiry terjadwal dengan konfirmasi final. Koreksi 10.20 yang menghapus cooldown hanya memungkinkan pemeriksaan RECONFIRM yang masih sah sejak rekonsiliasi tersebut. M5 paling cepat 10.25 bila tepat di awal bar. Jangan menghidupkan hak hangus. Sisa pending yang masih aktif tunduk pada veto terkini, fill masa lalu tidak dibatalkan.
- <b>B002 · Adopsi.</b> AD-02 memakai kontribusi neto sejak adopsi. Dengan harga buka asli untuk komponen realized dan floating, 600 + 600 − 1.000 = 200. Menggunakan realized berbasis adopsi lalu mengurangi seluruh baseline lagi memberi −300. Tutup penuh tanpa perubahan harga dan tanpa biaya baru memberi nol. Uji alokasi swap dan biaya aktual per broker. Jangan mengurangi biaya yang sama dua kali.
- <b>B004 · Tidak menerima perpanjangan retry.</b> DLCA-01.1 mewajibkan kesempatan asli masih sah. Jika retry spread berakhir 10.05, R1 pulih 10.06 tidak menciptakan hak. Jika retry tidak pernah dimulai, R1 dapat diperiksa segera. Dua sejarah berbeda. Pengecualian K05 hanya sesuai RC-15.3.
- <b>B005 · Pertahankan F04.</b> B = 90, dua order, plafon 45. Fill pertama 46,5 dan sisa 45 memproyeksikan 91,5. Batalkan sisa yang gagal sesuai F04 dan RC-14. Jangan menghapus anggaran peluang hanya karena cap lain 100. Pisahkan dari REDUCE atas pelampauan aktual akibat fill atau pengetatan cap sah sesuai 03.3 B.
- <b>B006 · Pertahankan F01.2.</b> Penolakan profil menjaga generasi lama dan proteksi. Entry tetap tertahan sesuai S5.3 dan RC-18.4. Usulan pemulihan melalui pengajuan ulang profil sah termasuk profil lama, dengan validasi dan otorisasi yang masih berlaku. Jangan aktifkan profil tertolak secara otomatis.
- <b>B008 · Perbaiki koreksi AG.</b> Uji k = 0…n, n = 1…100 menghasilkan 148 pembulatan turun keliru pada floor((k/n)×n) dengan floating point biner. Untuk n₁=3 dan n₂=2, λ=1/2 memberi langkah (1,1). Grid k/3 hanya menghasilkan (0,0), (1,0), (2,1), (3,2). Jika jumlah langkah tambahan maksimal dua, grid kehilangan solusi sah terbaik. Uji 1 ≤ m \< n ≤ 24 menemukan 1.782 dari 2.024 titik interior j/m menghasilkan pasangan yang tidak terjangkau grid k/n. Pertahankan semua titik perubahan unik k/nᵢ sebagai pecahan eksak, abaikan penyebut nol, bandingkan secara aman terhadap overflow. Tidak mengasumsikan margin monoton.
- <b>B009 · Bias sampel latih.</b> Hasil selesai saja bisa menunjukkan +20 dibanding +5, sementara memasukkan dua floating −15 menghasilkan rerata snapshot +2,5 untuk metode pertama. Tampilkan cakupan dan analisis sensitivitas terpisah. Jangan mengubah floating menjadi hasil final, menganggap SL pasti, atau menambah penalti seleksi tanpa protokol praregistrasi.
- <b>A008 + B009 · Redundansi.</b> Gunakan F04.3 sebagai rujukan substitusi porsi sekali. Cap, NetStress dan EquityStress tetap tiga pembanding. Tidak perlu modul baru.

## Batas verifikasi

Urutan kedatangan notifikasi tidak membuktikan kronologi eksekusi menurut [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction). Semua angka pengujian ChatGPT adalah contoh atau enumerasi sintetis di memori. Tidak ada simulasi eksekusi terminal atau bukti profitabilitas. 03.1–03.5 CLOSED sesuai keputusan pemilik. Tindak lanjut tercatat di FIA-03-FC.
</content>
</page>
---

## FIA-03-FC · Final Closure & Technical Corrections · MDR-20261231-21 · CLOSED (desain) · PRD HOLD

Source: https://app.notion.com/p/447fe767ef7a8177983bf42942b4783a

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a8177983bf42942b4783a as of 2026-12-31T08:34:22.829Z:
<page url="https://app.notion.com/p/447fe767ef7a8177983bf42942b4783a">
<ancestor-path>
<parent-page url="https://app.notion.com/p/447fe767ef7a81978fb6fa477f4f961b" title="20261231 · FIA-03 · Independent Final Architecture Review · MDR-20261231-15 · Mandat · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FIA-03-FC · Final Closure & Technical Corrections · MDR-20261231-21 · CLOSED (desain) · PRD HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · FIA-03 Final Closure & Technical Corrections · MDR-20261231-21</b><br /><b>FIA-03 CLOSED (desain) · TC-01–TC-04 APPROVED · Bukti PARTIALLY VERIFIED</b><br />PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED. Laporan ini tidak mengubah keputusan, membuka holdout atau memberi izin eksekusi.

## 1. Acuan dan hasil

<mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> adalah register keputusan. <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> adalah konsolidasi aktif. <mention url="https://app.notion.com/p/447fe767ef7a816dba99ff8736ed4edd">FIA-03-R · Rekonsiliasi ChatGPT × Codex CLI × AG × Claude · MDR-20261231-15 · HOLD</mention> mencatat rekonsiliasi. Laporan asli <mention url="https://app.notion.com/p/447fe767ef7a8132847cc7e7fef5a39b">FIA-03-A — Codex CLI Independent Final Architecture Review (MDR-20261231-15)</mention> (A001–008), <mention url="https://app.notion.com/p/447fe767ef7a81f3a35ed2c28972a182">FIA-03-B — Antigravity Independent Review & Verification of Codex CLI (MDR-20261231-15)</mention> (B001–009) dan <mention url="https://app.notion.com/p/447fe767ef7a8192a80af029d8a89e26">20261231 · FIA-03-C · Claude · Independent Review · MDR-20261231-15 · HOLD</mention> (C1–2) memakai baseline MDR-20261231-15. Semua ID dipetakan di bawah. Satu temuan dapat memuat lebih dari satu isu. Putusan awal reviewer dipertahankan sebagai histori.

| Sumber | Keputusan pemilik | Uji pembeda |
| --- | --- | --- |
| A001, C1 | 03.1 · MDR-16 · Cakupan efektif saat kejadian | ALL → EAX\_ONLY sah sebelum transaksi manual baru berarti EAX tidak menyentuh transaksi itu. STOP tetap terkunci. Kewajiban lama tetap mengikat. Opsi pembekuan cakupan ditolak. |
| A002 | 03.2 A · MDR-17 · Immediate Apply | Peak 400, floor 300, Net 350. Trail baru 40 memberi floor 360 dan CLOSING. Tidak menunggu siklus berikutnya. |
| B003, C2 | 03.3 B · MDR-18 · Strict Risk Enforcement | Aktual 80, cap baru 50 → kelebihan 30. Jika fill tambahan 20 terjadi sebelum pengurangan, kelebihan 50. Bila 30 sudah selesai dikurangi, sisanya 20. Target hanya EAX yang sah. Tidak ada pengurangan ganda. |
| A005 | 03.4 A · MDR-19 · Current Net Revaluation | Peak sah 120 dan Net 15 dikoreksi +20 → Net 35, peak 120. Jangan membentuk peak retroaktif 140. Floor aktif tidak turun. |
| A007, B009 bagian H | 03.5 A · MDR-20 · Episode Finality | RECONFIRM terjadwal tepat H masih INCOMPLETE. Perbandingan terkait INCONCLUSIVE. Hasil periode tetap dicatat. NEW SIGNAL tanpa hak aktif tidak ditahan jika bukti sudah final. |

Semua nomor pendek MDR pada halaman ini bertanggal 20261231. Persetujuan 03.5 hanya untuk metodologi episode. Tidak ada persetujuan untuk mengubah skor pelatihan atau menambahkan penalti.

## 2. Koreksi yang mengikuti aturan aktif

- <b>A006 dan B007 · Akhir siklus dan koreksi.</b> F03, RC-02 dan DLCA-03.1. Hitung sisa dari akhir siklus yang sah menurut kewajiban terakhir yang benar-benar selesai. Bedakan bukti efektif dari waktu diterima. Jika akhir terbukti 10.00 dan diketahui 10.07, durasi 60 menit menyisakan 53 menit. Jadwal expiry saja belum membuktikan finalitas. Saat bukti material belum pasti tetap rekonsiliasi. Untuk RECONFIRM yang masih sah, gunakan acuan paling akhir antara rekonsiliasi final dan akhir cooldown. Tidak ada hak baru karena revisi. Validasi pending yang masih berjalan tanpa membatalkan transaksi historis.
- <b>A008 dan B009 bagian reservasi · Satu aturan.</b> Rujuk F04.3. Ganti proyeksi porsi sendiri sekali. Pindahkan hanya porsi terisi ke aktual. Sisa belum final tetap dicadangkan. Cap, NetStress basket dan EquityStress akun tetap diuji sendiri-sendiri. Tidak perlu modul tambahan.
- <b>B002 · Adopsi.</b> AD-02 memakai realized yang dibukukan sejak adopsi dan floating sisa dengan basis harga buka asli yang sama. Kurangi floating neto awal bertanda sekali. Contoh 600 + 600 − 1.000 = 200. Tutup pada harga adopsi tanpa biaya baru memberi nol. Jangan mengurangi baseline lagi jika nilai sudah dinyatakan sebagai selisih sejak adopsi. Verifikasi swap dan biaya broker tersisa.
- <b>B004 · Tidak ada perpanjangan retry.</b> DLCA-01.1 dan RC-15. R1 pulih 10.06 tidak menghidupkan hak spread yang sudah habis 10.05. Jika hak belum kedaluwarsa, evaluasi segera setelah R1 pulih sesuai syarat lain. Pengecualian K05 tetap terbatas sesuai RC-15.3.
- <b>B006 · Reload ditolak.</b> Sesuai F01.2, S5.3 dan RC-18.4, jangan mengganti generasi sah atau melepas proteksi. Entry tetap ditahan. Gunakan pengajuan ulang profil yang sah dengan otorisasi yang berlaku. Perluasan mengikuti konfirmasi AD-01. Tidak ada bypass otomatis.
- <b>B008 · Skala bersama LAYERING.</b> DLCA-04.1 tetap berlaku. Hasil floor berubah hanya pada titik k/nᵢ milik setiap order dengan nᵢ positif. Sertakan titik nol, gabungkan pecahan yang setara, periksa dari terbesar dengan aritmetika eksak dan proteksi overflow. Bila seluruh nᵢ nol, hanya ada vektor minimum. Optimasi pencarian hanya jika monoton terbukti. Vektor langkah untuk (3,2) pada 1/2 adalah (1,1). Grid k/3 melewatkannya. Perbaikan ini mempertahankan rumus pemilik dan tidak menambah input.
- <b>B009 bagian pelatihan.</b> RC-07.2 berlaku saat cutoff latih. Laporkan cakupan hasil yang dikeluarkan dan alasannya. Jangan mengisi hasil yang belum diketahui dengan nol, MTM atau simulasi SL sebagai hasil final. T dan H akhir studi tidak dipindahkan ke setiap fold.

## 3. Empat koreksi teknis · APPROVED

Pemilik menyetujui paket TC-01–TC-04 opsi A dalam MDR-20261231-21. Keempat aturan internal tetap berlaku tanpa parameter tambahan.

1. <b>TC-01 · B001 · Validasi LockRiskBuffer.</b> Default nol tetap. Tolak nilai negatif, nonfinit atau satuan tidak sah sebelum aktivasi. Gunakan satuan profil yang sah dan normalisasi sekali sebelum dibandingkan dalam mata uang akun. Wajib hasil penjumlahan finit. Uji hanya untuk izin tambahan menurut S6.5 dan F02.2. Floor 150, buffer −120 dan NetStress 90 dapat menghasilkan izin keliru terhadap 30. Buffer nol menolak 90. Buffer 10 mensyaratkan lebih dari 160. Tidak mengubah ambang close.
2. <b>TC-02 · A003 · Prioritas reservasi saat cap bersama turun.</b> Hitung dulu aktual dan komitmen yang belum bisa dilepas. Di antara rencana sah yang berbagi batas terlanggar, pertahankan urutan FIRST saat alokasi beserta pemecah seri S4. Lepas prioritas terakhir dahulu dan periksa ulang setiap perubahan yang terkonfirmasi. Jangan memecah rencana, membatalkan peluang independen di luar batas tersebut atau memakai ruang dari cancel broker belum final. Beban tetap 20, A lebih dahulu 20, B berikutnya 20, cap baru 40 → lepas B dan pertahankan A bila semua syarat lain lulus. Saat cancel belum final, tetap blokir tambahan terkait. REDUCE atas aktual mengikuti 03.3 tanpa menunggu pelepasan kapasitas semu.
3. <b>TC-03 · A004 · Valuasi FX.</b> Untuk komponen yang dinilai, gunakan satu waktu valuasi, sisi harga dan skenario yang konsisten pada validasi, Dashboard, riset dan pemeriksaan pascafill. Untuk pasangan langsung dengan kurs keluar yang ditentukan skenario, gunakan risiko yang lebih besar antara estimasi akun yang sah dan perhitungan skenario langsung yang terverifikasi. Jangan menjumlahkannya. Jika kurs silang independen, gunakan jalur dan sisi konversi terverifikasi pada cutoff sesuai aturan stres yang berlaku. Jangan menebak kurs masa depan. Jangan mengonversi ulang nominal akun. Bukti wajib kurang → tahan tambahan dan rekonsiliasi. Selisih estimasi sendiri tidak memberi mandat REDUCE tanpa bukti aktual. Contoh hipotetis 100 USD dibagi 1,1000 atau 1,0900 menghasilkan 90,91 atau 91,74 EUR. Cap 91 membedakan keputusan. Perilaku aktual broker belum diuji.
4. <b>TC-04 · B005 · Plafon order setelah fill.</b> Pertahankan plafon awal dan anggaran peluang saat memvalidasi sisa sesuai F04. Bedakan kuota pembagian awal dari cap risiko aktual. Jika pembagian awal terlampaui akibat slippage, batalkan sisa terkait yang tidak lagi layak. REDUCE berlaku saat cap risiko aktual yang mengikat terlampaui sesuai 03.3. B/L tidak memicu likuidasi tersendiri. Contoh B = 90, dua order masing-masing 45, fill aktual 46,5 dan sisa 45 menghasilkan proyeksi 91,5. Batalkan sisa. Jika cap aktual yang mengikat 100 dan batas lain aman, jangan kurangi posisi hanya karena pembagian 45. Jika cap transaksi aktual 45, terapkan 03.3. Selisih nominal tidak sama dengan volume lot.

## 4. Bukti pemeriksaan ulang

Semua uji berikut memakai angka sintetis dalam memori. Tidak ada data broker, data tersegel atau implementasi EA.

- <b>03.5</b> · 141 kombinasi waktu dengan T dan H eksklusif. Lahir sebelum, tepat atau setelah T. Bukti awal relatif H pada −3, −1, 0, +1. Hak tidak ada, masih menunggu, berakhir gagal atau berlanjut. Waktu evaluasi relatif H pada −2, −1, 0, +1 dan hasil lanjutan pada −1, 0, +1, +2. Abaikan urutan mustahil dan dimensi yang tidak relevan. Bandingkan aturan status dengan waktu terakhir seluruh bukti yang diperlukan. 94 di luar kelompok, 8 FINAL, 39 INCOMPLETE, 0 selisih. Angka mencerminkan kombinasi, bukan frekuensi pasar.
- <b>03.3</b> · 3.780 skenario risiko aditif. Aktual 0–100, cap 5–100, fill 0–40 pada langkah 5. Dalam asumsi pengurangan tepat tanpa batas lot, total kebutuhan saat mengurangi sebelum lalu sesudah fill sama dengan mengurangi sekali sesudah fill. Selisih 0. Tidak membuktikan kelayakan broker atau margin nonlinier.
- <b>B008</b> · 1.000 kombinasi tiga order, nᵢ = 0–9. Gabungan titik perubahan dibandingkan dengan seluruh k/2520, 0 ≤ k ≤ 2520. Penyebut 2520 habis dibagi 1–9. Nol perbedaan himpunan vektor. Grid tunggal k/max(nᵢ) melewatkan setidaknya satu vektor pada 720 kombinasi. Belum ada pengukuran performa MT5.
- <b>TC-01</b> · Model sintetis menolak −120, NaN dan tak hingga. Dengan floor 150, buffer nol menahan 150 dan meloloskan 151 pada uji tersebut. Buffer 10 menahan 160 dan meloloskan 161.

## 5. Batas dan penutupan

Sumber platform [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit) dan [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction). Estimasi laba dalam mata uang akun pada kondisi pasar kini tidak membuktikan konversi skenario stres. Urutan notifikasi juga tidak cukup untuk menetapkan kronologi broker.<br />Review dan lima pertanyaan 03.1–03.5 selesai. Pembekuan spesifikasi masih ditahan. TC-01–TC-04 telah disahkan melalui MDR-20261231-21. Tidak ada keputusan pemilik tersisa dalam FIA-03. Pengujian FX, partial fill, restart, kewenangan, persisten lintas crash, biaya aktual, paritas dan edge tetap NOT VERIFIED. Persetujuan desain tidak mengizinkan pembangunan atau trading.
</content>
</page>
---

## 01 — Codex CLI · Forensic Execution Log & Quota Block Report (MDR-20261231-23 · BLOCKED)

Source: https://app.notion.com/p/447fe767ef7a81d3a32aeb43269113f0

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81d3a32aeb43269113f0 as of 2026-12-31T09:26:50.890Z:
<page url="https://app.notion.com/p/447fe767ef7a81d3a32aeb43269113f0">
<ancestor-path>
<parent-page url="https://app.notion.com/p/447fe767ef7a8140bb77f38b89a3b88b" title="20261231 · Claude · Interim Checkpoint & GPT RETURN HANDOVER · MDR-20261231-23 · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"01 — Codex CLI · Forensic Execution Log & Quota Block Report (MDR-20261231-23 · BLOCKED)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · Codex CLI Batch Execution Log · Baseline MDR-20261231-23</b><br /><b>STATUS WORKSTREAM CODEX CLI: BLOCKED (ChatGPT Workspace Out of Credits) · TANPA SIMULASI</b><br /><b>PRD: HOLD · DEVELOPMENT: HOLD · EA: HOLD · G7: SEALED · NOT READY / DISARMED</b>

## 1. Ringkasan Eksekusi Aktual

Sesuai mandat Interim Execution Directive dan permintaan audit pada <mention url="https://app.notion.com/p/447fe767ef7a8140bb77f38b89a3b88b">20261231 · Claude · Interim Checkpoint & GPT RETURN HANDOVER · MDR-20261231-23 · HOLD</mention> §5, Antigravity menyiapkan workspace audit terisolasi di luar repository (<code>interim_fg03_04_workspace/sources/</code>) dalam mode <b>Stage 1 Blind</b> (tanpa menyertakan teks analisis interim Claude) dan mengeksekusi <code>codex-cli</code> secara langsung dalam mode non-interaktif <code>read-only</code>.

Proses <code>codex exec</code> berhasil memulai sesi baru namun ditolak oleh server OpenAI karena kuota/kredit workspace ChatGPT yang dipakai bersama oleh autentikasi <code>codex-cli</code> sedang habis. Sesuai aturan tata kelola proyek, <b>Antigravity tidak menyimulasikan hasil Codex CLI</b> dan menghentikan hanya workstream Codex CLI sembari menuntaskan review independen AG secara penuh.

## 2. Bukti Forensik CLI

| Parameter Forensik | Nilai Aktual |
| --- | --- |
| <b>Executable</b> | <code>C:\Users\Administrator\AppData\Local\Microsoft\WinGet\Links\codex.EXE</code> |
| <b>CLI Version</b> | <code>codex-cli 0.180.0</code> |
| <b>Auth Status (</b><b><code>codex login status</code></b><b>)</b> | <code>Logged in using ChatGPT</code> |
| <b>Command (Sanitized)</b> | <code>codex.EXE exec -C <scratch>/interim_fg03_04_workspace/sources --skip-git-repo-check --sandbox read-only --no-read-memories --no-subagents --config approval_policy="never" --effort high --json -o <scratch>/logs/codex_stage1_blind.md -</code> |
| <b>Start UTC</b> | <code>2026-12-31T09:17:51.158664+00:00</code> |
| <b>End UTC</b> | <code>2026-12-31T09:18:07.163140+00:00</code> (<code>16.0s</code>) |
| <b>Thread ID</b> | <code>01a2cb64-3feb-7580-a6a6-8270f3d93ceb</code> |
| <b>Exit Code</b> | <code>1</code> |
| <b>Output Bytes</b> | <code>0</code> |
| <b>Stage 1 Blind Prompt </b><b><code>SHA-256</code></b> | <code>25d106d60632d74b5239fcc45ee49f79f98a117ae0405c01e0127e2e0ae56f28</code> |

### Output Verbatim <code>codex_stage1_events.jsonl</code>

```json
{"type":"thread.started","thread_id":"01a2cb64-3feb-7580-a6a6-8270f3d93ceb"}
{"type":"turn.started"}
{"type":"error","message":"Your workspace is out of credits. Add credits to continue."}
{"type":"turn.failed","error":{"message":"Your workspace is out of credits. Add credits to continue."}}
```

## 3. Manifest Snapshot Sumber Beku (<code>MANIFEST.json</code>)

Seluruh sumber primer telah dibekukan dan siap dipakai ulang tanpa perubahan byte segera setelah kuota/kredit workspace tersedia kembali:

| File Snapshot | Sumber Otoritatif | Ukuran (Byte) | <code>SHA-256</code> |
| --- | --- | --- | --- |
| <code>01-MDR-20261231-23.md</code> | <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> | <code>184.747</code> | <code>3e98bd3fe81ac76aae9a1766ba44da9cb53737742b59817a9fea94053a1498b8</code> |
| <code>02-Konsolidasi-Desain-Aktif.md</code> | <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> | <code>55.053</code> | <code>6ab5440553497fe312318fa3dd7f4fa612b1e1fbdab674795ca46dac934f05d2</code> |
| <code>03-FIA03-FC-Final-Closure-MDR21.md</code> | <mention url="https://app.notion.com/p/447fe767ef7a8177983bf42942b4783a">FIA-03-FC · Final Closure & Technical Corrections · MDR-20261231-21 · CLOSED (desain) · PRD HOLD</mention> | <code>12.142</code> | <code>1faf1f2c5e5cd5bc3945472001732de14bf1f8f0ace84708db0de0306d1866f2</code> |
| <code>04-Final-PrePRD-Readiness-Check.md</code> | <mention url="https://app.notion.com/p/447fe767ef7a81ea9edbc0bbe9cd5e34">20261231 · ChatGPT · Final Pre-PRD Readiness Check · MDR-20261231-21 · HOLD</mention> | <code>21.900</code> | <code>57644eb021e04f279fa3efa47a76777fa9884f9d08f4b9987ce96cfe90106c62</code> |
| <code>05-Final-Grill-01-Approved-02-Open.md</code> | <mention url="https://app.notion.com/p/447fe767ef7a81e293c8d380fb4cd083">20261231 · ChatGPT · MDR-20261231-22 · Final Grill 01 A APPROVED · Grill 02 Basket OPEN · HOLD</mention> | <code>6.255</code> | <code>1c17c6818339cc75ad90d28d00c146395cda14eaa9e83eb2dbafcc98d36b5bff</code> |
| <code>06-Final-Grill-02-Approved-03-Open.md</code> | <mention url="https://app.notion.com/p/447fe767ef7a818f805bdc190f109d91">20261231 · ChatGPT · MDR-20261231-23 · Final Grill 02 A APPROVED · Grill 03 Proteksi Individual OPEN · HOLD</mention> | <code>7.432</code> | <code>3b194795ff39154531b572e62161296e3dd996d503562baae94bc2523bdc3f86</code> |
| <code>07-Shared-Memory-Handoff04.md</code> | <mention url="https://app.notion.com/p/445fe767ef7a811e998cd8b40c5354db">04 · Konflik terbuka dan handoff</mention> | <code>82.600</code> | <code>7610a32305c8ecefe83c0da18765cb6efd3c58c96ba05592df9f3bcb562f557e</code> |
| <code>08-Repo-Governance-Snapshot.md</code> | <code>C:\EAX\eax-adaptive-mt5</code> (<code>9bf63424...</code>) | <code>2.026</code> | <code>6f3dcd692857b452293cb26abb667cc9316542c8c8e84ff78837503af8241547</code> |

## 4. Prosedur Pemulihan Workstream Codex CLI

Begitu kuota mingguan ChatGPT / kredit workspace OpenAI aktif kembali (atau <code>codex login</code> dialihkan ke kredensial API yang diotorisasi pemilik), jalankan ulang skrip <code>run_codex_stage1.py</code> pada snapshot beku di atas untuk melengkapi konfirmasi independen kedua atas <code>MDR-20261231-23</code>.
</content>
</page>
---

## 02 — Antigravity · Independent Cross-Audit, MQL5 Verification & AG × Claude Reconciliation (MDR-20261231-23 · HOLD)

Source: https://app.notion.com/p/447fe767ef7a814493fdc68f176ac739

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a814493fdc68f176ac739 as of 2026-12-31T09:26:50.948Z:
<page url="https://app.notion.com/p/447fe767ef7a814493fdc68f176ac739">
<ancestor-path>
<parent-page url="https://app.notion.com/p/447fe767ef7a8140bb77f38b89a3b88b" title="20261231 · Claude · Interim Checkpoint & GPT RETURN HANDOVER · MDR-20261231-23 · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-4-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-5-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"02 — Antigravity · Independent Cross-Audit, MQL5 Verification & AG × Claude Reconciliation (MDR-20261231-23 · HOLD)"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b><date start="2026-12-31" /></b><b> WIB · Antigravity Independent Cross-Audit, MQL5 Verification & AG × Claude Reconciliation</b><br /><b>BASELINE: MDR-20261231-23 · SEMUA USULAN BERSTATUS PROPOSED · PRD/DEV/EA: HOLD · G7: SEALED · NOT READY / DISARMED</b>

Acuan keputusan tunggal tetap <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> (<code>MDR-20261231-23</code>). Laporan ini menjawab permintaan audit silang pada <mention url="https://app.notion.com/p/447fe767ef7a8140bb77f38b89a3b88b">20261231 · Claude · Interim Checkpoint & GPT RETURN HANDOVER · MDR-20261231-23 · HOLD</mention> §5 serta memeriksa <mention url="https://app.notion.com/p/447fe767ef7a818f805bdc190f109d91">20261231 · ChatGPT · MDR-20261231-23 · Final Grill 02 A APPROVED · Grill 03 Proteksi Individual OPEN · HOLD</mention> dan <mention url="https://app.notion.com/p/447fe767ef7a81ea9edbc0bbe9cd5e34">20261231 · ChatGPT · Final Pre-PRD Readiness Check · MDR-20261231-21 · HOLD</mention> §2.4.

## 1. Pemeriksaan Repository, Lingkungan & Konflik Sumber

- <b>Repository lokal (</b><b><code>C:\EAX\eax-adaptive-mt5</code></b><b>):</b> working tree bersih (<code>0</code> perubahan belum ter-commit), berada pada branch lokal <code>t/dukascopy-m1-pipeline</code> (<code>HEAD</code>: <code>9bf63424452956b533fb532859a64ad878339629</code>), <code>4</code> commit lokal belum di-push di atas <code>main</code> / <code>origin/main</code> (<code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>). Keempat commit tersebut murni pipeline riset data historis Python (<code>research/dukascopy_pipeline/</code>), tanpa kode produksi MQL5 EA (<code>mql5/</code> hanya berisi <code>Scripts/smoke/</code>).
- <b>Konflik Dokumen Repo vs Notion (</b><b><code>REPORTED / PRESERVED UNDER HOLD</code></b><b>):</b> <code>docs/DECISIONS.md</code> (<code>2026-12-27</code> <code>D01–D05 OPEN</code>), <code>docs/spec/SPEC-v2.1.md</code>, dan <code>docs/spec/HANDOFF-v1.3.md</code> masih memuat aturan lama pra-redesign yang sudah <b>SUPERSEDED</b> oleh <code>MDR-20261231-23</code>. Sesuai mandat <code>PRD: HOLD</code> dan <code>Development: HOLD</code>, tidak ada file repository yang diubah.

## 2. Verifikasi Dokumentasi Resmi MQL5

1. <b><code>ENUM_ACCOUNT_INFO_DOUBLE</code></b><b> & </b><b><code>ENUM_DEAL_TYPE</code></b><b> (</b><b><code>CL-G01</code></b><b>):</b>
   - <code>AccountInfoDouble(ACCOUNT_EQUITY)</code> dihitung MT5 sebagai <code>Balance + Profit + Credit</code> (termasuk fasilitas bonus/kredit non-withdrawable <code>ACCOUNT_CREDIT</code>).
   - Arus kas deposit/penarikan dicatat sebagai <code>DEAL_TYPE_BALANCE</code>, sedangkan penambahan/pencabutan kredit broker dicatat sebagai <code>DEAL_TYPE_CREDIT</code>.
2. <b><code>OnTradeTransaction</code></b><b> vs </b><b><code>AccountInfoDouble</code></b><b> & </b><b><code>HistorySelect</code></b><b> (</b><b><code>CL-G02</code></b><b>):</b>
   - <code>OnTradeTransaction(TRADE_TRANSACTION_DEAL_ADD)</code> diproses melalui antrean event asinkron terminal (hingga \~1.024–1.204 elemen) dan tidak menjamin urutan kedatangan terhadap <code>OnTick()</code> / <code>OnTimer()</code>, sedangkan <code>AccountInfoDouble(ACCOUNT_BALANCE / ACCOUNT_EQUITY)</code> langsung mengembalikan snapshot akun terkini. Akibatnya, <code>OnTick()</code> dapat membaca penurunan <code>ACCOUNT_EQUITY</code> akibat penarikan sebelum ledger deal memproses <code>DEAL_TYPE_BALANCE</code>.
3. <b><code>SYMBOL_EXPIRATION_MODE</code></b><b> & </b><b><code>ORDER_TIME_SPECIFIED</code></b><b> (</b><b><code>04-A1</code></b><b>):</b>
   - <code>SymbolInfoInteger(symbol, SYMBOL_EXPIRATION_MODE)</code> mengembalikan bitmask dukungan server; kedaluwarsa otomatis di sisi server pada waktu tertentu hanya didukung bila bit <code>SYMBOL_EXPIRATION_SPECIFIED</code> (<code>4</code>) aktif dan order dikirim dengan <code>request.type_time = ORDER_TIME_SPECIFIED</code> serta <code>request.expiration</code> dalam waktu server (<code>TimeTradeServer()</code>).
   - Ketidakcocokan mode atau horizon waktu yang terlalu dekat dengan waktu server sekarang menghasilkan <code>10014</code> (<code>TRADE_RETCODE_INVALID_EXPIRATION</code>).
4. <b><code>TRADE_ACTION_SLTP</code></b><b>, </b><b><code>SYMBOL_TRADE_STOPS_LEVEL</code></b><b> & </b><b><code>SYMBOL_TRADE_FREEZE_LEVEL</code></b><b> (</b><b><code>03-A1..03-A3</code></b><b>):</b>
   - Untuk posisi <code>BUY</code>, server mewajibkan <code>SL <= Bid - StopsLevel</code> dan <code>TP >= Ask + StopsLevel</code> (sebaliknya pada <code>SELL</code>); pelanggaran menghasilkan <code>10016</code> (<code>TRADE_RETCODE_INVALID_STOPS</code>), dan zona beku menghasilkan <code>10029</code> (<code>TRADE_RETCODE_FROZEN</code>).
   - Jika harga sudah melewati <code>SL</code> lama (<code>Bid <= SL_lama</code> pada <code>BUY</code>), pengiriman ulang <code>SL_lama</code> pasti ditolak server (<code>10016</code>).
   - Pada eksekusi 2-tahap ECN (<code>MARKET</code> fill diikuti <code>TRADE_ACTION_SLTP</code>), <code>DEAL_SL</code> pada deal entry bernilai <code>0.0</code>, dan modifikasi ke <code>BE</code>/trailing menimpa <code>POSITION_SL</code> di server sehingga nilai <code>SL</code> awal untuk satuan <code>1R</code> (<code>Grill 03</code> <code>03.1</code>) hilang pasca-restart kecuali disimpan di ledger lokal EAX.

## 3. Ringkasan Uji Sintetis Independen AG (<code>ag_full_verification_suite.json</code>)

<i>Catatan:</i> Pembuktian perilaku model matematis & aritmetika IEEE-754 di luar repository; bukan uji runtime broker/MT5.

- <b><code>TEST_01</code></b><b> (</b><b><code>120</code></b><b> skenario arus kas harian + credit):</b> Tanpa penskalaan anchor/floor harian, terjadi <code>72</code> likuidasi harian palsu saat penarikan dan <code>48</code> pelanggaran harian tersembunyi saat deposit. Penskalaan <code>k = (E_guard + Δ)/E_guard</code> (<code>PERCENT</code>) dan <code>+Δ</code> (<code>MONEY</code>) mempertahankan rasio drawdown harian eksak (<code>0</code> drift). Pencabutan <code>Credit</code> <code>-200</code> pada basis <code>ACCOUNT_EQUITY</code> mentah memicu <code>HALT</code> maksimum palsu (<code>1.000 <= 1.080</code>), sedangkan basis <code>GuardEquity = Equity - Credit</code> kebal terhadap mutasi credit.
- <b><code>TEST_02</code></b><b> (</b><b><code>580</code></b><b> skenario rugi trading nyata + </b><b><code>247</code></b><b> skenario penarikan </b><b><code>PERCENT</code></b><b> — Falsifikasi Rumus </b><b><code>min(F, F + Δu)</code></b><b> Claude):</b> Rumus usulan Claude <code>CLOSE hanya jika equity <= min(F, F + Δu)</code> terbukti <b>TIDAK AMAN</b>: ketika posisi tertutup rugi nyata (<code>-150</code>) dan <code>ACCOUNT_BALANCE</code> turun lebih dulu (<code>1.000 → 850</code>, <code>ActualEquity = 840 <= 900</code>) sebelum deal close masuk histori, <code>Δu = -150</code> menggeser floor ke <code>min(900, 750) = 750</code> sehingga <b>melewatkan </b><b><code>328 / 580</code></b><b> pelanggaran kerugian nyata</b>! Bahkan pada penarikan murni <code>PERCENT</code> (<code>E = 910, F = 900, Δ = -500</code>), floor <code>PERCENT</code> sah adalah <code>405,49</code> sedangkan <code>min(900, 900 - 500) = 400,00</code> (menyisakan pita tanpa proteksi <code>$5,49</code> pada <code>247</code> skenario).
- <b><code>TEST_03</code></b><b> (</b><b><code>202</code></b><b> skenario pemulihan </b><b><code>SL == 0</code></b><b>):</b> Memetakan <code>102</code> kasus harga melewati <code>SL_target</code> (wajib <code>CLOSE</code> seketika, <code>0</code> retry modify), <code>6</code> kasus <i>StopsLevel wedge</i> (<code>SL_target < Bid < SL_target + StopsLevel</code>), dan <code>94</code> kasus pemulihan langsung.
- <b><code>TEST_04</code></b><b> (</b><b><code>1.352</code></b><b> sampel harga spread tepat </b><b><code>30</code></b><b> poin di IEEE-754 </b><b><code>double</code></b><b>):</b> Perbandingan <code>(Ask - Bid) <= 30 * _Point</code> dalam <code>double</code> mentah menghasilkan <b><code>203 / 1.352</code></b><b> (</b><b><code>15,01%</code></b><b>) penolakan palsu (</b><b><code>FALSE BLOCK</code></b><b>)</b> tepat di ambang batas; normalisasi ke integer tick/point <code>MathRound((Ask - Bid)/tick) <= max_ticks</code> menghasilkan <b><code>0</code></b><b> kesalahan</b>.
- <b><code>TEST_05</code></b><b> (Interaksi </b><b><code>MDR-23</code></b><b> </b><b><code>02.2</code></b><b> dengan pending aktif):</b> Pengetatan <code>Trail</code> <code>100 → 50</code> pada <code>Peak 400, Net 370</code> menaikkan <code>ActiveFloor</code> <code>300 → 350</code> (<code>Net 370 > 350</code> → posisi terbuka <code>HOLD</code>), tetapi pending aktif dengan <code>NetStress = 330</code> menjadi melanggar <code>TC-01</code> dan wajib dibatalkan melalui validasi ulang <code>DLCA-05.2.4</code>.

## 4. Verdict Independen AG per ID Claude (§5.3)

| ID | Verdict AG | Severity | Status Verifikasi | Catatan Kunci & Disagreement |
| --- | --- | --- | --- | --- |
| <b><code>CL-G01</code></b> | <b><code>PARTIALLY</code></b> | <code>CRITICAL</code> | <code>VERIFIED</code> | Celah anchor harian & credit <b>dikonfirmasi</b>, namun dilengkapi 2 syarat wajib: (1) penskalaan penarikan hanya pada floor <b>internal</b> (dilarang menurunkan floor eksternal prop sepihak sesuai <code>Q42.1</code>/<code>MDR-09</code>); (2) <code>EquityStress</code> wajib memakai basis <code>(Equity - Credit)</code> yang sama dengan <code>ActualGuardEquity</code>. |
| <b><code>CL-G02</code></b> | <b><code>PARTIALLY</code></b> <i>(Masalah </i><i><code>CONFIRMED</code></i><i>, Rumus </i><i><code>REFUTED</code></i><i>)</i> | <code>CRITICAL</code> | <code>VERIFIED</code> | <b>Disagreement Kritis:</b> Celah race <code>AccountInfoDouble</code> vs <code>HistoryDeals</code> dikonfirmasi, <b>tetapi rumus </b><b><code>min(F, F + Δu)</code></b><b> DITOLAK</b> karena menyamarkan rugi trading nyata sebagai penarikan (<code>328/580</code> gagal close). Diganti dengan <code>HistorySelect</code> sinkron pra-uji + pemeriksaan berkurangnya eksposur posisi terbuka. |
| <b><code>03-A1</code></b> | <b><code>CONFIRMED</code></b> | <code>CRITICAL</code> | <code>VERIFIED</code> | Dikonfirmasi penuh + tambahan aturan <i>StopsLevel wedge</i> & konflik <code>TRADE_ACTION_SLTP</code> atomik di dekat <code>TP</code> (<code>AG-INT-01</code>). |
| <b><code>03-A2</code></b> | <b><code>PARTIALLY</code></b> | <code>HIGH</code> | <code>VERIFIED</code> | Setuju <code>CLOSE</code> seketika bila <code>TP == 0</code> dan harga <code>>= TP_target</code> (<code>BUY</code>) / <code><= TP_target</code> (<code>SELL</code>). <b>Disagreement (</b><b><code>AG-INT-02</code></b><b>):</b> bila harga belum mencapai <code>TP_target</code> dan retry <code>Q52</code> habis, kombinasi <code>KEEP</code> tanpa batas waktu dengan blokir global <code>03.4</code> (<i>"tahan entry EAX"</i>) melumpuhkan seluruh 28 simbol dan melonggarkan <code>Q50.1</code> tanpa izin Owner. Butuh pilihan Owner antara <code>CLOSE</code> (<code>Q50.1</code> mutlak) atau <code>KEEP</code> dengan blokir khusus simbol terdampak. |
| <b><code>03-A3</code></b> | <b><code>CONFIRMED</code></b> | <code>CRITICAL</code> | <code>VERIFIED</code> | Dikonfirmasi & dinaikkan ke <code>CRITICAL</code> (hitung gagal-bentuk SL pada sesi pasar terbuka ke kuota <code>Q52</code>). Penyimpanan <code>initial_verified_sl</code> lintas restart dinaikkan dari <code>P2</code> ke <code>HIGH</code> (<code>AG-INT-03</code>) demi keutuhan satuan <code>1R</code> (<code>03.1</code>). |
| <b><code>04-A1</code></b> | <b><code>CONFIRMED</code></b> | <code>CRITICAL</code> | <code>VERIFIED</code> (dokumen MQL5) | Dikonfirmasi (<code>SYMBOL_EXPIRATION_SPECIFIED</code>  • <code>ORDER_TIME_SPECIFIED <= planned_expiry</code>, tolak tanpa fallback <code>VIRTUAL</code>/<code>GTC</code>) + aturan penolakan <code>10014</code> pada saudara pending <code>LAYERING</code> <code>MARKET FIRST</code> (<code>AG-INT-04</code>). |
| <b><code>04-A2</code></b> | <b><code>CONFIRMED</code></b> | <code>MEDIUM</code> | <code>VERIFIED</code> | Dikonfirmasi (<code><=</code> PASS, <code>></code> BLOCK) + wajib normalisasi integer tick/point guna mencegah <code>15,01%</code> false block IEEE-754. |
| <b><code>04-A3</code></b> | <b><code>CONFIRMED</code></b> | <code>HIGH</code> | <code>VERIFIED</code> | Dikonfirmasi (<code>PAUSE</code> membatalkan pending entry <code>BROKER</code> dalam mandat EAX & menonaktifkan <code>VIRTUAL</code> tanpa hidup kembali, reservasi ditahan sampai final). |

## 5. Detail Temuan Lengkap & Temuan Baru AG (<code>AG-INT-01..06</code>)

### 5.1 Koreksi & Penyempurnaan atas 8 Item (<code>AG-CL-G01..02</code>, <code>AG-FG03-01..03</code>, <code>AG-FG04-01..03</code>)

1. <b><code>AG-CL-G01</code></b><b> (</b><b><code>CRITICAL</code></b><b> · Ref: </b><b><code>MDR-42</code></b><b>, </b><b><code>MDR-22</code></b><b>, </b><b><code>Q39–42</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Tetapkan <code>GuardEquity = ACCOUNT_EQUITY - ACCOUNT_CREDIT</code> secara konsisten pada <code>ActualGuardEquity</code>, <code>EquityStress</code>, HWM internal, jangkar harian internal, dan floor internal (abaikan <code>DEAL_TYPE_CREDIT</code> dari arus kas <code>Δ</code>). Terapkan faktor <code>MDR-42</code> (<code>k = (E_guard + Δ)/E_guard</code> atau <code>+Δ</code>) pada jangkar & floor harian <b>internal</b> tepat satu kali per arus kas <code>DEAL_TYPE_BALANCE</code> terverifikasi; floor prop eksternal tetap mengikuti mandat eksternal (<code>Q42.1</code>).
2. <b><code>AG-CL-G02</code></b><b> (</b><b><code>CRITICAL</code></b><b> · Ref: </b><b><code>MDR-42</code></b><b> </b><b><code>01.3–01.5</code></b><b>, </b><b><code>MDR-22</code></b><b> §1–§2 · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Setiap kali <code>(AccountBalance, AccountCredit)</code> berbeda dari ledger deal terekonsiliasi, jalankan <code>HistorySelect</code> sinkron dan proses seluruh deal baru sebelum memperbarui HWM atau menguji <code>ActualGuardEquity <= floor</code>. Jika sesudah <code>HistorySelect</code> sinkron masih ada selisih saldo <code>Δu != 0</code>: (a) bila jumlah/volume posisi terbuka <b>berkurang</b> sejak snapshot terakhir, evaluasi <code>ActualGuardEquity <= F</code> <b>seketika</b> (jangan tunda likuidasi rugi nyata); (b) hanya bila seluruh posisi terbuka utuh, masuk <code>RECONCILING</code> (<code>BLOCK</code> entry, bekukan ratchet) selama jendela sinkronisasi ketat terbatas (<code>T_sync_max</code>), lalu fail-closed terhadap <code>F</code> terverifikasi terakhir (<code>MDR-42</code> <code>01.5</code>).
3. <b><code>AG-FG03-01</code></b><b> (</b><b><code>03-A1</code></b><b> + </b><b><code>AG-INT-01</code></b><b> · </b><b><code>CRITICAL</code></b><b> · Ref: </b><b><code>Grill 03</code></b><b> </b><b><code>03.2/03.4</code></b><b>, </b><b><code>RC-10</code></b><b>, </b><b><code>AD-03</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Kandidat SL pemulihan = <code>tighten(last_verified_sl, active_BE, active_Trail)</code> (dilarang memperlebar SL). Bila <code>Bid <= SL_target</code> (<code>BUY</code>) atau <code>Ask >= SL_target</code> (<code>SELL</code>), wajib <b><code>CLOSE</code></b><b> seketika (</b><b><code>0</code></b><b> retry)</b>. Di dalam <i>StopsLevel wedge</i> (<code>SL_target < Bid < SL_target + StopsLevel</code>), tahan entry dan pantau tiap tick (<code>CLOSE</code> bila menyentuh <code>SL_target</code>, pasang <code>SL_target</code> saat jarak legal terpenuhi, atau <code>CLOSE</code> saat kuota/tenggat pemulihan tanpa SL <code>Q52</code> habis).
4. <b><code>AG-FG03-02</code></b><b> (</b><b><code>03-A2</code></b><b> + </b><b><code>AG-INT-02</code></b><b> · </b><b><code>HIGH</code></b><b> · Ref: </b><b><code>Grill 03</code></b><b> </b><b><code>03.2/03.4</code></b><b>, </b><b><code>Q50.1</code></b><b>, </b><b><code>Q52</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Bila <code>TP == 0</code> dan harga sudah mencapai/melewati <code>TP_target</code>, wajib <code>CLOSE</code> seketika. Bila harga belum mencapai <code>TP_target</code> dan retry <code>Q52</code> habis sementara <code>SL</code> sah, Owner memilih antara <b>Sub-opsi 03.4-Strict</b> (<code>CLOSE</code> sesuai <code>Q50.1</code> mutlak) atau <b>Sub-opsi 03.4-KeepSL</b> (<code>KEEP</code> selama <code>SL</code> sah + pantau virtual <code>TP_target</code> + blokir entry <b>khusus simbol terdampak</b>, bukan blokir seluruh portofolio).
5. <b><code>AG-FG03-03</code></b><b> (</b><b><code>03-A3</code></b><b> + </b><b><code>AG-INT-03</code></b><b> · </b><b><code>CRITICAL</code></b><b> · Ref: </b><b><code>Grill 03</code></b><b> </b><b><code>03.1–03.4</code></b><b>, </b><b><code>Q52</code></b><b>, </b><b><code>OD-02.4</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Gagal membentuk kandidat SL sah saat <code>SL == 0</code> pada sesi pasar simbol terbuka dihitung ke dalam batas retry <code>Q52</code> hingga <code>CLOSE</code> (jangan membakar retry saat sesi pasar simbol tutup). Simpan <code>{position_id, initial_verified_sl, last_verified_sl, be_activated, trail_activated}</code> secara persisten lintas restart agar denominator <code>1R</code> (<code>03.1</code>) dan <code>last_verified_sl</code> tidak hilang di MT5.
6. <b><code>AG-FG04-01</code></b><b> (</b><b><code>04-A1</code></b><b> + </b><b><code>AG-INT-04</code></b><b> · </b><b><code>CRITICAL</code></b><b> · Ref: </b><b><code>Pre-PRD</code></b><b> §2.4, </b><b><code>FIA-G2</code></b><b>, </b><b><code>TC-04</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Pending <code>BROKER</code> berdurasi waktu wajib lulus bit <code>SYMBOL_EXPIRATION_SPECIFIED</code> dan memakai <code>ORDER_TIME_SPECIFIED <= planned_expiry</code> (waktu server); bila tidak didukung atau ditolak <code>10014</code>, batalkan/tolak tanpa beralih otomatis ke <code>VIRTUAL</code> atau <code>GTC</code>. Pada <code>LAYERING</code> <code>MARKET FIRST</code>, penolakan <code>10014</code> atas saudara pending hanya menggugurkan saudara tersebut dan melepas reservasinya tanpa melikuidasi posisi <code>MARKET</code> yang telah terisi dan terproteksi.
7. <b><code>AG-FG04-02</code></b><b> (</b><b><code>04-A2</code></b><b> · </b><b><code>MEDIUM</code></b><b> · Ref: </b><b><code>Pre-PRD</code></b><b> §2.4, </b><b><code>RC-10</code></b><b>, </b><b><code>RC-15</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> Nilai terukur <code><=</code> ambang maksimum → <code>PASS</code>, <code>></code> ambang maksimum → <code>BLOCK</code> untuk spread, gap, dan slippage, setelah kedua sisi dinormalisasi ke integer tick/point yang sama.
8. <b><code>AG-FG04-03</code></b><b> (</b><b><code>04-A3</code></b><b> · </b><b><code>HIGH</code></b><b> · Ref: </b><b><code>Pre-PRD</code></b><b> §2.4, </b><b><code>Q44</code></b><b>, </b><b><code>MDR-16</code></b><b>, </b><b><code>TC-02</code></b><b> · Owner Decision: </b><b><code>REQUIRED</code></b><b>):</b>
   - <b>Remediasi Minimal:</b> <code>PAUSE</code> meminta <code>CANCEL</code> seluruh pending entry <code>BROKER</code> dalam mandat EAX (kecuali SL/TP dan pending eksternal di luar mandat), menonaktifkan pending <code>VIRTUAL</code> tanpa hidup kembali saat <code>RESUME</code>, menahan reservasi sampai status <code>BROKER</code> final, dan melindungi late fill.

### 5.2 Dua Aturan Konsistensi Lintas Modul Tambahan AG (Dalam Mandat Aktif)

- <b><code>AG-INT-05</code></b><b> (</b><b><code>MEDIUM</code></b><b> · </b><b><code>VERIFIED</code></b><b> · Ref: </b><b><code>MDR-20261231-23</code></b><b> </b><b><code>02.2</code></b><b>, </b><b><code>DLCA-05.2.4</code></b><b>, </b><b><code>TC-01/02</code></b><b> · Status: </b><b><code>INTERNAL RULE WITHIN EXISTING MANDATE</code></b><b>):</b><br />Setiap reload profil sah pada siklus aktif (<code>MDR-23</code> <code>02.2</code>) yang menaikkan <code>ActiveFloor</code> atau memperketat <code>BasketSL</code> tanpa memicu <code>CLOSING</code> wajib langsung memicu validasi ulang seluruh pending entry aktif dalam mandat terhadap floor/batas baru sesuai <code>DLCA-05.2.4</code> dan pembatalan berprioritas <code>TC-02</code>.
- <b><code>AG-INT-06</code></b><b> (</b><b><code>MEDIUM</code></b><b> · </b><b><code>VERIFIED</code></b><b> · Ref: </b><b><code>Konsolidasi</code></b><b> §1 </b><b><code>D01</code></b><b>, </b><b><code>FH-A</code></b><b>, </b><b><code>RC-05</code></b><b> · Status: </b><b><code>INTERNAL RULE WITHIN EXISTING MANDATE</code></b><b>):</b><br />Wajib periksa <code>AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_HEDGING</code> secara fail-closed saat startup, reload, dan pergantian akun; akun <code>NETTING</code> atau <code>EXCHANGE</code> wajib ditolak (<code>DISARMED / HALT</code>) karena merusak isolasi tiket posisi <code>LAYERING</code>, <code>PYRAMIDING >= BE</code>, satuan <code>1R</code> individual, dan pemisahan <code>EAX_ONLY</code>.

## 6. Kesimpulan Kesiapan Pre-PRD

- <b>Verdict Desain Saat Ini:</b> <b><code>DESIGN CONDITIONAL / PRE-PRD HOLD</code></b> — <code>Final Grill 01</code> dan <code>02</code> telah tuntas (<code>MDR-22</code>, <code>MDR-23</code>), namun PRD belum boleh dibuka sebelum Owner memutuskan <b>3 paket keputusan tersisa</b>: (1) Amendemen Account Guard <code>AG-CL-G01/G02</code>, (2) <code>Final Grill 03</code> beserta amendemen <code>03-A1..03-A3</code>, dan (3) <code>Final Grill 04</code> beserta amendemen <code>04-A1..04-A3</code>.
</content>
</page>
---

## FH-01 · Final Architecture Hardening CI-01–10 · Multi-Leg Execution & Risk · HOLD

Source: https://app.notion.com/p/445fe767ef7a81ed84aed1f7a3bfded6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81ed84aed1f7a3bfded6 as of 2026-12-30T04:58:53.232Z:
<page url="https://app.notion.com/p/445fe767ef7a81ed84aed1f7a3bfded6">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2" title="FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81fb9243eeef32978673" title="P1 · Konsolidasi 57 temuan menjadi 41 kelompok dan urutan grill · HOLD"/>
<ancestor-3-page url="https://app.notion.com/p/445fe767ef7a819492f5cd4c07dab9c1" title="02 · Arsip audit P1 dan Q58"/>
<ancestor-4-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-5-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-6-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FH-01 · Final Architecture Hardening CI-01–10 · Multi-Leg Execution & Risk · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-26 · FH-C APPROVED · CI-06 · Smart Cancel</b><br />Ey · “Setuju FH-C opsi C — Smart Cancel sebagai aturan internal tetap tanpa parameter tambahan.”<br />MANAGED ONLY. CLOSE ALL dan CLOSE SYMBOL menutup posisi serta membatalkan pending sesuai cakupan. Tunggu episode sinyal baru dalam cakupan tersebut meski RECONFIRM aktif. CLOSE PROFIT dan CLOSE LOSS hanya menutup posisi managed yang dipilih sesuai hasil dan membatalkan sisa pending entry dengan opportunity\_id terkait. Pertahankan posisi lain serta pending independen. Re-entry selektif mengikuti OD-Q10 setelah rekonsiliasi. Berlaku untuk VIRTUAL dan BROKER. Pembatalan manual tidak memicu fallback MARKET. EMERGENCY STOP tetap terkunci sampai reset manual. OD-Q12 tetap mengikat. Menggantikan status FH-C OPEN sebelumnya. PRD dan development HOLD · NOT READY / DISARMED.<br /><b>FH-02 · Pemeriksaan konsistensi akhir · MDR-20261230-26</b> · <mention url="https://app.notion.com/p/446fe767ef7a810b9a3dd3cc3cf6fe43">FH-02 · Pemeriksaan konsistensi akhir CI-01–CI-10 · MDR-26 · HOLD</mention><br />FH-A/B/C disetujui. Temuan desain masih terbuka pada CI-01 kompatibilitas model dan Q25, CI-04 urutan fill seri dengan basis berbeda, CI-06 late fill saat cancel selektif. Matriks model lama FH-01 dan FD-01 bersifat historis. Saran FH-02 belum menjadi keputusan pemilik. PRD dan development HOLD.

<b>MDR-20261230-25 · FH-B APPROVED · CI-02 / Q28 · Hybrid Dynamic Risk</b><br />Ey · “Setuju FH-B opsi C — Hybrid Dynamic Risk sebagai aturan internal tetap tanpa parameter tambahan, termasuk FIXED LOT per order.”<br />SINGLE mengikuti sizing efektif. LAYERING membagi satu anggaran risiko per peluang. PYRAMIDING menghitung ulang sisa risiko pada tiap tambahan yang terkonfirmasi sesuai Q25. Untuk RISK\_PERCENT, plafon risiko per order = min(B/L, R/S, batas transaksi). B adalah anggaran peluang sebelum pembagian, L jumlah order yang bisa terisi bersama, R sisa risiko simbol setelah eksposur dan reservasi, S slot bebas. Gunakan snapshot sama, tanpa pembagian ganda. Hitung volume dari risiko ke SL masing-masing dan bulatkan turun. Jangan naikkan ke minimum lot.<br />FIXED LOT berlaku per order. Capital Feasibility menampilkan total volume dan risiko gabungan sebelum submit. Contoh 3 × 0,01 lot = 0,03 lot. Tolak rencana utuh sebelum submit jika slot tidak cukup, volume tidak layak atau batas gabungan gagal. Reservasi dipertahankan selama masih mungkin terisi, tanpa hitung ganda. Seluruh batas risiko dan proteksi tetap berlaku. Menggantikan status FH-B OPEN sebelumnya. PRD dan development HOLD · NOT READY / DISARMED.<br /><b>FH-C OPEN · CI-06 · Usulan cakupan penutupan manual</b><br />OD-Q12 tetap MANAGED ONLY. CLOSE ALL sudah menunggu sinyal baru. Usulan memperlakukan CLOSE SYMBOL dengan aturan yang sama pada simbol terkait, walau RECONFIRM aktif. Untuk CLOSE PROFIT/LOSS, usulan membatalkan hanya pending entry yang terhubung dengan opportunity\_id posisi terpilih, termasuk virtual dan broker. Jangan memicu fallback dari pembatalan manual. Pertahankan posisi yang tidak dipilih dan peluang lain. Re-entry selektif mengikuti OD-Q10 setelah rekonsiliasi. Emergency Stop tetap memerlukan reset manual. Menunggu persetujuan, tanpa parameter baru.

<b>MDR-20261230-24 · FH-A APPROVED · Amendemen OD-Q7.1</b><br />Ey · “Setuju FH-A — SINGLE default MARKET, LAYERING dan PYRAMIDING. Hapus MULTI\_LEG, tetap 7 EntryMode configurable global, per cluster dan per simbol.”<br />Tiga model entry berlaku. SINGLE membuka satu posisi, LAYERING membagi satu rencana dan PYRAMIDING menambah posisi searah yang sudah untung dan terlindungi sesuai Q25. Default SINGLE dengan MARKET dan satu posisi per simbol. MULTI\_LEG dihapus dari pilihan. Tujuh EntryMode tetap MARKET, LIMIT, STOP, MARKET\_LIMIT, MARKET\_STOP, LIMIT\_STOP dan ALL. ALL untuk batch riset tetap tiga simulasi independen. Kombinasi operasional diuji tersendiri.<br />Setiap order yang dapat terisi tetap memerlukan reservasi, identitas dan rekonsiliasi. Tidak ada pengecualian baru terhadap Q25 atau batas risiko. Edge belum terbukti. PRD dan development HOLD · NOT READY / DISARMED.<br /><b>FH-B OPEN · Usulan alokasi risiko</b><br />Untuk RISK\_PERCENT gunakan satu anggaran per peluang. Batas per order = min(anggaran peluang / jumlah order yang bisa terisi bersama, sisa risiko simbol / slot bebas, batas transaksi). Hitung kedua pembagian dari snapshot awal yang sama. Untuk FIXED usulkan lot eksplisit per order dengan pratinjau total dan validasi risiko gabungan. Tolak rencana sebelum submit bila slot, lot minimum atau batas gabungan gagal. PYRAMIDING menghitung ulang sisa risiko saat ada konfirmasi baru. Tidak ada parameter tambahan. Menunggu pemilik.

30 Desember 2026 WIB · <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> · <mention url="https://app.notion.com/p/445fe767ef7a818fa54bc2cee82690e2">FD-01 · Final Decision Consolidation & Architecture Consistency Check · HOLD</mention><br />DESIGN REVIEW · PRD dan development HOLD · NOT READY / DISARMED. Tidak ada amendemen MDR. Semua resolusi baru PROPOSED. Pengujian hanya model abstrak, bukan bukti MT5.

## 1. Kontrak Multi-Leg · CI-01/02

Tujuan · satu kesempatan, satu anggaran, maksimal satu leg asli per metode terpilih. Default MARKET/SINGLE/1 dan batas profil tetap berlaku. Satu mesin untuk SINGLE dan kombinasi. Tidak ada parameter tambahan.

- PIN memasok arah dan asal episode. Decision membentuk opportunity\_id stabil per akun, profil, simbol, arah, episode dan kesempatan re-entry sah. Jangan buat ID baru setiap tick, restart atau perubahan spread. Identitas leg = kesempatan + metode. Percobaan submit dan deal broker memiliki ID terpisah. Satu fallback tetap di kesempatan asal.
- Risk menghitung kelayakan bersama sebelum submit pertama. Bekukan rencana leg dan batas uang, bukan izin trading. Simpan rencana dan reservasi sebelum efek eksternal. Verifikasi ulang pada pemicu dan sebelum submit. Pending BROKER di luar kendali lokal dapat terisi selama cancel. Selalu anggarkan skenario tersebut.
- Execution mengunci kesempatan sebelum submit. Fill positif pertama mengonsumsi sinyal untuk mencegah rencana kedua. Partial fill menutup hak tambah volume leg itu, membatalkan hanya sisa leg tersebut dan mempertahankan reservasi sampai final. Deal duplikat tidak menambah volume. Late fill nyata tetap dicatat dan dilindungi. Jangan kirim order pengganti untuk mengejar kekurangan.
- Usulan FH-A · MULTI\_LEG mempertahankan leg saudara yang sudah dianggarkan hanya jika sinyal, izin, Q25, proteksi dan cap tetap sah. Veto bersama membatalkan seluruh sisa. Kegagalan satu leg setelah submit tidak membatalkan fill sah secara otomatis. Saat proteksi belum terverifikasi, tahan tambahan dan kelola risiko dahulu. Jangan membuka ulang leg yang batal.
- FIRST\_TRIGGER · hanya satu kandidat menang. Untuk VIRTUAL, pilih satu secara deterministik dan kunci sebelum submit. Jika dua trigger terjadi pada observasi sama tanpa urutan tepercaya, usulan batal kesempatan dan jurnal konflik. Untuk BROKER, jangan mengasumsikan OCO atomik. Jika satu fill wajib dijamin, jangan terima profil yang hanya mengandalkan cancel sesudah fill. Reservasi ganda membatasi dampak, tidak menjamin eksklusivitas.
- Protection mengendalikan tiap fragmen fisik sejak fill. Reconciliation menggabungkan posisi, deal, sisa order, intent dan kewajiban close. Kesempatan selesai hanya sesudah seluruh leg final dan tidak ada request ambigu. Siklus basket boleh tetap berjalan bersama posisi terbuka. Jangan samakan dua lifecycle ini.

### Batas risiko dan slot

Gunakan satu snapshot per keputusan. B = batas risiko kesempatan sebelum alokasi leg, diturunkan sekali dari sizing yang berlaku. R = sisa risiko simbol sesudah eksposur dan reservasi. S = slot bebas sebelum rencana. L = jumlah leg yang dapat terisi bersamaan. Untuk MULTI\_LEG perlu S ≥ L. Jika S atau R nol, tolak. Cap transaksi, cluster, portofolio, margin, guard dan basket tetap diperiksa bersama.

- Usulan FH-B untuk RISK\_PERCENT · plafon per leg = min(B/L, R/S, batas per transaksi). B tidak boleh diambil dari nilai yang sudah dibagi per slot lalu dibagi kembali. Volume dibulatkan turun menggunakan risiko harga dan SL leg masing-masing. Jangan memperbesar leg lain dari selisih pembulatan. Jika total melampaui cap lain atau ada leg minimum tidak layak sebelum submit, tolak rencana utuh dan laporkan alasan. Sesudah submit, batalkan tambahan yang tak lagi layak, rekonsiliasi yang terisi.
- Contoh B=60, R=120, S=L=3 memberi 20 per leg. B=120, R=60, S=3, L=2 memberi 20 per leg. Sisa tersedia untuk kesempatan lain sesuai cap. Hindari menghitung reservasi rencana sendiri dua kali saat memeriksa pemicu.
- FIXED tetap menguji volume eksplisit tanpa pecah atau naik otomatis. Jika profil tidak menjelaskan apakah nominal lot berlaku per leg atau total kesempatan, jangan menggandakan lot. Usulan FH-B · lot yang diminta per leg harus eksplisit pada pratinjau total dan lulus anggaran gabungan. Jika tidak ada batas kesempatan yang dapat diturunkan dari profil, blokir kombinasi tersebut sampai makna dikunci.
- Setelah fill, ganti porsi reservasi terkait dengan Effective Risk aktual. Contoh uang ekuivalen linear 20 menjadi 8 terisi + 12 belum pasti, ditambah 40 saudara. Jika risiko aktual menjadi 11, total 63. Tandai defisit 3, blokir tambahan, batalkan sisa yang menambah risiko dan rekonsiliasi. Jangan menghapus defisit dengan membatasi angka laporan. BE tetap memakai slot. Sisa berpotensi membuat posisi baru harus ikut dicadangkan.
- Invariant volume per order · volume diminta = volume deal unik terisi + sisa belum final + volume tidak terisi final. Jangan menambah sisa batal ke sisa working secara bersamaan. Koreksi broker harus direkonsiliasi, bukan diabaikan sebagai duplikat.

### Matriks kompatibilitas usulan dari 21 pasangan FD-01

- 3 metode tunggal × SINGLE sah. Enam pasangan metode tunggal dengan kebijakan tambahan redundan, tampilkan SINGLE saja untuk pilihan baru.
- 4 kombinasi × SINGLE tidak memiliki pemilih leg. Tolak tanpa konversi senyap.
- 4 kombinasi × MULTI\_LEG perlu 2 atau 3 slot dan seluruh pemeriksaan bersama. Default 1 menolak.
- LIMIT\_STOP × FIRST\_TRIGGER memerlukan eksklusivitas. Tiga kombinasi FIRST\_TRIGGER dengan MARKET akan cenderung langsung memilih MARKET. Tampilkan konsekuensi ini. Jangan menciptakan strategi penundaan baru.
- Konflik material Q25 · setelah MARKET BUY, BUY LIMIT lebih rendah dapat menambah posisi rugi tanpa sinyal baru. Rencana bersama tidak memberi pengecualian otomatis. Bila Q25 memerlukan kondisi yang belum terbukti saat fill berikutnya, jangan pre-place order broker yang tak dapat menegakkannya. Usulan aman: terapkan Q25 juga pada leg saudara, gunakan trigger virtual bila diperlukan atau tolak profil yang tidak kompatibel. Jangan mengganti BROKER ke VIRTUAL secara diam-diam.

## 2. Interaksi lain dan kriteria penerimaan

### CI-03 · Emergency Stop dan recovery

Latch darurat bertahan lintas restart. Blokir pembukaan sebelum pembatalan. Hanya kelola managed terverifikasi. Fill tiba terlambat saat latch aktif → lindungi, jadwalkan close sesuai hak, rekonsiliasi ulang. Pasar tutup bukan selesai. Reset manual tidak menghapus outstanding close dan tidak menaikkan kewenangan. Lulus bila restart, klik ganda atau AUTO\_RESUME tidak membuka posisi baru. Akun berbeda tetap DISARMED.

### CI-04 · Basis siklus

Gunakan snapshot per percobaan sesuai OD-Q4. Komit satu kali mengikuti kronologi eksekusi positif yang terbukti. Jika waktu seri dan nilai snapshot identik, angka basis tidak ambigu, tetapi identitas tetap direkonsiliasi. Jika nilai berbeda dan urutan tidak terbukti, PROTECTION sampai ada bukti. Hanya kehilangan permanen atas bukti wajib memicu OD-Q6. Uji A=950, B=920 dan urutan laporan terbalik. Jangan memilih dengan nomor tiket tanpa bukti kronologi.

### CI-05 · Retry, veto dan fallback

Sebelum submit normal, spread pulih dapat segera diproses dalam OD-Q3. Setelah pending aktif, veto memicu cancel OD-Q9. Tidak ada retry normal yang menghidupkan order lama. Default CANCEL. Fallback MARKET hanya sekali untuk kesempatan yang seluruh leg relevannya expiry alami final, tanpa fill sama sekali, tanpa intent ambigu, tanpa veto, sinyal valid dan semua gate lolos. Leg saudara sudah terisi berarti fallback dilarang. Uji expiry dan veto pada cutoff sama, veto menang.

### CI-06 · Manual close dan re-entry

Usulan FH-C · CLOSE ALL dan CLOSE SYMBOL membatalkan pending dalam scope dan menunggu episode baru meski RECONFIRM aktif. CLOSE PROFIT/LOSS menarget posisi terpilih, usulan batalkan juga sisa entry dari kesempatan yang posisi terpilihnya ditutup agar tak terisi kembali. Jangan sentuh kesempatan lain. Perlu persetujuan karena memperluas cakupan cancel selektif. Jika target material berubah, minta konfirmasi baru. Emergency tetap mempunyai latch terpisah.

### CI-07 · Jam konfirmasi

Gunakan waktu terakhir dari veto dan cooldown yang memang perlu satu bar konfirmasi. Satu bar Directional penuh yang memenuhi kedua syarat cukup. Veto baru mematahkan konfirmasi. Contoh M5, veto berakhir 10.01, cooldown 10.07 → bar 10.10–10.15. Expiry eksklusif 10.15 tidak lolos. Spread saja mengikuti OD-Q3. Jangan menambahkan retry normal ke OD-04.2. Konvensi batas eksklusif masih perlu paritas uji.

### CI-08 · Floor dan arus kas

Satu evaluasi net basket pada cutoff yang sama, biaya sekali. Continuous First Lock 30, Trail 100 → aktif 130. Peak naik 200 → floor 100. Net kembali 100 → CLOSING. Stress 100 dengan buffer nol menolak tambahan. Deposit/payout tidak mengubah basis siklus atau floor basket. Guard internal mengikuti unit, eksternal tetap mengikat. Gunakan unit uang konsisten pada perbandingan batas. Jangan reset streak saat cooldown selesai.

### CI-09 · Riset

ALL batch berarti tiga ledger terpisah dengan sumber peluang bersama. ALL operasional merupakan strategi gabungan yang harus punya trial sendiri. Jangan menjumlah hasil simulasi tunggal. Hitung peluang sebelum cabang, sertakan non-fill, partial dan biaya. Diagnostic tidak diekspor. G7 tertutup.

### CI-10 · PIN dan dashboard

Invalidasi sinyal generasi sebelumnya saat reload. Jangan menghapus ownership, reservasi, floor, latch atau rekam konsumsi. Uji A→B→A dengan generation berbeda, frame lama ditolak. Pending yang kehilangan sumber sah mengikuti OD-Q9. FULL dan HIDDEN harus menghasilkan keputusan sama pada stream identik. Seluruh Permission tanpa Directional memblokir entry. X1 OFF tidak memveto. Proteksi tetap independen.

## 3. Bukti terbatas · enumerasi JavaScript sementara

- CI-01/02 · 600 kasus, 0 deviasi dari model.
- CI-01 partial · 210 kasus, 0 deviasi dari model.
- CI-03/06 · 32 kasus, 0 deviasi dari model.
- CI-04 · 6 kasus, 0 deviasi dari model.
- CI-05 · 128 kasus, 0 deviasi dari model.
- CI-07 · 1200 kasus, 0 deviasi dari model.
- CI-08 · 5 kasus, 0 deviasi dari model.
- CI-10 · 9 kasus, 0 deviasi dari model.
- CI-09 · 6 kasus, 0 deviasi dari model.
- CI-03 replay · 120 kasus, 0 deviasi dari model.<br />Total 2.316 pemeriksaan sintetis pada aturan terisolasi. Ini pemeriksaan aritmetika dan tabel keputusan usulan. Tidak menguji EA. Ruang uji:
- B=\[0,1,5,6,20,60,61,120\], R=\[0,1,20,60,120\], S=0..4, L=1..3. Pembulatan ke bawah satu unit. Jumlah tidak melampaui B/R. Partial 1..20 dan late 0..sisa, satu replay identik, risiko linear. Tidak membuktikan slippage.
- 32 kombinasi latch, managed, otorisasi, flat, pending. 120 permutasi restart, fill, duplikat, laporan cancel, resume dengan latch tersimpan. Periksa tetap terblokir dan satu kewajiban close. Tidak memodelkan kegagalan disk atau reset manual.
- 3 pasangan waktu fill × 2 urutan laporan. 128 kombinasi tujuh syarat fallback. M5 menit selesai 0..29 × expiry 0..39 dibandingkan daftar bar penuh. Lima titik net 129,130,200,140,100.
- Generasi PIN 3×3. Enam urutan simulasi tiga mode, peluang hasil 2 dan 10, LIMIT melewatkan yang pertama, kapasitas satu. Hasil tiap urutan M=2, L=10, S=2.<br />Tidak ada pemeriksaan Git, kode produk, terminal, tester atau broker pada sesi ini. Simulasi tidak menguji race broker, histori sebenarnya, ketahanan persistence atau paritas UI. RV-01–22 tetap NOT VERIFIED.

## 4. Urutan tindak lanjut

Keputusan pemilik hanya bila perilaku berubah: FH-A cakupan konsumsi, partial dan Q25, FH-B alokasi gabungan serta arti FIXED, FH-C batas cancel manual. Belum ada persetujuan default baru. Tunda pembekuan PRD, pengembangan dan trading.

<page url="https://app.notion.com/p/446fe767ef7a810b9a3dd3cc3cf6fe43">
FH-02 · Pemeriksaan konsistensi akhir CI-01–CI-10 · MDR-26 · HOLD
</page>
</content>
</page>