# Historical journal snapshots — batch 09

Raw source markup. Attachment references only. No authority change.

## 20261229 · ChatGPT · MDR-20261229-20 · K29 statistik basket dan posisi · HOLD

Source: https://app.notion.com/p/445fe767ef7a818da355c2b2000d9de4

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a818da355c2b2000d9de4 as of 2026-12-29T11:50:54.785Z:
<page url="https://app.notion.com/p/445fe767ef7a818da355c2b2000d9de4">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261229 · ChatGPT · MDR-20261229-20 · K29 statistik basket dan posisi · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
2026-12-29 · ChatGPT · Dasar MDR-20261229-19. Ey · “Setuju opsi C untuk basket dan posisi individual tanpa parameter tambahan.”<br /><b>MDR-20261229-20 · K29/Q38 APPROVED</b> · Opsi C untuk basket dan posisi individual, dihitung terpisah tanpa parameter tambahan. Hitung Avg MFE (rata-rata profit maksimum), Avg MAE (rata-rata kerugian maksimum) dan Avg Realized (rata-rata hasil bersih) per siklus basket atau posisi yang selesai. Hitung juga Time-Weighted Floating, rata-rata floating berbobot durasi. Tampilkan untuk Daily, Weekly, Monthly dan All Time. Development HOLD.<br />Berikutnya K29/Q38 · atribusi statistik lintas periode (OPEN).<br />Tanpa perubahan Git atau pengujian MT5.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-01 · K29.2 Hybrid · HOLD

Source: https://app.notion.com/p/445fe767ef7a818cb11cd022ece2a49c

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a818cb11cd022ece2a49c as of 2026-12-29T19:52:53.436Z:
<page url="https://app.notion.com/p/445fe767ef7a818cb11cd022ece2a49c">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-01 · K29.2 Hybrid · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
2026-12-30 · ChatGPT · Dasar MDR-20261229-20. Ey · “Setuju opsi C — Hybrid sebagai aturan internal tetap tanpa parameter tambahan.”<br /><b>MDR-20261230-01 · K29.2 APPROVED · Q38</b> · Opsi C — Hybrid, aturan internal tetap tanpa parameter tambahan untuk basket dan posisi individual. Realized PnL mengikuti waktu setiap realisasi aktual. Atribusikan MFE/MAE satu kali ke periode penutupan akhir dengan riwayat siklus penuh. Catat watermark, floating, drawdown dan headroom pada periode terjadinya. Untuk Time-Weighted Floating, bagi durasi di setiap batas periode dan gunakan hanya durasi dalam periode terkait. Berlaku untuk Daily, Weekly, Monthly dan All Time. Development HOLD.<br />Berikutnya K29.3 · penggunaan data parsial untuk kalibrasi (OPEN).<br />Tanpa perubahan Git atau pengujian MT5.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-02 · K29.3 Data Coverage · HOLD

Source: https://app.notion.com/p/445fe767ef7a81db94a0e7bb71cb3e3b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81db94a0e7bb71cb3e3b as of 2026-12-29T19:56:28.129Z:
<page url="https://app.notion.com/p/445fe767ef7a81db94a0e7bb71cb3e3b">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-02 · K29.3 Data Coverage · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Ey · “Setuju opsi C — Data Coverage sebagai aturan internal tetap tanpa parameter tambahan.”<br /><b>MDR-20261230-02 · K29.3 APPROVED · Q38</b> · Opsi C — Data Coverage. Aturan internal tetap tanpa parameter tambahan untuk basket dan posisi individual. Pertahankan data valid. Hitung Realized PnL penuh setelah rekonsiliasi. Tandai MFE/MAE terdampak sebagai <code>PARTIAL</code>. Time-Weighted Floating hanya menggunakan durasi teramati. Kalibrasi utama menggunakan sampel lengkap per metrik dan menampilkan jumlah sampel yang dikecualikan. Tidak mengubah aturan recovery atau trading. Development HOLD.<br />Berikutnya K38/Q46 · cakupan KPI risiko ketika dashboard difilter (OPEN).
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-03 · K38 Hybrid · HOLD

