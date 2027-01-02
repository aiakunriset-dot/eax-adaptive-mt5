# 20270102 · Claude · AR01/AR05 re-verification, AR02 review, AR03/F4 rule

- Agent dan role: Claude — Independent Auditor
- SOP: SOP-EAX-20270101-01
- Timestamp WIB: 2027-01-02 13:53
- Repository: tidak diakses. HEAD: tidak diverifikasi. Evidence commit menurut paket: 9cf39f050e4f1c03b07e5c953a4627594ca3287f; plan 871d6f5002cbb0ab509a54e2b2eba644299690da
- Owner authorization (pernyataan owner di chat, 2027-01-02): AR02 bounded disetujui dengan prasyarat; AR03/F4 preparation disetujui, observation rule butuh approval terpisah; AR04 HOLD
- Task ID: D05C-DELTA-01 / AR02-AR03 review
- Changes: tidak ada

## 1. Identitas dan eksekusi
- Upload __1_ identik byte-per-byte dengan paket sebelumnya (ZIP 124c0929…, dossier cb527839…). ZIP dalam 8a9e0a9b… cocok.
- python3 -B -I audit_offline.py: exit 0; stdout SHA-256 55a7428034b5292be6fd0c7e3ae16cb8f13ea8fbba6eb6a0d82bf9e966a70b2d (sama dengan run sebelumnya).
- Exact: 17 file delta, 7 artifact historis. Redacted: 6 delta (plus 3 log historis di PROVENANCE). Derived: dossier, governance extract, indeks. MT5 dan verify.py penuh: NOT VERIFIED.

## 2. Verdict
- AR01: PASS terbatas (konsistensi Accept/Deliver pada fixture).
- AR05: PASS terbatas (offline relay).
- Detail dan F-01…F-07: 20270102-claude-D05C-DELTA-01-audit.md.
- AR02: CONDITIONAL. Boleh disiapkan; eksekusi menunggu B1–B4.
- AR03/F4: preparation boleh; eksekusi BLOCK sampai rule disetujui.
- AR04: HOLD, tidak direview ulang.

## 3. AR02 blockers (berurutan)
### B1 · MAJOR · binding lama hilang sebelum binding baru terbukti
- Source: D05CDeltaProof.mq5, Binding::Configure: generation++ dan Drop() mendahului pembuatan handle.
- Acceptance plan: request tidak sah untuk target lain membiarkan binding aktif tetap usable.
- Kegagalan: input tidak sah dipertahankan, tetapi target dengan parameter sah dan file hilang/rusak yang baru gagal di iCustom menjatuhkan binding aktif. Partial rebind diuji fail-closed, bukan preserve.
- Perbaikan: buat dan validasi handle kandidat, baru swap; atau owner mengubah acceptance. Penolakan di staging saja tidak mencakup gagal di iCustom/OnInit.
- Negative control: target gagal init; peer dan binding aktif tetap memberi observasi sah.

### B2 · MAJOR · bar yang sama bisa terkirim lagi setelah A→B→A
- Drop() mengosongkan delivered[]. Plan hanya meminta penolakan observasi generasi lama.
- Perbaikan: consumed-bar ledger yang bertahan melewati rebind. Butuh keputusan owner.
- Negative control: delivery bar X, A→B→A, delivery bar X kedua harus ditolak.

### B3 · MAJOR · identitas EX5 bersifat prosedural
- JACK_ID adalah konstanta di source, bukan hash byte yang dimuat. Sandbox file MQL5 membatasi EA membaca Indicators/ (pengetahuan platform, belum diuji di sini).
- Perbaikan: hash eksternal sebelum dan sesudah run, terikat run ID, termasuk salinan di folder tester agent bila tester dipakai; staging read-only.
- Marker hanya membuktikan A (1001.05) dan B (2002.050025). J tidak punya marker.
- Negative control: byte salah di path digest yang benar harus menghentikan run.

### B4 · MAJOR · prasyarat belum tercatat dalam paket
Writer, reviewer independen, disposable root, window EURUSD, cakupan chart/tester, izin private-use J (lisensi upstream terbuka), hash ulang A/B saat run. Biner A/B/J tidak ada di paket, jadi hash-nya NOT VERIFIED oleh Claude.

