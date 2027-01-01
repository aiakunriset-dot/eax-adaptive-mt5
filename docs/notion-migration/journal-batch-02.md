# Historical journal snapshots — batch 02

Raw source markup. Attachment references only. No authority change.

## 20261231 · AG × Codex CLI × Claude · Interim Cross-Audit & GPT Return Handover · MDR-20261231-23 · HOLD

Source: https://app.notion.com/p/447fe767ef7a8135aaefffc9fde24233

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a8135aaefffc9fde24233 as of 2026-12-31T09:29:08.333Z:
<page url="https://app.notion.com/p/447fe767ef7a8135aaefffc9fde24233">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · AG × Codex CLI × Claude · Interim Cross-Audit & GPT Return Handover · MDR-20261231-23 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
## Journal Data Contract (Append-Only Child Page under <code>01</code>)

- <b><code>ENTRY_ID</code></b><b>:</b> <code>JRN-20261231-AG-INTERIM-MDR23-01</code>
- <b><code>TIMESTAMP_WIB</code></b><b>:</b> <code>2026-12-31 16:30 WIB</code>
- <b><code>AGENT</code></b><b>:</b> <code>Antigravity (Interim Workflow Orchestrator, Repository Custodian & Independent Technical Verifier)</code>
- <b><code>MODEL</code></b><b>:</b> <code>Antigravity Orchestrator + codex-cli 0.180.0 (BLOCKED: workspace out of credits)</code>
- <b><code>PROJECT</code></b><b>:</b> <code>EAX Adaptive MT5 (Full System Redesign)</code>
- <b><code>SESSION_ID</code></b><b>:</b> <code>412dd8b7-ea0d-4940-8b6d-aaadfdaa821c</code>
- <b><code>BASE_CONTEXT_ID</code></b><b>:</b> <code>MDR-20261231-23</code> · <mention url="https://app.notion.com/p/447fe767ef7a818f805bdc190f109d91">20261231 · ChatGPT · MDR-20261231-23 · Final Grill 02 A APPROVED · Grill 03 Proteksi Individual OPEN · HOLD</mention> · <mention url="https://app.notion.com/p/447fe767ef7a8140bb77f38b89a3b88b">20261231 · Claude · Interim Checkpoint & GPT RETURN HANDOVER · MDR-20261231-23 · HOLD</mention>
- <b><code>REPOSITORY_HEAD</code></b><b>:</b> <code>9bf63424452956b533fb532859a64ad878339629</code> (<code>branch: t/dukascopy-m1-pipeline</code>, <code>4</code> commit lokal di atas <code>main</code> / <code>origin/main</code> <code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>, working tree clean)
- <b><code>OWNER_STATUS</code></b><b>:</b> <code>PRD: HOLD | Development: HOLD | EA implementation: HOLD | Production: NOT READY | Trading: DISARMED | G7: SEALED</code>
- <b><code>PHASE</code></b><b>:</b> <code>Pre-PRD Final Grill & Interim Cross-Audit (MDR-20261231-23)</code>
- <b><code>TASK</code></b><b>:</b> <code>Eksekusi AG & Codex Interim Execution Directive: verifikasi workspace/repo, pembekuan snapshot Stage 1 Blind, eksekusi Codex CLI read-only, review independen AG + verifikasi MQL5 + uji sintetis atas CL-G01/CL-G02/Grill 03/Grill 04, rekonsiliasi AG × Claude × Codex CLI, dan publikasi EAX — GPT RETURN HANDOVER</code>
- <b><code>OWNER_REQUEST</code></b><b>:</b> <code>Menjaga kontinuitas audit Pre-PRD & Final Grill bersama Claude dan Codex CLI selama kuota mingguan ChatGPT belum tersedia, menjalankan cross-audit otomatis read-only, melaporkan konflik, memelihara EAX — GPT RETURN HANDOVER, dan mempertahankan seluruh status HOLD.</code>
- <b><code>FACTS</code></b><b>:</b>
  1. <code>MDR</code> terbaru yang disahkan Owner adalah <code>MDR-20261231-23</code> (<code>Final Grill 01 A</code> dan <code>Final Grill 02 A</code> APPROVED; <code>FIA-03</code> CLOSED pada tingkat desain via <code>MDR-20261231-21</code>). <code>Final Grill 03</code> dan <code>Final Grill 04</code> masih <code>OPEN</code>.
  2. Repository lokal <code>C:\EAX\eax-adaptive-mt5</code> bersih (<code>0</code> perubahan uncommitted), berada di branch <code>t/dukascopy-m1-pipeline</code> (<code>9bf6342</code>, 4 commit riset data Dukascopy Python belum di-push di atas <code>main</code> <code>b9b732e</code>), tanpa kode produksi EA (<code>mql5/</code> hanya berisi <code>Scripts/smoke/</code>). Dokumen repo <code>docs/DECISIONS.md</code> dan <code>docs/spec/</code> masih versi pra-redesign (<code>2026-12-27</code>) dan tidak diubah selama <code>HOLD</code>.
  3. Eksekusi langsung <code>codex-cli 0.180.0</code> pada snapshot beku <code>Stage 1 Blind</code> (<code>thread_id: 01a2cb64-3feb-7580-a6a6-8270f3d93ceb</code>) berhenti dengan <code>exit_code: 1</code> dan pesan server <code>"Your workspace is out of credits. Add credits to continue."</code> karena <code>codex login status</code> memakai <code>Logged in using ChatGPT</code> pada workspace yang sama. Hasil Codex tidak disimulasikan.
  4. Dokumentasi resmi MQL5 membuktikan <code>ACCOUNT_EQUITY = Balance + Profit + Credit</code>, <code>OnTradeTransaction</code> bersifat antrean asinkron terhadap <code>AccountInfoDouble</code>, server pending expiry saat terminal offline mewajibkan <code>SYMBOL_EXPIRATION_SPECIFIED</code> + <code>ORDER_TIME_SPECIFIED</code>, dan <code>DEAL_SL</code> bernilai <code>0.0</code> pada entry 2-tahap ECN sehingga <code>SL</code> awal tertimpa saat <code>PositionModify</code>.
- <b><code>APPROVED_DECISIONS</code></b><b>:</b> <code>TIDAK ADA keputusan baru sejak MDR-20261231-23 (seluruh keputusan MDR-20261231-23 ke bawah tetap dipertahankan utuh).</code>
- <b><code>PROPOSALS</code></b><b>:</b>
  1. <code>AG-CL-G01</code>: Basis seragam <code>GuardEquity = ACCOUNT_EQUITY - ACCOUNT_CREDIT</code> pada <code>ActualGuardEquity</code> dan <code>EquityStress</code>, serta penskalaan arus kas <code>MDR-42</code> pada jangkar/floor harian <b>internal</b> (tanpa menurunkan batas prop eksternal sepihak).
  2. <code>AG-CL-G02</code>: Tolak rumus <code>min(F, F + Δu)</code>; wajibkan <code>HistorySelect</code> sinkron sebelum ratchet/uji breach saat <code>Balance/Credit</code> berubah, uji <code>ActualGuardEquity <= F</code> seketika bila eksposur terbuka berkurang, dan batasi <code>RECONCILING</code> hanya bila seluruh posisi terbuka utuh.
  3. <code>AG-FG03-01..03</code>: Pengesahan <code>Final Grill 03</code> dengan larangan pelebaran SL pemulihan + <code>CLOSE</code> seketika saat melewati <code>last_verified_sl</code> + <i>StopsLevel wedge</i> (<code>03-A1</code>), <code>CLOSE</code> saat <code>TP == 0</code> dan harga <code>>= TP_target</code> + pilihan Owner atas <code>03.4-Strict</code> vs <code>03.4-KeepSL</code> berskop simbol (<code>03-A2</code>), penghitungan gagal-bentuk SL di pasar terbuka ke kuota <code>Q52</code>, serta persistensi <code>initial_verified_sl</code> lintas restart (<code>03-A3</code>).
  4. <code>AG-FG04-01..03</code>: Pengesahan <code>Final Grill 04</code> dengan kewajiban <code>SYMBOL_EXPIRATION_SPECIFIED</code> + <code>ORDER_TIME_SPECIFIED <= planned_expiry</code> tanpa fallback diam-diam (<code>04-A1</code>), komparator <code><=</code> ternormalisasi integer tick/point (<code>04-A2</code>), dan pembatalan pending entry EAX saat <code>PAUSE</code> (<code>04-A3</code>).
- <b><code>FINDINGS</code></b><b>:</b>
  - <code>5</code> item Claude dikonfirmasi dengan penguatan MQL5 (<code>03-A1</code>, <code>03-A3</code>, <code>04-A1</code>, <code>04-A2</code>, <code>04-A3</code>), <code>3</code> item diberi verdict <code>PARTIALLY</code> dengan koreksi/pembantahan kritis (<code>CL-G01</code>, <code>CL-G02</code>, <code>03-A2</code>), dan <code>2</code> aturan konsistensi lintas modul baru ditambahkan dalam mandat aktif (<code>AG-INT-05</code> validasi ulang pending pasca-pengetatan <code>MDR-23</code> <code>02.2</code>; <code>AG-INT-06</code> gate fail-closed akun <code>ACCOUNT_MARGIN_MODE_RETAIL_HEDGING</code>).
  - Uji sintetis AG membuktikan rumus <code>min(F, F + Δu)</code> gagal melikuidasi <code>328 / 580</code> skenario rugi trading nyata yang deal-nya terlambat dan perbandingan <code>double</code> mentah <code>(Ask - Bid) <= 30 * _Point</code> gagal pada <code>203 / 1.352</code> (<code>15,01%</code>) harga tepat di batas.
- <b><code>CHANGES</code></b><b>:</b>
  - <b>Repository (</b><b><code>C:\EAX\eax-adaptive-mt5</code></b><b>):</b> <code>NONE</code> (<code>0</code> file diubah).
  - <b>Notion Shared Memory:</b> Membuat subhalaman <mention url="https://app.notion.com/p/447fe767ef7a81d3a32aeb43269113f0">01 — Codex CLI · Forensic Execution Log & Quota Block Report (MDR-20261231-23 · BLOCKED)</mention> dan <mention url="https://app.notion.com/p/447fe767ef7a814493fdc68f176ac739">02 — Antigravity · Independent Cross-Audit, MQL5 Verification & AG × Claude Reconciliation (MDR-20261231-23 · HOLD)</mention>, membuat halaman konsolidasi <code>EAX — GPT RETURN HANDOVER</code> di bawah <code>Handoff 04</code>, memperbarui header <code>Handoff 04</code>, dan menambahkan entri jurnal append-only ini.
- <b><code>VERIFICATION</code></b><b>:</b> <code>PARTIALLY VERIFIED</code> (verifikasi desain, dokumen resmi MQL5, dan <code>2.501</code> skenario uji sintetis selesai <code>VERIFIED</code>; workstream Codex CLI <code>BLOCKED</code> oleh kuota workspace; perilaku runtime MT5/broker <code>NOT VERIFIED</code>).
- <b><code>EVIDENCE</code></b><b>:</b>
  - Subhalaman Codex CLI: <mention url="https://app.notion.com/p/447fe767ef7a81d3a32aeb43269113f0">01 — Codex CLI · Forensic Execution Log & Quota Block Report (MDR-20261231-23 · BLOCKED)</mention>
  - Subhalaman AG: <mention url="https://app.notion.com/p/447fe767ef7a814493fdc68f176ac739">02 — Antigravity · Independent Cross-Audit, MQL5 Verification & AG × Claude Reconciliation (MDR-20261231-23 · HOLD)</mention>
  - Artefak lokal: <code>INTERIM-CROSS-AUDIT-MDR23-AG-CODEX.md</code>, <code>scratch/interim_fg03_04_workspace/sources/MANIFEST.json</code>, <code>scratch/interim_fg03_04_workspace/logs/ag_full_verification_suite.json</code>, <code>scratch/interim_fg03_04_workspace/logs/codex_stage1_events.jsonl</code>.
- <b><code>OPEN_ISSUES</code></b><b>:</b>
  1. Putusan Owner atas <code>AG-CL-G01 & AG-CL-G02</code>, <code>Final Grill 03</code> (<code>03-A1..03-A3</code>), dan <code>Final Grill 04</code> (<code>04-A1..04-A3</code>).
  2. Pemulihan kuota workspace OpenAI/ChatGPT untuk menjalankan ulang <code>run_codex_stage1.py</code> dan rekonsiliasi ChatGPT.
  3. Konfirmasi teks sumber minor <code>Q49.2/Q49.3</code>, <code>Q51</code>, <code>Q40</code> serta divergensi branch lokal <code>t/dukascopy-m1-pipeline</code> vs <code>main</code>.
- <b><code>NEXT_ACTION</code></b><b>:</b> <code>Menunggu keputusan Owner (Ey) atas 3 paket terbuka (Account Guard G01/G02, Final Grill 03, Final Grill 04); seluruh gate PRD, Development, dan EA tetap HOLD.</code>
- <b><code>SYNC_STATUS</code></b><b>:</b> <code>SYNCED</code>
</content>
</page>
---

## FCA-01-CLAUDE — Final Independent Cross-Audit — MDR-20261231-25 — HOLD