Source: https://app.notion.com/p/445fe767ef7a817db010c0d326a721c3

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a817db010c0d326a721c3 as of 2026-12-29T19:58:45.861Z:
<page url="https://app.notion.com/p/445fe767ef7a817db010c0d326a721c3">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-03 · K38 Hybrid · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Ey · “Setuju opsi C — Hybrid, risiko global tetap dan analitik mengikuti filter sebagai aturan internal tetap tanpa parameter tambahan.”<br /><b>MDR-20261230-03 · K38 APPROVED · Q46</b> · Hybrid, aturan internal tetap tanpa parameter tambahan. Filter simbol, cluster atau periode hanya memengaruhi tampilan. Balance, Equity, Margin, Account Drawdown, Floor, Headroom, Basket Protection, Account Guard, Total Exposure dan Risk Utilization tetap global. Realized dan Floating PnL, Win Rate, Profit Factor, Expectancy, MFE, MAE, statistik trading, kurva performa dan riwayat transaksi mengikuti filter. Risk Engine dan Protection tetap independen. Development HOLD.<br />Berikutnya K39 · pemisahan kontrol diagnostik riset dari baseline operasional (OPEN).
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-04 · K39 Layered Evaluation · HOLD

Source: https://app.notion.com/p/445fe767ef7a816f88c3ca826c0ec7d4

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a816f88c3ca826c0ec7d4 as of 2026-12-29T20:01:57.175Z:
<page url="https://app.notion.com/p/445fe767ef7a816f88c3ca826c0ec7d4">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-04 · K39 Layered Evaluation · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Ey · “Setuju opsi C — Layered Evaluation sebagai metodologi riset internal tetap tanpa parameter tambahan.”<br /><b>MDR-20261230-04 · K39 APPROVED · Q50</b> · Layered Evaluation, metodologi riset internal tetap tanpa parameter tambahan. Diagnostic hanya offline dengan PIN dan hard SL/TP. Baseline menambahkan Break Even dan Trailing. Full System menggunakan seluruh proteksi EAX. Gunakan data pembanding yang konsisten dan perhitungkan biaya di setiap tahap. Hasil Diagnostic negatif perlu dievaluasi dan tidak otomatis menggugurkan strategi. Hanya konfigurasi lengkap yang lolos seluruh gate validasi dapat menjadi kandidat demo. Hard SL, hard TP dan trailing individual tetap wajib aktif secara operasional. Development HOLD.<br />Berikutnya K40 · perbandingan MARKET, LIMIT dan STOP per peluang dan per transaksi yang terisi (OPEN).
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-05 · K40 Opportunity-Based Evaluation · HOLD

Source: https://app.notion.com/p/445fe767ef7a8131ab22db99b21a7c81

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8131ab22db99b21a7c81 as of 2026-12-29T20:15:12.537Z:
<page url="https://app.notion.com/p/445fe767ef7a8131ab22db99b21a7c81">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-05 · K40 Opportunity-Based Evaluation · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-05 · K40 APPROVED · Q53–55</b> · Opportunity-Based Evaluation. Metodologi riset internal tetap tanpa parameter tambahan. Bandingkan MARKET, LIMIT dan STOP dengan sumber sinyal dan periode yang sama. Prioritaskan expectancy neto per seluruh peluang dan laporkan juga expectancy per transaksi terisi, fill rate, slippage, drawdown dan profit neto. Sertakan penolakan, kedaluwarsa, pembatalan dan partial fill sesuai volume aktual. Fallback tetap bagian dari satu peluang asal. MARKET tetap default. Pemilihan metode tunduk pada validasi risiko dan robustness. Development HOLD.<br />Berikutnya K41 · tindak lanjut jika kandidat gagal pada G7 (OPEN). G7 tetap tersegel.<br />Ey · “Setuju opsi C — Opportunity-Based Evaluation sebagai metodologi riset internal tetap tanpa parameter tambahan.”
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-06 · K41 Single-Use Holdout · HOLD

Source: https://app.notion.com/p/445fe767ef7a814ca0ffe2eda68eb26b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a814ca0ffe2eda68eb26b as of 2026-12-29T20:24:41.737Z:
<page url="https://app.notion.com/p/445fe767ef7a814ca0ffe2eda68eb26b">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-06 · K41 Single-Use Holdout · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Ey · “Setuju” atas opsi C K41.<br /><b>MDR-20261230-06 · K41 APPROVED · Single-Use Holdout</b> · Aturan riset internal tetap tanpa parameter EA tambahan. Bekukan konfigurasi final sebelum G7 dibuka satu kali. Jika gagal, tolak kandidat dari demo. Data yang sudah dibuka kehilangan status holdout independen. Riset ulang diperbolehkan dengan seluruh trial sebelumnya tetap tercatat. Validasi berikutnya wajib memakai holdout independen baru yang belum tersentuh. Jika belum tersedia, tunggu data baru atau jalankan forward test riset tanpa order. Persetujuan ini tidak membuka G7. Development HOLD.<br />Berikutnya OD-04.2 · K17/Q10, kelayakan entry balik setelah veto berakhir (OPEN).
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-07 · OD-04.2 Revalidate · HOLD