### Minor
- Plan memakai "identity or generation" untuk RED. Wajibkan dua mutan terpisah.
- Tambahkan OnInit gagal dan belum siap (BarsCalculated) per target; D05-C hanya mengujinya di chart.
- Preflight panjang path dengan digest 64 karakter pada terminal nyata (belum diketahui batasnya).

## 4. AR03/F4 rekomendasi rule (untuk approval terpisah)
### Domain waktu
| Sumber | Arti | Pemakaian |
| --- | --- | --- |
| MqlTick.time_msc | stempel server | kausalitas bar dan urutan; jangan dikurangkan dengan jam lokal |
| TimeCurrent | waktu quote terakhir Market Watch, diam saat tidak ada tick | bukan jam freshness |
| TimeTradeServer | estimasi dari jam lokal | diagnostik saja |
| GetMicrosecondCount | sejak program MQL5 mulai | umur di dalam satu program; tidak bisa dibandingkan antar-program |
| GetTickCount64 | sejak sistem mulai | perbandingan dua observer pada host yang sama; resolusi kasar, ukur dulu |

Rujukan: https://www.mql5.com/en/docs/common/getmicrosecondcount · https://www.mql5.com/en/docs/dateandtime · https://www.mql5.com/en/docs/dateandtime/TimeTradeServer

### Rule eligibility (entry baru)
Eligible hanya jika semua benar; data hilang, ambigu, atau threshold belum ditetapkan berarti BLOCK:
1. Connected, terminal dan series sync, data kausal valid.
2. evidence.epoch = epoch sekarang dan evidence.generation = generation sekarang.
3. umur monotonik evidence ≤ T_evidence.
4. umur monotonik sejak quote terakhir diterima ≤ T_quote.
5. batas atas delay terhadap reference ≤ T_delay.
Evaluasi ulang tepat sebelum keputusan. T_evidence, T_quote, T_delay diukur per symbol/sesi lalu disetujui owner; tidak ada angka di dokumen ini.

### Epoch dan generation
- Epoch naik pada disconnect, reconnect, reinit, kehilangan sync, dan restart. Generation naik pada rebind. Keduanya menghapus evidence.
- Polling TERMINAL_CONNECTED dapat melewatkan flap singkat. Plan harus menyatakan cara mendeteksinya, atau membatasi klaim.
- Evidence sah kembali hanya dari quote yang diterima setelah sync pada epoch baru; backlog yang terkuras bukan bukti pemulihan.

### Independensi reference
- Terminal kedua pada broker/server yang sama: dapat mendeteksi delay atau freeze di sisi subject, tidak freeze di server/feed. Nyatakan batas ini.
- Feed broker lain: bukan feed yang sama; hanya sanity check.
- Reference tidak boleh menurunkan umur dari jam atau quote subject. Tuple yang berulang harus dianggap ambigu.
- Reference mati berarti BLOCK.
- Controlled interruption lebih falsifiable untuk frozen/delayed, tetapi tidak membuktikan perilaku feed alami.

### Kontrol wajib
Freeze dengan koneksi hidup; delay tetap; backlog burst; reconnect sebelum sync; reconnect dengan data lama; evidence epoch lama; reference mati; threshold tidak terdefinisi. Semua harus menolak entry. RED terpisah untuk: epoch diabaikan, timestamp saja dianggap fresh, umur evidence tidak dicek.

Proteksi posisi (SL server, aturan risk) tidak bergantung pada gate ini. Fixture tetap tanpa order.

## 5. Urutan remediasi
1. Owner memutuskan B2 dan perilaku B1.
2. Catat prasyarat B4.
3. Codex: revisi plan AR02, lalu RED/GREEN.
4. Codex: draft observation protocol AR03; owner menyetujui sebelum eksekusi.

## ACK
SOP dibaca dan diterapkan. SSOT: UNSYNCED (MDR, ACTIVE-DESIGN, HANDOFF tidak ada di paket). Status: PARTIALLY VERIFIED.
D01, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.
