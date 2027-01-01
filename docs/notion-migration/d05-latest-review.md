# D05 source snapshots

Original source markup retained. Attachment references are not attachment bytes. Historical evidence not re-executed.

## 20270101 · ChatGPT · D05-B Review Reconciliation · Targeted Delta R01–R04 · HOLD

Source: https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5 as of 2027-01-01T10:36:01.357Z:
<page url="https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · ChatGPT · D05-B Review Reconciliation · Targeted Delta R01–R04 · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>SOP-EAX-20270101-01 ACK · ChatGPT · 2027-01-01 WIB (jam presisi tidak diverifikasi).</b> Baseline MDR-20270101-02 / TS-03. Evidence: <mention url="https://app.notion.com/p/448fe767ef7a81c18213d87aafec2ec6">20270101 · Codex · D05-B Native PIN Interchangeability · VERIFIED scoped · HOLD</mention>, <mention url="https://app.notion.com/p/448fe767ef7a8188b9cdcc34dad3a0f9">20270101 · Claude · EAX-D05-B Independent Review · PARTIALLY VERIFIED · BLOCK promosi · HOLD</mention>, <mention url="https://app.notion.com/p/448fe767ef7a81c5a5b4ca152e1a129f">20270101 · Codex · WP01 Final Targeted Correction C1–C3 · HOLD</mention>. Reported HEAD e93606b4246f9cb6187226ef2091c39830563a7b, proof/wp01-targeted-closure; not independently checked. Read-only source/log reconciliation; no native execution or code changes.

## Restored chat acceptance matrix — original, not retroactive test results

| ID | Skenario | Expected result |
| --- | --- | --- |
| N01 | MACD → RSI → MACD | Tiga generation berbeda |
| N02 | Mengubah parameter RSI | Binding lama invalid |
| N03 | Provider invalid | BLOCK |
| N04 | Buffer tidak lengkap | BLOCK |
| N05 | Data stale | BLOCK |
| N06 | MTF 1/2/3 | Closed-bar alignment |
| N07 | E1 Directional + R1 Permission | Entry eligibility hanya jika keduanya memenuhi kontrak |
| N08 | R1 BLOCK → ALLOW | Validasi ulang |
| N09 | Mengganti E1 | R1 dan slot lain tidak terdampak |
| N10 | Chart vs Strategy Tester | Output dan timestamp konsisten |
| N11 | Replay dan truncated history | Kausalitas serta sensitivitas warmup terukur |
| N12 | Negative control | Harness mendeteksi pelanggaran invariant |

Original G01–G05 from ChatGPT chat review: G01 same-provider parameter changes untested; G02 integrated E1×R1 absent; G03 independently truncated history absent; G04 physical memory reclamation unverified; G05 operational broker freshness unverified. These are chat review IDs, not MDR FCA-G IDs. Codex fixture N01–N12 uses different numbering. Preserve both; map by semantic condition, not ID.

Owner actual chat direction: “Yang pertama adalah indikator yang tersedia di mt5 dahulu. Yang penting cara kerjanya. Kalau sudah bisa baru indicator pihak ke3/ex.5.” Followed by “Next” and “Codex selesai. Langkah selanjutnya”. This records native-first sequencing, not new production parameters or retroactive formal MDR authorization. MDR-02 expressly names iMACD; obtain explicit owner scope for any further RSI/ADX delta execution.

## Reconciliation / proposed delta (not an execution authorization)