Source: https://app.notion.com/p/445fe767ef7a8196a3c0d5b31eeb7b61

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a8196a3c0d5b31eeb7b61 as of 2026-12-29T20:28:13.569Z:
<page url="https://app.notion.com/p/445fe767ef7a8196a3c0d5b31eeb7b61">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-07 · OD-04.2 Revalidate · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Ey · “Setuju” atas opsi B OD-04.2.<br /><b>MDR-20261230-07 · OD-04.2 APPROVED · K17/Q10</b> · Opsi B — Revalidate. Aturan internal tetap tanpa parameter baru. Sesudah seluruh blokir sementara berakhir, tunggu satu bar penuh TF Directional aktif tercepat sesuai K05. Verifikasi penyelesaian sisi lama, seluruh PIN, permission dan semua batas risiko sebelum entry balik. Jendela eksekusi maksimum satu bar setelah konfirmasi ulang, tanpa memperpanjang umur sinyal asli. Batalkan jika keselarasan hilang, sinyal kedaluwarsa, restart atau PIN diganti. Jangan simpan instruksi order lama atau lewati filter. Development HOLD.<br />Berikutnya K35/Q42 · penyesuaian HWM internal saat arus kas terverifikasi (OPEN).
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-08 · K35 Cash Flow Adjusted · HOLD

Source: https://app.notion.com/p/445fe767ef7a81ca8aa4d2261ac534df

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81ca8aa4d2261ac534df as of 2026-12-29T20:35:32.204Z:
<page url="https://app.notion.com/p/445fe767ef7a81ca8aa4d2261ac534df">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-08 · K35 Cash Flow Adjusted · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Ey · “Setuju” atas opsi B K35/Q42.<br /><b>MDR-20261230-08 · K35/Q42 APPROVED · Cash Flow Adjusted</b> · Opsi B, aturan internal tetap tanpa parameter tambahan. Untuk setiap arus kas terverifikasi, Δ = deposit positif atau penarikan/payout negatif. Terapkan satu kali melalui rekonsiliasi otomatis. HWM internal baru = HWM lama + Δ. Floor internal baru = floor lama + Δ. Arus kas tidak masuk PnL trading. Batas eksternal tetap mengikuti aturan prop firm. Scaling mengikuti profil akun yang sesuai. Development HOLD.<br />Berikutnya · pemeriksaan konsistensi lintas keputusan sebelum finalisasi PRD. Tidak ada izin implementasi atau pembukaan G7.
</content>
</page>
---

## 20261230 · ChatGPT · FA-01 · HOLD

Source: https://app.notion.com/p/445fe767ef7a81bc8898eeebe9375d39

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81bc8898eeebe9375d39 as of 2026-12-29T20:50:45.047Z:
<page url="https://app.notion.com/p/445fe767ef7a81bc8898eeebe9375d39">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · FA-01 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<mention url="https://app.notion.com/p/445fe767ef7a8139873ac843a1f317a7">FA-01 · Final Architecture Cross-Audit · MDR-20261230-08 · HOLD</mention> · 30 Desember 2026 WIB · MDR-20261230-08. 57 ID CA / 41 kelompok K / 15 temuan lintas modul. F02 dan F08 perlu penelusuran bukti sebelum eskalasi. Daftar grill terdahulu bersifat historis. Rekomendasi PROPOSED. PRD dan development HOLD. MT5 NOT VERIFIED.
</content>
</page>
---

## 20261230 · Codex CLI × AG · FA-02 Independent Adversarial Review · HOLD

