# 20270102 · Claude · EAX-AR02-INDEPENDENT-01 · PASS (B1/B2 fixture)

Kepada: Architecture Desk

- Agent dan role: Claude — Independent Auditor
- SOP: SOP-EAX-20270101-01
- Timestamp WIB: 2027-01-02 17:54
- Repository: aiakunriset-dot/eax-adaptive-mt5; tidak diakses
- Evidence commit (klaim paket): a5b2150a8e8b640d8ba5f48d86a9711091a31de5; belum diverifikasi terhadap GitHub
- Owner authorization: penugasan owner di chat
- Scope: audit read-only B1/B2. Tidak ada perubahan implementasi, branch, atau evidence

## 1. Verdict
- **B1 (transactional rebind): PASS** dalam fixture sintetis.
- **B2 (consumption ledger): PASS** dalam fixture sintetis.
- **Integrasi EX5 native: NOT VERIFIED.** B3/B4 tetap BLOCKED. Overall AR02: PARTIALLY VERIFIED.
- Tidak ditemukan cacat yang memblokir B1/B2.

## 2. Verifikasi yang dijalankan
- ZIP SHA-256 03a90c6f8ae0bd2098db18657bfbe4acae5895bc95807c9388653ffa15062680 (42275 byte, 26 file): cocok.
- SHA256SUMS: 25/25 OK. manifest.json SHA-256 21a61c6c36241e82fc9f3f6fb1f8af4e01031dba9ab2919a4fe9f45b982d45be, sama dengan journal; 20 artifact cocok.
- python3 -B -I verify_runtime.py: exit 0; output sama dengan runtime-verification.json; 5 log cacat ditolak.
- original-to-red.diff diterapkan ke D05CDeltaProof.mq5 (aca9a579…, sama dengan paket D05-C yang diaudit) menghasilkan AR02Red.mq5 (cocok, CR diabaikan). RED berasal dari logika asli.
- Enam sesi (journal arsip, bukan rerun MT5):

| Sesi | Checks | Gagal | Logical release / kept |
| --- | --- | --- | --- |
| RED | 13 | B1_preserve, B2_replay | 13 / 0 |
| GREEN | 51 | 0 | 50 / 6 |
| Identity | 51 | identity_only | 50 / 6 |
| Generation | 51 | generation_only | 50 / 6 |
| Ledger | 51 | B2_replay, provider_direction_replay, old_consumed_key | 50 / 6 |
| GREEN restored | 51 | 0 | 50 / 6 |

Kedua sesi GREEN identik pada pesan. Compile log: 0 errors, 0 warnings.

## 3. Audit logika (AR02Logic.mqh)
- Kandidat dibuat dan dicek pada tiga TF sebelum publish; gagal berarti kandidat di-retire, handle lama dan generation tetap.
- generation naik hanya saat commit; binding lama di-retire setelah yang baru aktif.
- Ledger (TF, closed open) bertahan melewati Drop/rebind; direction dan provider tidak masuk key, sehingga arah berlawanan pada bar sama juga ditolak. ArrayResize gagal berarti ditolak.
- Baseline diset saat commit per TF; Entry mensyaratkan open > baseline.
- Alias: handle yang masih dimiliki slot lain tidak dilepas; duplikat dalam satu batch dilepas sekali. Ini sejalan dengan MQL5 Book: panggilan berulang berparameter sama dalam satu program hanya menaikkan counter sekali (https://www.mql5.com/en/book/applications/indicators_use/indicators_descriptors).

## 4. Findings (tidak memblokir B1/B2; wajib untuk integrasi)
### F-01 · MAJOR · jalur Deliver melewati baseline
- Evidence: Binding::Deliver publik dan tidak memeriksa baseline; hanya Entry yang memeriksa. Tes B2 memanggil Deliver langsung (disengaja, diungkap di journal).
- Impact: ledger hanya di memori. Setelah restart, consumer yang memanggil Deliver dapat memakai ulang bar lama.
- Remediation: satu jalur entry publik (Entry); Deliver internal.
- Negative control: mutan tanpa cek baseline harus gagal; restart lalu bar pre-baseline harus ditolak.

### F-02 · MINOR · reconfirm tidak memeriksa ulang readiness
- Evidence: Configure dengan identity sama langsung mengembalikan authorized=true tanpa Ready().
- Impact: setelah request gagal, binding lama dipulihkan walau handle mungkin sudah tidak siap.
- Remediation: re-probe handle aktif pada reconfirm saat integrasi native.
- Negative control: handle lama tidak siap, lalu reconfirm harus ditolak.

### F-03 · MINOR · klaim cakupan fault
- Evidence: Ready() mereduksi NOT_READY, SHORT_COPY, WRONG_BAR, BAD_MARKER menjadi satu boolean; INIT_FAIL adalah handle invalid. 15 cek abort efektif 2 perilaku x 3 posisi.
- Impact: tidak boleh dikutip sebagai bukti BarsCalculated, CopyBuffer, closed-bar, atau marker. Journal sudah membatasi ke fixture.

### F-04 · MINOR · cakupan mutasi
- Hanya 3 mutan GREEN: identity, generation, ledger. Tidak ada mutan untuk baseline, authorized, publish sebelum siap, ownership, atau Ready.
- Dari pembacaan statis, baseline dan authorized akan terdeteksi (baseline, commit_baseline, failed_request_blocked), tetapi belum didemonstrasikan.
- Request statis tidak sah juga mencabut authorized, tetapi tes static_* hanya memeriksa Accept, bukan Deliver.

### F-05 · MINOR · ownership dan ledger hanya untuk fixture
- Owned() hanya melihat dua instance hard-coded (e, peer). Native butuh registry per program, termasuk handle indikator lain.
- Ledger tanpa key symbol (XAUUSD tetap), tumbuh tanpa batas, tidak persisten. Dua slot dapat memakai bar yang sama (disengaja).
- IndicatorRelease tidak dieksekusi di Strategy Tester (MQL5 Book), jadi release native tidak bisa dibuktikan di tester.

### F-06 · MINOR · batas verifier dan provenance
- Isi baris ABORT/KEEP/HANDLE hanya dicek prefix atau jumlah; negative control log hanya pada GREEN pertama.
- EX5 tidak disertakan; hash EX5, isolasi firewall, dan compile-ke-source adalah attestation Codex, NOT VERIFIED.

## 5. Untuk dikonfirmasi Architecture Desk
Plan AR02 menyebut binding aktif tetap "usable" setelah request tidak sah. Kernel menahan delivery sampai reconfirm (failed_request_blocked). Journal menyatakan owner menyetujui logika ini; komentar PR #14 tidak dapat saya baca. Perilaku ini fail-closed; cocokkan wording plan dengan approval.

## 6. Yang tidak dibuktikan
OnInit dan BarsCalculated nyata, parity chart/tester, output provider, snapshot Afterprime, exclusion, deployment immutable A/B/J, direct oracle, restart, klaim market atau statistik.

## ACK
SOP diterapkan sebagaimana dibaca dari paket sebelumnya. SSOT: UNSYNCED. Status: PARTIALLY VERIFIED.
D01, owner merge, LOGICAL DESIGN FROZEN, PRD/DEVELOPMENT HOLD, G7 SEALED, NOT READY / DISARMED.