- R01 / G01: actual input signature + version + symbol + TF identity in binding/observation and no-op fast path. Period-only and TF-only changes invalidate prior generation; identical config preserves it. Reuse C2 pattern.
- R02 / G05: connect freshness gate to actual eligibility, synthetic attestation explicitly labelled; no-attestation native data BLOCK. Old epoch/generation reject. Do not invent clock threshold or attest broker freshness.
- R03: reuse C1 shared-handle guard on release and rollback; test identical native bindings, unaffected peer reads; separate logical ownership and actual release ACK. C1 verified on custom fixture, not native identity guarantee.
- R04 / G02: exact complete distinct active TF set, same cutoff, valid current generation, role-specific unanimous state and permission; R1 BLOCK/invalid denies; ALLOW after revalidation only. Apply approved existing source-bar alignment and age semantics; unknown gap blocks affected eligibility. Test missing/duplicate frame, stale or wrong identity, mixed cutoff, NONE/disagreement, valid ALLOW/BLOCK combinations. No trade.
- R05: correct claims: 15 rows, 8 unique native samples, fixed cutoff; include relevant missing branches in delta only. R06/G03: restore history first/bars/shift diagnostics and gap test in R04; full independently truncated-history proof remains open, do not hold unrelated isolated feasibility on it. R07: lazy calculation is hypothesis, successful changed order observed. G04 physical memory reclamation deferred, no extrapolation.
- RED/GREEN and targeted regression, negative controls for each critical invariant; publish source/diffs, commands, hashes, logs and coverage delta for independent review. No repeat full WP01 or D05-B. Existing F4 operational freshness remains open. No third-party PIN yet.

<b>Next:</b> Codex delta only after owner confirms scope; then Claude review changed evidence and ChatGPT reconcile. GO for preparation; BLOCK execution without scope confirmation, BLOCK promotion. No production, main, G7, trading, PRD, or new parameters. LOGICAL DESIGN FROZEN · DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.
</content>
</page>
---

## 20270101 · Codex · EAX-D05-B Targeted Closure · Native proof · HOLD