Source: https://app.notion.com/p/447fe767ef7a816f8c6bdd8941055032

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a816f8c6bdd8941055032 as of 2026-12-31T11:11:49.842Z:
<page url="https://app.notion.com/p/447fe767ef7a816f8c6bdd8941055032">
<ancestor-path></ancestor-path>
<properties>
{"title":"FCA-01-CLAUDE — Final Independent Cross-Audit — MDR-20261231-25 — HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED · Seluruh rekomendasi PROPOSED</b>

31 Desember 2026 WIB · Tidak ada perubahan MDR, Konsolidasi, keputusan pemilik, repo atau konfigurasi.

## 1. Executive Verdict

- <b>Scope:</b> modul A–I, baseline MDR-20261231-25.
- <b>Design freeze eligibility: NO.</b>
- <b>Alasan:</b> 4 temuan P0 dan 9 P1 membuat dua implementasi yang patuh dapat bertindak berbeda (close atau tahan, entry atau tidak). Algoritma trailing/BE belum didefinisikan.
- <b>Yang sudah kuat:</b> pemisahan izin entry dan kewajiban close; tiga uji risiko terpisah (cap, NetStress, EquityStress); reservasi sampai final; register keputusan tunggal; CLOSE mendahului MODIFY.
- <b>Keterbatasan:</b> tidak ada uji MT5/broker; bagian lama MDR terpotong saat dibaca.
- <b>Independensi:</b> laporan FCA-01 ChatGPT tidak dibuka. Claude penulis FIA-02-C, FIA-03-C dan checkpoint MDR-23, sehingga C01, C03, C04, M02 dan M08 bukan temuan buta; semuanya diuji ulang terhadap teks MDR-25.

## 2. Audit Coverage Matrix

### Source inventory

| Sumber | Cakupan baca | Status |
| --- | --- | --- |
| MDR | Entri 25 sampai 45 dibaca; 41–44 dibaca pada sesi sebelumnya; entri lebih lama lewat Konsolidasi | APPROVED, sebagian |
| Konsolidasi | §1–10 penuh | Turunan; isi tertinggal (D01) |
| Shared Memory root | Penuh | Header masih MDR-23 |
| Final DLCA Cross-Audit | Penuh | HISTORICAL; F01–F05 closed |
| Final DLCA Closure | Penuh | HISTORICAL |
| FIA-03-FC | Penuh | CLOSED desain |
| Readiness Check MDR-21 | Penuh | HISTORICAL; ditindaklanjuti Grill 01–04 |
| Kontrak buffer PIN, data riset, G7 | Tidak tersedia atau tersegel | UNVERIFIED |

### Modul

| Modul | Status desain | Gap |
| --- | --- | --- |
| A Arsitektur | PARTIALLY VERIFIED | D01–D03 |
| B PIN dan sinyal | PARTIALLY VERIFIED | M03; kontrak fisik buffer belum ada |
| C Entry dan eksekusi | BLOCKED | C03, M04, M05 |
| D Risiko | BLOCKED | C02, M06 |
| E Proteksi individual | BLOCKED | C04, M01, M02, M09 |
| F Basket dan akun | BLOCKED | C01, M07, M08, D04 |
| G Kewenangan dan recovery | PARTIALLY VERIFIED | M03 |
| H Dashboard dan parameter | PARTIALLY VERIFIED | D03 |
| I Riset dan edge | NOT VERIFIED | R01 |

### Decision traceability

| Requirement | MDR | Algoritma / parameter | Acceptance criteria | Evidence | Status |
| --- | --- | --- | --- | --- | --- |
| Entry hanya dari PIN sah | 30/54, 30/57, 31/03 | AND Directional, TF1–3, umur \< N | T-B | Teks | PASS desain |
| Satu peluang satu rencana | 30/51, 30/53, 31/04 | opportunity\_id, RECONFIRM | M03 | Teks | Celah restart |
| Sizing tidak melampaui cap | 31/05, 31/14 | min(B/L, R/S, C/L, P/L, T) | risiko ≤ cap | Boundary | PASS desain |
| Penegakan cap aktual | 31/18, 30/45 | REDUCE | C02 | Model | BLOCKED |
| Hard SL/TP | 30/49, 31/24 | ATR, RR, max/min | C04, M02, M09 | Model | BLOCKED |
| Trailing wajib | 31/24 | tidak terdefinisi | M01 | Teks | BLOCKED |
| Basket close | 31/12, 31/17, 31/23 | Net ≤ −SL atau floor; Net ≥ TP | inklusif | Boundary | PASS desain |
| Izin tambah saat basket/akun | 31/06, 31/12 | NetStress, EquityStress | ketat | Boundary | M06 |
| Account Guard | 30/42, 31/22 | equity ≤ floor | C01, M07, M08 | Model | BLOCKED |
| Pending dan PAUSE | 31/25 | expiry absolut | C03, M04, M05 | Model | BLOCKED |
| Scope dan STOP | 31/11, 31/16 | scope saat kejadian | uji MDR-16 | Teks | PASS desain |
| Riset tanpa bias | 30/48, 31/10, 31/20 | episode, T/H, Holm | R01 | Teks | NOT VERIFIED |

## 3. Findings Register

Nomor "31/nn" = MDR-20261231-nn; "30/nn" = MDR-20261230-nn. Kolom Param/Owner: perlu parameter baru / perlu keputusan pemilik.

### FCA-C01 · P0 · Arus kas terhadap anchor harian dan credit

- <b>Ref/bukti:</b> 30/42 01.2 menskalakan "HWM dan floor internal"; anchor harian tidak disebut; 31/22 menutup saat equity ≤ floor; Konsolidasi §5 tidak memuat rumus harian.
- <b>Root cause:</b> transformasi arus kas tidak mencakup seluruh acuan guard.
- <b>Counterexample:</b> anchor 1.000, limit 5% (floor 950), flat, tarik 100. Anchor tetap: 900 ≤ 950, breach. Anchor disesuaikan: floor 855, tidak breach. Credit yang dicabut broker menurunkan equity dengan cara serupa.
- <b>Dampak:</b> close dan blokir tanpa kerugian trading.
- <b>Expected:</b> arus kas murni tidak mengubah status breach.
- <b>Koreksi:</b> transformasi yang sama untuk anchor dan floor harian; guard memakai Equity − Credit. Aturan eksternal yang lebih ketat tetap mengikat.
- <b>AC:</b> contoh tidak breach; rugi 50 tanpa arus kas tetap breach.
- <b>Param:</b> NO · <b>Owner:</b> YES · OWNER\_DECISION\_REQUIRED

### FCA-C02 · P0 · Pemicu REDUCE tidak tertutup

- <b>Ref:</b> 31/18 03.3.1 dan 03.3.3; 30/45 04.1; RiskCapital = min(Balance, Equity).
- <b>Root cause:</b> pemicu menyebut fill dan pengetatan cap, tetapi tidak menyebut cap persen yang menyusut karena modal turun, atau fill eksternal.
- <b>Counterexample 1:</b> RiskCapital 10.000, cap 2% = 200, risiko 200. Tarik 100: cap 198. Tafsir A: REDUCE. Tafsir B: blokir saja.
- <b>Counterexample 2:</b> cap portofolio 200, EAX 150, posisi HP 100. Tafsir A: kurangi EAX 50 ("akibat fill", "posisi EAX yang berkontribusi"). Tafsir B: blokir dan alarm.
- <b>Bukti pembantah:</b> "tidak ada perluasan REDUCE atas eksternal" melindungi posisi eksternal, bukan EAX. Teks condong ke A untuk fill eksternal dan ke B untuk penurunan modal.
- <b>Dampak:</b> kerugian terealisasi dari tindakan yang mungkin tidak dimaksud.
- <b>Koreksi:</b> daftar pemicu tertutup: (1) fill EAX, (2) pengetatan cap lewat profil. Penurunan modal atau fill eksternal: BLOCK dan alarm.
- <b>Risiko koreksi:</b> eksposur dapat tetap di atas cap.
- <b>AC:</b> kedua counterexample tanpa REDUCE (jika koreksi disetujui).
- <b>Param:</b> NO · <b>Owner:</b> YES

### FCA-C03 · P0 · Pending BROKER dapat terisi setelah expiry

- <b>Ref:</b> 31/25 04.1 dan 04.3; FIA-G2.
- <b>Root cause:</b> expiry ditegakkan EA; tidak ada kewajiban expiry di server.
- <b>Counterexample:</b> expiry 10.05, terminal putus 10.04–10.10, harga menyentuh 10.07: fill, lalu diperlakukan sebagai late fill yang dipertahankan.
- <b>Dampak:</b> entry setelah hak berakhir.
- <b>Expected:</b> tidak ada fill setelah expiry rencana.
- <b>Koreksi:</b> pending BROKER membawa SL, TP dan expiry server ≤ expiry rencana dalam order itu sendiri; bila simbol tidak mendukung ORDER\_TIME\_SPECIFIED, tolak tanpa beralih diam-diam. Alternatif lebih sederhana: DEFER BROKER dari V1.
- <b>Platform:</b> dukungan expiry ditentukan per simbol lewat [SYMBOL\_EXPIRATION\_MODE](https://mql5.com/tr/book/automation/symbols/symbols_expiration).
- <b>AC:</b> timeline di atas tidak menghasilkan fill.
- <b>Param:</b> NO · <b>Owner:</b> YES · lalu RUNTIME\_VALIDATION

### FCA-C04 · P0 · SL pemulihan tanpa acuan

- <b>Ref:</b> 31/24 03.1–03.2; AD-03; 30/49 10.2.
- <b>Root cause:</b> setelah SL hilang, himpunan kandidat tidak memuat SL terverifikasi terakhir.
- <b>Counterexample:</b> BUY 100, SL 95 dihapus dari HP, harga 93, jarak ATR 5. Pemulihan dari harga kini memasang 88; rugi rencana 12, bukan 5.
- <b>Bukti pembantah:</b> AD-03 "jangan memperlebar SL" mendukung larangan, tetapi tidak mewajibkan menyimpan acuan. Price movement atau SL hilang juga bukan pemicu REDUCE.
- <b>Koreksi:</b> simpan SL terverifikasi terakhir; pemulihan tidak boleh lebih buruk; bila harga sudah melewatinya, CLOSE. Posisi adopsi tanpa riwayat mengikuti AD-03.
- <b>AC:</b> contoh menghasilkan CLOSE; simetris SELL.
- <b>Param:</b> NO (state) · <b>Owner:</b> NO · TECHNICAL\_CLARIFICATION

### FCA-M01 · P1 · Algoritma trailing dan BE belum ada

- <b>Ref:</b> 31/24 sendiri menyatakan Q51, basis aktivasi, partial dan retry terminal belum tertutup; Konsolidasi §10.1.
- <b>Counterexample:</b> entry 100, harga 110. Trail jarak 1×ATR (ATR 4) memberi SL 106; trail 50% gerak memberi 105. Keduanya tidak dilarang teks.
- <b>Dampak:</b> proteksi wajib tidak dapat diimplementasikan atau diuji secara deterministik.
- <b>Koreksi:</b> satu mode trail V1 dengan input, satuan, harga acuan (Bid BUY, Ask SELL), aktivasi, latch lintas restart, batas retry. Mode lain DEFER.
- <b>AC:</b> test vector harga ke SL untuk BUY dan SELL.
- <b>Param:</b> tidak baru; pakai yang sudah disetujui · <b>Owner:</b> YES

### FCA-M02 · P1 · Posisi dapat tanpa SL tanpa batas

- <b>Ref:</b> 31/24 03.2: CLOSE hanya bila pemulihan "terbukti gagal final".
- <b>Counterexample:</b> SL hilang, ATR tidak sah setelah restart: tidak ada permintaan, retry tidak pernah habis.
- <b>Koreksi:</b> gagal membentuk SL sah dihitung sebagai satu percobaan dalam batas retry yang ada.
- <b>AC:</b> setelah batas tercapai, CLOSE.
- <b>Param:</b> NO · <b>Owner:</b> NO · TECHNICAL\_CLARIFICATION

### FCA-M03 · P1 · Episode yang sudah berakhir dapat hidup lagi setelah restart

- <b>Ref:</b> 30/53 14.3; 30/56 18.3 (tiga kelompok persisten: otorisasi, guard, basket). Konsumsi disebut dipertahankan untuk reload, bukan sebagai isi persistensi.
- <b>Counterexample:</b> STATE BUY, MARKET ditolak final nol fill, restart 30 menit kemudian, STATE masih BUY. Tidak ada jejak deal; entry dapat dikirim lagi.
- <b>Bukti pembantah:</b> "tanpa entry historis saat baseline" bisa mencakup restart, tetapi tidak dinyatakan. Entri lama MDR terpotong, sehingga keyakinan sedang.
- <b>Koreksi paling sederhana:</b> restart membentuk baseline; episode berjalan tidak memberi hak entry baru. Tanpa ledger tambahan.
- <b>Risiko:</b> peluang sah setelah restart terlewat.
- <b>AC:</b> contoh tidak entry; episode baru sesudahnya entry.
- <b>Param:</b> NO · <b>Owner:</b> YES

### FCA-M04 · P1 · VIRTUAL setelah PAUSE → RESUME

- <b>Ref:</b> 31/25 04.4 "nonaktifkan" (VIRTUAL) vs "batalkan" (BROKER); 04.5 "sebelum expiry dan semua gate lulus → ALLOW".
- <b>Counterexample:</b> expiry 10.05, PAUSE 10.01, RESUME 10.02, trigger 10.03: satu implementasi submit, yang lain tidak.
- <b>Koreksi:</b> PAUSE membatalkan final pending VIRTUAL, sama dengan BROKER.
- <b>AC:</b> contoh tidak submit.
- <b>Param:</b> NO · <b>Owner:</b> YES (ratifikasi)

### FCA-M05 · P1 · Gap, toleransi dan deviation VIRTUAL

- <b>Ref:</b> 31/25 04.3; Konsolidasi §4 (harga LIMIT virtual tidak dijamin).
- <b>Root cause:</b> "quote melewati harga rencana" tidak membedakan STOP/LIMIT atau arah merugikan, dan toleransinya tidak ditunjuk.
- <b>Counterexample:</b> BUY LIMIT 100, Ask lompat ke 99,8. Tafsir ketat: NO SUBMIT. Tafsir harga lebih baik: submit.
- <b>Platform:</b> pada Market Execution, field deviation [diabaikan](https://www.mql5.com/en/book/automation/experts/experts_market_buy_sell), sehingga toleransi hanya bisa dicek sebelum kirim.
- <b>Koreksi:</b> STOP: Ask − trigger ≤ toleransi; LIMIT: submit hanya bila Ask ≤ limit dan gate lulus; SELL cermin dengan Bid; akui slippage pascakirim dan evaluasi fill aktual.
- <b>AC:</b> nilai −1, 0, +1 tick di toleransi.
- <b>Param:</b> NO · <b>Owner:</b> NO · TECHNICAL\_CLARIFICATION + RUNTIME\_VALIDATION

### FCA-M06 · P1 · Besaran harga stres tidak didefinisikan

- <b>Ref:</b> 30/44 "SL tertekan", 31/06 "harga keluar stres", OD-Q2.
- <b>Counterexample:</b> floor 150, NetStress tanpa slippage 160 lolos; dengan stres 15 menjadi 145 ditolak.
- <b>Koreksi:</b> nyatakan bahwa stres memakai nilai slippage profil yang sudah ada (satu definisi untuk tiga uji); bila tidak sah, BLOCK.
- <b>AC:</b> validator, Dashboard dan riset memberi angka sama.
- <b>Param:</b> NO jika memakai yang ada · <b>Owner:</b> ratifikasi

### FCA-M07 · P1 · Rumus floor Account Guard per profil belum ada

- <b>Ref:</b> Q39–42; detail Q40 sebagian (§10.1); Readiness §2.1.
- <b>Counterexample:</b> hari dibuka balance 1.000, equity 1.040, limit 5%: anchor balance memberi floor 950, anchor equity 988. Equity 970 tahan atau tutup.
- <b>Koreksi:</b> tetapkan per profil: acuan harian, waktu reset, statis atau trailing, satuan.
- <b>AC:</b> contoh menghasilkan satu keputusan.
- <b>Param:</b> tergantung skema yang ada · <b>Owner:</b> YES

### FCA-M08 · P1 · Urutan arus kas vs uji breach

- <b>Ref:</b> 30/42 01.3 mewajibkan rekonsiliasi sebelum peak/floor diperbarui; 31/22 menguji equity ≤ floor.
- <b>Counterexample:</b> equity 1.000, floor 900, tarik 500; snapshot equity tiba sebelum deal: 500 ≤ 900, CLOSE. Setelah penyesuaian floor 450.
- <b>Bukti pembantah:</b> 31/22 §2 melarang menyimpulkan breach dari data hilang, tetapi tidak menyebut selisih balance belum terjelaskan.
- <b>Koreksi:</b> selama ada selisih Δu: BLOCK, bekukan ratchet, CLOSE hanya bila equity ≤ min(F, F+Δu).
- <b>AC:</b> urutan kedatangan tidak mengubah tindakan.
- <b>Param:</b> NO · <b>Owner:</b> NO · TECHNICAL\_CLARIFICATION + RUNTIME\_VALIDATION

### FCA-M09 · P1 · SL/TP yang dihapus harian oleh mode GTC simbol

- <b>Ref:</b> kewajiban hard SL/TP; tidak ada uji SYMBOL\_ORDER\_GTC\_MODE dalam sumber yang dibaca.
- <b>Bukti platform:</b> MT5 memiliki mode order yang [menghapus SL/TP di akhir hari perdagangan](https://www.mql5.com/en/forum/171718/4155435).
- <b>Counterexample:</b> simbol bermode harian, posisi menginap: SL dan TP hilang saat pergantian hari.
- <b>Koreksi:</b> eligibility simbol menolak mode selain GTC untuk SL/TP.
- <b>AC:</b> simbol bermode harian ditolak sebelum entry.
- <b>Param:</b> NO · <b>Owner:</b> NO · TECHNICAL\_CLARIFICATION + RUNTIME\_VALIDATION

### FCA-D01 · P2 · Konsolidasi tertinggal

§5 tidak memuat 31/23 (tolak reload yang mematikan lock terpicu atau melonggarkan Basket SL); §4 dan §6 belum memuat 31/24–25; header root masih MDR-23. Developer yang membaca §5 saja dapat mematikan lock. Koreksi: sinkronkan turunan. AC: tiap MDR 31/22–25 punya rujukan di badan. DOC\_ONLY.

### FCA-D02 · P2 · Entri MDR-20261231-24 ganda

Dua entri ber-ID sama dengan teks berbeda (salah satu memuat "tidak memperluas hak modifikasi"). Koreksi: tandai satu sebagai salinan superseded atas persetujuan pemilik. DOC\_ONLY.

### FCA-D03 · P2 · Kamus parameter dan matriks acceptance belum ada

Tidak ada satu daftar fungsi, tipe, satuan, rentang, default, pewarisan dan perilaku nilai hilang; matriks Readiness berhenti di MDR-21. Koreksi: susun sebagai turunan MDR tanpa parameter baru. DOC\_ONLY.

### FCA-D04 · P2 · Pelonggaran batas Account Guard saat berjalan

31/23 menolak pelonggaran Basket SL saat siklus aktif; tidak ada aturan setara untuk batas drawdown. Contoh: equity mendekati floor lalu limit dinaikkan dari 5% ke 10%. Usulan: tolak pelonggaran selama ada eksposur. Owner: YES.

### FCA-R01 · P2 · Paritas riset dan aturan seleksi

Belum ada jalur yang menjamin Python menerima sinyal PIN identik dengan MQL5 (closed bar, MTF, repaint). Ambang G0–G6, metrik seleksi utama dan ukuran sampel minimum belum dibekukan (memang wajib sebelum optimasi). Laba neto per peluang dengan penyebut sama tidak mengontrol risiko; praregistrasikan anggaran risiko setara. RESEARCH\_VALIDATION.

## 4. Algorithm & Parameter Consistency

| Formula | Putusan |
| --- | --- |
| Plafon per order min(B/L, R/S, C/L, P/L, T) | Konsisten |
| Activation = First Lock + Trail; floor = peak − Trail; ratchet max | Konsisten; floor saat aktivasi = First Lock |
| Basket close: Net ≤ −SL, Net ≤ floor, Net ≥ TP | Konsisten, inklusif |
| NetStress > max(−SL, floor+buffer) | Konsisten; stres belum terdefinisi (M06) |
| EquityStress > floor | Konsisten; floor belum terdefinisi (M07) |
| EffectiveRisk, NetStress, EquityStress | Tiga fungsi berbeda; bukan redundan |
| Arus kas k = (E+Δ)/E | Tidak lengkap (C01, M08) |
| REDUCE | Pemicu ambigu (C02) |
| Trailing, BE | Tidak ada (M01) |

## 5. Complexity Reduction Register

| Item | Aksi | Alasan |
| --- | --- | --- |
| Tiga uji risiko, reservasi, MDR tunggal, 1–3 TF per PIN | KEEP | Fungsi berbeda dan material |
| Restart jadi baseline | SIMPLIFY | Menutup M03 tanpa state baru |
| Satu aturan cancel untuk VIRTUAL dan BROKER | MERGE | Menutup M04 |
| RC-04, 31/18, TC-04 menjadi satu tabel pemicu REDUCE | MERGE | Menutup C02 |
| Entri MDR-24 ganda | REMOVE (arsip) | Satu sumber |
| Pending BROKER | DEFER (usulan) | Menghapus C03 dan sebagian race cancel; mengubah mandat, perlu pemilik |
| Mode trail tambahan | DEFER | Satu mode terdefinisi cukup untuk V1 |

## 6. Acceptance Criteria & Evidence

Yang benar-benar dijalankan: skrip Python <code>fca01.py</code>, SHA-256 <code>493375637d584c6b1472dfa122c4763b43d6abd1ba8971697a537a7a521725d4</code> (sandbox sementara). Ini model logika, bukan uji MT5. Angka menunjukkan kombinasi, bukan frekuensi pasar.

| Uji | Metode (cara mengulang) | Kasus | Hasil |
| --- | --- | --- | --- |
| C01 | anchor 1.000, floor 950; rugi 0–60/10, tarik 0–500/10; anchor tetap vs diskalakan | 357 | 240 berbeda |
| M08 | floor 900, equity 905–1.200/5, tarik 10–500/10; uji sebelum vs sesudah penyesuaian | 3.000 | 2.130 close palsu |
| C02 modal | cap 2%, risiko 150–200/5, penurunan modal 0–1.000/50 | 231 | 50 berbeda |
| C02 eksternal | cap 200, EAX dan manual 0–200/10 | 441 | 210 berbeda |
| C04 | entry 100, SL 92–99, harga 85–105, ATR 2–8; BUY dan SELL cermin | 1.176 per sisi | 867 lebih lebar; 644 harga sudah lewat SL |
| M04 | expiry 10, pause p, resume r, trigger t ∈ 0–12, p \< r | 1.014 | 165 berbeda |
| M05 | trigger 1.000 tick, toleransi 0/2/5, quote 990–1.010 | 33 STOP, 33 LIMIT | 7 dan 30 berbeda |
| C03 | offline \[a,b), trigger t, 0–15, expiry 10 | 1.920 | 165 fill lewat expiry; 0 dengan expiry server |
| Boundary | enam pembanding pada 159/160/161 dan NaN | 24 | Inklusif/ketat sesuai teks; NaN selalu False, sehingga pola "blokir bila risiko > cap" meloloskan NaN. AC: uji finit dahulu |

Belum dijalankan: restart, late fill, penolakan broker, perubahan profil di terminal. AC pada temuan adalah test vector, bukan hasil uji.

## 7. Remaining Owner Decisions

1. Kontrak Account Guard: anchor/credit (C01) dan rumus floor per profil (M07).
2. REDUCE oleh penurunan modal atau fill eksternal: kurangi atau blokir (C02)?
3. BROKER: wajib expiry server, atau tunda dari V1 (C03)?
4. Satu kontrak trailing/BE V1 (M01).
5. Restart = baseline, PAUSE membatalkan VIRTUAL, pelonggaran guard ditolak (M03, M04, D04).

## 8. Final Readiness

| Lapisan | Status |
| --- | --- |
| Design verification | BLOCKED (4 P0) |
| Synthetic verification | PARTIALLY VERIFIED |
| Runtime MT5 | NOT VERIFIED |
| Broker | NOT VERIFIED |
| Statistical edge | NOT VERIFIED |
| Demo / live | NOT READY / DISARMED |
</content>
</page>
---

## FCA-01-R — ChatGPT × Claude · Final Cross-Audit Reconciliation · MDR-20261231-25 · HOLD

Source: https://app.notion.com/p/447fe767ef7a81e3a630dc6921a9aaf0

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81e3a630dc6921a9aaf0 as of 2026-12-31T15:16:26.129Z:
<page url="https://app.notion.com/p/447fe767ef7a81e3a630dc6921a9aaf0">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"FCA-01-R — ChatGPT × Claude · Final Cross-Audit Reconciliation · MDR-20261231-25 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ACUAN AKTIF MDR-20261231-29 · FCA-G01–G04 APPROVED (DESIGN) · PARTIALLY VERIFIED · FDC-01–06 CONSOLIDATED (LOGICAL) · DESIGN FREEZE HOLD · PRD/development HOLD · G7 SEALED · NOT READY / DISARMED</b>

<date start="2026-12-31" /> · Rekonsiliasi atas <mention url="https://app.notion.com/p/447fe767ef7a816f8c6bdd8941055032">FCA-01-CLAUDE — Final Independent Cross-Audit — MDR-20261231-25 — HOLD</mention>, <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>, <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention> dan <mention url="https://app.notion.com/p/447fe767ef7a81ea9edbc0bbe9cd5e34">20261231 · ChatGPT · Final Pre-PRD Readiness Check · MDR-20261231-21 · HOLD</mention>. Temuan awal ChatGPT CA-01–06 dicocokkan dengan laporan Claude. Audit awal memakai MDR-20261231-25. Perkembangan keputusan: pemilik telah menyetujui FCA-G01 opsi A beserta G01.1–G01.4 dan menegaskan EAX Simplification Principle; dicatat dalam MDR-20261231-26. FCA-G02 dan G03 kemudian disahkan melalui MDR-20261231-27 dan -28. FCA-G04 disahkan melalui MDR-20261231-29. Seluruh kelompok keputusan FCA-G01–G04 telah disahkan; koreksi dokumentasi, pembuktian dan usulan lain yang belum disahkan tidak otomatis selesai. Tidak ada izin implementasi.

## Rekonsiliasi 18 temuan Claude

| ID | Putusan temuan | Penyelesaian minimum |
| --- | --- | --- |
| C01 | VALID | Daily anchor/floor internal perlu transformasi cash flow; credit tidak boleh otomatis dikurangi dari equity yang disetujui. Gabung G01. |
| C02 | VALID | RC-04 dan FIA-03.3 jelas untuk fill EAX, pengetatan profil dan harga saja. Penurunan modal karena cash flow dan fill eksternal perlu mandat eksplisit. G02. |
| C03 | VALID | Pertahankan BROKER sebagai opsi yang hanya eligible jika server dapat menegakkan expiry absolut dan proteksi wajib; tidak menghapus mode tanpa owner. G03 dan runtime. |
| C04 | VALID | Pulihkan dari SL terakhir yang terbukti, bukan stop lebih longgar dari harga baru. Jika batas itu telah ditembus secara sah, CLOSE dalam mandat. Posisi adopsi tanpa riwayat tetap AD-03. G04. |
| M01 | VALID | Q50–52 belum memuat formula aktivasi BE/trailing lengkap; jangan mengarang mode. G04. |
| M02 | VALID | Data hilang bukan rejection final; jangan menghitung setiap tick tanpa data sebagai retry. Definisikan batas pemulihan yang sah, bukti final dan CLOSE jika tidak dapat dipulihkan dalam mandat. G04. |
| M03 | PARTIALLY VALID | RC-14.3 melarang hak lama hidup lagi. Restart harus membuktikan identitas kesempatan, konsumsi, intent dan finalitas; jika tidak, baseline tanpa entry historis. Jangan membatalkan hak/rencana yang masih sah dan terbukti hanya karena restart. Klarifikasi teknis. |
| M04 | VALID | MDR-25 dan acceptance menghendaki cancel VIRTUAL; nonaktifkan berarti terminal untuk rencana terkait, bukan suspend. Tidak menghidupkan pending lama pada RESUME. Klarifikasi redaksi. |
| M05 | VALID | Bedakan hit LIMIT/STOP dan deviasi merugikan sesuai arah; quote lebih baik tidak otomatis gagal. Semua gate berlaku. G03. |
| M06 | VALID | Slippage stress satuan harga perlu kontrak; jangan menyamakan estimasi stres dengan jaminan deviation order. G03. |
| M07 | VALID | Q40 hanya sebagian. Daily anchor, floor maksimum dan reset masing-masing profil perlu spesifikasi. G01. |
| M08 | VALID | Tolak formula min(F,F+delta) universal: salah untuk PERCENT dan dapat melewatkan breach. RC-01.3–5/OD-02.4: rekonsiliasi dulu, tahan tambahan bila bukti kurang, jangan mengarang breach. G01. |
| M09 | PARTIALLY VALID | MetaQuotes mendokumentasikan DAILY menghapus SL/TP tetapi DAILY\_EXCLUDING\_STOPS mempertahankannya. Jangan menolak semua non-GTC; validasi kemampuan proteksi persisten. Runtime. |
| D01 | VALID | Sinkronkan badan konsolidasi, header dan status historis; jangan mengubah mandat. |
| D02 | VALID | Dua entri MDR-24, jadikan satu kanonis dan satu riwayat terlabel; tidak menghapus bukti. |
| D03 | VALID | Kamus parameter dan matriks AC diturunkan setelah kontrak material selesai; jangan menebak nilai/mode. |
| D04 | VALID | Pelonggaran guard belum memiliki kebijakan eksplisit sepadan basket. G01. |
| R01 | VALID | Gate pembuktian, bukan bukti cacat algoritma: paritas PIN, praregistrasi sampel/biaya/risiko dan seleksi. G7 tetap sealed. |

16 VALID, 2 PARTIALLY VALID untuk temuan, bukan penerimaan semua rekomendasi. CA-01=D02; CA-02=D01; CA-03=C04/M01/M02; CA-04=C01/M07/M08; CA-05=M05; CA-06=r ubah referensi REDUCE menjadi FIA-03.3 MDR-18, bukan FG03.3. Tidak dihitung dua kali.

## Status empat kelompok material · MDR-20261231-29 (FDC-01–06)

- G01 — Account Guard: C01/M07/M08/D04. CLOSED pada tingkat keputusan melalui MDR-20261231-26: formula internal, cash flow, credit/bukti dan perubahan batas. Pembuktian implementasi/broker tetap terbuka.
- G02 — Risk Enforcement: C02. CLOSED melalui MDR-20261231-27. Fill relevan, pengetatan profil dan perubahan kapasitas akibat arus kas terverifikasi memicu REDUCE jika aktual melebihi cap; sasaran hanya EAX sah. Pergerakan harga saja tetap BLOCK tanpa REDUCE otomatis.
- G03 — Execution Contract: C03/M05/M06. CLOSED pada tingkat keputusan melalui MDR-20261231-28; server expiry, SL/TP persisten, trigger/toleransi dan harga stress terpadu. BROKER opsional, VIRTUAL default. Runtime dan capability broker masih NOT VERIFIED.
- G04 — Individual Protection: C04/M01/M02. CLOSED pada tingkat keputusan melalui MDR-20261231-29: InitialR, BE/trailing, basis setelah partial, stop terakhir dan pemulihan final. Implementasi dan pembuktian belum dilakukan.<br />M03/M04/M09 ditangani sebagai klarifikasi teknis/runtimes sejauh tidak mengubah mandat. D01–D03 dan CA-06 dokumentasi. R01 pembuktian riset.

## G01 · Rancangan audit historis — Strict Account Guard

<b>Status terbaru: opsi A G01.1–G01.4 APPROVED.</b> Klausul kanonis berada di <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>. Enam butir berikut dipertahankan sebagai jejak rancangan audit, bukan penomoran keputusan baru. Alternatif basis Equity-Credit tidak disahkan. Prinsip biner berlaku per tindakan; ketidakpastian broker tetap memerlukan rekonsiliasi, bukan disederhanakan menjadi asumsi aman.

1. Internal daily anchor = Balance terverifikasi pada reset profil; uji equity aktual terhadap floor harian. PERCENT: A\*(1-d), MONEY: A-D. Internal maximum floor = HWM equity\*(1-d) atau HWM-D; ratchet terus, tidak reset oleh pergantian hari. Mandat eksternal memakai rumus/anchor/jam reset terverifikasi miliknya sendiri. Tidak mengklaim aturan suatu prop firm. Reset harian memakai jadwal profil yang sah, tidak mengasumsikan rollover universal.
2. Arus kas murni terverifikasi: terapkan RC-01 pada seluruh anchor/floor internal terkait sekali sebelum ratchet dan evaluasi breach. PERCENT k=(E+delta)/E, MONEY tambah delta; E sesuai basis equity internal yang sah. Jangan menghapus breach terdahulu atau menyesuaikan batas eksternal sepihak.
3. Credit: pertahankan equity aktual MDR-42 sebagai baseline; credit tidak otomatis dianggap deposit/withdrawal. Jika credit material belum memiliki perlakuan profil terverifikasi, BLOCK tambahan risiko, rekonsiliasi, pertahankan proteksi yang sah. Tidak mengubah basis menjadi Equity-Credit tanpa keputusan owner. Alternatif bila owner menghendaki basis bebas credit harus konsisten dari anchor hingga HWM/stress dan tidak menimpa mandat eksternal.
4. Bila perubahan saldo/credit belum terklasifikasi, jangan ratchet atau menyimpulkan breach dari snapshot yang tidak terbukti sebanding. BLOCK dan rekonsiliasi; kewajiban close yang sudah terbukti dan guard independen yang sah tetap berlaku.
5. Usulan tolak reload yang melemahkan floor internal selama ada eksposur atau pending terkait; perketat jika sah, uji floor lama lalu baru. Recovery MDR-22 tetap berlaku. Tidak ada reset otomatis HWM maksimum dari reload.
6. Angka contoh hanya test vector: A=1000, d=5%, floor=950; equity 970 tetap di atas floor ini. E=1000, withdrawal 100, k=0.9, floor 855, equity 900: tidak ada breach baru dari arus kas saja. E=1000, floor 900, withdrawal 500, floor benar 450; equity 430 setelah rugi tambahan wajib CLOSE jika bukti sah, sedangkan formula sementara min(900,400) salah menahan close. Tepat floor memicu close.

## Bukti terbatas

ChatGPT menjalankan perhitungan numerik in-memory: empat kasus cash flow (loss 0/49/50/51, delta -100) menjaga status breach sebelum/sesudah transformasi persen; lima kasus formula M08 (equity 399/400/430/450/451) menunjukkan dua false hold dari formula Claude terhadap floor persen terverifikasi. 28 kombinasi quote 97–103 × BUY/SELL × LIMIT/STOP dengan trigger 100 dan toleransi adverse 2 menghasilkan 14 eligible untuk gate harga saja. Tidak menguji broker, runtime, data riil atau keseluruhan sistem. Skrip Claude dilaporkan pada halaman sumber tetapi tidak dijalankan ulang.

Sumber platform: [Symbol Properties](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants), [Pending expiration](https://www.mql5.com/en/book/automation/symbols/symbols_expiration), [Market buy/sell](https://www.mql5.com/en/book/automation/experts/experts_market_buy_sell), [Deal properties](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties). Deviation diabaikan pada Market/Exchange Execution; jangan menjanjikan harga fill. Server expiry perlu bukti mode simbol dan konfirmasi server; late fill tetap rekonsiliasi sesuai mandat, bukan jaminan absolut tiada fill.

## Closure

FCA-G01–G04 CLOSED pada tingkat keputusan melalui MDR-20261231-26 sampai -29. Konsolidasi logis dan acceptance matrix telah tersedia di <mention url="https://app.notion.com/p/447fe767ef7a8178939ee8bb4d3f5424">EAX — Final Design Consolidation · FDC-01–06 · MDR-20261231-29 · HOLD</mention>. D01/D02 dan CA-06 ditindaklanjuti melalui sinkronisasi badan konsolidasi, arsip duplikat MDR-24 dan rujukan FIA-03.3; D03 memiliki dictionary logis/40 AC namun parameter fisik/numerik serta pengujian belum selesai. M03/M04 ditangani aturan recovery dan cancel final; M09 dan R01 tetap memerlukan pembuktian. Design freeze HOLD; tidak menyatakan seluruh temuan terverifikasi implementasi. Tidak ada perubahan repository atau konfigurasi operasional, dan tidak ada izin PRD/development. Pemicu/sasaran REDUCE mengikuti MDR-27. Runtime MT5, broker, PIN edge NOT VERIFIED. Dokumen ini adalah rekonsiliasi terarah 18 temuan Claude + enam temuan awal ChatGPT, bukan audit ulang seluruh repo. Claude melaporkan keterbatasan baca MDR lama; ChatGPT memeriksa klausul terkait, bukan verifikasi semua implementasi.

## FCA-G02 — Pemicu Risk Enforcement & REDUCE · CLOSED / APPROVED · MDR-20261231-27

<b>Opsi A disahkan melalui MDR-20261231-27.</b> Dasar aktif: RC-04 / MDR-20261230-45, FIA-03.3 / MDR-20261231-18, TC-02/TC-04 dan FCA-G01 / MDR-20261231-26. Persetujuan G01 tidak mencakup pilihan di bagian ini. Tidak ada parameter baru atau perubahan live.

### Masalah dan dua pilihan

Cap risiko persen dihitung dari modal aktual. Arus kas terverifikasi dapat menurunkan cap; fill manual/EA lain dapat meningkatkan risiko akun meskipun di luar ManagementScope. Harus jelas apakah kejadian tersebut hanya menahan tambahan risiko atau juga memicu pengurangan posisi EAX.

| Pilihan | Arus kas menurunkan cap hingga aktual melampauinya | Fill eksternal membuat cap terlampaui | Trade-off |
| --- | --- | --- | --- |
| A — Event-Driven Strict Enforcement | REDUCE target EAX yang sah | REDUCE target EAX yang sah | Memulihkan cap sejauh kewenangan memungkinkan; dapat merealisasikan rugi/biaya pada EAX akibat tindakan eksternal. |
| B — Existing Triggers Only | BLOCK tambahan dan alarm | BLOCK tambahan dan alarm | Tidak mengurangi posisi EAX karena dua kejadian itu; pelampauan cap dapat tetap berlangsung. |

Kedua opsi mempertahankan REDUCE akibat fill EAX atau pengetatan cap oleh profil sah, larangan REDUCE otomatis akibat pergerakan harga saja, serta prioritas Account Guard/Basket/Emergency yang sudah disahkan. Tidak ada pengurangan otomatis atas posisi eksternal oleh mandat REDUCE ini.

### Rekomendasi A — G02.1–G02.4

1. <b>G02.1 · Daftar pemicu tertutup.</b> Evaluasi REDUCE ketika ada fill terverifikasi (EAX atau eksternal yang relevan terhadap batas), pengetatan cap melalui profil sah, atau arus kas terverifikasi yang mengubah modal dan cap. Sesudah rekonsiliasi kejadian, periksa total risiko aktual terkini terhadap setiap cap terkait. Jangan membatasi pengukuran hanya pada risiko satu deal. Pemicu tidak menciptakan REDUCE jika aktual masih ≤ cap. Pergerakan harga saja tetap menahan tambahan, memvalidasi ulang pending dan menjalankan guard yang berlaku, bukan memaksa partial close setiap tick. Proyeksi saja tetap terpisah.
2. <b>G02.2 · Satu perhitungan dan dua hasil.</b> Untuk pertanyaan REDUCE: pemicu sah, bukti cukup, aktual > cap dan target berwenang tersedia → REDUCE; selain itu NO REDUCE dari aturan ini. NO REDUCE bukan ALLOW ENTRY. Saat melebihi batas, blokir tambahan dan batalkan sisa pending yang memperburuk pelanggaran sesuai TC-02/TC-04. Cadangan broker yang belum final tetap dihitung pada proyeksi, tidak dicampur menjadi posisi aktual dan tidak dilepas dini. Pelanggaran aktual tidak menunggu pembatalan pending yang belum pasti untuk memperoleh mandat proteksi yang sudah sah.
3. <b>G02.3 · Batas kewenangan.</b> Kurangi hanya posisi asal EAX terverifikasi dalam mandat aktif yang berkontribusi pada cap yang dilanggar. Untuk fill EAX, dahulukan penyebab terbaru menurut FIA-03.3/RC-04. Bila pemicu adalah arus kas atau fill eksternal, pilih posisi EAX kontributor terbaru dengan aturan urutan/seri yang sama. Tidak menyasar manual/EA lain melalui REDUCE, termasuk hanya karena scope ALL. Jika target tidak ada atau tidak cukup, pertahankan BLOCK dan alarm; jangan memperluas kewenangan. Mandat CLOSE lain yang lebih tinggi tetap independen.
4. <b>G02.4 · Eksekusi minimal dan rekonsiliasi.</b> Pilih volume legal terkecil yang cukup; jika partial mustahil, gunakan aturan RC-04. Jangan memperlebar SL atau menghapus TP. Satu aksi efektif per target, verifikasi hasil, hitung ulang lalu lanjut hanya jika masih perlu. Jangan ulangi request ambigu. Berhenti saat cap terpenuhi atau tidak ada target sah. Jangan membangun kembali volume yang telah dikurangi; entry baru memerlukan kesempatan dan semua gate yang sah. Pemulihan tidak menghapus STOP/PAUSED/HALT.

### Acceptance vectors — belum dijalankan

Semua nominal dalam mata uang akun. Jumlah pengurangan uang adalah kebutuhan risiko minimum sebelum validasi langkah volume dan perhitungan ulang, bukan instruksi lot.

| Input | Hasil usulan A |
| --- | --- |
| RiskCapital 10.000, cap 2%=200, risiko aktual 200; withdrawal 100 terverifikasi membuat cap 198 | BLOCK tambahan; kurangi posisi EAX sah hingga risiko memenuhi cap terkini, dengan volume legal. |
| Cap portofolio 200; EAX 150; fill manual baru menambah risiko 100 | Total 250; kurangi kontributor EAX untuk memulihkan cap, nominal kebutuhan awal 50; manual tidak disentuh oleh REDUCE. |
| Aktual tepat cap, seluruh data sah | NO REDUCE; entry tetap mengikuti seluruh gate lain. |
| Pelampauan muncul dari harga saja, tidak ada pemicu REDUCE lain | BLOCK tambahan dan validasi ulang pending; tidak ada REDUCE hanya karena tick ini. CLOSE tetap berlaku bila guard aktual terpicu. |
| Kejadian/kepemilikan/risiko belum terbukti | BLOCK dan rekonsiliasi; jangan menyimpulkan REDUCE baru dari data tidak lengkap. Kewajiban lama tetap. |
| Risiko eksternal sendiri sudah melampaui cap dan tidak ada target EAX sah | BLOCK dan alarm; jangan mengurangi posisi eksternal tanpa mandat terpisah. |

<b>Konsekuensi yang perlu disetujui pemilik:</b> dalam EAX\_ONLY sekalipun, withdrawal atau transaksi manual dapat memicu partial/full close posisi EAX melalui opsi A, karena cap akun mengukur risiko akun penuh. Posisi manual tetap di luar tindakan REDUCE. Aktivitas eksternal berulang dapat menimbulkan pengurangan dan biaya berulang pada EAX; tidak ada klaim EAX dapat menghentikan sumber order eksternal.

Keputusan pemilik: opsi A G02.1–G02.4 APPROVED melalui MDR-20261231-27; opsi B tidak diadopsi. Contoh penerimaan belum diuji di MT5. Tidak ada pengujian runtime atau klaim performa. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

## FCA-G04 — Individual Position Protection · CLOSED / APPROVED · MDR-20261231-29

Acuan Q34–35, Q37, Q50–52, MDR-20261230-49/RC-10, AD-03, MDR-20261231-24, MDR-28 dan temuan C04/M01/M02. Bukti primer daftar lengkap mode Q51 tidak ditemukan dalam sumber yang diperiksa. Usulan satu kontrak V1 berikut bukan klaim bahwa mode lama telah disetujui atau boleh dihapus. Tidak menambah modul, mode pemilih atau fungsi konfigurasi baru; unit dan semantik fungsi V1 telah disetujui owner melalui MDR-20261231-29. Nominal default tidak ditetapkan tanpa kalibrasi.

### G04.1 · Satu basis proteksi

Hard SL/TP awal tetap ATR\_RR sesuai RC-10, wajib terverifikasi server. Untuk posisi EAX, saat hasil entry final dan proteksi awal terkonfirmasi, kunci InitialR = abs(harga buka aktual terverifikasi − harga SL awal terverifikasi). R wajib positif dan finit; simpan bersama identitas posisi serta bukti proteksi. Jangan hitung R dari SL yang telah dipindahkan. Gunakan harga buka aktual broker untuk evaluasi; pure partial close tidak mereset R, aktivasi atau stop. Perubahan volume/harga karena fill baru yang terbukti direkonsiliasi, tanpa memperlebar stop atau mereset R yang sah. Selama basis belum terbukti, tetap pertahankan hard SL/TP, BLOCK tambahan terdampak dan rekonsiliasi. Untuk adopsi Full Management, gunakan bukti InitialR lama jika tersedia. Tanpa bukti tersebut, usulkan basis referensi R adopsi dari jarak ATR\_RR closed-bar yang sah pada saat adopsi menurut aturan jarak RC-10, bukan mengarang risiko awal historis atau memakai jarak SL yang sudah profit sebagai InitialR. Acuan adopsi tidak memindahkan SL/TP lama yang sah; SL yang lebih ketat tetap dipertahankan. Jika basis referensi tidak dapat dibuktikan, tahan tambahan terdampak dan pertahankan proteksi sah. Basket Management Only tidak dimodifikasi individual.

Unit V1 disetujui: kelipatan R untuk jarak activation, initial lock dan trail; BE dan trailing memakai fungsi konfigurasi existing sesuai Q50–52, pewarisan global → cluster → simbol. Hard SL/TP dan trailing operasional tetap ON; BE mengikuti konfigurasi, default belum disimpulkan. Tidak memperkenalkan switch mode atau konversi profil diam-diam. Jangan menyimpulkan daftar field primer Q51 sudah lengkap; petakan fungsi dan unit secara eksplisit saat konsolidasi kamus parameter. Mode historis yang belum terbukti bukan mode aktif otomatis.

### G04.2 · Aktivasi dan satu stop decision

P = harga buka aktual; Q = Bid untuk BUY dan Ask untuk SELL; R = InitialR. Gerak menguntungkan = Q−P (BUY) atau P−Q (SELL). Aktivasi BE atau trail sesuai ambang fungsi profil: gerak ≥ ambang × R, pada quote sah. Aktivasi yang sudah terbukti disimpan per posisi dan tidak hilang pada pullback, partial close atau restart. Latch bukan perintah close dan tidak menyatakan stop baru sudah dipasang. Perubahan profil sah tidak boleh melemahkan SL yang telah terverifikasi.

BE bila diaktifkan dan memenuhi ambang: pilih harga tick paling dekat pada sisi menguntungkan dari P yang menghasilkan estimasi net PnL volume tersisa ≥ 0, berdasarkan valuasi broker, biaya entry yang dapat diatribusikan ke sisa volume, swap bertanda yang relevan dan estimasi biaya exit satu kali. Profit realized dari partial terdahulu tidak menjadi subsidi BE posisi tersisa. Bila valuasi BE tidak sah, jangan menebak atau memajukan BE; hard stops dan trailing harga yang sah tetap dikelola. BE bukan jaminan harga eksekusi atau net aktual.

Trailing continuous ketika aktif: L = initial lock dalam R (L ≥ 0), D = jarak trailing dalam R (D > 0), A = activation dalam R (A > L, seluruh nilai finit). BUY: candidate = max(P + L×R, Q − D×R). SELL: candidate = min(P − L×R, Q + D×R). Initial lock adalah jarak harga bruto, bukan klaim profit net; BE net dihitung terpisah. Bulatkan kandidat initial lock menuju proteksi (BUY naik/SELL turun) dan kandidat jarak trail menjauhi quote (BUY turun/SELL naik), lalu pilih yang lebih protektif. Initial lock adalah batas minimum harga proteksi; jika mendominasi, jarak aktual boleh lebih kecil daripada D. D mendefinisikan komponen trailing, bukan batas minimum jarak untuk initial lock. Bila hasil gabungan tidak legal menurut broker, kandidat trailing belum dapat dipasang; kandidat BE independen yang sah tetap dapat dipakai. Stop/freeze level dan harga quote aktual tetap mengikat; jangan memaksa kandidat yang tidak legal. L dan D tidak membuat hard stop virtual. Tidak ada mode step, perintah modify terpisah atau hitung ulang R dari stop berjalan.

Gabungkan hanya kandidat aktif/sah (SL server saat ini, BE, trailing). BUY max, SELL min. Jika SL sekarang hilang atau melemah di bawah batas proteksi terverifikasi, gunakan G04.3, bukan menganggap SL nol sebagai kandidat. Satu MODIFY hanya bila perbaikan minimal satu tick legal dan TP sah tetap dipertahankan. Jika kandidat paling protektif gagal validasi, boleh gunakan kandidat aktif lain yang sah dan lebih protektif dari SL sekarang, tanpa melonggarkan stop. CLOSE sah mengalahkan MODIFY. Status server final harus dikonfirmasi.

### G04.3 · Restore or close

Lacak proteksi terakhir terverifikasi, tidak sekadar request terakhir. Bila SL/TP wajib hilang atau SL dilemahkan di luar mandat, BLOCK tambahan risiko dan pulihkan dari acuan terakhir yang sah tanpa memperbesar kerugian rencana. Jika acuan SL/TP wajib telah terlewati pada sisi quote penutupan yang terverifikasi dan posisi masih terbuka, atau pemulihan legal tanpa pelemahan tidak mungkin pada bukti yang sah, latch CLOSE dalam mandat Full Management. Tidak menghitung SL baru dari harga kini untuk melebarkan batas lama. AD-03 tetap untuk adopsi tanpa riwayat. Bila hanya peningkatan BE/trail ditolak sementara SL/TP lama sah, HOLD dan pertahankan proteksi, bukan CLOSE.

Jika target pemulihan legal ada, kirim satu request; hasil ambigu → rekonsiliasi sebelum tindakan yang dapat bertentangan. Retry hanya setelah hasil final dan kondisi/data broker baru yang memungkinkan, mengikuti kontrak retry existing. N retry sah = maksimal satu percobaan awal + N retry untuk satu insiden berkelanjutan, tidak direset oleh tick, restart atau reload. Jika konfigurasi retry tidak dapat dibuktikan, jangan membuat retry tak terbatas. Penolakan final tak dapat diperbaiki, habis retry atau tidak ada pemulihan legal pada data sah → latch CLOSE. Disconnect/quote tidak sah bukan penolakan final dan tidak dihitung sebagai percobaan; BLOCK, alarm, rekonsiliasi dan lanjutkan kewajiban yang sudah terbukti saat akses kembali. CLOSE/modify tidak diduplikasi. Kewajiban tetap sampai final. Tidak ada janji close seketika saat broker/pasar tidak tersedia.

### G04.4 · Acceptance vectors

Hipotetis dalam satuan harga dengan tick legal, semua prasyarat diasumsikan sah. BUY P=100, SL awal 95, R=5, BE activation=1R, trailing A=2R, L=0,5R, D=1R. Pada Bid 105, BE net contoh 100,2 jika biaya mendukung. Pada Bid 110, trail target 105; Bid 112 → 107; Bid 109 → pertahankan 107. SELL simetris: P=100, SL awal 105, Ask 90 → SL 95; Ask 88 → 93; Ask 91 → tetap 93. Partial close tidak mengecilkan R; hasil realized tidak menurunkan target BE residual. BUY SL terakhir 95 hilang dan Bid 93 → CLOSE jika posisi/mandat/bukti sah. SL lama 95 masih sah, trailing modify ditolak → HOLD. Permintaan ambigu tidak diulang. Bila data hilang, tidak membuat harga atau retry palsu. Broker/market unavailable: kewajiban close tetap, bukan klaim telah tereksekusi.

Seluruh test vector di atas adalah spesifikasi uji, bukan hasil runtime. Owner telah menyetujui G04.1–G04.4 opsi A — Unified R-Based Protection melalui MDR-20261231-29. Tidak ada persetujuan pengembangan, demo, live atau pembukaan G7. Setelah disahkan, hanya konsolidasi dokumen, parameter dictionary/acceptance dan penutupan audit berdasarkan bukti; tidak membuka grill baru tanpa temuan material.

PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.
</content>
</page>
---

## EAX — Institutional Money Management · Prop Firm × Hedge Fund · MDR-20261231-27 · HOLD

Source: https://app.notion.com/p/447fe767ef7a81c6a9b0dcf177d89474

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81c6a9b0dcf177d89474 as of 2026-12-31T14:56:52.972Z:
<page url="https://app.notion.com/p/447fe767ef7a81c6a9b0dcf177d89474">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"EAX — Institutional Money Management · Prop Firm × Hedge Fund · MDR-20261231-27 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Institutional Money Management · EAX design research · MDR-20261231-27</b> · <date start="2026-12-31" /> WIB

<b>Status: benchmark VERIFIED pada tingkat sumber publik; desain/risk sizing belum diuji runtime atau OOS.</b> Tidak ada perubahan keputusan owner selain FCA-G02 A yang sudah disahkan. PRD dan development HOLD · G7 SEALED · NOT READY / DISARMED.

Acuan <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>, <mention url="https://app.notion.com/p/446fe767ef7a81158628dcee15f28071">EAX · Konsolidasi keputusan desain aktif</mention>, <mention url="https://app.notion.com/p/447fe767ef7a81e3a630dc6921a9aaf0">FCA-01-R — ChatGPT × Claude · Final Cross-Audit Reconciliation · MDR-20261231-25 · HOLD</mention>.

## 1. Benchmark eksplisit

Prop firm retail challenge bukan sama dengan hedge fund yang mengelola dana investor. Batas program berikut merupakan ketentuan publik, bukan target risiko per transaksi atau rekomendasi profil EAX.

| Program | Praktik | Sumber |
| --- | --- | --- |
| FTMO 1-Step | Daily loss 3%, maximum loss 10%; basis reset dan limit sesuai program | [1-Step](https://ftmo.com/en/1-step-challenge/) · [Objectives](https://ftmo.com/en/trading-objectives/) |
| The5ers High Stakes | Daily loss 5%, maximum loss 10%; contoh maximum floor statis terhadap initial balance | [High Stakes](https://www.the5ers.com/high-stakes/) · [Drawdown](https://www.the5ers.com/faqs/what-is-drawdown-and-how-is-it-calculated/) |
| SiegPath 1-Step Express | Daily floor 97% balance penutupan sebelumnya; maximum trailing 94% closed-balance HWM, capped at initial funded amount pada tahap live terotorisasi | [FAQ](https://siegpath.com/tools/faq) |
| Funded Trading Plus 1-Step Express | Trailing maksimum dengan jarak 6% modal awal dari balance HWM, berhenti di modal awal | [1-Step](https://www.fundedtradingplus.com/prop-trading-challenges/one-step) |
| Topstep Trading Combine | 50K: MLL 2K, trailing EOD balance sampai modal awal; liquidation ketika tersentuh | [Parameters](https://help.topstep.com/en/articles/8284197-trading-combine-parameters) |
| Man Group / AHL | Volatility targeting, risk allocation per kelompok, de-risking dan monitoring margin. | [Risk forecasting](https://www.man.com/insights/risky-business-why-the-smart) · [Multi-strategy](https://www.man.com/insights/building-a-multi-strategy-portfolio) |
| AQR | Risk allocation lintas asset class berdasarkan estimasi volatilitas pada produk managed futures yang dipublikasikan | [AQMRX](https://funds.aqr.com/funds/alternatives/aqr-managed-futures-strategy-fund/aqmrx) |
| FSB | Likuiditas dan margin readiness; stress test extreme but plausible | [Final report, 10 Dec 2024](https://www.fsb.org/2024/12/liquidity-preparedness-for-margin-and-collateral-calls-final-report/) |
| Cederburg et al. (2020) | 103 strategi saham: volatility-managed tidak sistematis mengungguli unmanaged; OOS yang implementable sering lebih lemah | [Journal of Financial Economics](https://www.sciencedirect.com/science/article/pii/S0304405X2030132X) |

Tidak mengklaim akses model proprietary, formula lot hedge fund, risk limit desk atau rekam hasil internal. Nama 1-Step Express dipakai lebih dari satu provider. Tidak mengasumsikan provider tertentu sebagai profil pengguna. Aturan eksternal harus diverifikasi pada produk, fase dan kontrak yang benar. MDR-26 internal tetap berlaku dan tidak mengadopsi trailing cap provider atau formula reset mereka secara otomatis.

## 2. Adopt by reuse — tanpa fitur baru

| Prinsip institusional | EAX aktif | Keputusan |
| --- | --- | --- |
| Capital preservation dan hard mandate | MDR-22/26, Account Guard | KEEP; batas eksternal terpisah |
| Size to risk bukan target lot | RC-05, RC-10, RC-16; ATR closed-bar dan risk-based sizing | KEEP; ATR stop sizing adalah pendekatan sederhana, bukan ekuivalen volatility targeting portofolio |
| Risk budget & concentration | F04 / RC-16, symbol/cluster/portfolio caps | KEEP; cluster statis; tidak menambah covariance engine |
| Dynamic headroom | DLCA-04.1, DLCA-05.1, F02, TC-01 | MERGE penggunaan validator; pilih volume legal terbesar yang lulus semua gate sebelum reservasi; tidak menambah mode |
| De-risking | MDR-18/27 | KEEP event-driven, bukan likuidasi setiap tick |
| Liquidity and funding readiness | Margin broker, spread/gap/slippage, stress valuation | KEEP dan buktikan runtime; stress margin di research terlebih dahulu |
| Profit protection | Basket SL/TP dan continuous lock existing | KEEP; tidak menambah stepped lock |
| Risk independence | MQL5 Risk Engine veto entry; Dashboard/read-only research bukan otoritas | KEEP |
| Kelly, martingale, dynamic leverage, ML lot, correlation overlay atau VaR/CVaR runtime | Tidak diperlukan untuk kontrak inti | DEFER/NO ADD; tidak menyatakan metode tersebut selalu buruk |

## 3. Satu kontrak money management

RiskCapital = min(Balance, Equity). RISK\_PERCENT: B = RiskCapital × r (r fraksi profil). Cap awal per order mengikuti RC-16/F04: min(B/L, R/S, C/L, P/L, T), tanpa C/L saat cluster OFF. R/C/P sisa cap yang sudah memperhitungkan posisi dan reservasi lain sekali; S slot simbol bebas, L jumlah order yang bisa terisi bersama, T batas transaksi. FIXED\_LOT tetap utuh atau ditolak. Harga SL/TP dari RC-10. Nilai risiko akun berdasarkan valuasi instrumen sah, bukan rumus pip universal.

Pilih volume legal terbesar dari rencana baru yang sekaligus memenuhi cap aktual/proyeksi sesuai kontraknya, EquityStress > floor equity tertinggi sebanding, NetStress > batas basket aktif (F02; termasuk buffer hanya saat lock aktif), margin dan gate lain. Jangan mengurangi seluruh headroom dengan risk cap sekali lagi: tiga perhitungan mempunyai basis berbeda. Tidak mengubah rencana aktif, lot minimum, SL/TP atau expiry untuk mengejar peluang. Tidak menggunakan headroom sebagai anggaran wajib dihabiskan.

Contoh hipotetis: balance 10.000, equity 9.800, risk percent 0,5% = 49. Floor equity 9.700; EquityStress sebelum kandidat 9.740. Kandidat tambahan penurunan stres 40 memberi 9.700 → BLOCK; 39 memberi 9.701 → lulus gate equity saja. Jika volume legal dan semua cap/NetStress/margin lulus, RISK\_PERCENT dapat memilih volume lebih kecil; FIXED\_LOT yang gagal tetap REJECT. Tidak mengasumsikan unit risiko transaksi selalu sama dengan penurunan equity stres. Angka hanya acceptance vector.

Keputusan tindakan biner terpisah: ENTRY ALLOW/BLOCK; CLOSE YES/NO berdasarkan aktual dan mandat; REDUCE YES/NO berdasarkan MDR-27; MODIFY YES/NO. Data/status ambigu tetap tercatat untuk rekonsiliasi. Gunakan satu snapshot dan satu evaluator untuk validator, feasibility, dashboard dan basis parity research; invalidasi/revalidate saat data material berubah dan sebelum submit/trigger. Pengurangan duplikasi bukan penghapusan gate.

## 4. Bukti performa yang diwajibkan

Sebelum optimasi, praregistrasikan risiko setara, sample, biaya, slippage, constraint dan metrik. Bandingkan FIXED\_LOT vs RISK\_PERCENT existing pada kesempatan PIN identik, instrumen/TF sama dan data yang sah; gunakan rencana baseline dan ablation feasible sizing, cluster guard, protections yang relevan tanpa menghapus hard safety operasional. Ukur net expectancy per peluang, net profit, PF, Sharpe/Sortino, Max DD, recovery factor, breach rate, margin headroom, reject/minimum-lot rate, turnover/cost serta frequency. Walk-forward dan stress; G7 tetap tersegel, tidak ada OOS baru dalam audit ini. Nilai trade-off: blokir berlebihan dapat mengurangi expectancy; sizing yang lebih kecil dapat meningkatkan jumlah peluang layak tetapi menurunkan profit nominal; bukti belum tersedia. Benchmark runtime pada target MT5 sebelum klaim latency.

## 5. FCA-G03 — APPROVED · MDR-20261231-28

G03.1 Broker capability: VIRTUAL tetap default; BROKER opsional hanya jika server dapat menerima expiry absolut yang tidak melampaui rencana dan proteksi wajib tetap persisten. Untuk V1 rekomendasikan ORDER\_TIME\_SPECIFIED dengan dukungan SYMBOL\_EXPIRATION\_SPECIFIED, konfirmasi expiry dan SL/TP; jangan pakai GTC atau SPECIFIED\_DAY sebagai pengganti diam-diam. Uji SYMBOL\_ORDER\_GTC\_MODE jika relevan; DAILY menghapus SL/TP, DAILY\_EXCLUDING\_STOPS mempertahankannya. Tolak kemampuan yang tidak memenuhi kontrak atau tidak dapat diverifikasi, tidak menghapus mode BROKER. Server expiry mengurangi risiko tetapi bukan jaminan mutlak terhadap race/late report. Rekonsiliasi waktu fill aktual, proteksi dan kewajiban menurut FIA-G2/MDR-27.

G03.2 Price gate: virtual BUY LIMIT Ask ≤ trigger; BUY STOP Ask ≥ trigger dan adverse gap ≤ toleransi sah; SELL LIMIT Bid ≥ trigger; SELL STOP Bid ≤ trigger dan adverse gap ≤ toleransi. Harga lebih baik pada LIMIT tidak otomatis ditolak. Tick size, spread, margin, risiko dan semua gate tetap wajib. Jangan mengejar harga. Toleransi adalah pemeriksaan pra-submit; tidak menjamin harga fill. Pending BROKER mengikuti kemampuan dan trigger broker yang dibuktikan. PAUSE membatalkan pending EAX final; tidak menghidupkan ulang rencana dibatalkan saat RESUME.

G03.3 Stress valuation: satu definisi harga keluar stress untuk EffectiveRisk (komponen stress), NetStress dan EquityStress; BUY = min(Bid, SL) − s, SELL = max(Ask, SL) + s untuk posisi berjalan, dengan s adverse slippage dalam satuan harga yang sah dari asumsi stress profil yang sudah ada. Rencana kandidat gunakan harga entry/exit stress yang konsisten dengan aturan existing; jangan menghitung spread/biaya dua kali. Jika s belum terdefinisi, tidak boleh mengasumsikan nol atau menyamakan deviation request sebagai jaminan. Kalibrasi dalam ruang parameter/asumsi existing sebelum validasi; bila bukti wajib tidak sah BLOCK. Skenario gap dan margin ekstrem di research. Pascafill mengikuti RC-04/FIA-03.3/MDR-27, bukan Final Grill 03.3 Stop Validation.

G03.4 Acceptance vectors: expiry 10:05, disconnect 10:04–10:10: server expiry diuji; tanpa kemampuan terverifikasi BROKER reject. BUY LIMIT 100, Ask 99.8: price gate pass; BUY STOP 100 dengan tolerance 0.2, Ask 100.2 pass price gate, 100.3 block (bandingkan integer tick bila sesuai). SELL simetris. GTC daily menghapus SL/TP: tidak eligible untuk kontrak persisten. Tidak ada klaim broker test. [MQL5 expiration rules](https://www.mql5.com/en/book/automation/symbols/symbols_expiration) · [MQL5 symbol properties](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants).

FCA-G03 A disahkan melalui MDR-20261231-28; G04 masih OPEN. Tidak ada parameter tambahan, perubahan default VIRTUAL atau izin development. Benchmark penelitian ini tidak membuktikan peningkatan performa EAX.
</content>
</page>
---

## EAX — TPV-01–06 Technical Evidence Report — MDR-29

Source: https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317 as of 2027-01-01T07:40:49.682Z:
<page url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"EAX — TPV-01–06 Technical Evidence Report — MDR-29"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
### WP01 field metadata clarification — proposal only

Each candidate field catalog record needs semantic\_id, supported\_schema\_version, value\_type, unit, domain, allowed\_scopes, override\_rule, required\_when, default\_status, approved\_default only when evidenced, source\_mdr and acceptance\_refs. The 44-row local mapping preserves original dictionary text; machine predicates and AC references must be resolved from cited sources before implementation. Unknown remains UNRESOLVED; it is never a wildcard, zero or OFF. This is structural metadata for the existing functions, not new trading parameters.

## WP01-20270101-CODEX · Physical Contract Validation · 1 Januari 2027 WIB

2027-01-01 WIB. <b>Overall PARTIALLY VERIFIED; production physical PIN contract D05 BLOCKED.</b>

LOGICAL DESIGN FROZEN / DEVELOPMENT HOLD / G7 SEALED / NOT READY / DISARMED.

Owner scope: isolated non-trading technical proof, no new framework. Exact baseline fetched into an independent repository at <code>checkout/</code>, branch <code>proof/wp01</code>, HEAD <code>ff8d082411ed03a327cbfb6ba46007e49f541c31</code>. Parent checkout remains <code>t/dukascopy-m1-pipeline</code> at <code>9bf63424452956b533fb532859a64ad878339629</code>; its existing [AGENTS.md](http://AGENTS.md) change is preserved. No main, MDR, PRD, production source, ticket, trading parameter, account/AutoTrading setting or G7 change. No order/position/pending tool. New native files/configs are confined to the WP01 proof namespace; the one new chart was closed by its exact ID.

## Results against the eight tasks

| Task | Actual result | Verdict / boundary |
| --- | --- | --- |
| Actual PIN inventory | 150 indicator files: 74 MQ5, 76 EX5. 71 bundled source/EX5 pairs plus proof A/B/C (source and EX5), ChainC/LeafD EX5 with source in supplied v3 ZIP. Source-declared versions, ordered inputs, buffer bindings, imports/includes and tester declarations plus SHA256 retained in indicator-inventory.json. Pinned repo has 16 tracked files and no production provider/EA. | Inventory VERIFIED for these inspected roots; no owner-designated production provider/ABI supplied. D05 BLOCKED. No buffer guessed or binary decompiled. |
| TS-03 physical contract | A v1.00: int InpPeriod=5; B v2.00: int InpPeriod=5 then double InpShift=.25; C v3.00: int InpPeriod=5. A/B source explicitly binds 0=direction \{-1,0,+1\}, 1=diagnostic fingerprint; EMPTY\_VALUE invalid, 0=NONE for these fixtures only. A uses sign(closed close minus lookback close), B its negative. C/LeafD constant +1, ChainC delegates two buffers to LeafD. | Fixture mapping VERIFIED; complete production ABI, event/permission/health payload, unsupported-version onboarding and atomic snapshot contract BLOCKED/NOT VERIFIED. Fingerprint is not an exact arbitrary ID; host owns generation/time metadata. ChainC has no declared version. |
| Actual tick/bar processing | Generated-every-tick run processed 32 native OnTick events and 5 primary M1 bars; native report counters positive; no trade/deal. Separate 1-, 2-, 3-active-handle variants each processed the same bounded window. | VERIFIED for generated tester events. Real-tick attempt stopped before fixture execution with <code>no history data</code>; December EURUSD tick cache 0 bytes. Original broker tick stream NOT VERIFIED; no substitution claim. |
| Quote startup root cause | Original unchanged timer fixture reproduces four quote failures and only one metadata snapshot. Copy differing only by CopyRates M1(2 bars) before SymbolInfoTick has count=2/error=0 for all five symbols, five metadata snapshots and zero quote failures at the same simulated 00:00:02/date/model. | Startup availability issue reproduced and controlled intervention VERIFIED on this build/date. Missing per-symbol data materialization/readiness gate, followed by one-shot query/removal, caused the original observed gap. Ongoing freshness NOT VERIFIED: five secondary timestamps did not advance in the short generated run. Structural quote validity is not entry permission. |
| Closed-bar/MTF/generation/stale/reload | 1/2/3 active native handles produced 6/12/18 exact-count observations, at M3/M5/M15 and two source cutoffs. Native OHLC reference matches; bar end \<= cutoff; A/B/A -> generations 1/2/3; same binding preserves generation; old generation, short read, empty value, future close and invalid direction rejected. Historical prefix recheck over later ticks; chart/tester 6/6 rows equal for three TF/two cutoffs. | VERIFIED for deterministic fixtures and bounded history/tick window; not production repaint, arbitrary mixed-buffer atomicity or universal PIN certification. Native dates share broker/tester basis; UTC conversion not asserted. |
| Tester dependencies/missing registered provider | Current A/B files preflight before native dispatch. In-memory missing registered B -> BLOCKED, zero native dispatches; missing-guard mutant wrongly dispatches one stub and is detected. No installed file removed. Prior actual abort and C/D local-loading evidence reused. | Registered preflight VERIFIED. Actual new production provider, arbitrary/remote/cloud onboarding still NOT VERIFIED. Missing dependency must invalidate run, not be treated as a product PASS. |
| TS-04 physical configuration | Review-only UTF-8 JSON envelope, typed values, deployment registry, bindings, semantic IDs and versioned metadata proposed. All 44 TS dictionary rows mapped without adding a trading function/default/domain/override authority. Unknown/deprecated/duplicate/conflicting invalid candidate rejects atomically; unresolved numbers stay unresolved. | PROPOSED, not approved physical schema; no native serializer/product validation implementation claimed. See [SCHEMA-PROPOSAL.md](http://SCHEMA-PROPOSAL.md) and parameter-dictionary-proposal.json. |
| CX-0221 originals | v3 pinned archive hash unchanged; all three existing ZIP inventories retained. Prior adequate 31-member/74-case/3-mutation evidence reused. A/B compile logs and original TPV-03/04/06 unittest sources/logs remain absent; historical scratch/tpv\_workspace path still missing. | Integrity anchor VERIFIED; missing originals not recovered or reconstructed. New WP01 logs are new evidence, not substitutes for original provenance. |

## Environment, commands and expected/actual evidence

Windows local MT5/MetaEditor build 6410; compiler AVX2+FMA3, Python 3.14.11. Account type explicitly DEMO with hedging, verified before native actions; identity/credentials not saved. Existing native MCP clients reused, [localhost](http://localhost) editor 22345 and terminal 22346. Native source/binary hashes in artifacts/evaluation.json; raw compile JSON logs confirm zero errors and zero warnings for each final fixture. No 100x autonomous mode, helper, browser, deployment or new package used. Quant-Pro owns workflow; CLI-Anything contributes native reuse/batching/structured results; 100x methods contribute invariants, bounded checks, negative controls and mutation within it.

Commands below run from the parent repository; prefix <code>python checkout/proof/wp01/</code> paths with <code>reports/wp01-20270101/</code>.

1. Baseline test-first: the positive tick/bar criterion was applied to the existing timer-only report <b>before</b> WP01Probe was written. It raised <code>AssertionError: Expected RED: prior timer fixture has 0 generated bars/ticks</code>. Four stdlib unittest controls then passed (<code>python -m unittest discover -s reports/wp01-20270101/checkout/proof/wp01 -p test_controls.py -v</code>). The enclosing shell ended 0 because unittest was the final command; the prior assertion was the observed RED, not a successful timer test.
2. <code>python .../native.py inventory</code> -> 150 files, 74 sources. <code>compile</code> / <code>compile_warm</code> / <code>compile_masks</code> -> final fixture compiles each 0 errors/0 warnings. <code>start</code> -> real-tick run 7725661605201118945 stopped with no report; <code>diagnose</code> -> <code>no history data, stop testing</code> before WP01 INIT. This failed attempt had an earlier fixture revision; no runtime acceptance is attributed to it.
3. <code>start generated</code> then <code>collect WP01Probe-generated</code> -> run 7725662091745056315, 32 ticks, 5 bars, gen=3, failures=0. <code>start one-generated</code> / <code>collect WP01OneTF-generated</code> -> 7725664206323959751, 6 DATA rows. <code>start two-generated</code> / <code>collect WP01TwoTF-generated</code> -> 7725664342031218188, 12 DATA rows. Three-active variant has 18 rows. Each report has zero trades/deals.
4. <code>start mutant-generated</code> / <code>collect WP01GenerationMutant-generated</code> -> 7725662224504171945, same events, <b>3 old\_generation failures</b>, mutant killed. <code>chart</code> / <code>chart_collect</code> -> six matching DATA rows and CHART\_END failures=0; <code>close_chart</code> closed only 141351892907482. <code>start open</code> -> 7725662501341758361 is a separate model diagnostic (five native OnTick callbacks; report generated\_ticks=14), not a speed benchmark or broker-real-tick claim.
5. <code>start cache-control</code> / <code>collect Proof-cache-control</code> -> 7725662958096454648, original binary again fails NAS100/XAUUSD/XAGUSD/XTIUSD. <code>compile_warm</code>, <code>start warm-control</code>, <code>collect WP01StartupWarm-warm-control</code> -> 7725663403588260301, zero quote failures, 5/5 exact history reads, five metadata snapshots. These timer controls intentionally have zero processed bars/ticks and are not used as tick coverage.
6. <code>python .../evaluate.py</code> -> exit 0: actual native traces/report assertions, 6/6 chart parity, 1/2/3 active-handle evidence, generation mutant detected, missing-dependency guard + isolated guard mutant detected, root-cause comparison, native source/EX5 hashes, dictionary IDs and zero trade/deal reports checked. Finite observations and two specific seeded defects only; no theorem/liveness/full-program or production correctness claim.

Filtered raw journal queries can include an earlier run in the time window. The evaluator retains raw JSON, requires truncated=false, and scopes each WP01 trace to its last INIT. Source timestamps and run IDs remain available; raw response counts are not called test counts. No finite model or historical test suite was rerun merely to increase a passing count.

## Source/hash anchors

- WP01Probe native MQ5: <code>49d75ffe394618fb8a5578a943ee387364690a42456423fb4e1b7b9391f1c934</code>; EX5: <code>d8447d4397860a8913f4d55390fdb5d253492098fb71fc4fe21afd896416bc51</code>.
- Generation mutant MQ5: <code>3633153dfe0a7a76dc2dab5201023662cd728d67f3d8e61024f5f80650cb0d6d</code>; changed predicate removes only <code>stamp==generation &&</code>.
- Startup warm MQ5: <code>8f4bdfb541d35ac435878b29151e871dd7019a8bbe37f952b40e41c9d2055f68</code>; original supplied source plus the five-line history request/logging insertion. Actual native source copies are in artifacts/native-sources/.
- CX-0221 original v3 ZIP: <code>29890cf582b652ca0008238d9b33b56b76ff1a5461bc88a417eb9ee6181ef1b9</code>.

## Unresolved and next action

D05 production provider/documentation and full physical ABI remain BLOCKED. Real broker tick data for the requested range, ongoing cross-symbol freshness, production repaint/mixed-payload behavior, exact identity transport and new production-provider onboarding remain unverified. Schema is a proposal. Claude independent spec/quality review per TS-09 remains pending; this author does not self-certify independent review. Existing CX originals/provenance remain incomplete.

Next action: owner/originating agent supplies the actual production PIN with lawful source/EX5, input/version/buffer/dependency documentation, and available native historical tick data. Retain all HOLD/DISARMED states; no strategy or production parameter is selected by this proof.

### Reviewable native source — [WP01Probe.mq](http://WP01Probe.mq)5

This is isolated proof source, not production code. Actual native-source SHA256 and EX5 hashes are listed above and in the local manifest. One/two-TF variants restrict loop bounds to 1/2 and subset diagnostic labels; generation mutant removes only the generation comparison. No execution API is present.

```c++
#property strict
#property version "1.00"
#property tester_indicator "EAX_TPV\\TPV_PinProviderA.ex5"
#property tester_indicator "EAX_TPV\\TPV_PinProviderB.ex5"
// Isolated diagnostics only. No execution, position or pending-order interface.
int handles[3];
ENUM_TIMEFRAMES frames[3]={PERIOD_M3,PERIOD_M5,PERIOD_M15};
string symbols[5]={"NAS100","XAUUSD","XAGUSD","JPN225","XTIUSD"};
bool quote_seen[5],quote_changed[5];
long initial_quote[5];
int generation=0,provider=-1,stage=0,ticks=0,bars=0,failures=0;
datetime last_bar=0;
bool observed=false,finished=false,prefix_done=false;
double prefix_value[3];

bool Accept(int stamp,int count,double value,datetime source_end,datetime cutoff)
{
   return stamp==generation && count==1 && MathIsValidNumber(value) && value!=EMPTY_VALUE && (value==-1||value==0||value==1) && source_end>0 && source_end<=cutoff;
}
void Check(bool condition,string name)
{
   if(!condition){failures++;PrintFormat("WP01|FAIL %s",name);}
}
void Controls()
{
   datetime c=D'2026.12.15 12:17';
   Check(Accept(generation,1,1,c-1,c),"positive");
   Check(!Accept(generation-1,1,1,c-1,c),"old_generation");
   Check(!Accept(generation,0,1,c-1,c),"short_read");
   Check(!Accept(generation,1,EMPTY_VALUE,c-1,c),"empty");
   Check(!Accept(generation,1,1,c+1,c),"forming_bar");
   Check(!Accept(generation,1,2,c-1,c),"invalid_direction");
   PrintFormat("WP01|CONTROLS generation=%d failures=%d",generation,failures);
}
bool Bind(int which)
{
   if(which==provider && handles[0]!=INVALID_HANDLE)return true;
   generation++;
   observed=false;
   for(int i=0;i<3;i++)
   {
      int old=handles[i];handles[i]=INVALID_HANDLE;
      if(old!=INVALID_HANDLE)IndicatorRelease(old);
      MqlParam p[3];
      p[0].type=TYPE_STRING;
      p[0].string_value=which==0?"EAX_TPV\\TPV_PinProviderA":"EAX_TPV\\TPV_PinProviderB";
      p[1].type=TYPE_INT;p[1].integer_value=5;
      p[2].type=TYPE_DOUBLE;p[2].double_value=0.25;
      handles[i]=IndicatorCreate(_Symbol,frames[i],IND_CUSTOM,which==0?2:3,p);
      if(handles[i]==INVALID_HANDLE)return false;
   }
   provider=which;
   PrintFormat("WP01|BIND generation=%d provider=%d",generation,provider);
   Controls();
   return true;
}
bool ReadFrame(int i,datetime cutoff,bool emit,double &value)
{
   int shift=iBarShift(_Symbol,frames[i],cutoff-1,false);
   if(shift<0)return false;
   datetime source=iTime(_Symbol,frames[i],shift);
   if(source+PeriodSeconds(frames[i])>cutoff){shift++;source=iTime(_Symbol,frames[i],shift);}
   if(source<=0||shift<1)return false;
   double d[1],sig[1],cl[1],ref[1];
   int n=CopyBuffer(handles[i],0,shift,1,d);
   if(BarsCalculated(handles[i])<=shift+5)return false;
   if(n!=1||CopyBuffer(handles[i],1,shift,1,sig)!=1||CopyClose(_Symbol,frames[i],shift,1,cl)!=1||CopyClose(_Symbol,frames[i],shift+5,1,ref)!=1)return false;
   if(!Accept(generation,n,d[0],source+PeriodSeconds(frames[i]),cutoff))return false;
   double expected=cl[0]>ref[0]?1:cl[0]<ref[0]?-1:0;
   if(provider==1)expected=-expected;
   double signature=provider==0?1001.05:2002.050025;
   Check(d[0]==expected,"ohlc_reference");
   Check(MathAbs(sig[0]-signature)<0.00000001,"input_signature");
   value=d[0];
   if(emit)PrintFormat("WP01|DATA gen=%d provider=%d tf=%d cutoff=%I64d source=%I64d end=%I64d count=%d dir=%.0f expected=%.0f close=%.8f ref=%.8f sig=%.8f",generation,provider,PeriodSeconds(frames[i]),(long)cutoff,(long)source,(long)(source+PeriodSeconds(frames[i])),n,d[0],expected,cl[0],ref[0],sig[0]);
   return true;
}
bool ReadSet(bool emit)
{
   datetime cutoffs[2]={D'2026.12.15 12:00',D'2026.12.15 12:17'};
   for(int c=0;c<2;c++)for(int i=0;i<3;i++)
   {
      double value=EMPTY_VALUE;
      if(!ReadFrame(i,cutoffs[c],emit,value))return false;
      if(generation==1 && c==1)prefix_value[i]=value;
   }
   if(emit)for(int mask=1;mask<=7;mask=mask*2+1)PrintFormat("WP01|ACTIVE mask=%d generation=%d exact_reads=1",mask,generation);
   return true;
}
void Quote(int i,string phase,bool warm)
{
   MqlTick q={};ResetLastError();
   bool copied=SymbolInfoTick(symbols[i],q);
   int error=GetLastError();
   bool ready=copied&&MathIsValidNumber(q.bid)&&MathIsValidNumber(q.ask)&&q.bid>0&&q.ask>=q.bid&&q.time_msc>0&&q.time<=TimeCurrent();
   if(phase!="poll"||(!quote_seen[i]&&ready))
      PrintFormat("WP01|QUOTE symbol=%s phase=%s time=%I64d copied=%d bid=%.8f ask=%.8f stamp=%I64d ready=%d error=%d sync=%d",symbols[i],phase,(long)TimeCurrent(),copied,q.bid,q.ask,q.time_msc,ready,error,SymbolIsSynchronized(symbols[i]));
   if(ready){quote_seen[i]=true;if(initial_quote[i]==0)initial_quote[i]=q.time_msc;else if(q.time_msc>initial_quote[i])quote_changed[i]=true;}
   if(warm){MqlRates r[];ResetLastError();int n=CopyRates(symbols[i],PERIOD_M1,0,2,r);PrintFormat("WP01|WARM symbol=%s count=%d error=%d",symbols[i],n,GetLastError());}
}
int OnInit()
{
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO)return INIT_FAILED;
   for(int i=0;i<3;i++)handles[i]=INVALID_HANDLE;
   PrintFormat("WP01|INIT tester=%d build=%d",MQLInfoInteger(MQL_TESTER),(int)TerminalInfoInteger(TERMINAL_BUILD));
   for(int i=0;i<5;i++)
   {
      Quote(i,"before_select",false);
      bool selected=SymbolSelect(symbols[i],true);
      PrintFormat("WP01|SELECT symbol=%s ok=%d",symbols[i],selected);
      Quote(i,"after_select",true);
      Quote(i,"after_history",false);
   }
   if(!Bind(0))return INIT_FAILED;
   EventSetTimer(1);
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   if(MQLInfoInteger(MQL_TESTER)||finished)return;
   // Chart has no guaranteed holiday ticks; historical parity is timer-driven.
   if(!observed && ReadSet(true)){observed=true;finished=true;PrintFormat("WP01|CHART_END failures=%d",failures);}
}
void OnTick()
{
   if(finished)return;
   ticks++;
   datetime current=iTime(_Symbol,PERIOD_M1,0);
   if(current!=last_bar){last_bar=current;bars++;PrintFormat("WP01|BAR index=%d time=%I64d ticks=%d",bars,(long)current,ticks);}
   for(int i=0;i<5;i++)Quote(i,"poll",false);
   if(!observed && ReadSet(true)){observed=true;PrintFormat("WP01|SET_READY generation=%d bars=%d",generation,bars);}
   if(observed&&stage==0&&bars>=2)
   {
      for(int i=0;i<3;i++){double value=EMPTY_VALUE;if(!ReadFrame(i,D'2026.12.15 12:17',false,value))return;Check(value==prefix_value[i],"prefix_changed");}
      prefix_done=true;stage=1;Check(Bind(1),"bind_B");return;
   }
   if(observed&&stage==1&&bars>=3){stage=2;Check(Bind(0),"bind_A_again");return;}
   if(observed&&stage==2&&bars>=5)
   {
      int saved=generation;Check(saved==3,"ABA_generation");
      Check(Bind(0),"same_binding_valid");
      Check(generation==saved,"same_binding_generation");
      Check(prefix_done,"prefix_control");
      for(int i=0;i<5;i++)PrintFormat("WP01|QUOTE_FINAL symbol=%s ready=%d changed=%d",symbols[i],quote_seen[i],quote_changed[i]);
      PrintFormat("WP01|END ticks=%d bars=%d generation=%d failures=%d",ticks,bars,generation,failures);
      finished=true;ExpertRemove();
   }
}
void OnDeinit(const int reason)
{
   EventKillTimer();
   for(int i=0;i<3;i++){int old=handles[i];handles[i]=INVALID_HANDLE;if(old!=INVALID_HANDLE)IndicatorRelease(old);}
   PrintFormat("WP01|DEINIT reason=%d ticks=%d bars=%d failures=%d",reason,ticks,bars,failures);
}

```

### TS-04 schema proposal — not approved

Source of truth remains MDR-20270101-01 and the existing TS/PRD dictionary. This proposal changes no trading semantics, default, range or override authority and is not an approved schema/ABI. No parser, framework or production implementation is introduced. <code>parameter-dictionary-proposal.json</code> maps every current TS dictionary row to a proposed semantic ID while preserving the exact functional label, type/unit/domain text, approved scope, default/unresolved state and MDR reference. IDs are review candidates, not frozen MQL input names.

## Candidate representation

One versioned UTF-8 JSON document is a physical format candidate. Root keys: <code>schema_id</code>, <code>schema_version</code>, <code>profile_id</code>, <code>source_baseline</code>, <code>provider_registry</code>, <code>bindings</code>, <code>values</code>. These are structural metadata, not new trading switches. A <code>values</code> record contains <code>semantic_id</code>, <code>scope</code> (kind and identity), <code>value</code>, <code>unit</code> where applicable, and <code>source_ref</code>. The serializer must preserve boolean vs integer vs decimal vs string, reject duplicates/unknown keys and nonfinite numbers, and never map null/absent/empty to zero or OFF. Identifiers and binary/source hashes are strings. Native datetime values can use explicitly typed UTC integer epoch strings, with unit and time basis declared; no arbitrary int64 identifier is carried in an indicator double.

Root version unknown -> reject whole candidate. Duplicate semantic ID at the same scope, deprecated/unknown field, invalid domain/unit, unapproved override or conflicting source -> collect all errors and reject atomically. Keep the previous validated effective profile and all established obligations; block affected additions. No deferred auto-apply or silent migration. Required numeric fields without approved values stay UNRESOLVED and cannot become an operational profile. Numeric example inputs used in fixtures are not production defaults.

<code>provider_registry</code> is deployment/catalog metadata: provider ID, source/version evidence, source and EX5 SHA256, explicit capability/slot-role compatibility, ordered typed input signature, buffer semantics by supported version, complete dependency closure and environment-specific registration evidence. A registry entry is not proof that arbitrary EX5 can supply the TS-03 payload. No universal host, buffer count or unlimited onboarding promise.

<code>bindings</code> map symbol and E1â€“E3/X1/R1 slot to a supported provider/version, effective typed inputs, approved role and 1â€“3 active timeframe identities. Inactive TF is absent/inactive, not a failed observation. Generation is runtime-managed and never a configurable value. Effective binding identity includes provider/version/hash, typed inputs and TF selection; A/B/A must create distinct generations, unchanged effective binding must not. A display-only change cannot reset generation or rights. Scope inheritance is field-specific from the dictionary, never a universal G->C->S rule. Unresolved scope or default stays unresolved for review.

System-managed opportunity/episode IDs, InitialR, risk bases, floors/HWM, current generation, expiry, reservations, authority and close obligations must not be accepted as user <code>values</code>. Broker metadata is observed/versioned data, never a universal configurable constant. Research-only controls do not enter the trading profile.

## TS-03 physical mapping supported by available material

The available A/B/C/ChainC/LeafD are proof fixtures, not production PINs. A has version 1.00, ordered input <code>(int InpPeriod=5)</code>; B version 2.00, <code>(int InpPeriod=5, double InpShift=0.25)</code>; C version 3.00, <code>(int InpPeriod=5)</code>. These values are source declarations of fixtures only. A/B buffer 0 maps \{-1,0,+1\} to SELL/NONE/BUY; EMPTY\_VALUE is invalid. A uses sign(close\[i\]-close\[i+period\]); B uses its negative. Buffer 1 is a diagnostic floating fingerprint, not an exact identity channel: 1001+period\*.01 for A; 2002+period\*.01+shift\*.0001 for B. C/LeafD produce constant +1 and 3003+period\*.01. ChainC delegates two buffers to LeafD and has no declared version; LeafD input uses its documented default through ChainC. Every index/type/meaning here derives from available source, not EX5 decompilation or guessing.

Reader-owned binding hash/generation, active TF mask, cutoff/source bar times, exact read count and status supplement the declared fixture payload. They are not fields carried by those two provider buffers. Permission/event/health completeness for a production provider is not established; these fixtures cannot be promoted into a universal TS-03 ABI or R1/Permission source. Scalar CopyBuffer reads of two deterministic fixture buffers do not prove atomic snapshots for arbitrary repainting/concurrent providers. Direction 0 is NONE for these sources, not a universal sentinel.

Price fingerprint decimals are inexact binary doubles and cannot serve as exact arbitrary identity. Store IDs as strings outside buffers; validate any claimed integer-double channel within exact representable bounds with a provider-specific contract. No production encoding is selected here.

Registered tester dependencies must exist and match the approved registry before dispatch; include the transitive closure. Missing registered file -> BLOCK and no tester\_run call; native abort is an invalid research run, not a successful negative product result. Historical local C/D loading only proves the tested local build; remote/cloud and actual new production-provider onboarding remain unverified.

## Acceptance still required before physical freeze

D05 selected legal production provider/documentation; actual supported ABI/version and all required TS-03 fields; repaint/prefix and atomicity for that provider; unsupported input/version and real dependency onboarding; native serializer/atomic profile rejection and exact metadata typing. Current proof separately executes one-, two- and three-active-handle deterministic fixture variants; this is fixture coverage, not production provider/schema certification. Native trace dates use the same broker/tester time basis; no unverified server-to-UTC conversion is asserted. No new trading parameter or default is proposed to fill these gaps.

### Machine-checked result and native source/binary hashes

```json
{
  "baseline": "MDR-20270101-01",
  "commit": "ff8d082411ed03a327cbfb6ba46007e49f541c31",
  "D05": "BLOCKED: no owner-designated production provider/physical contract supplied in inspected roots",
  "native_model": "generated every tick; actual broker real-tick start BLOCKED by no history data",
  "ticks_processed": 32,
  "primary_bars_processed": 5,
  "mtf_observations": 18,
  "timeframe_seconds": [
    180,
    300,
    900
  ],
  "closed_cutoffs": 2,
  "active_binding_runs": {
    "1": {
      "data_rows": 6,
      "ticks": 32,
      "bars": 5,
      "run_id": "7725664206323959751"
    },
    "2": {
      "data_rows": 12,
      "ticks": 32,
      "bars": 5,
      "run_id": "7725664342031218188"
    },
    "3": {
      "data_rows": 18,
      "ticks": 32,
      "bars": 5,
      "run_id": "7725662091745056315"
    }
  },
  "chart_tester_parity": "6/6 rows identical at two cutoffs and three TF",
  "ABA_generations": [
    1,
    2,
    3
  ],
  "no_native_failures": true,
  "generation_mutation": {
    "killed": true,
    "counterexamples": 3
  },
  "dependency_missing": {
    "result": {
      "status": "BLOCKED",
      "missing": [
        "C:\\Users\\Administrator\\AppData\\Roaming\\MetaQuotes\\Terminal\\982ADF22C7D4C6550E6794872457D9FE\\MQL5\\Indicators\\EAX_TPV\\TPV_PinProviderB.ex5"
      ]
    },
    "native_dispatches": 0
  },
  "dependency_guard_mutation": {
    "killed": true,
    "wrong_status": "READY",
    "stub_dispatches": 1
  },
  "quote_root_cause_control": {
    "cold_failure_symbols": [
      "NAS100",
      "XAUUSD",
      "XAGUSD",
      "XTIUSD"
    ],
    "warm_failure_symbols": [],
    "intervention": "only add CopyRates M1 count=2 before SymbolInfoTick in a copy of original broker() function",
    "warm_history_exact_count": "5/5",
    "metadata_snapshots": "1 -> 5",
    "limit": "availability/synchronization at startup, not ongoing tick freshness; one local date/build/model"
  },
  "coverage_limits": [
    "1/2/3 active-handle fixture variants verified; no production binding schema yet",
    "deterministic fixtures, not production PIN/repaint/atomic snapshot certification",
    "five secondary-symbol timestamps did not advance during generated-tick run",
    "real broker ticks unavailable",
    "no independent review"
  ],
  "fixture_hashes": {
    "WP01Probe": {
      "source_sha256": "49d75ffe394618fb8a5578a943ee387364690a42456423fb4e1b7b9391f1c934",
      "ex5_sha256": "d8447d4397860a8913f4d55390fdb5d253492098fb71fc4fe21afd896416bc51",
      "source_bytes": 7244,
      "ex5_bytes": 16786
    },
    "WP01GenerationMutant": {
      "source_sha256": "3633153dfe0a7a76dc2dab5201023662cd728d67f3d8e61024f5f80650cb0d6d",
      "ex5_sha256": "fc04626035a68ae06170fcf7dc5f67657c0972f41dcf5c02df1f17bd0d0c3936",
      "source_bytes": 7223,
      "ex5_bytes": 16864
    },
    "WP01StartupWarm": {
      "source_sha256": "8f4bdfb541d35ac435878b29151e871dd7019a8bbe37f952b40e41c9d2055f68",
      "ex5_sha256": "52495f1c1e9b2246ffe7e6ab33292b05a970cb54bc76513540e93825461fd1f0",
      "source_bytes": 7470,
      "ex5_bytes": 18858
    },
    "WP01OneTF": {
      "source_sha256": "5b603275203e45b4ee29f047bf0a059bc46f19e75174df03a3387fd9fb294830",
      "ex5_sha256": "d1b8da17ee9da0dc042b01db6e0113cc34f19073ce37fa19ece59e0fa529f976",
      "source_bytes": 7244,
      "ex5_bytes": 15960
    },
    "WP01TwoTF": {
      "source_sha256": "c0f8a8cd6a3901e0200dca6447b63c4646188f135911fe692451ddc896654f1a",
      "ex5_sha256": "0a2d253ec69d8374c35ca74119272b1a8ab40d86cd6b419997c02fbb55746402",
      "source_bytes": 7244,
      "ex5_bytes": 16874
    }
  },
  "cx0221_archive_sha256": "29890cf582b652ca0008238d9b33b56b76ff1a5461bc88a417eb9ee6181ef1b9",
  "schema_dictionary_rows": 44,
  "orders": "no order/position/pending tools; seven native reports have zero trades/deals",
  "verdict": "PARTIALLY VERIFIED; production physical contract D05 BLOCKED"
}
```

### Startup intervention (only functional source change from supplied Proof)

```c++
MqlRates startup[];
ResetLastError();
int count=CopyRates(s,PERIOD_M1,0,2,startup);
PrintFormat("PX|warm_init %s count=%d err=%d",s,count,GetLastError());
// Existing SymbolInfoTick call follows unchanged.
```

Status drift is recorded without rewriting repository snapshots: old ACTIVE-DESIGN/DECISIONS status text predates MDR-20270101-01; the latest owner decision and this explicit proof mandate govern only isolated non-trading work. All development/main/trading/G7 restrictions remain. Native IndicatorRelease tester limitation follows [MetaQuotes reference](https://www.mql5.com/en/docs/series/indicatorrelease); logical generation invalidation is tested, physical resource release in tester is not asserted. [SymbolInfoTick reference](https://www.mql5.com/en/docs/marketinformation/symbolinfotick) documents current quote retrieval; positive quote shape alone is not freshness proof.

Independent Claude review per TS-09 remains pending. This appendix records facts, bounded results, proposals and unresolved gaps; it does not approve a product ABI, schema, PRD, strategy or readiness.

<b><date start="2026-12-31" /></b><b> WIB · Technical Proof Validation (TPV-01–06) · Baseline MDR-20261231-29</b><br /><b>Pinned main:</b> <code>ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a</code> · <b>Demo Account:</b> <code>Afterprime-Ltd</code> (<code>hedging</code>, <code>USD</code>, Build <code>6410</code>, login/nama/saldo di-redact, <b>0 order</b>)<br /><b>DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED</b>

Acuan otoritatif: <mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention> (<code>MDR-20261231-29</code>) dan <mention url="https://app.notion.com/p/447fe767ef7a8178939ee8bb4d3f5424">EAX — Final Design Consolidation · FDC-01–06 · MDR-20261231-29 · HOLD</mention>. Tidak ada perubahan repository utama, MDR, kode produksi, PRD, tiket, atau G7.

## 1. Ringkasan Verdict

| Proof | Ref MDR / AC | Eksekusi Aktual | Gagal | Verdict | Celah Utama |
| --- | --- | --- | --- | --- | --- |
| <b>TPV-01</b> | D01, D05, FDC-07 §5 | Inventory lokal/remote/MT5/MetaEditor | 0 | <b>PARTIALLY VERIFIED</b> | 0 PIN produksi (.mq5/.ex5) ditemukan (<code>DATA NOT AVAILABLE</code>); checkout lokal masih di <code>t/dukascopy-m1-pipeline</code> (<code>9bf63424</code>), belum fetch <code>ca73bc3c</code>. |
| <b>TPV-05</b> | FDC-07 §4, RC-10, MDR-28 | 6 simbol (5 prioritas + USDJPY), 20 calc MCP + native MQL5 dump | 0 | <b>VERIFIED</b> | Seluruh 5 simbol prioritas + USDJPY terverifikasi read-only. Ditemukan bug serialisasi MCP <code>tick_size/tick_value=0</code> dan margin rate <code>XTIUSD = 15% (~1:6.67)</code>. |
| <b>TPV-02</b> | Q1–6, TCV-01, AC 01 | 4 compile (0/0) + 5 run Strategy Tester | 0 | <b>PARTIALLY VERIFIED</b> | <code>A→B→A</code>, <code>MISSING [4802]</code>, hash Reader tetap identik, dan <code>C</code> undeclared termuat di local agent Build 6410. Belum diuji: live chart, dependency transitif <code>C→D</code>, remote/Cloud agent. |
| <b>TPV-03</b> | Q7–21, RC-19, AC 01–09 | 7 unittest + 4 closed-bar CopyBuffer tester | 0\* | <b>PARTIALLY VERIFIED</b> | 7/7 uji integritas offline lulus (\*1 fixture awal <code>test_02</code> diperbaiki cutoff 1200→1350, rerun 7/7 OK). Belum ada PIN produksi & parity terminal-vs-tester. |
| <b>TPV-04</b> | FDC-03, S5.3, MDR-23–29, AC 10/15/28/29/34 | 5 unittest (21 model/mode, atomic reject, G→C→S) | 0 | <b>VERIFIED</b> (offline logis) | Seluruh kontrak logis lulus; ABI fisik MQL5 belum dibekukan. |
| <b>TPV-06</b> | TCV-03, F04, TC-02/04, AC 11/18/19/25/33/35 | 6 unittest (24 permutasi event, late fill, ticket change, restart) | 0 | <b>VERIFIED</b> (sintetis offline) | Replay sintetis deterministik lulus; bukan bukti runtime broker. |

## 2. TPV-01 · Inventory Lokal, Environment & PIN

- <b>Pinned remote </b><b><code>main</code></b><b> (clone read-only terisolasi):</b> <code>ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a</code> (<code>ACTIVE-DESIGN.md</code> SHA-256 <code>6196DAF2...EECA1</code>, <code>HANDOFF-CURRENT.md</code> <code>E8D64592...B602</code>, <code>AGENTS.md</code> <code>1520FFF2...83A5</code>, <code>DECISIONS.md</code> <code>9B09487F...A6DB</code>).
- <b>Divergensi checkout lokal (</b><b><code>C:\EAX\eax-adaptive-mt5</code></b><b>, tidak diubah):</b> Branch <code>t/dukascopy-m1-pipeline</code> (<code>HEAD 9bf63424452956b533fb532859a64ad878339629</code>), local <code>main</code>/<code>origin/main</code> masih <code>b9b732e1dc538230f6ce2c4d8225dc80712c6b5f</code>; working tree bersih.
- <b>MT5 & MetaEditor:</b> Build <code>5.0.0.6410</code> · <code>terminal64.exe</code> (<code>FD9BBF72...CD82</code>), <code>metaeditor64.exe</code> (<code>197DC3A0...4B01</code>) · Demo <code>Afterprime-Ltd</code>, <code>hedging</code>, <code>USD</code>, <code>mcp_trade_allowed: false</code>, <code>AVX2 + FMA3</code>.
- <b>Python:</b> <code>3.14.11</code>, <code>pip 26.3</code>, <code>pytest</code> tidak terpasang (uji memakai stdlib <code>unittest</code>).
- <b>PIN Aktual:</b> <b>0 indikator kustom</b> di <code>MQL5\Indicators\</code> (di luar <code>Examples\</code> & <code>Free Indicators\</code>). 109 indikator tersedia semuanya bawaan MetaQuotes.

## 3. TPV-05 · Broker Read-Only Diagnostics (<code>Afterprime-Ltd</code> Build <code>6410</code>)

Seluruh angka di bawah adalah pembacaan native MQL5 <code>SymbolInfo*</code> / <code>SymbolInfoSessionTrade</code> / <code>SymbolInfoMarginRate</code> dan <code>OrderCalcMargin</code>/<code>OrderCalcProfit</code> read-only (<code>0</code> order).

| Simbol | Digits / Pt / TickSize | TickVal (USD) | Contract | Vol Min/Max/Step | Cur (B/P/M) | MarginRate | Exp / Fill | Stops / Freeze | Sesi Mon–Thu / Fri |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| <b>NAS100</b> | 2 / 0.01 / 0.01 | 0.010000 | 1 | 0.10 / 1000 / 0.10 | USD/USD/USD | 0.0100 (1:100) | 15 / 2 (IOC) | 0 / 0 | 01:00–00:00 / 01:00–00:00 |
| <b>XAUUSD</b> | 2 / 0.01 / 0.01 | 1.000000 | 100 | 0.01 / 100 / 0.01 | XAU/USD/USD | 0.0100 (1:100) | 15 / 2 (IOC) | 0 / 0 | 01:05–23:58 / 01:05–23:54 |
| <b>XAGUSD</b> | 3 / 0.001 / 0.001 | 5.000000 | 5000 | 0.01 / 100 / 0.01 | XAG/USD/USD | 0.0100 (1:100) | 15 / 2 (IOC) | 0 / 0 | 01:05–23:58 / 01:05–23:54 |
| <b>JPN225</b> | 2 / 0.01 / 0.01 | 0.000062 | 1 | 1.00 / 25000 / 1.00 | JPY/JPY/JPY | 0.0100 (1:100) | 15 / 2 (IOC) | 0 / 0 | 01:00–00:00 / 01:00–00:00 |
| <b>XTIUSD</b> | 3 / 0.001 / 0.001 | 0.100000 | 100 | 0.01 / 1000 / 0.01 | USD/USD/USD | <b>0.1500 (\~1:6.67)</b> | 15 / 2 (IOC) | 0 / 0 | 01:00–00:00 / 01:00–00:00 |
| USDJPY (ref) | 3 / 0.001 / 0.001 | 0.619548 / 0.619567 | 100000 | 0.01 / 200 / 0.01 | USD/JPY/USD | 1.0000 (FX) | 15 / 2 (IOC) | 0 / 0 | 00:05–23:58 / 00:05–23:55 |

- <b>MCP Live </b><b><code>OrderCalcMargin</code></b><b> / </b><b><code>OrderCalcProfit</code></b><b> (Δ ±1.0 pada </b><b><code>volume_min</code></b><b>):</b> <code>NAS100</code> \$27.23 / \$0.10; <code>XAUUSD</code> \$35.75 / \$1.00; <code>XAGUSD</code> \$21.24 (sell \$21.23) / \$5.00; <code>JPN225</code> \$3.70 / \$0.01; <code>XTIUSD</code> \$12.15 (sell \$12.14) / \$1.00.
- <b>Temuan Material Broker:</b> (1) <code>get_marketwatch_symbols</code> MCP mengembalikan <code>tick_size=0, tick_value=0</code> untuk semua simbol (bug serialisasi MCP; wajib gunakan <code>SymbolInfoDouble</code> native MQL5). (2) Margin rate <code>XTIUSD</code> adalah <b>15% (\~1:6.67)</b>, bukan 1:200. (3) Semua simbol hanya mendukung <code>SYMBOL_FILLING_IOC (2)</code>, tanpa <code>FOK (1)</code>. (4) Semua simbol mendukung bit <code>SYMBOL_EXPIRATION_SPECIFIED</code> (<code>expiration_mode=15</code>).

## 4. TPV-02 · Dynamic PIN Loader & Strategy Tester (<code>TCV-01</code>)

- <b>Fixture terisolasi (0 order/posisi):</b> <code>TPV_PinProviderA.ex5</code> (<code>3B61BAB7...E4F6</code>), <code>B.ex5</code> (<code>C56756FC...6CD9</code>, 2 input), <code>C.ex5</code> (<code>3A61B57B...733A</code>, <b>tanpa</b> <code>#property tester_indicator</code>), dan <code>TPV_PinReader.ex5</code> (<code>CF413DF29E73756F000BF1BDCFB075182A8619F1F9DEDAEBAFC4A9F116334950</code>). Seluruh 4 compile: <b>0 errors, 0 warnings</b>.
- <b>5 Run Strategy Tester (</b><b><code>XAUUSD, M15, m1 ohlc, 2026-12-14..18</code></b><b>, hash Reader identik sebelum & sesudah):</b>
  - <code>A1</code> (<code>run 7725497803915719013</code>): <code>LOADED</code>, <code>dir=1.0, sig=1001.0500</code>.
  - <code>B2</code> (<code>run 7725498087820016777</code>): <code>LOADED</code> (2 param dinamis), <code>dir=-1.0, sig=2002.0500</code>.
  - <code>A3</code> (<code>run 7725498120926115282</code>): <code>LOADED</code> (param <code>p=7</code>), <code>dir=1.0, sig=1001.0700</code>.
  - <code>MISS4</code> (<code>run 7725498141523475061</code>): <code>BLOCK_LOAD_FAILED</code> (<code>[4802]</code> / <code>[557]</code>).
  - <code>C5</code> (<code>run 7725498162282461951</code>): <b><code>LOADED</code></b> (<code>7812 bytes loaded</code>, <code>dir=1.0, sig=3003.0500</code>) walau tidak dideklarasikan di <code>#property tester_indicator</code> pada <b>local agent Build 6410</b>.
- <b>Batas Bukti </b><b><code>TCV-01</code></b><b>:</b> Belum menguji dependency transitif (<code>C→D</code>), Cloud/remote agent, atau parity chart terminal langsung.

## 5. TPV-03, TPV-04 & TPV-06 · Offline Automated Verification (<code>unittest</code>)

Command: <code>python -m unittest discover -s &lt;ws&gt;\tests -p "test_tpv*.py" -v</code> → <b><code>Ran 18 tests in 0.010s — OK (EXIT=0)</code></b>. Log SHA-256: <code>72EDDE575BE5B5AC3FF486A48C910B21AF904B8A5813D26B5D69498CC83D7F74</code>.

- <b>TPV-03</b> (<code>8019BB6D...6CA0</code>): 7/7 OK (1–3 TF, async MTF, forming/future bar reject, sentinel/NaN/Inf/short-copy, STATE/EVENT/CROSS, A→B→A gen & dedup, PERMISSION, repaint detector).
- <b>TPV-04</b> (<code>F275D9F7...BA79</code>): 5/5 OK (21 pasangan model/mode 10 valid / 11 ditolak, atomic multi-error reject mempertahankan profil lama, larangan override global-only, non-weakening siklus aktif MDR-23/26, domain A>L≥0 & D>0).
- <b>TPV-06</b> (<code>F605A32D...1A5A</code>): 6/6 OK (partial fill & cancel conservation, late fill REDUCE, 24 permutasi event + duplikat idempoten, stabilitas <code>POSITION_IDENTIFIER</code>, ambiguity block, restart & corrupt checkpoint fallback <code>PROTECTION</code>).

## 6. Sisa Celah & Langkah Berikutnya

1. Sinkronisasi checkout lokal <code>C:\EAX\eax-adaptive-mt5</code> ke <code>origin/main</code> (<code>ca73bc3c</code>) hanya dengan otorisasi owner (tanpa auto-merge).
2. Penyediaan file/kontrak PIN produksi aktual (<code>D05</code>) untuk menutup <code>TPV-01/02/03</code> sepenuhnya.
3. Pengingat implementasi kelak: gunakan <code>SymbolInfoDouble</code> & <code>OrderCalcMargin</code> native MQL5 (bukan tick MCP JSON), tangani <code>IOC</code> (<code>fill=2</code>), dan tetap deklarasikan <code>#property tester_indicator</code> bila menggunakan remote/Cloud tester.
4. Laporan lokal lengkap: <code>TPV-01-06-TECHNICAL-EVIDENCE-MDR29.md</code>.

<b>DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.</b>

## Addendum TPV-R-20270101-CX · MDR-20261231-29

DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED<br />MCP [localhost](http://localhost) terkonfigurasi. initialize → MetaTrader 5 MCP 1.0, notifications/initialized → tools/list → get\_trading\_account\_info → type demo, margin\_mode hedging, currency USD, experts\_trade\_allowed true, mcp\_trade\_allowed false. Tidak mengubah izin. Tidak ada order, penulisan kode, pengulangan TPV-04/06 atau perubahan MDR.

### R-01 · PARTIAL · koreksi nilai native

Expected XAGUSD BUY dan SELL menguntungkan 1.0 pada volume minimum terukur. 0.01 × 5000 × 1 = USD 50 per sisi. Cek tick 1/0.001 × 5 × 0.01 = USD 50. Actual native pb=1:50.0000 dan ps=1:50.0000. USD 5 di laporan tidak valid sebagai bukti delta 1.0. Delta 0.1 akan menghasilkan USD 5 secara aritmetis saja. Penyebab historis NOT VERIFIED. Tabel AG menyimpan quote tetapi payload MCP asli termasuk close dan respons mentah tidak ditemukan di scratch/tpv\_workspace. Berdasar label tabel saja BUY 42.483→43.483 dan SELL 42.457→41.457 adalah input yang diharapkan. Jangan menggabungkan quote ini dengan run tester.<br />[TPV-01-06-TECHNICAL-EVIDENCE-MDR29.md](http://TPV-01-06-TECHNICAL-EVIDENCE-MDR29.md) · SHA256 dan kutipan ringkasan AG

```txt
620E8CF6448110163FE949D87BDA61426AFCC3FCCAA73C4EC5B293DE5153914A
| Simbol | Vol Min | Bid / Ask (`17:55`) | Margin BUY / SELL (USD) | Profit BUY (`+1.0`) / SELL (`-1.0`) (USD) |
| :--- | :---: | :---: | :---: | :---: |
| `NAS100` | `0.1` | `27226.42 / 27227.62` | `$27.23 / $27.23` | `$0.10 / $0.10` |
| `XAUUSD` | `0.01` | `3574.84 / 3575.00` | `$35.75 / $35.75` | `$1.00 / $1.00` |
| `XAGUSD` | `0.01` | `42.457 / 42.483` | `$21.24 / $21.23` | `$5.00 / $5.00` |
| `JPN225` | `1` | `60156.35 / 60162.21` | `$3.70 / $3.70` | `$0.01 / $0.01` |
| `XTIUSD` | `0.01` | `80.962 / 80.984` | `$12.15 / $12.14` | `$1.00 / $1.00` |
```

Bukti asli tester · waktu simulasi 2026.12.14 00:00:00, log 20261231. Expected empat fungsi sukses per simbol. Actual mb/ms margin BUY/SELL dan pb/ps profit BUY/SELL masing-masing flag 1 pada kelima simbol. Nominal USD sesuai dump. Harga numerik ask/bid tester tidak dicetak. mrate hanya BUY initial/maintenance. DATA NOT AVAILABLE untuk SELL rates, trade mode, timestamp server/quote lengkap, biaya, swap dan pengecualian sesi per tanggal. day=1..5 adalah jadwal mingguan. Tetap BLOCK bila data wajib hilang. Tidak menetapkan konstanta atau menyimpulkan leverage.

### R-02 · VERIFIED sebatas metadata tester

Kelima simbol exe=2 Market Execution, fill=2 flag SYMBOL\_FILLING\_IOC. Market menggunakan ORDER\_FILLING\_IOC sesuai flag, RETURN tidak berlaku untuk market execution langsung. Pending saat placement menggunakan ORDER\_FILLING\_RETURN. Jangan cast flag ke enum request. ord=127, exp=15 mendukung GTC, DAY, SPECIFIED dan SPECIFIED\_DAY. gtc=0 SYMBOL\_ORDERS\_GTC menyatakan pending dan SL/TP persisten sampai dibatalkan menurut metadata. Perilaku lintas rollover dan konfigurasi broker terkini NOT VERIFIED. VIRTUAL default, BROKER tetap diblokir bila persyaratan belum lengkap. [MetaQuotes Symbol Properties](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)<br />Command ringkas dari root data MT5 dan hasil · SHA256 log, payload native, source

```txt
Select-String Tester/logs/20261231.log 'TPV05_|TPV02_INIT'
Get-Content MQL5/Experts/EAX_TPV/TPV_PinReader.mq5 | Select-String 'OrderCalc|MarginRate|ask|bid|vmin'
992816B5A4E6E49CA47F70D3FEFE4C4D82C5481CCB50CD542D71E746A7E0B3CE
TPV02_INIT|gen=1|tester=1|sym=XAUUSD|tf=15|provider=EAX_TPV\TPV_PinProviderA|period=5|has2=0|shift=0.2500
TPV05_ACCT|type=0|mmode=2|cur=USD|build=6410
TPV05_SPEC|NAS100|digits=2|pt=0.01000000|ts=0.01000000|tv=0.010000|tvp=0.010000|tvl=0.010000|cs=1.00|vmin=0.10|vmax=1000.00|vstep=0.10|vlim=0.00|mi=0.00|mm=0.00|mh=0.00|exp=15|fill=2|ord=127|exe=2|calc=2|stops=0|freeze=0|gtc=0|cur=USD/USD/USD|mb=1:26.3200|ms=1:26.3200|pb=1:0.1000|ps=1:0.1000|mrate=1:0.0100/0.0000
TPV05_SESS|NAS100|day=1|01:00-00:00;
TPV05_SESS|NAS100|day=2|01:00-00:00;
TPV05_SESS|NAS100|day=3|01:00-00:00;
TPV05_SESS|NAS100|day=4|01:00-00:00;
TPV05_SESS|NAS100|day=5|01:00-00:00;
TPV05_SPEC|XAUUSD|digits=2|pt=0.01000000|ts=0.01000000|tv=1.000000|tvp=1.000000|tvl=1.000000|cs=100.00|vmin=0.01|vmax=100.00|vstep=0.01|vlim=0.00|mi=0.00|mm=0.00|mh=0.00|exp=15|fill=2|ord=127|exe=2|calc=2|stops=0|freeze=0|gtc=0|cur=XAU/USD/USD|mb=1:37.3000|ms=1:37.3000|pb=1:1.0000|ps=1:1.0000|mrate=1:0.0100/0.0000
TPV05_SESS|XAUUSD|day=1|01:05-23:58;
TPV05_SESS|XAUUSD|day=2|01:05-23:58;
TPV05_SESS|XAUUSD|day=3|01:05-23:58;
TPV05_SESS|XAUUSD|day=4|01:05-23:58;
TPV05_SESS|XAUUSD|day=5|01:05-23:54;
TPV05_SPEC|XAGUSD|digits=3|pt=0.00100000|ts=0.00100000|tv=5.000000|tvp=5.000000|tvl=5.000000|cs=5000.00|vmin=0.01|vmax=100.00|vstep=0.01|vlim=0.00|mi=0.00|mm=0.00|mh=0.00|exp=15|fill=2|ord=127|exe=2|calc=2|stops=0|freeze=0|gtc=0|cur=XAG/USD/USD|mb=1:21.9300|ms=1:21.9000|pb=1:50.0000|ps=1:50.0000|mrate=1:0.0100/0.0000
TPV05_SESS|XAGUSD|day=1|01:05-23:58;
TPV05_SESS|XAGUSD|day=2|01:05-23:58;
TPV05_SESS|XAGUSD|day=3|01:05-23:58;
TPV05_SESS|XAGUSD|day=4|01:05-23:58;
TPV05_SESS|XAGUSD|day=5|01:05-23:54;
TPV05_SPEC|JPN225|digits=2|pt=0.01000000|ts=0.01000000|tv=0.000062|tvp=0.000062|tvl=0.000062|cs=1.00|vmin=1.00|vmax=25000.00|vstep=1.00|vlim=0.00|mi=0.00|mm=0.00|mh=0.00|exp=15|fill=2|ord=127|exe=2|calc=2|stops=0|freeze=0|gtc=0|cur=JPY/JPY/JPY|mb=1:3.6300|ms=1:3.6300|pb=1:0.0100|ps=1:0.0100|mrate=1:0.0100/0.0000
TPV05_SESS|JPN225|day=1|01:00-00:00;
TPV05_SESS|JPN225|day=2|01:00-00:00;
TPV05_SESS|JPN225|day=3|01:00-00:00;
TPV05_SESS|JPN225|day=4|01:00-00:00;
TPV05_SESS|JPN225|day=5|01:00-00:00;
TPV05_SPEC|XTIUSD|digits=3|pt=0.00100000|ts=0.00100000|tv=0.100000|tvp=0.100000|tvl=0.100000|cs=100.00|vmin=0.01|vmax=1000.00|vstep=0.01|vlim=0.00|mi=0.00|mm=0.00|mh=0.00|exp=15|fill=2|ord=127|exe=2|calc=2|stops=0|freeze=0|gtc=0|cur=USD/USD/USD|mb=1:11.4600|ms=1:11.4600|pb=1:1.0000|ps=1:1.0000|mrate=1:0.1500/0.0000
TPV05_SESS|XTIUSD|day=1|01:00-00:00;
TPV05_SESS|XTIUSD|day=2|01:00-00:00;
TPV05_SESS|XTIUSD|day=3|01:00-00:00;
TPV05_SESS|XTIUSD|day=4|01:00-00:00;
TPV05_SESS|XTIUSD|day=5|01:00-00:00;

   double bid = SymbolInfoDouble(sym, SYMBOL_BID);
   double ask = SymbolInfoDouble(sym, SYMBOL_ASK);
   double vmin = SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN);
   bool ok_mb = OrderCalcMargin(ORDER_TYPE_BUY, sym, vmin, ask, m_buy);
   bool ok_ms = OrderCalcMargin(ORDER_TYPE_SELL, sym, vmin, bid, m_sell);
   bool ok_pb = OrderCalcProfit(ORDER_TYPE_BUY, sym, vmin, ask, ask + 1.0, p_buy);
   bool ok_ps = OrderCalcProfit(ORDER_TYPE_SELL, sym, vmin, bid, bid - 1.0, p_sell);
   bool ok_mr = SymbolInfoMarginRate(sym, ORDER_TYPE_BUY, mr_init_buy, mr_maint_buy);
```

### R-03 · BLOCKED

Expected satu chart demo A→B→A, hash tetap, invalidasi generation/cache/sinyal lama, missing/invalid fail closed dan parity shift 1 dengan cutoff dan input sama. Actual hash Reader EX5 sama dengan laporan AG. Source iCustom di OnInit, generation input manual, IndicatorRelease di OnDeinit. Tidak ada jalur reload internal atau bukti invalidasi. A pertama period 5 dan A terakhir 7. Run tester terpisah tidak menguji parity. Chart tidak dijalankan. D tidak tersedia dan C tanpa dependency D. D01 membatasi penulisan harness ke Antigravity.

```txt
RK	0	22:58:06.841	Core 1	2026.12.14 00:00:00   TPV02_INIT|gen=1|tester=1|sym=XAUUSD|tf=15|provider=EAX_TPV\TPV_PinProviderA|period=5|has2=0|shift=0.2500
FE	0	22:58:06.841	Core 1	2026.12.17 23:59:59   TPV02_DEINIT|gen=1|provider=EAX_TPV\TPV_PinProviderA|reason=1|released=1
DF	0	22:58:13.275	Core 1	2026.12.14 00:00:00   TPV02_INIT|gen=2|tester=1|sym=XAUUSD|tf=15|provider=EAX_TPV\TPV_PinProviderB|period=5|has2=1|shift=0.2500
QQ	0	22:58:13.275	Core 1	2026.12.17 23:59:59   TPV02_DEINIT|gen=2|provider=EAX_TPV\TPV_PinProviderB|reason=1|released=1
DR	0	22:58:20.964	Core 1	2026.12.14 00:00:00   TPV02_INIT|gen=3|tester=1|sym=XAUUSD|tf=15|provider=EAX_TPV\TPV_PinProviderA|period=7|has2=0|shift=0.2500
JE	0	22:58:20.964	Core 1	2026.12.17 23:59:59   TPV02_DEINIT|gen=3|provider=EAX_TPV\TPV_PinProviderA|reason=1|released=1
PH	0	22:58:25.559	Core 1	2026.12.14 00:00:00   TPV02_INIT|gen=4|tester=1|sym=XAUUSD|tf=15|provider=EAX_TPV\TPV_PinProviderDOES_NOT_EXIST|period=5|has2=0|shift=0.2500
PM	0	22:58:30.631	Core 1	2026.12.14 00:00:00   TPV02_INIT|gen=5|tester=1|sym=XAUUSD|tf=15|provider=EAX_TPV\TPV_PinProviderC|period=5|has2=0|shift=0.2500
LJ	0	22:58:30.631	Core 1	2026.12.17 23:59:59   TPV02_DEINIT|gen=5|provider=EAX_TPV\TPV_PinProviderC|reason=1|released=1
```

### R-04 · Environment VERIFIED · D05 BLOCKED

```txt
git clone --no-checkout --single-branch --branch main https://github.com/aiakunriset-dot/eax-adaptive-mt5.git "$env:TEMP\eax-tpv29-isolated"
cd "$env:TEMP\eax-tpv29-isolated"
git rev-parse origin/main
ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a
git checkout --detach ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a
git status --short --branch
## HEAD (no branch)
git ls-files '*.mq5' '*.ex5'
mql5/Scripts/smoke/SmokeFail.mq5
mql5/Scripts/smoke/SmokeOk.mq5
```

Checkout asal bersih t/dukascopy-m1-pipeline 9bf63424452956b533fb532859a64ad878339629. EAX 0 EX5, EAX\_TPV 3 fixture, Examples 59, Free Indicators 12. Tidak ada kontrak produksi teridentifikasi. A/B/C buffer 0 direction, 1 signature. A int period default 5, sign(close\[i\]−close\[i+period\]), 1001+period×0.01. B int period 5 dan double shift 0.25, arah terbalik, 2002+period×0.01+shift×0.0001. C int period 5, arah +1, 3003+period×0.01. Examples/[RSI.mq](http://RSI.mq)5 reference saja, InpPeriodRSI int default 14, buffer 0 data, 1 dan 2 kalkulasi. Kontrak lainnya tidak diasumsikan.

```txt
Get-ChildItem MQL5/Indicators -Recurse -Filter *.ex5
TPV_PinProviderA, TPV_PinProviderB, TPV_PinProviderC, Accelerator, AD, ADX, ADXW, Alligator, AMA, ASI, ATR, Awesome_Oscillator, BB, Bears, Bulls, BW-ZoneTrade, CCI, CHO, CHV, ColorBars, ColorCandlesDaily, ColorLine, Custom Moving Average, DEMA, DeMarker, DPO, Envelopes, Force_Index, Fractals, FrAMA, Gator, Gator_2, Heiken_Ashi, Ichimoku, MACD, MarketFacilitationIndex, MFI, MI, Momentum, OBV, OsMA, ParabolicSAR, Price_Channel, PVT, ROC, RSI, RVI, StdDev, Stochastic, TEMA, TRIX, Ultimate_Oscillator, VIDYA, Volumes, VROC, WPR, W_AD, ZigZag, ZigzagColor, FlameChart, ChartPanel, SimplePanel, Camarilla Channel, DeMark Channel, Donchian Channel, Fibonacci Channel, Keltner Channel, MarketProfile Canvas, MarketProfile, MurreyMath Channel, NRTR Channel, Parabolic Channel, Pivot Channel, Woodie Channel
Get-ChildItem MQL5/*/EAX_TPV/* -File | Get-FileHash
CF413DF29E73756F000BF1BDCFB075182A8619F1F9DEDAEBAFC4A9F116334950 TPV_PinReader.ex5
69326E85B912BABD41D3999C73774ECD125DBF6E68D3FE874F040DF4C524F28B TPV_PinReader.mq5
3B61BAB77AA48754FDB2FE3BBD9BDABDE0B7D237F3A5FA015285BA3E9051E4F6 TPV_PinProviderA.ex5
4312627D3F36BD584491983A2D900258A5805F2AC10157A07C8F520AADD5E781 TPV_PinProviderA.mq5
C56756FC2580C1AC3780482B65C0BA374E30273CE326BF13D357020E22C46CD9 TPV_PinProviderB.ex5
1FCA8068BE6232172873CD82B71004F4C140E99BB1E1DE35065C14295401DD3A TPV_PinProviderB.mq5
3A61B57B27594C23B074F6F6EC0F3E147B82299C416E86660B02EA6A0AF3733A TPV_PinProviderC.ex5
B8BB9AE8BFCC3B51C4E91FF1B168B687B8CC785EAB50FDAD86E76F5046AD6D9E TPV_PinProviderC.mq5
```

## Targeted proof checkpoint

TPV29-CX-0209 · MDR-20261231-29 · DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED · D05 BLOCKED<br />Codex temporary owner authorization limited to non-trading isolated proof. D01 unchanged for production. Separate ca73bc3 worktree. Dukascopy clean. Proof, ChainC and LeafD compiled via native MetaEditor with 0 errors and 0 warnings each. A/B reused. R-03 BLOCKED. Initial portable chart loaded earlier build without PX evidence. Local tester twice reported “tester not started because the account is not specified”. Final build has no runtime evidence. R-01 PARTIAL. New native values DATA NOT AVAILABLE. Previous XAGUSD USD 50 per side remains historical. No orders. Await approval before interrupting active demo terminal for chart then local tester. Independent review pending.<br />C:\\EAX\\review-bundle\\[TPV29-CX-20270101-v2.zip](http://TPV29-CX-20270101-v2.zip) · 22 extracted hashes verified · SHA256 4AD57C5B2E6E1A5931C6A9E2EC659E990EAECF64A412F7413E00D0252FF57D74<br />Expected one chart A B A, missing and invalid BLOCK, C calling D, same binary and EURUSD M5 cutoff 2026-12-15 12:00 in local tester. Empty evidence check returned false across all checks.

```txt
4AD57C5B2E6E1A5931C6A9E2EC659E990EAECF64A412F7413E00D0252FF57D74
E7232E54716D418F6563054AD9A9B63311A114E43CC57E7F63260D579CBF4019 ChainC.ex5
6BCBB1D29D0EB53EB32421B10529D2C476505878ADF5843D85716AD352D9A9D8 ChainC.log
871BB28D9F10A2BE6E82CDBBFFBFB1F0D1ED559337AFAAAEFBF6ACA71AA66FB8 ChainC.mq5
072A48DF253E5149997DA0470C0444F9AD1E33EB39DB76A77B089AEC895951C2 chart.ini
6D62B6B07FC805B73C9F0759902F98163284D8CD7385F22C4B843C7A6DF23B21 check.py
3322FB22D7FBD7D134095F0C76A142A999E4789BF8174A9F10A49547D5AC28EA commands.txt
E7CCAE7910E2ABA2FF0506AB98372C5999DA085292698D56DD1E16C603951FAA LeafD.ex5
5DD7114D7A2DD5B60DD749695BB033C8E9A0C22471788CA6FA1294A7FDB7F579 LeafD.log
B8BB9AE8BFCC3B51C4E91FF1B168B687B8CC785EAB50FDAD86E76F5046AD6D9E LeafD.mq5
920B92778B1D726E5B089E0FB5B914B59406532E1584A91A6E7A46C1DE13CB2B portable.txt
B51DFF18859B5214BC3303F823AD4AD23C70BFB333C07FC79155879A5E7CF2B7 Proof.ex5
B7C97F5963C1CC2DC9AFBC2C8408E86371A5D1AD2096BD81125342666014E501 Proof.log
0AD07ADB0C84A590B22D11927CD6234B227149B9A5FC824531E6FC2D535E9842 Proof.mq5
1AACDFF12C9EEABCE660C995293946EB6B26DC04B24BEEBD26547355748F541F README.md
2D37466CEDB4E2C3641BF50ECAD5DA7962377CCC1259C4D92AA393F777F26EB6 red.txt
CA5294EB95CE808814C31EEB9EE1DEECE361EF2FD6098E4FCBF557156309DF3C scenario.txt
D15E5B996606CD36053AB32EF224E2A780B12745BDD50FB490501ED56074CF4C startup.txt
DD6FFD0DE5F2524DF6329452FDDEC5090E1221B787AFBA80182444990DE5BAC1 test.ini
3B61BAB77AA48754FDB2FE3BBD9BDABDE0B7D237F3A5FA015285BA3E9051E4F6 TPV_PinProviderA.ex5
4312627D3F36BD584491983A2D900258A5805F2AC10157A07C8F520AADD5E781 TPV_PinProviderA.mq5
C56756FC2580C1AC3780482B65C0BA374E30273CE326BF13D357020E22C46CD9 TPV_PinProviderB.ex5
1FCA8068BE6232172873CD82B71004F4C140E99BB1E1DE35065C14295401DD3A TPV_PinProviderB.mq5

```

### Reader source

```c++
#property tester_indicator "EAX_TPV\\TPV_PinProviderA.ex5"
#property tester_indicator "EAX_TPV\\TPV_PinProviderB.ex5"
#property tester_indicator "EAX_TPV\\ChainC.ex5"
int generation=0,h=INVALID_HANDLE,stamp=0;
double cache=EMPTY_VALUE;
bool signal=false,finished=false;
bool valid(int g){return signal && stamp==g && generation==g && h!=INVALID_HANDLE && cache!=EMPTY_VALUE;}
void reset(){
 int old=h;
 generation++;
 h=INVALID_HANDLE;
 stamp=0;
 cache=EMPTY_VALUE;
 signal=false;
 bool release=old!=INVALID_HANDLE && IndicatorRelease(old);
 PrintFormat("PX|reset g=%d old=%d release=%d handle=%d cacheEmpty=%d signal=%d",generation,old,release,h,cache==EMPTY_VALUE,signal);
}
bool probe(string name,int buf,double id,int expected){
 int prev=generation;
 reset();
 if(valid(prev)||valid(generation)||h!=INVALID_HANDLE||cache!=EMPTY_VALUE||signal)return false;
 ResetLastError();
 h=iCustom(_Symbol,PERIOD_M5,"EAX_TPV\\"+name);
 if(h==INVALID_HANDLE){
 PrintFormat("PX|%s BLOCK create err=%d",name,GetLastError());
 return name=="Absent"&&!valid(prev);
 }
 datetime bar=D'2026.12.15 11:55';
 int k=iBarShift(_Symbol,PERIOD_M5,bar,true);
 if(k<1||iTime(_Symbol,PERIOD_M5,k-1)!=bar+300)return false;
 double a[1],b[1];
 for(int i=0;i<50;i++){
 ResetLastError();
 if(CopyBuffer(h,1,k,1,b)==1 && CopyBuffer(h,buf,k,1,a)==1){
 if(buf!=0||MathAbs(b[0]-id)>0.000001||a[0]!=expected)return false;
 cache=a[0];stamp=generation;signal=true;
 PrintFormat("PX|g=%d h=%d stale=%d DATA %s EURUSD M5 cutoff=20261215T1200 bar=%s close=%.8f ref=%.8f dir=%g sig=%.6f",generation,h,valid(prev),name,TimeToString(bar),iClose(_Symbol,PERIOD_M5,k),iClose(_Symbol,PERIOD_M5,k+5),cache,b[0]);
 return valid(generation)&&!valid(prev);
 }
 int e=GetLastError();
 if(buf==9 && BarsCalculated(h)>k && CopyBuffer(h,0,k,1,a)==1){
 PrintFormat("PX|invalid buffer=9 BLOCK err=%d",e);
 return !valid(prev)&&!valid(generation);
 }
 Sleep(50);
 }
 return false;
}
void broker(string s){
 if(!SymbolSelect(s,true)){Print("PX|select failed ",s);return;}
 MqlTick q;
 if(!SymbolInfoTick(s,q)||q.bid<=0||q.ask<=0){Print("PX|quote failed ",s);return;}
 double v=SymbolInfoDouble(s,SYMBOL_VOLUME_MIN);
 PrintFormat("PX|META %s tick=%I64d bid=%.9f ask=%.9f account=%s leverage=%d",s,q.time_msc,q.bid,q.ask,AccountInfoString(ACCOUNT_CURRENCY),AccountInfoInteger(ACCOUNT_LEVERAGE));
 PrintFormat("PX|%s digits=%d point=%.10f ticksize=%.10f tv=%.10f profit=%.10f loss=%.10f contract=%.6f",s,SymbolInfoInteger(s,SYMBOL_DIGITS),SymbolInfoDouble(s,SYMBOL_POINT),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_SIZE),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE_PROFIT),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE_LOSS),SymbolInfoDouble(s,SYMBOL_TRADE_CONTRACT_SIZE));
 PrintFormat("PX|%s VOLUME_MIN=%.8f VOLUME_STEP=%.8f VOLUME_MAX=%.8f VOLUME_LIMIT=%.8f MARGIN_INITIAL=%.8f MARGIN_MAINTENANCE=%.8f MARGIN_HEDGED=%.8f",s,SymbolInfoDouble(s,SYMBOL_VOLUME_MIN),SymbolInfoDouble(s,SYMBOL_VOLUME_STEP),SymbolInfoDouble(s,SYMBOL_VOLUME_MAX),SymbolInfoDouble(s,SYMBOL_VOLUME_LIMIT),SymbolInfoDouble(s,SYMBOL_MARGIN_INITIAL),SymbolInfoDouble(s,SYMBOL_MARGIN_MAINTENANCE),SymbolInfoDouble(s,SYMBOL_MARGIN_HEDGED));
 PrintFormat("PX|%s TRADE_MODE=%I64d TRADE_CALC_MODE=%I64d TRADE_EXEMODE=%I64d FILLING_MODE=%I64d ORDER_MODE=%I64d EXPIRATION_MODE=%I64d ORDER_GTC_MODE=%I64d TRADE_STOPS_LEVEL=%I64d TRADE_FREEZE_LEVEL=%I64d",s,SymbolInfoInteger(s,SYMBOL_TRADE_MODE),SymbolInfoInteger(s,SYMBOL_TRADE_CALC_MODE),SymbolInfoInteger(s,SYMBOL_TRADE_EXEMODE),SymbolInfoInteger(s,SYMBOL_FILLING_MODE),SymbolInfoInteger(s,SYMBOL_ORDER_MODE),SymbolInfoInteger(s,SYMBOL_EXPIRATION_MODE),SymbolInfoInteger(s,SYMBOL_ORDER_GTC_MODE),SymbolInfoInteger(s,SYMBOL_TRADE_STOPS_LEVEL),SymbolInfoInteger(s,SYMBOL_TRADE_FREEZE_LEVEL));
 PrintFormat("PX|%s CURRENCY_BASE=%s CURRENCY_PROFIT=%s CURRENCY_MARGIN=%s",s,SymbolInfoString(s,SYMBOL_CURRENCY_BASE),SymbolInfoString(s,SYMBOL_CURRENCY_PROFIT),SymbolInfoString(s,SYMBOL_CURRENCY_MARGIN));
 PrintFormat("PX|%s SWAP_MODE=%I64d SWAP_ROLLOVER3DAYS=%I64d START_TIME=%I64d EXPIRATION_TIME=%I64d MARGIN_HEDGED_USE_LEG=%I64d",s,SymbolInfoInteger(s,SYMBOL_SWAP_MODE),SymbolInfoInteger(s,SYMBOL_SWAP_ROLLOVER3DAYS),SymbolInfoInteger(s,SYMBOL_START_TIME),SymbolInfoInteger(s,SYMBOL_EXPIRATION_TIME),SymbolInfoInteger(s,SYMBOL_MARGIN_HEDGED_USE_LEG));
 PrintFormat("PX|%s SWAP_LONG=%.8f SWAP_SHORT=%.8f SWAP_SUNDAY=%.8f SWAP_MONDAY=%.8f SWAP_TUESDAY=%.8f SWAP_WEDNESDAY=%.8f SWAP_THURSDAY=%.8f SWAP_FRIDAY=%.8f SWAP_SATURDAY=%.8f",s,SymbolInfoDouble(s,SYMBOL_SWAP_LONG),SymbolInfoDouble(s,SYMBOL_SWAP_SHORT),SymbolInfoDouble(s,SYMBOL_SWAP_SUNDAY),SymbolInfoDouble(s,SYMBOL_SWAP_MONDAY),SymbolInfoDouble(s,SYMBOL_SWAP_TUESDAY),SymbolInfoDouble(s,SYMBOL_SWAP_WEDNESDAY),SymbolInfoDouble(s,SYMBOL_SWAP_THURSDAY),SymbolInfoDouble(s,SYMBOL_SWAP_FRIDAY),SymbolInfoDouble(s,SYMBOL_SWAP_SATURDAY));
 for(int day=0;day<7;day++){
 datetime from,to;
 for(uint n=0;SymbolInfoSessionTrade(s,(ENUM_DAY_OF_WEEK)day,n,from,to);n++)
 PrintFormat("PX|%s day=%d trade=%d-%d",s,day,from,to);
 }
 for(int i=0;i<2;i++){
 ENUM_ORDER_TYPE side=i==0?ORDER_TYPE_BUY:ORDER_TYPE_SELL;
 double o=i==0?q.ask:q.bid,c=o+(i==0?1:-1),p=0,m=0,a=0,b=0;
 bool rate=SymbolInfoMarginRate(s,side,a,b);
 ResetLastError();
 bool ok=OrderCalcProfit(side,s,v,o,c,p);
 int err=GetLastError();
 ResetLastError();
 bool mk=OrderCalcMargin(side,s,v,o,m);
 int me=GetLastError();
 PrintFormat("PX|CALC %s %s v=%.6f open=%.8f close=%.8f delta=%.8f profit=%d/%.8f/%d margin=%d/%.8f/%d rate=%d/%.8f/%.8f",s,EnumToString(side),v,o,c,c-o,ok,p,err,mk,m,me,rate,a,b);
 }
}
int OnInit(){
 PrintFormat("PX|init mode=%d tester=%d symbol=%s",AccountInfoInteger(ACCOUNT_TRADE_MODE),MQLInfoInteger(MQL_TESTER),_Symbol);
 if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO||_Symbol!="EURUSD"||_Period!=PERIOD_M5)return INIT_FAILED;
 EventSetTimer(2);
 return INIT_SUCCEEDED;
}
void OnTimer(){
 if(finished)return;
 finished=true;
 int k=iBarShift(_Symbol,PERIOD_M5,D'2026.12.15 11:55',true);
 double diff=iClose(_Symbol,PERIOD_M5,k)-iClose(_Symbol,PERIOD_M5,k+5);
 int dir=diff>0?1:diff<0?-1:0;
 string a="TPV_PinProviderA",b="TPV_PinProviderB";
 bool ok=k>0 && probe(a,0,1001.05,dir)&&probe(b,0,2002.050025,-dir)&&probe(a,0,1001.05,dir)&&probe("Absent",0,0,0)&&probe(a,9,0,0)&&probe("ChainC",0,3003.05,1);
 reset();
 PrintFormat("PX|loader=%d k=%d err=%d",ok,k,GetLastError());
 {
 string names[]={"NAS100","XAUUSD","XAGUSD","JPN225","XTIUSD"};
 for(int i=0;i<5;i++)broker(names[i]);
 }
 Print("PX|END");
 ExpertRemove();
}

```

### ChainC source

```c++
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots 2
#property indicator_type1 DRAW_NONE
#property indicator_type2 DRAW_NONE
double a[],b[];
int d;
int OnInit(){
 SetIndexBuffer(0,a);SetIndexBuffer(1,b);
 d=iCustom(_Symbol,_Period,"EAX_TPV\\LeafD");
 PrintFormat("PX|C>D handle=%d",d);
 return d==INVALID_HANDLE?INIT_FAILED:INIT_SUCCEEDED;
}
int OnCalculate(const int n,const int prev,const int begin,const double &price[]){
 if(BarsCalculated(d)<n)return 0;
 if(CopyBuffer(d,0,0,n,a)!=n||CopyBuffer(d,1,0,n,b)!=n)return 0;
 return n;
}
void OnDeinit(const int reason){if(d!=INVALID_HANDLE)IndicatorRelease(d);}

```

## Final targeted evidence · supersedes 0209 runtime status

TPV29-CX-0221 \| MDR-20261231-29 \| ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a<br />Afterprime-Ltd demo USD build 6410. 2027-01-01 WIB. Isolated non-trading proof only.<br />R-03 VERIFIED for these fixtures and a single historical cutoff. Expected A/B/A (+1,-1,+1), stale=0, BLOCK on missing and invalid buffer, C reading D (+1). Actual identical DATA rows for chart and local tester, 2026-12-15 EURUSD M5 11:55 closed at 12:00, close 1.07413 vs 1.07334 five bars earlier. Different relative shifts 3269/144. Seven logical resets each. Handle 10 reused, release returned true for active chart handles. No claim of physical tester unloading. ChainC calls LeafD (renamed original C fixture), reader declares ChainC only for that chain. No production PIN/edge inference.<br />Final Proof.ex5 37052CC894B6DA969F81D194CEF31C8E922CAED69FDD9F79B95614FA0DB2A7B2 measured before and after each run. All three compiled files 0 errors and 0 warnings. A/B reused. No recompile during final pair.<br />First build in first/ showed chart missing error 4802 and tester fatal 565 on missing file. Final chart still tests actual missing file. Final tester rejects unknown name before iCustom using fixture manifest. This does not prove recovery if a declared file disappears. Buffer 9 blocked with 4806 in both. Tester exits on timer after PX\|END before new ticks. Historical read only.<br />R-01 VERIFIED for requested native demo snapshot. Expected positive successful BUY/SELL margin and profit with zero errors for favorable unit price changes. All ten chart results met these checks. CALC profit and margin each encode success/value/error. Rate fields encode success/initial/maintenance. XAGUSD 0.01 x 5000 x 1 = USD 50 each, matching measured tick economics. First JPN225 zero values rejected. After USDJPY quote available both sides USD 0.01 profit and USD 3.67 margin. No causal guarantee. Broker values are dated observations only. Tester quotes unavailable for four symbols at startup. Do not use tester for broker conclusions. Weekly trade sessions in seconds. Separate commissions and date-specific holiday overrides DATA NOT AVAILABLE.<br />No orders. D05 BLOCKED. All HOLD unchanged. Independent review pending. Previous portable diagnostics and red.txt are historical only. Run python [check.py](http://check.py) from the extracted folder.<br /><code>TPV29-CX-20270101-v3.zip SHA256 29890cf582b652ca0008238d9b33b56b76ff1a5461bc88a417eb9ee6181ef1b9</code>

### Final chart native log

```txt
37052CC894B6DA969F81D194CEF31C8E922CAED69FDD9F79B95614FA0DB2A7B2
37052CC894B6DA969F81D194CEF31C8E922CAED69FDD9F79B95614FA0DB2A7B2
EN	0	02:18:26.750	Proof (EURUSD,M5)	PX|init mode=0 tester=0 symbol=EURUSD
JK	0	02:18:28.753	Proof (EURUSD,M5)	PX|reset g=1 old=-1 release=0 handle=-1 cacheEmpty=1 signal=0
KF	0	02:18:29.113	Proof (EURUSD,M5)	PX|g=1 h=10 stale=0 DATA TPV_PinProviderA EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=1 sig=1001.050000
FO	0	02:18:29.113	Proof (EURUSD,M5)	PX|reset g=2 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
QH	0	02:18:29.263	Proof (EURUSD,M5)	PX|g=2 h=10 stale=0 DATA TPV_PinProviderB EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=-1 sig=2002.050025
KS	0	02:18:29.267	Proof (EURUSD,M5)	PX|reset g=3 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
FO	0	02:18:29.369	Proof (EURUSD,M5)	PX|g=3 h=10 stale=0 DATA TPV_PinProviderA EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=1 sig=1001.050000
KP	0	02:18:29.369	Proof (EURUSD,M5)	PX|reset g=4 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
CL	0	02:18:29.369	Proof (EURUSD,M5)	PX|Absent BLOCK create err=4802
RG	0	02:18:29.369	Proof (EURUSD,M5)	PX|reset g=5 old=-1 release=0 handle=-1 cacheEmpty=1 signal=0
OL	0	02:18:29.479	Proof (EURUSD,M5)	PX|invalid buffer=9 BLOCK err=4806
KI	0	02:18:29.479	Proof (EURUSD,M5)	PX|reset g=6 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
FH	0	02:18:29.646	ChainC (EURUSD,M5)	PX|C>D handle=10
GM	0	02:18:29.822	Proof (EURUSD,M5)	PX|g=6 h=10 stale=0 DATA ChainC EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=1 sig=3003.050000
PP	0	02:18:29.822	Proof (EURUSD,M5)	PX|reset g=7 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
HS	0	02:18:29.822	Proof (EURUSD,M5)	PX|loader=1 k=3269 err=0
JH	0	02:18:29.823	Proof (EURUSD,M5)	PX|META NAS100 tick=1798751909626 bid=27138.470000000 ask=27139.670000000 account=USD leverage=100
MJ	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 digits=2 point=0.0100000000 ticksize=0.0100000000 tv=0.0100000000 profit=0.0100000000 loss=0.0100000000 contract=1.000000
CS	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 VOLUME_MIN=0.10000000 VOLUME_STEP=0.10000000 VOLUME_MAX=1000.00000000 VOLUME_LIMIT=0.00000000 MARGIN_INITIAL=0.00000000 MARGIN_MAINTENANCE=0.00000000 MARGIN_HEDGED=0.00000000
MF	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 TRADE_MODE=4 TRADE_CALC_MODE=2 TRADE_EXEMODE=2 FILLING_MODE=2 ORDER_MODE=127 EXPIRATION_MODE=15 ORDER_GTC_MODE=0 TRADE_STOPS_LEVEL=0 TRADE_FREEZE_LEVEL=0
EL	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 CURRENCY_BASE=USD CURRENCY_PROFIT=USD CURRENCY_MARGIN=USD
LO	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 SWAP_MODE=3 SWAP_ROLLOVER3DAYS=5 START_TIME=0 EXPIRATION_TIME=0 MARGIN_HEDGED_USE_LEG=0
GM	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 SWAP_LONG=-6.48400000 SWAP_SHORT=1.09000000 SWAP_SUNDAY=0.00000000 SWAP_MONDAY=1.00000000 SWAP_TUESDAY=1.00000000 SWAP_WEDNESDAY=1.00000000 SWAP_THURSDAY=1.00000000 SWAP_FRIDAY=3.00000000 SWAP_SATURDAY=0.00000000
LM	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 day=1 trade=3600-86400
QF	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 day=2 trade=3600-86400
FN	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 day=3 trade=3600-86400
CG	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 day=4 trade=3600-86400
PH	0	02:18:29.823	Proof (EURUSD,M5)	PX|NAS100 day=5 trade=3600-86400
HL	0	02:18:29.823	Proof (EURUSD,M5)	PX|CALC NAS100 ORDER_TYPE_BUY v=0.100000 open=27139.67000000 close=27140.67000000 delta=1.00000000 profit=1/0.10000000/0 margin=1/27.14000000/0 rate=1/0.01000000/0.00000000
HI	0	02:18:29.823	Proof (EURUSD,M5)	PX|CALC NAS100 ORDER_TYPE_SELL v=0.100000 open=27138.47000000 close=27137.47000000 delta=-1.00000000 profit=1/0.10000000/0 margin=1/27.14000000/0 rate=1/0.01000000/0.00000000
FP	0	02:18:29.823	Proof (EURUSD,M5)	PX|META XAUUSD tick=1798751909223 bid=3578.450000000 ask=3578.620000000 account=USD leverage=100
PN	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD digits=2 point=0.0100000000 ticksize=0.0100000000 tv=1.0000000000 profit=1.0000000000 loss=1.0000000000 contract=100.000000
FH	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD VOLUME_MIN=0.01000000 VOLUME_STEP=0.01000000 VOLUME_MAX=100.00000000 VOLUME_LIMIT=0.00000000 MARGIN_INITIAL=0.00000000 MARGIN_MAINTENANCE=0.00000000 MARGIN_HEDGED=0.00000000
RR	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD TRADE_MODE=4 TRADE_CALC_MODE=2 TRADE_EXEMODE=2 FILLING_MODE=2 ORDER_MODE=127 EXPIRATION_MODE=15 ORDER_GTC_MODE=0 TRADE_STOPS_LEVEL=0 TRADE_FREEZE_LEVEL=0
PL	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD CURRENCY_BASE=XAU CURRENCY_PROFIT=USD CURRENCY_MARGIN=USD
CH	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD SWAP_MODE=1 SWAP_ROLLOVER3DAYS=3 START_TIME=0 EXPIRATION_TIME=0 MARGIN_HEDGED_USE_LEG=0
HI	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD SWAP_LONG=-62.00700000 SWAP_SHORT=26.55100000 SWAP_SUNDAY=0.00000000 SWAP_MONDAY=1.00000000 SWAP_TUESDAY=1.00000000 SWAP_WEDNESDAY=3.00000000 SWAP_THURSDAY=1.00000000 SWAP_FRIDAY=1.00000000 SWAP_SATURDAY=0.00000000
HI	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD day=1 trade=3900-86280
MF	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD day=2 trade=3900-86280
RO	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD day=3 trade=3900-86280
GG	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD day=4 trade=3900-86280
RL	0	02:18:29.823	Proof (EURUSD,M5)	PX|XAUUSD day=5 trade=3900-86040
CH	0	02:18:29.824	Proof (EURUSD,M5)	PX|CALC XAUUSD ORDER_TYPE_BUY v=0.010000 open=3578.62000000 close=3579.62000000 delta=1.00000000 profit=1/1.00000000/0 margin=1/35.79000000/0 rate=1/0.01000000/0.00000000
MQ	0	02:18:29.824	Proof (EURUSD,M5)	PX|CALC XAUUSD ORDER_TYPE_SELL v=0.010000 open=3578.45000000 close=3577.45000000 delta=-1.00000000 profit=1/1.00000000/0 margin=1/35.78000000/0 rate=1/0.01000000/0.00000000
EK	0	02:18:29.824	Proof (EURUSD,M5)	PX|META XAGUSD tick=1798751882160 bid=42.417000000 ask=42.443000000 account=USD leverage=100
RE	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD digits=3 point=0.0010000000 ticksize=0.0010000000 tv=5.0000000000 profit=5.0000000000 loss=5.0000000000 contract=5000.000000
EP	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD VOLUME_MIN=0.01000000 VOLUME_STEP=0.01000000 VOLUME_MAX=100.00000000 VOLUME_LIMIT=0.00000000 MARGIN_INITIAL=0.00000000 MARGIN_MAINTENANCE=0.00000000 MARGIN_HEDGED=0.00000000
QL	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD TRADE_MODE=4 TRADE_CALC_MODE=2 TRADE_EXEMODE=2 FILLING_MODE=2 ORDER_MODE=127 EXPIRATION_MODE=15 ORDER_GTC_MODE=0 TRADE_STOPS_LEVEL=0 TRADE_FREEZE_LEVEL=0
IF	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD CURRENCY_BASE=XAG CURRENCY_PROFIT=USD CURRENCY_MARGIN=USD
LS	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD SWAP_MODE=1 SWAP_ROLLOVER3DAYS=3 START_TIME=0 EXPIRATION_TIME=0 MARGIN_HEDGED_USE_LEG=0
QF	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD SWAP_LONG=-9.41680000 SWAP_SHORT=2.75710000 SWAP_SUNDAY=0.00000000 SWAP_MONDAY=1.00000000 SWAP_TUESDAY=1.00000000 SWAP_WEDNESDAY=3.00000000 SWAP_THURSDAY=1.00000000 SWAP_FRIDAY=1.00000000 SWAP_SATURDAY=0.00000000
CG	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD day=1 trade=3900-86280
RN	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD day=2 trade=3900-86280
ME	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD day=3 trade=3900-86280
DM	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD day=4 trade=3900-86280
MD	0	02:18:29.824	Proof (EURUSD,M5)	PX|XAGUSD day=5 trade=3900-86040
PM	0	02:18:29.824	Proof (EURUSD,M5)	PX|CALC XAGUSD ORDER_TYPE_BUY v=0.010000 open=42.44300000 close=43.44300000 delta=1.00000000 profit=1/50.00000000/0 margin=1/21.22000000/0 rate=1/0.01000000/0.00000000
FK	0	02:18:29.824	Proof (EURUSD,M5)	PX|CALC XAGUSD ORDER_TYPE_SELL v=0.010000 open=42.41700000 close=41.41700000 delta=-1.00000000 profit=1/50.00000000/0 margin=1/21.21000000/0 rate=1/0.01000000/0.00000000
NL	0	02:18:29.932	Proof (EURUSD,M5)	PX|cross=USDJPY bid=162.92800000 ask=162.93200000 time=1798751907808
CN	0	02:18:29.932	Proof (EURUSD,M5)	PX|META JPN225 tick=1798751909626 bid=59802.120000000 ask=59807.980000000 account=USD leverage=100
HP	0	02:18:29.932	Proof (EURUSD,M5)	PX|JPN225 digits=2 point=0.0100000000 ticksize=0.0100000000 tv=0.0000613753 profit=0.0000613753 loss=0.0000613768 contract=1.000000
KI	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 VOLUME_MIN=1.00000000 VOLUME_STEP=1.00000000 VOLUME_MAX=25000.00000000 VOLUME_LIMIT=0.00000000 MARGIN_INITIAL=0.00000000 MARGIN_MAINTENANCE=0.00000000 MARGIN_HEDGED=0.00000000
ML	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 TRADE_MODE=4 TRADE_CALC_MODE=2 TRADE_EXEMODE=2 FILLING_MODE=2 ORDER_MODE=127 EXPIRATION_MODE=15 ORDER_GTC_MODE=0 TRADE_STOPS_LEVEL=0 TRADE_FREEZE_LEVEL=0
FR	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 CURRENCY_BASE=JPY CURRENCY_PROFIT=JPY CURRENCY_MARGIN=JPY
DF	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 SWAP_MODE=3 SWAP_ROLLOVER3DAYS=5 START_TIME=0 EXPIRATION_TIME=0 MARGIN_HEDGED_USE_LEG=0
IG	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 SWAP_LONG=-6.78300000 SWAP_SHORT=0.35800000 SWAP_SUNDAY=0.00000000 SWAP_MONDAY=1.00000000 SWAP_TUESDAY=1.00000000 SWAP_WEDNESDAY=1.00000000 SWAP_THURSDAY=1.00000000 SWAP_FRIDAY=3.00000000 SWAP_SATURDAY=0.00000000
LF	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 day=1 trade=3600-86400
IO	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 day=2 trade=3600-86400
FP	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 day=3 trade=3600-86400
KH	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 day=4 trade=3600-86400
PQ	0	02:18:29.933	Proof (EURUSD,M5)	PX|JPN225 day=5 trade=3600-86400
QD	0	02:18:29.933	Proof (EURUSD,M5)	PX|CALC JPN225 ORDER_TYPE_BUY v=1.000000 open=59807.98000000 close=59808.98000000 delta=1.00000000 profit=1/0.01000000/0 margin=1/3.67000000/0 rate=1/0.01000000/0.00000000
LM	0	02:18:29.933	Proof (EURUSD,M5)	PX|CALC JPN225 ORDER_TYPE_SELL v=1.000000 open=59802.12000000 close=59801.12000000 delta=-1.00000000 profit=1/0.01000000/0 margin=1/3.67000000/0 rate=1/0.01000000/0.00000000
EK	0	02:18:29.933	Proof (EURUSD,M5)	PX|META XTIUSD tick=1798751909525 bid=80.747000000 ask=80.769000000 account=USD leverage=100
PG	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD digits=3 point=0.0010000000 ticksize=0.0010000000 tv=0.1000000000 profit=0.1000000000 loss=0.1000000000 contract=100.000000
ES	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD VOLUME_MIN=0.01000000 VOLUME_STEP=0.01000000 VOLUME_MAX=1000.00000000 VOLUME_LIMIT=0.00000000 MARGIN_INITIAL=0.00000000 MARGIN_MAINTENANCE=0.00000000 MARGIN_HEDGED=0.00000000
KM	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD TRADE_MODE=4 TRADE_CALC_MODE=2 TRADE_EXEMODE=2 FILLING_MODE=2 ORDER_MODE=127 EXPIRATION_MODE=15 ORDER_GTC_MODE=0 TRADE_STOPS_LEVEL=0 TRADE_FREEZE_LEVEL=0
CE	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD CURRENCY_BASE=USD CURRENCY_PROFIT=USD CURRENCY_MARGIN=USD
NS	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD SWAP_MODE=3 SWAP_ROLLOVER3DAYS=5 START_TIME=0 EXPIRATION_TIME=0 MARGIN_HEDGED_USE_LEG=0
MP	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD SWAP_LONG=0.92100000 SWAP_SHORT=-3.37700000 SWAP_SUNDAY=0.00000000 SWAP_MONDAY=1.00000000 SWAP_TUESDAY=1.00000000 SWAP_WEDNESDAY=1.00000000 SWAP_THURSDAY=1.00000000 SWAP_FRIDAY=3.00000000 SWAP_SATURDAY=0.00000000
NQ	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD day=1 trade=3600-86400
ON	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD day=2 trade=3600-86400
DG	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD day=3 trade=3600-86400
EL	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD day=4 trade=3600-86400
RD	0	02:18:29.933	Proof (EURUSD,M5)	PX|XTIUSD day=5 trade=3600-86400
PP	0	02:18:29.933	Proof (EURUSD,M5)	PX|CALC XTIUSD ORDER_TYPE_BUY v=0.010000 open=80.76900000 close=81.76900000 delta=1.00000000 profit=1/1.00000000/0 margin=1/12.12000000/0 rate=1/0.15000000/0.00000000
GI	0	02:18:29.933	Proof (EURUSD,M5)	PX|CALC XTIUSD ORDER_TYPE_SELL v=0.010000 open=80.74700000 close=79.74700000 delta=-1.00000000 profit=1/1.00000000/0 margin=1/12.11000000/0 rate=1/0.15000000/0.00000000
MO	0	02:18:29.933	Proof (EURUSD,M5)	PX|END

```

### Final local tester log

```txt
37052CC894B6DA969F81D194CEF31C8E922CAED69FDD9F79B95614FA0DB2A7B2
RI	0	02:19:21.480	Core 1	program file added: Indicators\EAX_TPV\LeafD.ex5. 7696 bytes loaded
GK	0	02:19:21.480	Core 1	program file added: Indicators\EAX_TPV\ChainC.ex5. 8418 bytes loaded
LL	0	02:19:21.480	Core 1	program file added: Indicators\EAX_TPV\TPV_PinProviderB.ex5. 8324 bytes loaded
HS	0	02:19:21.480	Core 1	program file added: Indicators\EAX_TPV\TPV_PinProviderA.ex5. 8448 bytes loaded
CO	0	02:19:21.480	Core 1	2026.12.16 00:00:00   PX|init mode=0 tester=1 symbol=EURUSD
HI	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=1 old=-1 release=0 handle=-1 cacheEmpty=1 signal=0
JH	0	02:19:21.480	Core 1	program file added: \Indicators\EAX_TPV\TPV_PinProviderA.ex5. 8448 bytes loaded
JG	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|g=1 h=10 stale=0 DATA TPV_PinProviderA EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=1 sig=1001.050000
EL	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=2 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
DK	0	02:19:21.480	Core 1	program file added: \Indicators\EAX_TPV\TPV_PinProviderB.ex5. 8324 bytes loaded
HI	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|g=2 h=10 stale=0 DATA TPV_PinProviderB EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=-1 sig=2002.050025
LS	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=3 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
NM	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|g=3 h=10 stale=0 DATA TPV_PinProviderA EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=1 sig=1001.050000
ME	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=4 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
RK	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|Absent BLOCK manifest
HM	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=5 old=-1 release=0 handle=-1 cacheEmpty=1 signal=0
MP	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|invalid buffer=9 BLOCK err=4806
KD	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=6 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
KG	0	02:19:21.480	Core 1	program file added: \Indicators\EAX_TPV\ChainC.ex5. 8418 bytes loaded
JM	0	02:19:21.480	Core 1	program file added: \Indicators\EAX_TPV\LeafD.ex5. 7696 bytes loaded
NN	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|C>D handle=10
IE	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|g=6 h=10 stale=0 DATA ChainC EURUSD M5 cutoff=20261215T1200 bar=2026.12.15 11:55 close=1.07413000 ref=1.07334000 dir=1 sig=3003.050000
LI	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|reset g=7 old=10 release=1 handle=-1 cacheEmpty=1 signal=0
GH	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|loader=1 k=144 err=0
QD	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|quote failed NAS100
NN	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|quote failed XAUUSD
FR	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|quote failed XAGUSD
NI	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|cross=USDJPY bid=161.75000000 ask=161.84900000 time=1797379500000
GH	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|META JPN225 tick=1797382800000 bid=57736.480000000 ask=57781.840000000 account=USD leverage=100
GK	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 digits=2 point=0.0100000000 ticksize=0.0100000000 tv=0.0000617860 profit=0.0000617860 loss=0.0000618238 contract=1.000000
LP	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 VOLUME_MIN=1.00000000 VOLUME_STEP=1.00000000 VOLUME_MAX=25000.00000000 VOLUME_LIMIT=0.00000000 MARGIN_INITIAL=0.00000000 MARGIN_MAINTENANCE=0.00000000 MARGIN_HEDGED=0.00000000
HR	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 TRADE_MODE=4 TRADE_CALC_MODE=2 TRADE_EXEMODE=2 FILLING_MODE=2 ORDER_MODE=127 EXPIRATION_MODE=15 ORDER_GTC_MODE=0 TRADE_STOPS_LEVEL=0 TRADE_FREEZE_LEVEL=0
IH	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 CURRENCY_BASE=JPY CURRENCY_PROFIT=JPY CURRENCY_MARGIN=JPY
MK	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 SWAP_MODE=3 SWAP_ROLLOVER3DAYS=5 START_TIME=0 EXPIRATION_TIME=0 MARGIN_HEDGED_USE_LEG=0
RK	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 SWAP_LONG=-6.78300000 SWAP_SHORT=0.35800000 SWAP_SUNDAY=0.00000000 SWAP_MONDAY=1.00000000 SWAP_TUESDAY=1.00000000 SWAP_WEDNESDAY=1.00000000 SWAP_THURSDAY=1.00000000 SWAP_FRIDAY=3.00000000 SWAP_SATURDAY=0.00000000
QD	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 day=1 trade=3600-86400
NN	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 day=2 trade=3600-86400
KP	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 day=3 trade=3600-86400
DE	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 day=4 trade=3600-86400
EO	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|JPN225 day=5 trade=3600-86400
GO	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|CALC JPN225 ORDER_TYPE_BUY v=1.000000 open=57781.84000000 close=57782.84000000 delta=1.00000000 profit=1/0.01000000/0 margin=1/3.57000000/0 rate=1/0.01000000/0.00000000
LK	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|CALC JPN225 ORDER_TYPE_SELL v=1.000000 open=57736.48000000 close=57735.48000000 delta=-1.00000000 profit=1/0.01000000/0 margin=1/3.57000000/0 rate=1/0.01000000/0.00000000
II	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|quote failed XTIUSD
DS	0	02:19:21.480	Core 1	2026.12.16 00:00:02   PX|END
37052CC894B6DA969F81D194CEF31C8E922CAED69FDD9F79B95614FA0DB2A7B2

```

### Final reader source

```c++
#property tester_indicator "EAX_TPV\\TPV_PinProviderA.ex5"
#property tester_indicator "EAX_TPV\\TPV_PinProviderB.ex5"
#property tester_indicator "EAX_TPV\\ChainC.ex5"
int generation=0,h=INVALID_HANDLE,stamp=0;
double cache=EMPTY_VALUE;
bool signal=false,finished=false;
bool valid(int g){return signal && stamp==g && generation==g && h!=INVALID_HANDLE && cache!=EMPTY_VALUE;}
void reset(){
 int old=h;
 generation++;
 h=INVALID_HANDLE;
 stamp=0;
 cache=EMPTY_VALUE;
 signal=false;
 bool release=old!=INVALID_HANDLE && IndicatorRelease(old);
 PrintFormat("PX|reset g=%d old=%d release=%d handle=%d cacheEmpty=%d signal=%d",generation,old,release,h,cache==EMPTY_VALUE,signal);
}
bool probe(string name,int buf,double id,int expected){
 int prev=generation;
 reset();
 if(valid(prev)||valid(generation)||h!=INVALID_HANDLE||cache!=EMPTY_VALUE||signal)return false;
 ResetLastError();
 // A missing file terminates this tester build before iCustom returns.
 if(MQLInfoInteger(MQL_TESTER) && name!="TPV_PinProviderA" && name!="TPV_PinProviderB" && name!="ChainC"){
 PrintFormat("PX|%s BLOCK manifest",name);
 return name=="Absent"&&!valid(prev)&&!valid(generation);
 }
 h=iCustom(_Symbol,PERIOD_M5,"EAX_TPV\\"+name);
 if(h==INVALID_HANDLE){
 PrintFormat("PX|%s BLOCK create err=%d",name,GetLastError());
 return name=="Absent"&&!valid(prev);
 }
 datetime bar=D'2026.12.15 11:55';
 int k=iBarShift(_Symbol,PERIOD_M5,bar,true);
 if(k<1||iTime(_Symbol,PERIOD_M5,k-1)!=bar+300)return false;
 double a[1],b[1];
 for(int i=0;i<50;i++){
 ResetLastError();
 if(CopyBuffer(h,1,k,1,b)==1 && CopyBuffer(h,buf,k,1,a)==1){
 if(buf!=0||MathAbs(b[0]-id)>0.000001||a[0]!=expected)return false;
 cache=a[0];stamp=generation;signal=true;
 PrintFormat("PX|g=%d h=%d stale=%d DATA %s EURUSD M5 cutoff=20261215T1200 bar=%s close=%.8f ref=%.8f dir=%g sig=%.6f",generation,h,valid(prev),name,TimeToString(bar),iClose(_Symbol,PERIOD_M5,k),iClose(_Symbol,PERIOD_M5,k+5),cache,b[0]);
 return valid(generation)&&!valid(prev);
 }
 int e=GetLastError();
 if(buf==9 && BarsCalculated(h)>k && CopyBuffer(h,0,k,1,a)==1){
 PrintFormat("PX|invalid buffer=9 BLOCK err=%d",e);
 return !valid(prev)&&!valid(generation);
 }
 Sleep(50);
 }
 return false;
}
void broker(string s){
 if(!SymbolSelect(s,true)){Print("PX|select failed ",s);return;}
 if(SymbolInfoString(s,SYMBOL_CURRENCY_PROFIT)!=AccountInfoString(ACCOUNT_CURRENCY)){
 string cross=AccountInfoString(ACCOUNT_CURRENCY)+SymbolInfoString(s,SYMBOL_CURRENCY_PROFIT);
 MqlTick fx={};
 if(SymbolSelect(cross,true)){
 for(int n=0;n<100;n++){
 if(SymbolInfoTick(cross,fx)&&fx.bid>0&&SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE)>0)break;
 Sleep(100);
 }
 PrintFormat("PX|cross=%s bid=%.8f ask=%.8f time=%I64d",cross,fx.bid,fx.ask,fx.time_msc);
 }
 }
 MqlTick q;
 if(!SymbolInfoTick(s,q)||q.bid<=0||q.ask<=0){Print("PX|quote failed ",s);return;}
 double v=SymbolInfoDouble(s,SYMBOL_VOLUME_MIN);
 PrintFormat("PX|META %s tick=%I64d bid=%.9f ask=%.9f account=%s leverage=%d",s,q.time_msc,q.bid,q.ask,AccountInfoString(ACCOUNT_CURRENCY),AccountInfoInteger(ACCOUNT_LEVERAGE));
 PrintFormat("PX|%s digits=%d point=%.10f ticksize=%.10f tv=%.10f profit=%.10f loss=%.10f contract=%.6f",s,SymbolInfoInteger(s,SYMBOL_DIGITS),SymbolInfoDouble(s,SYMBOL_POINT),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_SIZE),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE_PROFIT),SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE_LOSS),SymbolInfoDouble(s,SYMBOL_TRADE_CONTRACT_SIZE));
 PrintFormat("PX|%s VOLUME_MIN=%.8f VOLUME_STEP=%.8f VOLUME_MAX=%.8f VOLUME_LIMIT=%.8f MARGIN_INITIAL=%.8f MARGIN_MAINTENANCE=%.8f MARGIN_HEDGED=%.8f",s,SymbolInfoDouble(s,SYMBOL_VOLUME_MIN),SymbolInfoDouble(s,SYMBOL_VOLUME_STEP),SymbolInfoDouble(s,SYMBOL_VOLUME_MAX),SymbolInfoDouble(s,SYMBOL_VOLUME_LIMIT),SymbolInfoDouble(s,SYMBOL_MARGIN_INITIAL),SymbolInfoDouble(s,SYMBOL_MARGIN_MAINTENANCE),SymbolInfoDouble(s,SYMBOL_MARGIN_HEDGED));
 PrintFormat("PX|%s TRADE_MODE=%I64d TRADE_CALC_MODE=%I64d TRADE_EXEMODE=%I64d FILLING_MODE=%I64d ORDER_MODE=%I64d EXPIRATION_MODE=%I64d ORDER_GTC_MODE=%I64d TRADE_STOPS_LEVEL=%I64d TRADE_FREEZE_LEVEL=%I64d",s,SymbolInfoInteger(s,SYMBOL_TRADE_MODE),SymbolInfoInteger(s,SYMBOL_TRADE_CALC_MODE),SymbolInfoInteger(s,SYMBOL_TRADE_EXEMODE),SymbolInfoInteger(s,SYMBOL_FILLING_MODE),SymbolInfoInteger(s,SYMBOL_ORDER_MODE),SymbolInfoInteger(s,SYMBOL_EXPIRATION_MODE),SymbolInfoInteger(s,SYMBOL_ORDER_GTC_MODE),SymbolInfoInteger(s,SYMBOL_TRADE_STOPS_LEVEL),SymbolInfoInteger(s,SYMBOL_TRADE_FREEZE_LEVEL));
 PrintFormat("PX|%s CURRENCY_BASE=%s CURRENCY_PROFIT=%s CURRENCY_MARGIN=%s",s,SymbolInfoString(s,SYMBOL_CURRENCY_BASE),SymbolInfoString(s,SYMBOL_CURRENCY_PROFIT),SymbolInfoString(s,SYMBOL_CURRENCY_MARGIN));
 PrintFormat("PX|%s SWAP_MODE=%I64d SWAP_ROLLOVER3DAYS=%I64d START_TIME=%I64d EXPIRATION_TIME=%I64d MARGIN_HEDGED_USE_LEG=%I64d",s,SymbolInfoInteger(s,SYMBOL_SWAP_MODE),SymbolInfoInteger(s,SYMBOL_SWAP_ROLLOVER3DAYS),SymbolInfoInteger(s,SYMBOL_START_TIME),SymbolInfoInteger(s,SYMBOL_EXPIRATION_TIME),SymbolInfoInteger(s,SYMBOL_MARGIN_HEDGED_USE_LEG));
 PrintFormat("PX|%s SWAP_LONG=%.8f SWAP_SHORT=%.8f SWAP_SUNDAY=%.8f SWAP_MONDAY=%.8f SWAP_TUESDAY=%.8f SWAP_WEDNESDAY=%.8f SWAP_THURSDAY=%.8f SWAP_FRIDAY=%.8f SWAP_SATURDAY=%.8f",s,SymbolInfoDouble(s,SYMBOL_SWAP_LONG),SymbolInfoDouble(s,SYMBOL_SWAP_SHORT),SymbolInfoDouble(s,SYMBOL_SWAP_SUNDAY),SymbolInfoDouble(s,SYMBOL_SWAP_MONDAY),SymbolInfoDouble(s,SYMBOL_SWAP_TUESDAY),SymbolInfoDouble(s,SYMBOL_SWAP_WEDNESDAY),SymbolInfoDouble(s,SYMBOL_SWAP_THURSDAY),SymbolInfoDouble(s,SYMBOL_SWAP_FRIDAY),SymbolInfoDouble(s,SYMBOL_SWAP_SATURDAY));
 for(int day=0;day<7;day++){
 datetime from,to;
 for(uint n=0;SymbolInfoSessionTrade(s,(ENUM_DAY_OF_WEEK)day,n,from,to);n++)
 PrintFormat("PX|%s day=%d trade=%d-%d",s,day,from,to);
 }
 for(int i=0;i<2;i++){
 ENUM_ORDER_TYPE side=i==0?ORDER_TYPE_BUY:ORDER_TYPE_SELL;
 double o=i==0?q.ask:q.bid,c=o+(i==0?1:-1),p=0,m=0,a=0,b=0;
 bool rate=SymbolInfoMarginRate(s,side,a,b);
 ResetLastError();
 bool ok=OrderCalcProfit(side,s,v,o,c,p);
 int err=GetLastError();
 ResetLastError();
 bool mk=OrderCalcMargin(side,s,v,o,m);
 int me=GetLastError();
 PrintFormat("PX|CALC %s %s v=%.6f open=%.8f close=%.8f delta=%.8f profit=%d/%.8f/%d margin=%d/%.8f/%d rate=%d/%.8f/%.8f",s,EnumToString(side),v,o,c,c-o,ok,p,err,mk,m,me,rate,a,b);
 }
}
int OnInit(){
 PrintFormat("PX|init mode=%d tester=%d symbol=%s",AccountInfoInteger(ACCOUNT_TRADE_MODE),MQLInfoInteger(MQL_TESTER),_Symbol);
 if(AccountInfoInteger(ACCOUNT_TRADE_MODE)!=ACCOUNT_TRADE_MODE_DEMO||_Symbol!="EURUSD"||_Period!=PERIOD_M5)return INIT_FAILED;
 EventSetTimer(2);
 return INIT_SUCCEEDED;
}
void OnTimer(){
 if(finished)return;
 finished=true;
 int k=iBarShift(_Symbol,PERIOD_M5,D'2026.12.15 11:55',true);
 double diff=iClose(_Symbol,PERIOD_M5,k)-iClose(_Symbol,PERIOD_M5,k+5);
 int dir=diff>0?1:diff<0?-1:0;
 string a="TPV_PinProviderA",b="TPV_PinProviderB";
 bool ok=k>0 && probe(a,0,1001.05,dir)&&probe(b,0,2002.050025,-dir)&&probe(a,0,1001.05,dir)&&probe("Absent",0,0,0)&&probe(a,9,0,0)&&probe("ChainC",0,3003.05,1);
 reset();
 PrintFormat("PX|loader=%d k=%d err=%d",ok,k,GetLastError());
 {
 string names[]={"NAS100","XAUUSD","XAGUSD","JPN225","XTIUSD"};
 for(int i=0;i<5;i++)broker(names[i]);
 }
 Print("PX|END");
 ExpertRemove();
}

```

### Tooling verification addendum · 2027-01-01 WIB

CX-0221 artifact recovery: original ZIP v3 SHA256 MATCH; 31/31 manifest members verified, 3/3 corrupt/missing/unsafe-path controls rejected; 4/4 DATA parity. Full v3 manifest and final source hash now available in linked journal. Archived Proof/ChainC/LeafD compile logs recovered (all 0 errors/0 warnings); not a fresh build. A/B compile logs and TPV-03/04/06 unittest sources/logs absent. [check.py](http://check.py) prints failed broker pairs without asserting them, so its exit code alone is insufficient. XAGUSD USD50 supersedes historical USD5. Physical contract and runtime gaps unchanged.

<mention url="https://app.notion.com/p/448fe767ef7a8192b281db060907a196">20270101 · Codex · Final Tooling Integration Verification · PARTIAL · HOLD</mention>

### Native MCP continuation · 2027-01-01 WIB

Evidence-integrity continuation: original CX-0221 ZIP still unchanged. Three packaging pairs produced identical canonical hashes. Bounded 68-state artifact check accepts original and rejects 31 single-file deletions, 31 corruptions, 5 unsafe extra paths (67/67 controls). Not a product/runtime correctness proof or exhaustive archive parser proof. Existing synthetic unittest source/log gaps remain.

<mention url="https://app.notion.com/p/448fe767ef7a816cb00dfb02fe0a6d8b">20270101 · Codex · Native MCP Benchmark 12/12 · Terminal pending · HOLD</mention>

### WP01 targeted remediation · 2027-01-01 WIB · F1 / F2 / F5

Scope: isolated non-trading proof at baseline MDR-20270101-01 / <code>ff8d082411ed03a327cbfb6ba46007e49f541c31</code>. Parent development branch source was inspected read-only. No production/main/MDR/strategy/order/G7 changes. LOGICAL DESIGN FROZEN / DEVELOPMENT HOLD / G7 SEALED / NOT READY / DISARMED. This addendum supersedes earlier WP01 F1/F2 test implications only within the scoped fixture; F3/F4/F6 were not repeated.

#### Repaired source and native F1/F2 evidence

Sources are in <code>reports/wp01-20270101/checkout/proof/wp01-remediation/</code>; exact native compiled copies are under <code>reports/wp01-20270101/remediation-artifacts/native-sources/</code>. Baseline adapter preserves original Bind/Accept behavior while instrumenting native IndicatorCreate/Release and injecting only TF2/TF3 creation failures.

| Case | Command/result | Actual evidence |
| --- | --- | --- |
| RED | <code>python render.py baseline</code>; native compile/start/collect <code>R1Baseline</code> | Tester run 7725679406330051422; compile 0 errors/0 warnings; 18 named violations. TF2 failure left provider A while a B fingerprint was read; A-to-B then TF3 failure also leaked published logical ownership. Cached generation 5 observation consumed at generation 7. |
| F1/F2 GREEN | <code>python render.py fixed</code>; native compile/start/collect <code>R1Fixed</code> | Run 7725680118354372436; 0 errors/0 warnings. TF2 failure: provider -1, owned 0, one temp created, four releases, then A restored at generation 3. TF3: provider -1, owned 0, two temps created, five releases, A restored at generation 5. No eligibility on incomplete set. Final failures 0, logical created/released 18/18. |
| F2 actual-consumer mutation | <code>python render.py mutant</code>; native compile/start/collect <code>R1ConsumeMutant</code> | Run 7725681524254270425; mutation removes only stored-generation equality from actual Consume. Old observation is accepted; two named violations; failures 2. Mutation killed through actual ReadObservation → cached Observation → Consume after A/B/A. |
| Native release acknowledgment | <code>python render.py chart</code>; chart/collect/close <code>R1FixedChart</code> | Chart 141398049843220 closed by exact ID; tester=0; 18/18 IndicatorRelease API acknowledgments; failures=0. Physical calculation-block memory reclamation is NOT MEASURED. |

All tester scenarios are timer/history handle-consumer diagnostics with 0 bars/ticks and 0 trades/deals; prior sufficient synthetic tick-stream proof was not repeated. This evidence does not claim real-tick or production PIN compatibility.

Fixed native source SHA256: <code>4a6d7abc927d0ba4b788425967796b8037aec582e158a860bb60dd44649854ec</code>; EX5: <code>18fe85945b744e1643060a5e83fc2e00a1502d8b1d8e8729466de328a2b9eb08</code>. Consumer mutant source/EX5: <code>595645e5658a81358b16be39dced3133598ddf6b113adbdc6786389ac9bb7737</code> / <code>07a45f4243dfa4b60c02f67fa78488986f54fc218505ccfc02bda93f89e4d847</code>. Baseline source/EX5: <code>44af7f0af53be067f8c9d67ff738fadb9b9eecaa560221a8641daa98f4b97b0a</code> / <code>ca4d3c1caa966811eccee3798861599df5ac37f737f92f7bdc371e01d4bf441e</code>. Chart source/EX5: <code>a193e9ea2923b1555acf24a6e76704a29fcb81729f22f4ba3c54ff9239914c31</code> / <code>72b2df330265764d91b7af8f5b87c415c30a9912f8441c2eaaab8035414b7152</code>.

#### F5 existing JSON and candidate schema

Existing <code>parameter-dictionary-proposal.json</code> remains unchanged: it has 44 grouped source rows. A read-only source snapshot from this TS was used because the local source scope string has encoding corruption <code>Gâ†’Câ†’S</code>; this had caused the initial text-token scope extraction to omit G/C. The canonical snapshot restores only the source-backed G→C→S scope. Tests accept approved G/C, reject unapproved A. No broadening or overwrite of the original file.

Candidate catalog: 103 atomic semantic descriptors across the same 44 rows (including UI and derived/non-input records), each with ID, row reference, type, unit, domain, MDR reference, scope source, input classification and no-implicit-default policy. 20 domains and 8 scope contracts remain unresolved; supplied unresolved values reject. UI rows 43/44 are non-trading; derived stress s is not configurable or user input. Basis is SERVER. No defaults are inserted. This remains a candidate inventory, not an approved complete operating profile or physical schema.

Test-first command: <code>python -m unittest discover -s reports/wp01-20270101/checkout/proof/wp01-remediation -p test_schema.py -v</code>. Canonical-scope RED: 30 tests, exactly two failures (SINGLE+ALL and mixed ProfitLock units), zero errors. After adding same-scope model/mode and lock-unit rules: <b>30/30 passed</b>, exit 0; log <code>schema-final.txt</code>. Strict actual entrypoint is <code>load_candidate_json -> strict_loads -> validate_candidate</code>; recursive duplicate-key, nonfinite, trailing content, unknown/type/unit/domain/scope errors reject. A duplicate-key mutation removes <code>object_pairs_hook</code> and is killed through the actual JSON entrypoint. No MQL5 production JSON parser exists or was verified.

#### Read-only development data and PIN inventory

Dukascopy branch <code>t/dukascopy-m1-pipeline</code>, HEAD <code>9bf63424452956b533fb532859a64ad878339629</code>. Config declares XAUUSD, XAGUSD, JP225, WTIUSD, NAS100; raw tick and M1 BID/ASK, with derived M3/M5/M15/M30/H1/H4 capability. Dukascopy-node 1.52.0 is config-declared only. Source declares UTC and America/New\_York session projection; broker conversion is unverified. Configured Colab/Drive paths were inaccessible locally: 0 row-data files opened, actual files/rows, coverage, gaps and QA metrics are DATA NOT AVAILABLE. Pipeline sources were hash-checked unchanged; pipeline was not imported or run; G7 was not accessed. Supply an accessible development-only manifest/path with explicit G7 exclusion to measure data.

PIN directory inventory: 150 indicator files; 8 non-bundled fixture files unchanged. A/B/C and ChainC/LeafD contracts are documented locally with observed versions, inputs and buffers. MetaQuotes RSI/MACD source/binary hashes and declared inputs/buffers are recorded in <code>raw-indicator-candidates.json</code>; these are raw sample indicators, not signed-direction/permission/event/health EAX contracts. No owner-designated production PIN exists: <b>D05 BLOCKED</b>.

#### Evidence and verdict

Commands above plus <code>python catalog.py</code> and <code>python evaluate.py</code>; evaluation exit 0, F5 tests 30, duplicate-key mutation killed, native compile/source/EX5 hashes cross-checked, development pipeline source hashes unchanged, no G7 payload accessed. Full logs, JSON results, candidate hashes and code live under <code>reports/wp01-20270101/remediation-artifacts/</code>; local narrative <code>reports/wp01-20270101/REMEDIATION.md</code>.

Verdict: <b>F1/F2 scoped native fixture proof VERIFIED; F5 offline candidate validation VERIFIED with unresolved physical contracts; research data measured coverage NOT AVAILABLE; D05 BLOCKED; overall PARTIALLY VERIFIED.</b> Independent targeted review pending. No readiness or hold status changed.

## WP01 Targeted Closure R2 · 1 January 2027 WIB · PARTIALLY VERIFIED

SOP-EAX-20270101-01 ACK · Codex · MDR-20270101-01 · proof/wp01-targeted-closure @ e93606b. [E0 original artifacts](https://app.notion.com/p/448fe767ef7a816b925ce962bb9ec09f) and [R2 report, source, raw logs, mutants and manifest](https://app.notion.com/p/448fe767ef7a814b8e62db5cd8955c4e) are SYNCED. Both Notion attachments were read back byte for byte against local ZIPs. 56 original and 47 R2 files checked against their respective SHA256 manifests.

F1 found actual shared handles 10/11/12. Unconditional E1 release during failed TF2 rebind broke X1. In the bounded repair, X1 read all three frames at g1 and E1 stayed invalid until rebuilt. F2 period 5→7 and M15→M30 advanced g3→g4→g5 and rejected old observations. Identical requests preserved generation and handles. F5 scoped offline G→C→S checks passed 18/18 including atomic rejection and prior obligation markers. Both native mutations and eight offline mutations detected. Five demo chart IDs closed. No production change.

Next action is independent source, log and manifest verification. Physical schema, complete profile, SL units and native parser remain unverified. F4 and D05 remain PROPOSED. Logical design FROZEN · Development HOLD · G7 SEALED · NOT READY / DISARMED.
</content>
</page>
---

## 20261231 · AG · TPV-01–06 Technical Proof Validation · MDR-20261231-29 · HOLD

Source: https://app.notion.com/p/447fe767ef7a81c0bf7ae1d9d94d7d13

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81c0bf7ae1d9d94d7d13 as of 2026-12-31T16:00:30.533Z:
<page url="https://app.notion.com/p/447fe767ef7a81c0bf7ae1d9d94d7d13">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20261231 · AG · TPV-01–06 Technical Proof Validation · MDR-20261231-29 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
## Journal Data Contract (Append-Only Child Page under <code>01</code>)

- <b><code>ENTRY_ID</code></b><b>:</b> <code>JRN-20261231-AG-TPV01-06-MDR29</code>
- <b><code>TIMESTAMP_WIB</code></b><b>:</b> <code>2026-12-31 23:02 WIB</code>
- <b><code>AGENT</code></b><b>:</b> <code>Antigravity</code>
- <b><code>MODEL</code></b><b>:</b> <code>Antigravity (Gemini)</code>
- <b><code>PROJECT</code></b><b>:</b> <code>EAX Adaptive MT5 (Full System Redesign)</code>
- <b><code>SESSION_ID</code></b><b>:</b> <code>412dd8b7-ea0d-4940-8b6d-aaadfdaa821c</code>
- <b><code>BASE_CONTEXT_ID</code></b><b>:</b> <code>MDR-20261231-29</code> · <code>ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a</code> · <mention url="https://app.notion.com/p/447fe767ef7a8178939ee8bb4d3f5424">EAX — Final Design Consolidation · FDC-01–06 · MDR-20261231-29 · HOLD</mention>
- <b><code>REPOSITORY_HEAD</code></b><b>:</b> <code>remote main ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a</code> (clone read-only); local <code>C:\EAX\eax-adaptive-mt5</code> tidak diubah (<code>t/dukascopy-m1-pipeline</code> @ <code>9bf63424452956b533fb532859a64ad878339629</code>, local <code>main</code> <code>b9b732e1</code>)
- <b><code>OWNER_STATUS</code></b><b>:</b> <code>DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED</code>
- <b><code>PHASE</code></b><b>:</b> <code>Technical Proof Validation (TPV-01–06)</code>
- <b><code>TASK</code></b><b>:</b> <code>Eksekusi pembuktian teknis non-trading TPV-01, TPV-05, TPV-02, TPV-03, TPV-04, dan TPV-06 pada baseline MDR-20261231-29 dan main commit ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a.</code>
- <b><code>OWNER_REQUEST</code></b><b>:</b> <code>Lanjutkan Technical Proof Validation TPV-01–06 dengan aturan demo read-only, tanpa order, tanpa ubah repo utama/MDR/G7, dan simpan laporan EAX — TPV-01–06 Technical Evidence Report — MDR-29 di Notion.</code>
- <b><code>FACTS</code></b><b>:</b> <code>TPV-01 PARTIALLY VERIFIED (0 PIN produksi ditemukan; checkout lokal belum fetch ca73bc3c). TPV-05 VERIFIED (5 simbol prioritas + USDJPY; MCP tick_size/tick_value=0 bug ditemukan; XTIUSD margin rate 15% ~1:6.67; filling mode IOC=2; expiration_mode=15). TPV-02 PARTIALLY VERIFIED (4/4 compile 0 errors 0 warnings; 5/5 Strategy Tester runs sukses; A→B→A tanpa recompile; C undeclared termuat di local agent Build 6410). TPV-03 PARTIALLY VERIFIED (7/7 unittest OK pasca perbaikan cutoff test_02). TPV-04 VERIFIED offline logis (5/5 unittest OK). TPV-06 VERIFIED sintetis offline (6/6 unittest OK). 0 order dikirim.</code>
- <b><code>APPROVED_DECISIONS</code></b><b>:</b> <code>Tidak ada keputusan owner baru; seluruh MDR-20261231-29 dipertahankan utuh.</code>
- <b><code>PROPOSALS</code></b><b>:</b> <code>1. Gunakan SymbolInfoDouble & OrderCalcMargin native MQL5 (bukan tick JSON MCP). 2. Perhitungkan IOC-only dan margin rate per simbol (XTIUSD 15%). 3. Sediakan PIN produksi aktual (D05) dan sinkronkan checkout lokal bila diotorisasi owner.</code>
- <b><code>FINDINGS</code></b><b>:</b> <code>BUG-MCP-TICK (tick_size/tick_value=0 di JSON MCP), MARGIN-XTIUSD (15% / ~1:6.67), FILL-IOC-ONLY (fill_mode=2), LOCAL-TESTER-UNDECLARED-C (TPV_PinProviderC termuat di Core 1 Build 6410 tanpa tester_indicator), REPO-LOCAL-LAG (local main b9b732e1 vs remote ca73bc3c).</code>
- <b><code>CHANGES</code></b><b>:</b> <code>Repository utama: NONE (0 perubahan). Fixture terisolasi: MQL5\{Indicators,Experts}\EAX_TPV\ (0 trading calls) & scratch\tpv_workspace\. Notion: membuat EAX — TPV-01–06 Technical Evidence Report — MDR-29 dan entri jurnal ini.</code>
- <b><code>VERIFICATION</code></b><b>:</b> <code>PARTIALLY VERIFIED (TPV-05 VERIFIED; TPV-04/06 VERIFIED offline; TPV-01/02/03 PARTIALLY VERIFIED karena absennya PIN produksi & uji live chart/remote agent).</code>
- <b><code>EVIDENCE</code></b><b>:</b> <code>447fe767... (FDC); Strategy Tester run_ids 7725497803915719013, 7725498087820016777, 7725498120926115282, 7725498141523475061, 7725498162282461951; TPV_PinReader.ex5 SHA-256 CF413DF29E73756F000BF1BDCFB075182A8619F1F9DEDAEBAFC4A9F116334950; tpv_unittest_output.txt SHA-256 72EDDE575BE5B5AC3FF486A48C910B21AF904B8A5813D26B5D69498CC83D7F74.</code>
- <b><code>OPEN_ISSUES</code></b><b>:</b> <code>PIN produksi aktual (D05), sinkronisasi checkout lokal ke ca73bc3c, uji dependency transitif C→D & remote/Cloud tester agent, serta uji broker runtime pasca-PRD.</code>
- <b><code>NEXT_ACTION</code></b><b>:</b> <code>Rekonsiliasi hasil TPV-01–06 dengan pemilik / ChatGPT untuk keputusan PIN produksi aktual (D05) dan kelayakan Design Freeze. Pertahankan seluruh HOLD.</code>
- <b><code>SYNC_STATUS</code></b><b>:</b> <code>SYNCED</code>
</content>
</page>
---

## TPV-R-20270101-CX · Targeted closure · HOLD

Source: https://app.notion.com/p/447fe767ef7a81cc9bbbd5da8e5b3d97

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81cc9bbbd5da8e5b3d97 as of 2026-12-31T18:31:18.522Z:
<page url="https://app.notion.com/p/447fe767ef7a81cc9bbbd5da8e5b3d97">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"TPV-R-20270101-CX · Targeted closure · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
ENTRY\_ID TPV-R-20270101-CX<br />TIMESTAMP\_WIB 2027-01-01 01:31:03<br />AGENT Codex<br />MODEL GPT-6<br />PROJECT EAX Adaptive MT5<br />SESSION\_ID UNKNOWN<br />BASE\_CONTEXT\_ID MDR-20261231-29<br />REPOSITORY\_HEAD ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a detached<br />OWNER\_STATUS HOLD · NOT READY / DISARMED<br />PHASE TPV<br />TASK R-01–04<br />OWNER\_REQUEST Targeted closure only<br />FACTS Demo MCP verified. Dukascopy clean.<br />APPROVED\_DECISIONS Unchanged<br />PROPOSALS NONE<br />FINDINGS TPV-R-20270101-CX · <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention> · MDR-20261231-29 · DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED<br />R-01 PARTIAL XAGUSD native USD 50 BUY/SELL, payload MCP historis dan manifest lengkap belum tersedia. R-02 metadata tester VERIFIED. R-03 BLOCKED reload chart, invalidasi, parity dan C→D. R-04 clone detached VERIFIED, D05 BLOCKED. Tindak lanjut Antigravity untuk harness terisolasi dan bukti native yang kurang.<br />CHANGES Notion addendum and TEMP clone<br />VERIFICATION Readback, hash, tester log and source<br />EVIDENCE Tester/logs/20261231.log SHA256 992816B5A4E6E49CA47F70D3FEFE4C4D82C5481CCB50CD542D71E746A7E0B3CE<br />OPEN\_ISSUES R-01, R-03, D05<br />NEXT\_ACTION Recover original MCP payload and obtain chart proof<br />SYNC\_STATUS SYNCED (report readback)
</content>
</page>
---

## TPV29-CX-0209 · isolated proof checkpoint · HOLD

Source: https://app.notion.com/p/447fe767ef7a81b89aded96ae81d6797

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81b89aded96ae81d6797 as of 2026-12-31T19:10:10.312Z:
<page url="https://app.notion.com/p/447fe767ef7a81b89aded96ae81d6797">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"TPV29-CX-0209 · isolated proof checkpoint · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
ENTRY\_ID TPV29-CX-0209<br />TIMESTAMP\_WIB 2027-01-01 02:09:39<br />AGENT Codex<br />MODEL GPT-6<br />PROJECT EAX Adaptive MT5<br />SESSION\_ID UNKNOWN<br />BASE\_CONTEXT\_ID MDR-20261231-29<br />REPOSITORY\_HEAD ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a<br />OWNER\_STATUS HOLD<br />PHASE Technical proof<br />TASK R-03 and R-01<br />OWNER\_REQUEST Targeted evidence closure<br />FACTS TPV29-CX-0209 · MDR-20261231-29 · DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED · D05 BLOCKED<br />Codex temporary owner authorization limited to non-trading isolated proof. D01 unchanged for production. Separate ca73bc3 worktree. Dukascopy clean. Proof, ChainC and LeafD compiled via native MetaEditor with 0 errors and 0 warnings each. A/B reused. R-03 BLOCKED. Initial portable chart loaded earlier build without PX evidence. Local tester twice reported “tester not started because the account is not specified”. Final build has no runtime evidence. R-01 PARTIAL. New native values DATA NOT AVAILABLE. Previous XAGUSD USD 50 per side remains historical. No orders. Await approval before interrupting active demo terminal for chart then local tester. Independent review pending.<br />C:\\EAX\\review-bundle\\[TPV29-CX-20270101-v2.zip](http://TPV29-CX-20270101-v2.zip) · 22 extracted hashes verified · SHA256 4AD57C5B2E6E1A5931C6A9E2EC659E990EAECF64A412F7413E00D0252FF57D74<br />APPROVED\_DECISIONS Isolated proof only<br />PROPOSALS UNKNOWN<br />FINDINGS No portable tester account<br />CHANGES Isolated harness and evidence only<br />VERIFICATION Compile and ZIP only<br />EVIDENCE <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention><br />OPEN\_ISSUES R-03 R-01 D05<br />NEXT\_ACTION Confirm demo restart permission<br />SYNC\_STATUS Journal written, readback pending
</content>
</page>
---

## TPV29-CX-0221 · native proof results · HOLD

Source: https://app.notion.com/p/447fe767ef7a819280badd1f4157cbc9

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a819280badd1f4157cbc9 as of 2026-12-31T19:21:34.807Z:
<page url="https://app.notion.com/p/447fe767ef7a819280badd1f4157cbc9">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"TPV29-CX-0221 · native proof results · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
ENTRY\_ID TPV29-CX-0221<br />TIMESTAMP\_WIB 2027-01-01 02:21:07<br />AGENT Codex<br />MODEL GPT-6<br />PROJECT EAX Adaptive MT5<br />SESSION\_ID UNKNOWN<br />BASE\_CONTEXT\_ID TPV29-CX-0209 MDR-20261231-29<br />REPOSITORY\_HEAD ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a<br />OWNER\_STATUS HOLD<br />PHASE Technical proof<br />TASK R-03 R-01<br />OWNER\_REQUEST Complete targeted proof and restore demo<br />FACTS TPV29-CX-0221 · supersedes 0209. R-03 VERIFIED for fixture A/B/A and ChainC to LeafD at one closed cutoff. Actual missing file blocked on chart, fatal in initial tester, final tester uses manifest precheck. R-01 VERIFIED for native demo snapshot 5 instruments 10 calculations including XAGUSD USD 50 each for absolute delta 1. Tester missing four startup quotes. Commission and holiday exceptions DATA NOT AVAILABLE. Terminal restored demo, no orders. D05 BLOCKED. DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED. Independent review pending. <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention><br /><code>TPV29-CX-20270101-v3.zip SHA256 29890cf582b652ca0008238d9b33b56b76ff1a5461bc88a417eb9ee6181ef1b9</code><br />APPROVED\_DECISIONS Normal demo restart and isolated proof only<br />PROPOSALS UNKNOWN<br />FINDINGS Tester fatal on missing file. First JPN225 zero values rejected.<br />CHANGES Harness and evidence only<br />VERIFICATION 0 errors 0 warnings, matched DATA, 31 hashes checked<br />EVIDENCE Technical Evidence Report final targeted evidence<br />OPEN\_ISSUES D05 and independent review<br />NEXT\_ACTION Independent review<br />SYNC\_STATUS Report updated, journal readback pending
</content>
</page>
---

## TPV29 — ChatGPT Independent Evidence Review · CX-0221 · HOLD

Source: https://app.notion.com/p/447fe767ef7a81858935f33b33240a3b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81858935f33b33240a3b as of 2026-12-31T19:37:58.291Z:
<page url="https://app.notion.com/p/447fe767ef7a81858935f33b33240a3b">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"TPV29 — ChatGPT Independent Evidence Review · CX-0221 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>Baseline MDR-20261231-29 · 1 Januari 2027 · review independen ChatGPT atas TPV29-CX-0221.</b> Sumber <mention url="https://app.notion.com/p/447fe767ef7a819280badd1f4157cbc9">TPV29-CX-0221 · native proof results · HOLD</mention>, <mention url="https://app.notion.com/p/447fe767ef7a8196aaa7fe6760c7f317">EAX — TPV-01–06 Technical Evidence Report — MDR-29</mention>, <mention url="https://app.notion.com/p/446fe767ef7a81afa6f8f4bc5516fd43">20261230 · ChatGPT · MDR-20261230-36 · S5 approved · HOLD</mention> dan <mention url="https://app.notion.com/p/447fe767ef7a8178939ee8bb4d3f5424">EAX — Final Design Consolidation · FDC-01–06 · MDR-20261231-29 · HOLD</mention>. Status 0221 menggantikan checkpoint 0209. MDR-29 tetap berlaku; tidak mengubah D01 secara permanen. Claude belum mengaudit; dokumen ini terpisah agar review independen.

## Independent checks

ChatGPT mengekstrak final chart dan tester log dari Notion dengan JavaScript: empat baris DATA pada masing-masing log, exact string equality 4/4 (provider, symbol, TF, bar/cutoff, close/ref, direction, signature); 7 reset pada masing-masing log. EURUSD M5 bar 2026.12.15 11:55, cutoff 12:00; arah +1,-1,+1,+1. Reader EX5 hash 37052CC894B6DA969F81D194CEF31C8E922CAED69FDD9F79B95614FA0DB2A7B2 terlapor sama sebelum/sesudah. Source excerpt probe memanggil reset sebelum load, valid(g) memeriksa generation/stamp/signal/handle/cache; tidak menyimpulkan physical release pada tester atau bukti stale payload asinkron produksi. Chart missing 4802; invalid buffer 4806; tester unknown manifest precheck; ChainC memuat LeafD. Compile 3 file 0 error/warning dan 0 order dilaporkan Codex, bukan rerun ChatGPT.

Broker: ekstrak 10 baris CALC chart, cek delta close−open, sukses profit/margin/rate dan error=0; kalkulasi independen aritmetika CFD berdasarkan contract×volume×abs(delta), margin terisolasi berdasarkan contract×volume×open×initial rate, konversi JPN225 dengan USDJPY midpoint 162.93 hanya untuk cross-check pembulatan USD 2 digit, bukan aturan TC-03 produksi. 10/10 profit dan 10/10 margin cocok pada presisi terlapor, 10/10 delta cocok. Tidak menggunakan angka margin sebagai bukti margin portfolio.

| Symbol | Min lot | Profit favorable delta 1 (BUY/SELL) USD | Margin BUY/SELL USD |
| --- | --- | --- | --- |
| NAS100 | 0.10 | 0.10/0.10 | 27.14/27.14 |
| XAUUSD | 0.01 | 1/1 | 35.79/35.78 |
| XAGUSD | 0.01 | 50/50 | 21.22/21.21 |
| JPN225 | 1 | 0.01/0.01 | 3.67/3.67 |
| XTIUSD | 0.01 | 1/1 | 12.12/12.11 |

## Verdict terarah

| Item | Status | Batas |
| --- | --- | --- |
| R-01 | VERIFIED snapshot native | XAGUSD \$50 menggantikan hasil lama \$5 untuk delta 1. Tidak perlu recover payload lama; penyebab historis tetap unknown. Komisi dan jadwal khusus hari libur belum tersedia; freshness quote dan trade eligibility tidak dibuktikan oleh snapshot. |
| R-02 | VERIFIED metadata | chart demo menunjukkan Market Execution, IOC flag, exp=15, GTC=0; persistensi aktual/expiry server behavior tetap runtime gate; VIRTUAL default. |
| R-03 | VERIFIED fixture terbatas | satu sesi A/B/A, invalidasi logis, chain C/D dan parity satu bar historis; bukan ABI fisik, MTF/parity produksi, atau universal onboarding. |
| R-04 | VERIFIED isolated environment (prior evidence) | branch Dukascopy tidak diubah; main pinned ca73bc3. |
| D05 | BLOCKED | PIN produksi belum tersedia; jangan klaim edge. |
| TPV-04/06 | VERIFIED logis/sintetis terlapor | tidak diulang; bukan runtime. |

## Satu batas teknis material yang harus dipertahankan

Tester awal fatal 565 saat missing file; final tester memblokir nama unknown melalui hardcoded fixture manifest. Missing file yang sudah terdaftar belum dibuktikan dapat ditangani tanpa abort. Ini berarti fail-closed pada fixture bukan bukti lifecycle recovery umum. S5.2 menetapkan provider bisa diganti tanpa recompile Dashboard, tetapi indeks/host menunggu proof. Final reader memakai tester\_indicator A/B/ChainC; tidak membuktikan arbitrary new provider/dependency tanpa recompile tester binary. Jangan mempromosikan fixture allowlist menjadi katalog produk, atau menghapus requirement diam-diam. Sebelum menyatakan physical ABI/tester contract complete, buktikan preflight dependency dan kegagalan terdaftar pada jalur yang dipilih. Abort tester tidak menghasilkan entry tetapi run tidak valid, bukan PASS riset. Ini batas proof existing, bukan fitur/parameter baru. Klaim 31 hashes dan ZIP terlapor tidak diverifikasi independen karena paket asli tidak tersedia di sesi ini. Source/log Notion saja diperiksa. Tidak ada akses MT5 lokal atau pengujian baru.

## Recommendation

Kelayakan desain native makin kuat, tidak ditemukan kebutuhan owner grill baru. Jangan mengulang TPV atau audit desain umum. Setelah Claude menyelesaikan independent evidence review, rekonsiliasi hanya perbedaan material; logical design freeze dapat direkomendasikan apabila tidak ada blocker desain baru, dengan batas teknis eksplisit dan persetujuan owner. Physical contract, real PIN (D05), broker execution/recovery dan edge tetap belum verified. Tidak menyamakan logical freeze dengan PRD/development approval atau production readiness. DESIGN FREEZE HOLD · PRD/development HOLD · G7 SEALED · NOT READY / DISARMED. Tidak mengubah MDR, GitHub atau trading.
</content>
</page>
---

## TPV29 — Claude Independent Evidence Audit — CX-0221 — HOLD

Source: https://app.notion.com/p/447fe767ef7a81ca9aa4dfb246e17f3d

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/447fe767ef7a81ca9aa4dfb246e17f3d as of 2026-12-31T19:45:37.415Z:
<page url="https://app.notion.com/p/447fe767ef7a81ca9aa4dfb246e17f3d">
<ancestor-path></ancestor-path>
<properties>
{"title":"TPV29 — Claude Independent Evidence Audit — CX-0221 — HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>DESIGN FREEZE HOLD · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED</b>

1 Januari 2027 WIB · Baseline MDR-20261231-29 · Repo ca73bc3c1b85b566d51e2f77b9e67a48cb90ac9a · Tidak ada MDR, dokumen auditor lain, kode atau konfigurasi yang diubah.

## 1. Executive verdict

- <b>Logical design freeze: ACCEPT (rekomendasi)</b>, dengan dependency teknis dicatat eksplisit. Keputusan tetap di pemilik.
- <b>Material blocker untuk logical freeze: NONE.</b> Tidak ada bukti yang bertentangan dengan aturan logis.
- <b>Physical implementation contract: NOT READY.</b>
- <b>Production / live: NOT READY / DISARMED.</b>
- Label VERIFIED pada R-03 berlaku sempit: fixture, satu bar, satu TF. Itu bukan bukti kontrak PIN produksi.

## 2. Evidence verification matrix

Jenis: N = log MT5 native yang dibaca; S = sintetis; K = klaim tanpa artefak; C = saya hitung ulang.

| Item | Jenis | Hasil audit |
| --- | --- | --- |
| Chart dan tester: baris DATA A, B, A, ChainC | N | Identik; nilai sesuai source (1001,05; 2002,050025; 3003,05) |
| Buffer 9 diblokir (4806) | N | Cocok di chart dan tester |
| Provider hilang di chart (4802) | N | Cocok |
| Provider hilang di tester | N | Tidak diuji; diganti whitelist nama di harness |
| C memanggil D | N | Terbukti untuk nama literal; LeafD termuat di tester |
| Invalidasi generation, cache, sinyal lama | N | Hanya pembukuan variabel harness |
| Parity closed-bar | N | Satu bar historis, M5, satu bit arah |
| Margin 10 kalkulasi chart | C | 10/10 cocok |
| Profit 10 kalkulasi chart | C | Cocok setelah pembulatan sen; JPN225 lihat F5 |
| Filling IOC, expiry 15, GTC 0, order mode 127 | N | Konsisten dengan log; metadata saja |
| TPV-03, TPV-04, TPV-06 (18 unittest) | K | Source dan log tidak tersedia; tidak bisa dicocokkan |
| ZIP v3 dan hash isinya | K | ZIP tidak dilampirkan; format hash sah (64 hex), isi tidak diverifikasi |
| Commit repo dan hash file | K | Repo private; clone gagal tanpa kredensial |
| 0 order | K | Tidak ada fungsi trading pada source Proof dan ChainC yang ditampilkan; tidak ada ekspor deal history |

### Hitung ulang broker (chart, 2027-01-01 WIB, akun USD)

Semua simbol TRADE\_CALC\_MODE 2 (CFD): margin = lot × contract × harga × margin rate, dibagi USDJPY untuk JPN225.

| Simbol | Volume / contract | Margin BUY / SELL | Profit per gerak 1,0 (hitung; log) |
| --- | --- | --- | --- |
| NAS100 | 0,1 / 1 | 27,14 / 27,14 | 0,10; 0,10 |
| XAUUSD | 0,01 / 100 | 35,79 / 35,78 | 1,00; 1,00 |
| XAGUSD | 0,01 / 5000 | 21,22 / 21,21 | 50,00; 50,00 |
| JPN225 | 1 / 1 | 3,67 / 3,67 | 0,00614; 0,01 |
| XTIUSD | 0,01 / 100 | 12,12 / 12,11 | 1,00; 1,00 |

- Tick value konsisten dengan tick size × contract; JPN225 memakai ask USDJPY untuk profit dan bid untuk loss.
- XAGUSD: USD 50 benar. Angka lama USD 5 salah.
- Margin rate bukan leverage. Log menunjukkan leverage akun 100, sedangkan margin CFD mengikuti margin rate simbol (XTIUSD 0,15).
- Semua angka adalah observasi bertanggal, bukan konstanta atau bukti profitabilitas. Komisi dan pengecualian hari libur DATA NOT AVAILABLE.

## 3. Findings register

Severity menilai dampak pada tahap implementasi. Tidak satu pun memblokir logical freeze.

### F1 · P1 · Plug-and-play belum terbukti cukup

- <b>Bukti:</b> pada harness final, nama provider adalah literal yang dikompilasi dan dideklarasikan lewat tester\_indicator. Onboarding C yang tidak dideklarasikan hanya ada pada satu run AG di local tester. Tester final tidak memanggil iCustom untuk nama di luar whitelist; build awal fatal pada file hilang, sedangkan laporan AG mencatat BLOCK 4802. Perbedaan ini belum dijelaskan.
- <b>Dampak:</b> kebutuhan ganti PIN tanpa recompile belum terjamin untuk tester atau riset.
- <b>Tindakan (fase implementasi):</b> nyatakan batas tester dalam kontrak fisik; uji provider yang belum dikenal saat compile.

### F2 · P2 · Invalidasi hanya memeriksa harness sendiri

- <b>Bukti:</b> tidak ada artefak basi (handle, nilai atau baca terlambat) yang disodorkan ke pemakai. Mutasi sintetis: tanpa increment generation atau tanpa reset cache terdeteksi, tetapi <b>tanpa IndicatorRelease tetap lolos</b>. A pertama dan A ketiga memakai parameter dan hasil identik; run AG sebelumnya (period 7) lebih membedakan.
- <b>Tambahan:</b> handle 10 dipakai ulang oleh A, B dan ChainC, jadi handle tidak boleh menjadi identitas.

### F3 · P2 · Parity closed-bar lemah

- <b>Bukti:</b> satu cutoff historis (15 Des 11.55), M5, arah ±1, signature konstanta. Source provider A/B tidak ditampilkan.
- <b>Tidak diuji:</b> bar berjalan, TF1–TF3, STATE/EVENT/CROSS, repaint. Kesalahan off-by-one masih bisa lolos.

### F4 · P2 · Paket bukti tidak bisa direproduksi dari Notion

- <b>Bukti:</b> manifest yang ditampilkan adalah v2 (build sebelumnya, Proof.ex5 B51DFF18…). Untuk build final 37052CC8… tidak ada manifest v3, hash source maupun log compile. Unittest TPV-03/04/06 juga tidak disertakan; satu fixture diubah setelah gagal tanpa alasan tertulis.
- <b>Status laporan:</b> tabel §1–3 masih memuat XAGUSD USD 5 dan label VERIFIED; koreksinya hanya di addendum. TPV-04/06 sebaiknya berlabel REPORTED.

### F5 · P2 · Pembulatan sen pada OrderCalcProfit

- <b>Bukti:</b> JPN225 1 lot, gerak 1,0 = USD 0,00614, dikembalikan 0,01 (+63%).
- <b>Dampak:</b> menskalakan hasil probe kecil akan salah. Nilai di bawah setengah sen akan menjadi 0.
- <b>Tindakan:</b> valuasi pada volume dan jarak rencana sebenarnya; hasil 0 untuk jarak bukan nol dianggap tidak sah → BLOCK. Ini penerapan aturan "invalid bukan nol", tanpa parameter baru.

### F6 · P2 · Otorisasi penulisan harness tidak tercatat di MDR

- <b>Bukti:</b> D01 menetapkan Antigravity sebagai penulis; Codex menyebut otorisasi pemilik sementara hanya di laporannya. MDR terbaru tetap 29.
- <b>Tindakan:</b> pemilik mengonfirmasi atau menolak secara tertulis.

### F7 · P3 · Logika fixture jangan disalin ke produksi

- Loop Sleep hingga 50 × 50 ms di OnTimer akan menahan penanganan event, termasuk proteksi.
- Whitelist nama untuk tester adalah jalan pintas harness.
- Buffer tidak sah memberi error 4806 yang generik; schema provider harus menyatakan jumlah buffer.
- Reset manual generation bukan identitas produksi.

## 4. Material blockers yang tersisa

<b>Logical design freeze: NONE.</b>

Dependency yang harus ikut dicatat bersama freeze:

| Dependency | Tahap wajib |
| --- | --- |
| D05: PIN produksi belum ada | Physical contract |
| ABI/schema provider, jumlah buffer, batas tester (F1) | Physical contract |
| Invalidasi, MTF, closed-bar dan repaint pada PIN nyata (F2, F3) | Physical contract |
| Aturan valuasi F5 | Physical contract |
| Eksekusi, rejection, late fill, restart, rollover | Sebelum demo/live |
| Edge dan G0–G7 | Riset |

## 5. Logical design freeze: ACCEPT

- Bukti broker dan fixture tidak menunjukkan aturan logis yang tidak dapat diwujudkan pada akun demo ini.
- Dua syarat penutupan yang tercatat di FDC (reload/dependency fixture dan manifest broker) kini terpenuhi pada cakupan fixture, dengan pengecualian pada F1.
- Gap tersisa bersifat fisik, runtime atau kelengkapan bukti.
- Audit ini tidak mengaudit ulang desain. Penutupan temuan FCA lewat MDR-26–29 diterima sebagaimana tercatat.

## 6. Minimal next action

1. Pemilik memutuskan logical freeze dengan tabel dependency di atas.
2. Codex melampirkan ZIP v3 atau menempel manifest, hash source final dan log compile; tandai angka USD 5 sebagai superseded.
3. Pemilik mencatat keputusan F6.

Tidak diperlukan siklus audit desain baru.

## 7. Keterbatasan audit

- Tidak menjalankan MT5. Log dibaca, bukan direproduksi.
- ZIP tidak dilampirkan; repo tidak dapat diakses.
- MDR terpotong setelah entri lama seri 20261230; entri 20261231-01 sampai 29 terbaca.
- FDC (sumber wajib) memuat TPV-R dan TPV-R2 milik ChatGPT atas bukti sebelumnya, sehingga ikut terbaca. Review ChatGPT atas CX-0221 tidak dibuka.
- Claude adalah penulis FCA-01-CLAUDE, jadi tidak netral terhadap desain.
- Reproduksi: <code>tpv.py</code>, SHA-256 <code>62e11f04a4b3b4de5df964acfd87ae53fa0014a58ffe57c44beda75ab39ba7c6</code> (sandbox sementara). Margin = rumus di §2 terhadap bid/ask log; mutasi = port Python dari reset/valid/probe dengan urutan A, B, A, satu variabel dihapus per mutan.
</content>
</page>
---

## 20270101 · Codex · 100x Engineer v0.2.1 Installation & Verification · HOLD

Source: https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6 as of 2027-01-01T00:26:07.651Z:
<page url="https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · 100x Engineer v0.2.1 Installation & Verification · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
ENTRY\_ID: EAX-20270101-CODEX-100X-01<br />TIMESTAMP\_WIB: 2027-01-01 07:24 WIB<br />AGENT: Codex<br />MODEL: NOT VERIFIED<br />PROJECT: EAX Adaptive MT5<br />SESSION\_ID: NOT VERIFIED<br />BASE\_CONTEXT\_ID: <mention url="https://app.notion.com/p/447fe767ef7a81cab886c6e5849a0817">EAX — 100x Engineer Skill · Shared Agent Engineering Protocol</mention><br />REPOSITORY\_HEAD: 9bf63424452956b533fb532859a64ad878339629<br />OWNER\_STATUS: LOGICAL DESIGN FROZEN · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED<br />PHASE: 100x skill installation and integration verification<br />TASK: Install pinned 100x Engineer v0.2.1 for Codex shared skills, Claude Code if available, and Antigravity; integrate approved EAX precedence and method limits; verify environment, package, paths, CLI and preview configuration.<br />OWNER\_REQUEST: Adopt invariant testing, mutation testing, state-transition verification, independent review and evidence-based completion. Do not adopt autonomous development, automatic deployment, prototype-first risk logic or approval bypass. Do not run cook, overnight, grind, setup, or dependency-expanding automation. No EA development, orders, PRD/MDR/main/G7 changes. Save installation and verification results.<br />FACTS:

- Node.js v26.15.1, npm 11.21.3, Git [2.56.1.windows](http://2.56.1.windows).2. GitHub CLI gh unavailable.
- Codex CLI process observed. Claude launcher exists but invocation returned Access is denied. Antigravity executable not found.
- Pinned release v0.2.1 archive downloaded. SHA256 matched: 04a3de2e358d80e32d4df63188458c1978be6d96915ad04b7a827ba4647158f9.
- Provenance bundle downloaded (11,411 bytes) but not cryptographically verified because gh is unavailable. GitHub release page reports signed/verified tag commit 9b1c8be; this does not attest the archive by itself.
- Archive has 270 entries and no absolute or parent-traversal paths. package.json has no lifecycle install hooks. Installer and CLI entry points were inspected before execution.
- Project Quant-Pro remains present. User-level CLI-Anything exists at C:\\Users\\Administrator.codex\\skills\\cli-anything\\[SKILL.md](http://SKILL.md). No existing target link was replaced.<br />APPROVED\_DECISIONS:
- MDR/owner decisions and Quant-Pro take precedence over 100x. 100x is supporting verification and evidence tooling only.
- EAX readiness remains NOT READY / DISARMED; G7 stays SEALED and PRD/development stay HOLD.<br />PROPOSALS: None.<br />FINDINGS:
- Successful dry-run listed Codex shared skills, Claude Code, and Antigravity paths.
- 100x doctor: 0 failures, 3 warnings, 23 checks OK. Warnings: no judge selected; unslop-text absent by intentional --no-unslop; Playwright missing. No setup or dependency install was run.
- Symlink targets and readable main [SKILL.md](http://SKILL.md) verified at C:\\Users\\Administrator.agents\\skills\\100x, C:\\Users\\Administrator.claude\\skills\\100x, and C:\\Users\\Administrator.gemini\\config\\skills\\100x. All resolve to the installed package. Each main [SKILL.md](http://SKILL.md) SHA256: 7e251dcda707c466085fc43e50001cf9aed9fb2eeba9a12556984c2746bdc59a.
- 100x version returned 0.2.1.
- Effective deploy.preview returned off after global configuration. No project-local .100x/config.json exists.
- Runtime skill discovery after restarting agents is NOT VERIFIED. Codex was not restarted; Claude Code could not be launched; Antigravity is unavailable in PATH.<br />CHANGES:
- Installed global npm package with npm install -g --ignore-scripts at C:\\Users\\Administrator\\AppData\\Roaming\\npm\\node\_modules\\100x-engineer-skill.
- Linked 100x skills into shared Codex path, Claude Code path, and documented Antigravity path using --also claude,antigravity --no-unslop. No --force or --also all.
- Set global deploy.preview to off and verified the effective project value is off.
- Added a concise 100x precedence/safety overlay to local [AGENTS.md](http://AGENTS.md). Only local repository change; no main, MDR, PRD, G7, EA source or order action.<br />VERIFICATION:
- Environment versions and executable availability checked.
- Pinned release hash matched expected value.
- Archive paths, package lifecycle scripts, installer entry point and CLI entry point reviewed before installation.
- Dry-run succeeded before skill installation.
- 100x version: 0.2.1.
- 100x doctor: exit 0; 0 fail, 3 warn, 23 ok.
- Effective deploy.preview: off.
- Link targets, [SKILL.md](http://SKILL.md) readability and hashes checked for each configured agent path.
- No EAX build, test, mutation, order, or deployment command run.<br />EVIDENCE:
- Upstream install: [https://github.com/DeadInternetStudios/100x-engineer-skill/blob/v0.2.1/docs/install.md](https://github.com/DeadInternetStudios/100x-engineer-skill/blob/v0.2.1/docs/install.md)
- Upstream security: [https://github.com/DeadInternetStudios/100x-engineer-skill/blob/v0.2.1/SECURITY.md](https://github.com/DeadInternetStudios/100x-engineer-skill/blob/v0.2.1/SECURITY.md)
- Upstream harnesses: [https://github.com/DeadInternetStudios/100x-engineer-skill/blob/v0.2.1/docs/harnesses.md](https://github.com/DeadInternetStudios/100x-engineer-skill/blob/v0.2.1/docs/harnesses.md)
- Release: [https://github.com/DeadInternetStudios/100x-engineer-skill/releases/tag/v0.2.1](https://github.com/DeadInternetStudios/100x-engineer-skill/releases/tag/v0.2.1)
- Local branch: t/dukascopy-m1-pipeline. HEAD: 9bf63424452956b533fb532859a64ad878339629. Working tree change: [AGENTS.md](http://AGENTS.md) only.<br />OPEN\_ISSUES:
- Runtime discovery after restart for Codex, Claude Code and Antigravity not verified.
- Artifact provenance not cryptographically verified because gh is missing.
- Claude executable returned Access is denied; Antigravity command was not found. Their skill paths are installed and readable, but the apps could not be exercised.<br />NEXT\_ACTION: In fresh sessions, verify each available agent recognizes the 100x skill. Do not run 100x setup or autonomous modes. If provenance verification is required, use an already-authorized GitHub CLI environment; do not install new dependencies here.<br />SYNC\_STATUS: SYNCED
</content>
</page>
---

## 20270101 · Codex · 100x Installation Paths · Append-only correction

Source: https://app.notion.com/p/448fe767ef7a8132a847c5561e7c29aa

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a8132a847c5561e7c29aa as of 2027-01-01T00:27:01.826Z:
<page url="https://app.notion.com/p/448fe767ef7a8132a847c5561e7c29aa">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · 100x Installation Paths · Append-only correction"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
ENTRY\_ID: EAX-20270101-CODEX-100X-PATHS-02<br />TIMESTAMP\_WIB: 2027-01-01 07:27 WIB<br />AGENT: Codex<br />MODEL: NOT VERIFIED<br />PROJECT: EAX Adaptive MT5<br />SESSION\_ID: NOT VERIFIED<br />BASE\_CONTEXT\_ID: <mention url="https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6">20270101 · Codex · 100x Engineer v0.2.1 Installation & Verification · HOLD</mention><br />REPOSITORY\_HEAD: 9bf63424452956b533fb532859a64ad878339629<br />OWNER\_STATUS: LOGICAL DESIGN FROZEN · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED<br />PHASE: Installation report readback correction<br />TASK: Record literal Windows paths in code formatting after the preceding Notion readback showed Markdown backslash escaping around path segments.<br />OWNER\_REQUEST: Save installation and verification results append-only. Do not change MDR or readiness.<br />FACTS: The preceding report is present and readable. Its raw Windows paths were not all rendered with separators intact in Notion Markdown.<br />APPROVED\_DECISIONS: No change to MDR, readiness, PRD, development, or G7.<br />PROPOSALS: None.<br />FINDINGS: Correct literal install paths are:

- Codex shared skill: <code>C:\Users\Administrator\.agents\skills\100x\SKILL.md</code>
- Claude Code skill: <code>C:\Users\Administrator\.claude\skills\100x\SKILL.md</code>
- Antigravity skill: <code>C:\Users\Administrator\.gemini\config\skills\100x\SKILL.md</code>
- Package: <code>C:\Users\Administrator\AppData\Roaming\npm\node_modules\100x-engineer-skill</code><br />CHANGES: Added this append-only correction page. No local files or configuration changed in this correction.<br />VERIFICATION: All three original links and [SKILL.md](http://SKILL.md) files were readable and had the same verified file hash at the paths above.<br />EVIDENCE: Prior installation record: <mention url="https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6">20270101 · Codex · 100x Engineer v0.2.1 Installation & Verification · HOLD</mention>.<br />OPEN\_ISSUES: Runtime discovery after agent restart remains NOT VERIFIED. Artifact provenance remains not cryptographically verified.<br />NEXT\_ACTION: Verify discovery in fresh sessions when each agent can be launched.<br />SYNC\_STATUS: SYNCED
</content>
</page>
---

## 20270101 · Codex · 100x Skill Discovery Verified · HOLD

Source: https://app.notion.com/p/448fe767ef7a816e9349f6b15abe1a50

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a816e9349f6b15abe1a50 as of 2027-01-01T00:30:51.112Z:
<page url="https://app.notion.com/p/448fe767ef7a816e9349f6b15abe1a50">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · 100x Skill Discovery Verified · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
ENTRY\_ID: EAX-20270101-CODEX-100X-DISCOVERY-03<br />TIMESTAMP\_WIB: 2027-01-01 07:30 WIB<br />AGENT: Codex<br />MODEL: NOT VERIFIED<br />PROJECT: EAX Adaptive MT5<br />SESSION\_ID: NOT VERIFIED<br />BASE\_CONTEXT\_ID: <mention url="https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6">20270101 · Codex · 100x Engineer v0.2.1 Installation & Verification · HOLD</mention><br />REPOSITORY\_HEAD: 9bf63424452956b533fb532859a64ad878339629<br />OWNER\_STATUS: LOGICAL DESIGN FROZEN · PRD HOLD · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED<br />PHASE: Post-install agent discovery check<br />TASK: Record Codex skill discovery after the install session ended.<br />OWNER\_REQUEST: Verify skill discovery on each agent after restart; maintain EAX HOLD and safety boundaries.<br />FACTS: The active Codex session's available skills registry now includes 100x and all installed 100x mode skills from the shared agent skills directory. This is direct evidence that Codex discovery is active in this session.<br />APPROVED\_DECISIONS: No change to MDR or EAX readiness.<br />PROPOSALS: None.<br />FINDINGS: Codex skill discovery VERIFIED for this active session. Claude Code remains unverified because its launcher returned Access is denied. Antigravity remains unverified because its executable was not found; its documented skill path exists and is readable. Release provenance remains unverified because gh is unavailable.<br />CHANGES: Updated verification status only. No repo or config changes.<br />VERIFICATION: Current session skill registry lists 100x, 100x-adhd, 100x-bakeoff, 100x-continue, 100x-cook, 100x-grind, 100x-judge, 100x-mockup, 100x-overnight, 100x-report, 100x-setup, 100x-solo, 100x-status and 100x-wrapup.<br />EVIDENCE: <mention url="https://app.notion.com/p/448fe767ef7a8155a4f8de332169a6e6">20270101 · Codex · 100x Engineer v0.2.1 Installation & Verification · HOLD</mention> · <mention url="https://app.notion.com/p/448fe767ef7a8132a847c5561e7c29aa">20270101 · Codex · 100x Installation Paths · Append-only correction</mention><br />OPEN\_ISSUES: Claude Code and Antigravity runtime discovery not verified. Artifact provenance not cryptographically verified.<br />NEXT\_ACTION: Verify Claude Code and Antigravity in fresh usable sessions when available. Do not run setup or autonomous modes.<br />SYNC\_STATUS: SYNCED
</content>
</page>