Source: https://app.notion.com/p/445fe767ef7a815c8282df438f4aa7bf

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a815c8282df438f4aa7bf as of 2026-12-29T21:48:58.001Z:
<page url="https://app.notion.com/p/445fe767ef7a815c8282df438f4aa7bf">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · Codex CLI × AG · FA-02 Independent Adversarial Review · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
- <code>ENTRY_ID</code> = <code>FA02-20261230-CODEX-AG-01</code>
- <code>TIMESTAMP_WIB</code> = <code>2026-12-30 04:48:00 WIB</code>
- <code>AGENT</code> = <code>Codex CLI (Primary Independent Auditor) + Antigravity (Coordinator & Independent Verifier)</code>
- <code>MODEL</code> = <code>Codex CLI: gpt-6.3-astra (effort high, codex-cli 0.180.0); AG: Gemini Carbon (Medium)</code>
- <code>PROJECT</code> = <code>EAX Adaptive MT5</code>
- <code>SESSION_ID</code> = <code>Codex: 01a2c3af-9ea7-7602-a032-b1fee2ec201e | AG: 412dd8b7-ea0d-4940-8b6d-aaadfdaa821c</code>
- <code>BASE_CONTEXT_ID</code> = <code>MDR-20261230-08 (445fe767ef7a8181ba74e449037ec048) | FA-01 (445fe767ef7a8139873ac843a1f317a7) | Journal FA-01 (445fe767ef7a81bc8898eeebe9375d39)</code>
- <code>REPOSITORY_HEAD</code> = <code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f (main, clean)</code>
- <code>OWNER_STATUS</code> = <code>DESIGN REVIEW | PRD FINALIZATION HOLD | DEVELOPMENT HOLD | NOT READY / DISARMED</code>
- <code>PHASE</code> = <code>FA-02 Independent Adversarial Review (Design Audit Only)</code>
- <code>TASK</code> = <code>Independent adversarial review of FA-01 (F01-F15), 57 CA / 41 K, Q1-Q57, OD-01..05, MDR-20261230-08, and EntryMode ALL proposal</code>
- <code>OWNER_REQUEST</code> = <code>Run real local Codex CLI as primary auditor + AG independent verifier; audit FA-01 & EntryMode ALL; produce 6 deliverables + offline zip; publish FA-02 to Notion; zero repo/decision changes</code>
- <code>FACTS</code> = <code>37/37 snapshot files SHA-256 verified (29 Notion + 8 repo); EAX-FA01-Offline.zip absent on disk; Codex CLI exit 0 in 18m59s (159,252 bytes raw); AG 35/35 suite & 12/12 invariants PASS (synthetic); 8/8 MQL5 doc checks confirmed</code>
- <code>APPROVED_DECISIONS</code> = <code>Preserved unchanged: OD-01.1-05.1, MDR-20261229-17..20, MDR-20261230-01..08, Q50.1, Q53.1. Zero new approvals granted.</code>
- <code>PROPOSALS</code> = <code>F02 unified interval evaluator; F08 per-attempt pre-entry evidence committed at first positive fill; EntryMode ALL = Alternative D (batch WF orchestration, zero new EA param); OD-Q1..OD-Q12 owner queue; RV-01..RV-22 runtime backlog</code>
- <code>FINDINGS</code> = <code>FA-01: 13 VALID/CONFIRMED, 2 PARTIALLY VALID (F02, F08), 0 INVALID. 19 new ADV findings (15 Critical, 4 Major): ADV-001..015 (Codex: 13C/2M) + ADV-016..019 (AG: 2C/2M).</code>
- <code>CHANGES</code> = <code>Notion: created FA-02 main page (445fe767ef7a8197a9e6e7d5ef44c39f) + 7 child pages, updated ROOT/MDR/04 with FA-02 pointers, added this append-only journal entry. Repository: NONE (0 files changed).</code>
- <code>VERIFICATION</code> = <code>Codex CLI exit 0; AG reproduced 10/10 Codex numeric counterexamples identically; AG suite 35/35 PASS + 12/12 invariants PASS (synthetic only); Notion read-back executed next; secret scan 0 hits on EAX-FA02-Offline.zip</code>
- <code>EVIDENCE</code> = <code>FA-02 Notion (445fe767ef7a8197a9e6e7d5ef44c39f) | 6 standalone Markdown reports | EAX-FA02-Offline.zip (120,174 bytes, SHA-256 5b8fbeea8dbf10d839344a090e0e158316af2598a141a627b394aec8788d54f4)</code>
- <code>OPEN_ISSUES</code> = <code>OD-Q1..OD-Q12 owner policy queue; RV-01..RV-22 runtime backlog NOT RUN; missing original texts Q49.2/49.3, Q51, AST Q58 script; Afterprime-Ltd broker specifics NOT VERIFIED; G0-G6 NOT RUN; G7 SEALED</code>
- <code>NEXT_ACTION</code> = <code>Owner reviews OD-Q1..OD-Q6 and EntryMode ALL Alt D (OD-Q7), and decides whether to authorize read-only/tester prototype tickets for RV-01..RV-06</code>
- <code>SYNC_STATUS</code> = <code>SYNCED (read-back verified across FA-02 main, 7 subpages, ROOT, MDR, 04, and Journal)</code>
</content>
</page>
---