Source: https://app.notion.com/p/448fe767ef7a81858379d655fc14e24b

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81858379d655fc14e24b as of 2027-01-01T11:35:36.973Z:
<page url="https://app.notion.com/p/448fe767ef7a81858379d655fc14e24b">
<ancestor-path>
<parent-page url="https://app.notion.com/p/445fe767ef7a81038ea2ff2db0b4704c" title="01 · Jurnal bersama dan uji koneksi"/>
<ancestor-2-page url="https://app.notion.com/p/445fe767ef7a81eb8beac9e7ed2875f8" title="EAX Adaptive MT5 — Shared Memory"/>
<ancestor-3-data-source url="collection://443fe767-ef7a-81ce-a2ef-000b127a13ab" name="Documents"/>
<ancestor-4-database url="https://app.notion.com/p/443fe767ef7a8131b2f5d07e846d0b70" title="Documents"/>
</ancestor-path>
<properties>
{"title":"20270101 · Codex · EAX-D05-B Targeted Closure · Native proof · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>ENTRY\_ID</b> EAX-D05-B-TARGETED-CLOSURE-20270101

<b>TIMESTAMP\_WIB</b> 2027-01-01 18:34:04 WIB

<b>AGENT</b> Codex

<b>MODEL</b> GPT-6

<b>PROJECT</b> EAX Adaptive MT5

<b>SESSION\_ID</b> UNKNOWN

<b>BASE\_CONTEXT\_ID</b> MDR-20270101-02 / TS-03 / 448fe767ef7a810d9bdbf54df864dff5

<b>REPOSITORY\_HEAD</b> proof/wp01-targeted-closure @ e93606b4246f9cb6187226ef2091c39830563a7b, cocok dengan main GitHub

<b>OWNER\_STATUS</b> DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED

<b>PHASE</b> Proof native MT5 non-trading terisolasi

<b>TASK</b> EAX-D05-B Targeted Closure · SOP-EAX-20270101-01 ACK

<b>OWNER\_REQUEST</b> R01–R04 dan koreksi bukti R05–R07. RED/GREEN, kontrol negatif, regresi terarah dan publikasi untuk review independen.

<b>FACTS</b> RED 19 pelanggaran. GREEN 39/39 di chart dan tester. Lima kontrol negatif terdeteksi. Parity 13 baris, 10 sampel unik, satu cutoff. Tester run 7725799948364186203, 0 deal dan trade.

<b>APPROVED\_DECISIONS</b> Owner mengonfirmasi dalam sesi ini: “Setujui eksekusi sesuai scope tersebut”, termasuk penggunaan ulang fixture iRSI/iADX. MDR-20270101-01/02 tetap berlaku.

<b>PROPOSALS</b> Lanjutkan independent review paket ini pada lingkup delta.

<b>FINDINGS</b> RSI native M15 tercakup. R1 ALLOW dan attestation positif untuk test terintegrasi merupakan injeksi terkontrol. Data historis yang lebih tua tidak menutup gap bar yang diharapkan.

<b>CHANGES</b> Delta pada reports/wp01-20270101/closure/proof/d05b-delta. Menggunakan binding dan runner proof yang sudah ada serta guard WP01 C1.

<b>VERIFICATION</b> MetaEditor 0 error/0 warning untuk semua run. python [verify.py](http://verify.py) memeriksa kasus, hash source, hasil native, parity dan ID tester. 100x v0.2.1, deploy.preview=off.

<b>EVIDENCE</b> Lampiran di bawah dan <mention url="https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5">20270101 · ChatGPT · D05-B Review Reconciliation · Targeted Delta R01–R04 · HOLD</mention>.

<b>OPEN\_ISSUES</b> Independent review, freshness broker, truncated-history independen, repaint umum dan reclamation memori fisik.

<b>NEXT\_ACTION</b> Reviewer independen memeriksa perubahan dan bukti terarah. Pembaruan readiness mengikuti keputusan owner.

<b>SYNC\_STATUS</b> Paket dan lampiran diterbitkan untuk verifikasi baca ulang.

## Laporan proof

<b>VERIFIED untuk fixture terisolasi, menunggu independent review. DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED.</b>

Owner menyetujui delta R01–R04 dan koreksi bukti R05–R07, termasuk penggunaan ulang iRSI/iADX di fixture native MT5 non-trading. Acuan scope dan pemetaan terhadap matriks N01–N12 asli ada pada <mention url="https://app.notion.com/p/448fe767ef7a810d9bdbf54df864dff5">20270101 · ChatGPT · D05-B Review Reconciliation · Targeted Delta R01–R04 · HOLD</mention>.

SOP-EAX-20270101-01 ACK. Worktree <code>proof/wp01-targeted-closure</code> pada <code>e93606b4246f9cb6187226ef2091c39830563a7b</code>, cocok dengan main GitHub. Direktori delta berdiri sendiri. Native backend MetaEditor dan MT5 melalui runner proof yang sudah ada, dengan akun DEMO diverifikasi sebelum interaksi. Quant-Pro memandu alur, Superpowers TDD menentukan urutan RED/GREEN, 100x memandu pemeriksaan invarian dan mutasi, serta CLI-Anything memandu penggunaan backend native dan verifikasi artefak JSON. 100x lokal melaporkan 0.2.1. Tidak ada pipeline tambahan.

| Temuan | Bukti dan batas cakupan |
| --- | --- |
| R01 · Identitas binding | Key berisi simbol, provider, versi kontrak fixture dan build, argumen bertipe yang diberikan kepada constructor native, serta daftar TF aktif. RSI 14→21 dan M15→M30 terpisah menaikkan g1→g2→g3. Konfigurasi identik mempertahankan generasi, observasi dari g1 tetap BLOCK saat konfigurasi dipulihkan, dan pembacaan g3 mencatat nilai native RSI 21 termasuk M30. |
| R02 · F4 eligibility | Evaluator mewajibkan Connected, Synchronized, ValidCausalData dan attestation yang cocok dengan quote, epoch koneksi, dan generation masing-masing binding. Masukan native tanpa attestation dan kontrol dengan arah/izin yang memenuhi syarat keduanya BLOCK. Connected, sync, kausalitas, epoch, generation dan quote yang salah diuji secara terkontrol. Attestation dan skenario koneksi positif/negatif disuntikkan oleh fixture. Freshness broker operasional tetap OPEN. |
| R03 · Shared handle | Binding iMACD identik mengembalikan ID 10 pada build 6410. Guard WP01 C1 dilewati oleh mutant dan peer gagal baca. GREEN menjaga peer saat drop dan saat rollback setelah pembuatan TF1 lalu kegagalan TF2 yang disuntikkan. Total 21 referensi logis dibersihkan, 2 pelepasan API ditahan selama peer memakai handle, dan 19/19 pelepasan API terakui pada chart. Saldo logis akhir nol. Reclamation memori fisik tetap di luar bukti. |
| R04 · E1 × R1 | Evaluator memerlukan set TF aktif yang tepat, setiap frame unik, cutoff dan identitas binding yang sama, arah E1 bulat BUY/SELL dan seluruh R1 ALLOW. Uji 3×3 dan 2×1 memakai observasi native dengan state/permission yang disuntikkan untuk truth table. R1 BLOCK dan R1 invalid menahan eligibility. Kontrol recovery membaca ulang frame R1 secara native dan memberikan state ALLOW sintetis sebelum evaluasi ulang. |
| R05 · Coverage | Baseline D05-B memiliki 15 baris parity dengan 8 sampel native unik pada cutoff tetap. Delta membandingkan 13 baris dengan 10 sampel unik berdasarkan provider, argumen, TF dan source bar. Delta memperlihatkan native RSI M15 dan RSI periode 21 pada M1/M5/M30. Native RSI BUY/NONE dan native ADX ALLOW serentak pada 3 TF tidak tercapai pada cutoff ini. |
| R06 · Alignment | Medan <code>history_first</code>, <code>bars</code> dan <code>shift</code> dicatat. Untuk fixture intraday, hanya bar tertutup yang diharapkan pada grid setiap TF yang diterima. Kontrol gap mengganti M15 dengan satu bar lebih lama dan harus BLOCK. Untuk STATE ini hanya dibuktikan validitas bar saat evaluasi, tanpa episode/retry atau parameter umur baru. Histori awal berbeda antara chart dan tester. Uji terpotong independen, kalender broker, dan repaint umum tetap terbuka. |
| R07 · Readiness | Jalur GREEN menggunakan urutan CopyBuffer sebelum BarsCalculated dan mempertahankan exact-count dan warmup. Strategi Tester menyelesaikan rebind dengan urutan tersebut. Lazy calculation tetap hipotesis atas masalah sebelumnya. |

## RED, GREEN, dan kontrol negatif

| Run | Assertions | Pelanggaran |
| --- | --- | --- |
| D05DeltaRed2 chart | 34 | 19 |
| D05DeltaGreen chart | 39 | 0 |
| D05DeltaGreen tester | 39 | 0 |
| D05DeltaR01, bypass identitas fast path | 39 | 4 |
| D05DeltaR02, bypass F4 | 39 | 8 |
| D05DeltaR03, bypass peer guard | 39 | 3 |
| D05DeltaR04, bypass kelengkapan/keunikan TF | 39 | 3 |
| D05DeltaR06, bypass latest-closed grid | 39 | 1 |

Semua binary yang dijalankan dikompilasi dengan 0 error dan 0 warning. Percobaan compile RED pertama berhenti sebelum chart karena satu warning shadowing. Artefak tersebut dipertahankan. RED mempertahankan perilaku lama di balik adapter minimal untuk menjalankan uji terarah.

Tester run <code>7725799948364186203</code> menggunakan EURUSD M1 open prices, 2026-12-16–17 dengan cutoff server 2026-12-16 10:16. Bukti memakai 616 generated bars dan 2.438 generated ticks dengan 0 deal dan 0 trade. Deviasi absolut buffer maksimum chart/tester 5,40012479177676e-13, di bawah toleransi 1e-10. Chart proof ditutup sesuai ID masing-masing.

## Reproduksi dan review

Dari direktori ini, jalankan <code>python run_native.py D05DeltaRed2 chart</code> dan <code>python run_native.py D05DeltaGreen chart</code>, lalu <code>python run_native.py D05DeltaGreen tester</code> dan satu perintah <code>python run_native.py <fixture> chart</code> untuk setiap mutant di tabel. Runner memakai absolute paths MetaEditor, membuka chart EURUSD baru, dan melakukan cleanup per ID. Tujuan file dan log native menggunakan aturan no-overwrite. Untuk rerun gunakan salinan proof dengan nama fixture dan direktori output terpisah. Jalankan <code>python verify.py</code> untuk memeriksa set pelanggaran yang tepat, keseimbangan resource, ID tester, parity, alignment dan hashes.

<code>RED-to-GREEN.diff</code> membandingkan kedua source yang benar-benar dikompilasi. <code>verification.json</code> menyimpan hasil verifier, SHA-256 source, EX5 yang dicatat runner, dan SHA-256 artefak lokal. Jurnal native merupakan output MCP yang difilter berdasarkan tag fixture. Baseline source lokal <code>d05b/D05BProof.mq5</code> yang dipakai untuk RED memiliki SHA-256 <code>e46d629844889d6f13c004e301764433d664a7afa3635cd68825d491e2807112</code>. Ulangi hanya delta yang perlu untuk review independen.

## Lampiran untuk independent review

<file source="notion-file-block://448fe767-ef7a-81c6-bbbc-cc29271dfc6d/ebc7e85f-7fff-4602-8e9e-37256bf2bc9d?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=D05DeltaGreen.mq5.txt" />

<file source="notion-file-block://448fe767-ef7a-81f8-8367-c019ecf562ca/7046b279-5b63-49a8-8379-a073d209fee5?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=D05DeltaRed2.mq5.txt" />

<file source="notion-file-block://448fe767-ef7a-81c4-a341-dcca98f89b0e/25ec8fa9-b673-499d-beb5-4cb614e34089?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=RED-to-GREEN.diff.txt" />

<file source="notion-file-block://448fe767-ef7a-81df-a3d4-c4c1e02d13b3/d98bf8f2-07aa-4bf2-ba26-779160cc0d6d?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=verification.json" />

<file source="notion-file-block://448fe767-ef7a-8189-b1fe-e970bb11c2d8/32d003fc-0656-416e-8814-be014316f7cd?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=proof-source-and-runner.json" />

<file source="notion-file-block://448fe767-ef7a-81dc-a4b9-ed6a0af4f6ef/b3c2d612-a074-4692-922a-b7e1750b77eb?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=native-red-green-logs.json" />

<file source="notion-file-block://448fe767-ef7a-815d-b62f-c9753faeeb71/29503044-bd08-40c7-be20-690757fd9ad0?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=native-controls-R01-R02-logs.json" />

<file source="notion-file-block://448fe767-ef7a-81ed-8f0a-fd8ac757928b/da38b335-e67e-433d-b546-8281231cb28d?space_id=973fe767-ef7a-818a-a81e-0003f6315d81&name=native-controls-R03-R04-R06-logs.json" />
</content>
</page>
---

## 20270101 · Claude · EAX-D05-B Final Independent Delta Review · GO (isolated custom proof) · HOLD

Source: https://app.notion.com/p/448fe767ef7a81d38d5bca5a46f94f51

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81d38d5bca5a46f94f51 as of 2027-01-01T12:14:21.570Z:
<page url="https://app.notion.com/p/448fe767ef7a81d38d5bca5a46f94f51">
<ancestor-path></ancestor-path>
<properties>
{"title":"20270101 · Claude · EAX-D05-B Final Independent Delta Review · GO (isolated custom proof) · HOLD"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
<b>DEVELOPMENT HOLD · G7 SEALED · NOT READY / DISARMED · READ-ONLY · usulan PROPOSED</b>

## Verdict

- <b>GO (teknis)</b> untuk isolated, non-trading custom MQ5/EX5 compatibility proof, dengan C1–C4 di bawah masuk acceptance criteria. Eksekusinya tetap memerlukan scope dari pemilik.
- <b>BLOCK</b> untuk production, integrasi entry, dan penutupan D05.
- Mekanisme modular <b>native</b> (bind, identitas, generation, shared handle, agregasi E1 × R1) terbukti untuk fixture ini. Kompatibilitas PIN custom <b>NOT VERIFIED</b>.

## Yang diperiksa

- Dibaca: halaman evidence dan baseline, source GREEN, RED-to-GREEN.diff, verification.json, log native RED/GREEN dan lima mutan.
- Tidak dibaca atau dijalankan: source RED penuh, runner, [verify.py](http://verify.py), MT5. SHA-256 tidak dihitung ulang; hanya konsistensi antar-log dan verification.json.

## Assertion dan kontrol negatif

| Run | Hasil di log | Status |
| --- | --- | --- |
| GREEN chart dan tester | 39/39 ok=1; source berisi 39 assertion | VERIFIED |
| RED2 | 19 gagal dari 34 | VERIFIED |
| Mutan R01 | 4 gagal | VERIFIED |
| Mutan R02 | 8 gagal | VERIFIED |
| Mutan R03 | 3 gagal; release kedua ack=0 | VERIFIED |
| Mutan R04 | 3 gagal | VERIFIED |
| Mutan R06 | 1 gagal | VERIFIED |
| Parity | 13 baris, 10 sampel unik, satu cutoff | VERIFIED |

Batas: 39 adalah assertion dalam satu skenario, bukan 39 uji terpisah. RED hanya 34, jadi lima assertion tidak punya RED. Tiga di antaranya juga tidak dibunuh mutan mana pun: bind\_e1\_two\_r1\_one, two\_directional\_one\_permission, same\_native\_handle\_observed.

## Per fokus

| ID | Putusan |
| --- | --- |
| R01 | VERIFIED untuk built-in: input bertipe, build dan daftar TF masuk key; observasi lama ditolak |
| R02 | PARTIAL: logika evaluator terbukti; belum terhubung ke data native (C2) |
| R03 | VERIFIED scoped: satu release mematikan alias, guard mencegahnya; reclamation memori tidak diukur |
| R04 | VERIFIED scoped: set TF tepat dan unik, 3×3 dan 2×1; arah positif dan ALLOW disuntikkan |
| R05 | Klaim 13/10 cocok |
| R06 | Sesuai klaim, intraday saja. Grid ketat akan BLOCK bila bar tidak terbentuk (jeda sesi); validasi sebelum production |
| R07 | Lazy calculation tetap hipotesis |

## Temuan material

### C1 · P1 · Permintaan tidak sah menghapus binding yang sah

- <b>Evidence:</b> <code>Configure</code> menjalankan <code>generation++; Drop();</code> sebelum memeriksa peran slot, period dan TF ganda.
- <b>Counterexample:</b> E1 RSI sah pada g1. <code>Configure(RSI,3,14,PERIOD_M5)</code> (TF3 sama dengan TF2) menghasilkan g2, binding invalid, tiga handle dilepas. Tidak ada assertion untuk ini.
- <b>Bertentangan dengan:</b> MDR-20261230-56 18.1, profil ditolak tidak mengubah generation sah (dibaca pada sesi audit sebelumnya, tidak dibaca ulang kini).
- <b>Koreksi minimum:</b> validasi statis sebelum generation++ dan Drop; return false tanpa mengubah state, dan tahan tambahan sesuai S5.3. Perilaku kegagalan handle saat runtime tidak dibuka ulang di sini.
- <b>Acceptance:</b> tiga permintaan tidak sah; generation, handle dan pembacaan tetap.

### C2 · P2 · Gerbang F4 mencocokkan attestation dengan dirinya sendiri

- <b>Evidence:</b> <code>Eligible</code> tidak menerima quote saat keputusan. <code>Gate</code> membandingkan <code>p.quote</code> dengan <code>p.attested_quote</code>. connected, synchronized dan causal diisi literal oleh test.
- <b>Counterexample:</b> attestation dibuat pada tick t1; tick t2 masuk; Proof tidak berubah, tetap lolos.
- <b>Koreksi minimum (sebelum integrasi, tidak memblokir proof custom):</b> bandingkan dengan quote yang dibaca saat keputusan; ambil status koneksi dan sinkronisasi secara native. Tidak perlu parameter baru. Freshness operasional tetap OPEN.
- <b>Acceptance:</b> quote berubah tanpa attestation baru → BLOCK.

## Acceptance criteria untuk proof custom

- <b>C1:</b> seperti di atas.
- <b>C3 · identitas custom:</b> key memuat path, hash EX5, versi, tipe dan urutan input. Key sekarang hanya <code>native-builtin-v1</code> dan build. Uji: ganti EX5 dengan nama sama → generation baru.
- <b>C4 · handle bukan bukti siap:</b> handle valid tidak membuktikan indikator custom berhasil init. Uji provider yang gagal di OnInit dan file yang hilang → tidak ada observasi. Perilaku ini belum diuji.

<code>PeerOwns</code> hanya mengenal tiga binding dan mengecualikan slot sendiri. Bila kelak dipakai create-then-swap, handle aktif milik slot itu juga harus diperhitungkan.

## Pekerjaan berikutnya

1. Pemilik menetapkan satu custom PIN fixture dan menyetujui scope proof.
2. Codex menjalankan proof dengan C1, C3, C4, ditambah parity chart/tester dan prefix pada bar yang baru tertutup.
3. D05, freshness broker, repaint umum dan histori terpotong tetap OPEN.
</content>
</page>
---

## WP02 Edge Dossier · Persiapan · MDR-20270101-02

Source: https://app.notion.com/p/448fe767ef7a81d5abb2c6f644ba520d

Here is the result of "fetch" for the Page with URL https://app.notion.com/p/448fe767ef7a81d5abb2c6f644ba520d as of 2027-01-01T08:20:37.815Z:
<page url="https://app.notion.com/p/448fe767ef7a81d5abb2c6f644ba520d">
<ancestor-path></ancestor-path>
<properties>
{"title":"WP02 Edge Dossier · Persiapan · MDR-20270101-02"}
</properties>
<iconMetadata>null</iconMetadata>
<content>
Status PREPARATION ONLY. G0, registrasi dan run riset menunggu data dan otorisasi yang sah. Baseline metodologi RC-06/07 (MDR-20261230-48), DLCA-08.1 (MDR-20261231-10), finalitas (MDR-20261231-20), serta WP01 dan D05. Tidak ada trial, optimasi maupun klaim edge.

| Kandidat | Peran dan hipotesis yang akan diuji | Kelayakan teknis dan kontrol prasyarat |
| --- | --- | --- |
| MACD | E1 Directional STATE. Tanda Main−Signal pada closed bar. Baseline untuk membandingkan alternatif. | Satu iMACD per TF, dua buffer, inisialisasi historis dan warmup EMA perlu disejajarkan. Pertahankan NONE sah terpisah dari data invalid. Uji bukti D05 sebelum G0. |
| Donchian Breakout | Kandidat Directional. Close bar sinyal menembus kanal historis. Hipotesisnya trend capture setelah biaya, dengan risiko false breakout. | Eksklusi bar sinyal dari lookback kanal. Uji equality, boundary lookback, missing bars, mapping per TF dan apakah STATE atau event sesuai keputusan berikutnya. Window dan aturan pengulangan harus didaftarkan. |
| RSI | Kandidat Directional. Momentum atau mean reversion merupakan hipotesis terpisah yang harus didaftarkan sebelum pengujian. | Native iRSI layak dipertimbangkan. Tetapkan transform, price, warmup, batas equality dan arah secara eksplisit sebelum run. Periksa keputusan yang bertentangan antar-TF dan current-bar leakage. |
| Kaufman Efficiency Ratio | Kandidat Permission PIN, untuk menyaring kondisi arah yang berasal dari PIN Directional. Bandingkan dengan baseline tanpa permission. | Rasio perubahan absolut terhadap jumlah gerakan absolut pada closed bars. Missing history/penyebut nol harus memiliki kontrak eksplisit sebelum diterapkan. Periksa domain \[0,1\], dampak penurunan cakupan dan pemilihan ambang setelah melihat hasil. |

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

<mention url="https://app.notion.com/p/445fe767ef7a8181ba74e449037ec048">EAX Master Decision Register · Q1–Q57</mention>
</content>
</page>