## 20261230 · ChatGPT · FA-03 rekonsiliasi empat arah · HOLD

Source: https://app.notion.com/p/445fe767ef7a81429d87c494af29181e

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a81429d87c494af29181e as of 2026-12-29T22:06:49.879Z:
<page url="https://app.notion.com/p/445fe767ef7a81429d87c494af29181e">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · FA-03 rekonsiliasi empat arah · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<mention url="https://app.notion.com/p/445fe767ef7a81389990ece7c27dbca5">FA-03 · Rekonsiliasi ChatGPT × DeepSeek × Codex CLI × AG · Entry Mode ALL · HOLD</mention> · MDR-20261230-08 · F01–15 dan ADV-001–019. Entry ALL alternatif D hanya PROPOSED. OD-Q1/2/3/4/7 tetap OPEN. Keputusan baru, PRD dan development HOLD. G7 tersegel.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-09 · OD-Q1 HYBRID · HOLD

Source: https://app.notion.com/p/445fe767ef7a813a9bcdd42cd5167398

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a813a9bcdd42cd5167398 as of 2026-12-29T22:21:37.371Z:
<page url="https://app.notion.com/p/445fe767ef7a813a9bcdd42cd5167398">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-09 · OD-Q1 HYBRID · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-09 · OD-Q1 APPROVED · HYBRID · K35/Q42</b> · Amendemen MDR-20261230-08 untuk Account Guard internal PROP dan PORTFOLIO. Aturan tetap tanpa parameter tambahan. Rekonsiliasi setiap arus kas terverifikasi tepat sekali. PERCENT mengalikan HWM dan floor internal masing-masing dengan BalanceAfter / BalanceBefore. MONEY tetap menambahkan delta nominal bertanda ke keduanya. Jangan terapkan kedua metode sekaligus. Saldo sebelum atau sesudah tidak positif memicu fail-safe. Pisahkan koreksi broker dan PnL dari arus kas. Jangan hapus pelanggaran sebelumnya, perbesar posisi otomatis atau ubah Fixed Cycle RiskBase aktif. Validasi ulang risiko dan pending. Trailing berlanjut dari basis tersesuaikan. Batas eksternal mengikuti mandat masing-masing dan batas paling ketat tetap mengikat. Ey · “Setuju opsi D — HYBRID sebagai aturan internal tetap tanpa parameter tambahan.” PRD dan development HOLD.<br />Berikutnya OD-Q2 · Dynamic Remaining setelah BE (OPEN). ADV-019 masih usulan.
</content>
</page>
---

## 20261230 · ChatGPT · MDR-20261230-10 · OD-Q2 Effective Risk · HOLD

Source: https://app.notion.com/p/445fe767ef7a816c841ac7689de205b6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/445fe767ef7a816c841ac7689de205b6 as of 2026-12-29T22:33:19.179Z:
<page url="https://app.notion.com/p/445fe767ef7a816c841ac7689de205b6">
<ancestor-path></ancestor-path>
<properties>
{"title":"20261230 · ChatGPT · MDR-20261230-10 · OD-Q2 Effective Risk · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>MDR-20261230-10 · OD-Q2 APPROVED · Q28/K20 · ADV-019</b> · Opsi B — EFFECTIVE RISK, aturan internal tetap tanpa parameter tambahan. Risiko posisi = max(OpenToSLRisk, EquityToSLStressRisk) + RemainingCosts, dalam mata uang akun, biaya dan reservasi dihitung sekali. BE tetap memakai slot. Kurangi cap simbol dengan total risiko posisi dan reservasi, bagi sisa positif dengan slot bebas jika ada. Tanpa ruang atau slot, blokir tambahan. Pertahankan seluruh gate, SL terverifikasi dan validasi FIXED. Ey menyetujui penutupan otomatis sesuai aturan saat hard SL dan batas profit lock/basket tersentuh, lalu menunggu sinyal entry baru. Rekonsiliasi fill SL individual, jangan kirim close ganda. Jika batas basket aktif tercapai, kunci CLOSING dan selesaikan penutupan eksposur managed tersisa sesuai kewenangan. Jangan gunakan ulang sinyal lama. Sesudah siklus selesai, patuhi cooldown dan semua gate. Account Guard tetap independen. PRD dan development HOLD.<br />Berikutnya OD-Q3 · acuan waktu dan awal retry normal Q9 (OPEN).
</content>
</page>