# EAX Adaptive MT5 — Spec Gabungan v2.1

Draf untuk persetujuan · 27 Desember 2026 · Status: **NOT READY / DISARMED**

## 1. Status dokumen dan preseden

Dokumen ini menggabungkan [Developer Handoff v1.3](https://claude.ai/artifact/AgkXwq4QnRyfgHhLSgQqz9) dengan Greenfield Master Spec v2.0 (SQX Robustness Engine).

- v1.3 **tetap normatif** untuk eksekusi, risiko, basket, jadwal, persistensi, dashboard, daftar parameter, dan Lampiran A–E. Bagian itu tidak disalin ulang agar tidak ada dua versi yang berbeda.
- v2.1 menambah lapisan riset, mengubah roadmap, dan menutup celah. Jika v2.1 secara eksplisit mengubah v1.3, v2.1 menang.
- v2.0 tidak berlaku lagi sebagai spec; isinya hanya berlaku sejauh tercantum di sini.
- Butir bertanda **Usulan** belum menjadi keputusan sampai pemilik menyetujui dokumen ini. Angka bertanda Usulan dibekukan pemilik sebelum data dilihat.

## 2. Tujuan dan batasan

Dashboard dan EA MT5 berbasis PIN, dengan proses pembuktian strategi setara praktik profesional (cross-check ala StrategyQuant).

- MT5 native adalah satu-satunya otoritas live. Python hanya riset.
- Arsitektur agnostik simbol dan broker. Prioritas riset: NAS100, US30, XAUUSD.
- Bukan tujuan: strategy builder genetik, klaim profitabilitas, live tanpa persetujuan eksplisit.

## 3. Keputusan gabungan

| Topik | Keputusan |
| --- | --- |
| Combinator | AND-only: LEADER, TRIGGER, FILTER, SCHEDULE. OR, vote, weighted, MUX ditunda |
| Sinyal dan duplikasi | Aturan v1.3 (max\_age\_bar, signal\_id, intent ID). TTL 120 detik dan kunci (symbol, bar) dari v2.0 dibuang |
| Transport sinyal | PIN native di terminal. Jalur Python-JSON, ZeroMQ, DLL dibuang |
| Sizing | RiskBase = min(balance, equity). Kelly dan volatility targeting ditunda |
| Korelasi portofolio | Laporan riset berbentuk tabel. Live memakai MaxPosPerCluster |
| UI | Dashboard MT5 untuk kontrol. Laporan databank bersifat baca saja |
| Dibuang | Heatmap, Relative Strength, BR%, CSM, BQR, GAP, EAX auto-basket |
| Ditunda | ONNX/ML, drift detection, tier de-risking otomatis, panel prop-firm, mode OR/vote |

## 4. PIN EXIT (modul ablation, default OFF)

Tidak masuk baseline. Aturan **Usulan**:

- Hanya menutup posisi managed pada simbol dan arah yang dikonfigurasi; tidak pernah membuka atau membalik posisi.
- Dievaluasi pada bar tertutup, dan hanya event baru yang diamati setelah posisi terbuka.
- Status UNKNOWN, basi, atau invalid berarti **tidak ada aksi**; SL/TP dan basket tetap melindungi.
- FILTER BLOCK dan gerbang jadwal tidak pernah menahan exit.
- Basket SL, Account Guard, dan SL keras tidak bergantung pada PIN EXIT.
- Penutupan lewat antrean perintah yang sama, dengan reason code baru PIN\_EXIT.

## 5. Arsitektur

```
MT5 data + PIN -> Snapshot -> Signal -> Gate -> Risk -> Execution -> Broker
Protection/Guard (prioritas tertinggi) ------------> Execution
Reconciliation <-> Persistence/Journal      Dashboard -> antrean perintah

Recorder/Journal (file) -> Python: baseline -> funnel -> databank -> profil ber-hash
```

Satu-satunya artefak yang kembali dari riset ke EA adalah profil konfigurasi ber-hash SHA-256, dipasang manual dan diverifikasi saat OnInit.

### Rekaman PIN

Envelope PIN Protocol v1 dari v2.0 tidak dipakai sebagai transport. Ia diganti skema rekaman untuk riset dan jurnal:

`schema_ver, pin_id, role, symbol, broker_symbol, timeframe, bar_close_time_server, observed_at_server, observed_at_utc, direction, event, buffer_raw, valid, profile_ver, indicator_hash`

### Struktur repo (Usulan)

```
eax-adaptive-mt5/
  docs/       SPEC.md, DECISIONS.md, DEBT.md
  mql5/       Experts/, Include/, Scripts/ (pin_recorder, broker_diag), Tests/
  research/   reference/, baseline/, funnel/, databank/
  tests/      vectors/  (dipakai bersama MQL5 dan Python)
  reports/
```

Fungsi murni (sizing, siklus sinyal, akuntansi basket, floor Lock) ditulis di MQL5 dan referensi Python. Keduanya wajib menghasilkan keluaran sama pada test vector yang sama, dengan toleransi angka yang ditetapkan sebelum uji.

## 6. Data PIN dan repaint

Celah v1.3: Stage 0.1 mewajibkan uji non-repaint, sementara record-and-compare baru tersedia di SHADOW (Fase 2). Penyelesaian (**Usulan**):

1. Stage 0.1 membuat skrip atau EA perekam tanpa fungsi order.
2. Perekam menyimpan nilai bar tertutup secara live selama periode yang ditetapkan pemilik.
3. Nilai rekaman dibandingkan dengan hitungan ulang historis. Setiap perbedaan berarti PIN tidak lolos.
4. Ekspor historis untuk baseline dihasilkan bar demi bar di Strategy Tester, bukan satu kali CopyBuffer atas seluruh riwayat.

Batasan: periode di luar rekaman live tidak bisa dibuktikan bebas repaint, hanya disimpulkan. Indikator yang membaca sumber eksternal mungkin tidak bisa diuji di tester.

## 7. Baseline

Satu PIN dengan SL/TP ATR sederhana. Dilaporkan dua hasil (**Usulan**):

- **B0, sinyal murni:** tanpa Basket SL dan Account Guard. Mengukur edge sinyal.
- **B1, dengan guard:** Basket SL dan Account Guard aktif. Mengukur perilaku yang akan dijalankan.

Usulan kriteria: edge dinilai pada B0, dan B1 wajib tetap lolos syarat expectancy dan drawdown. Basket SL berupa nominal uang harus sudah dibekukan sebelum B1 dijalankan.

## 8. Funnel validasi (fail-fast)

Gagal di satu gerbang berarti REJECT atau RESEARCH AGAIN. Tidak ada rescue tuning.

| Gate | Isi | Lulus bila |
| --- | --- | --- |
| G0 Data | Verifikasi PIN, timestamp, anti-lookahead | Semua uji lulus |
| G1 Biaya dan sampel | Spread, komisi, swap, slippage, delay satu bar | Rata-rata PnL kotor semua trade > k × rata-rata biaya per trade; sampel efektif memadai |
| G2 Plateau | Hanya jika parameter dioptimasi | Tetangga parameter tetap kuat; puncak tunggal ditolak |
| G3 Walk-Forward | Purge dan embargo, state direset per fold | Mayoritas fold lolos, tanpa drawdown katastrofik |
| G4 Anti-overfit | DSR, PBO/CSCV, SPA atau Reality Check | Ambang beku terpenuhi |
| G5 Monte Carlo | Block bootstrap per siklus/waktu, skip trade, guncangan biaya dan parameter | P95/P99 drawdown dalam batas |
| G6 Multi-market | Simbol atau timeframe serupa | Edge tidak hanya muncul di satu dataset |
| G7 Holdout | Holdout tersegel, dibuka sekali | Kriteria beku terpenuhi |

Koreksi atas v2.0: rumus Break-Even Cost memakai PnL kotor **semua** trade, bukan hanya trade profit. NAS100 dan US30 tidak dihitung sebagai bukti independen.

Benchmark v1.3 (entri acak, buy-and-hold) tetap wajib di G1 sampai G7.

### Angka awal (Usulan, belum ditetapkan)

| Parameter | Usulan |
| --- | --- |
| k (kelipatan biaya) | 1,5 |
| Plateau | tetangga ≥ 90% Sharpe optimum |
| Walk-Forward | minimal 5 fold |
| PBO | tolak > 0,30; batas keras 0,50 |
| Monte Carlo | 5.000 simulasi; skip 5–10% |
| Guncangan biaya | spread dan slippage +25% sampai +100% |
| Guncangan parameter | ±10–20% |

## 9. Databank (SQLite)

PBO dan DSR tidak bisa dihitung dari metrik ringkas saja, sehingga deret return tiap percobaan wajib disimpan.

| Tabel | Isi pokok |
| --- | --- |
| strategy | ID, hipotesis (Edge Dossier), PIN, simbol, timeframe, status |
| trial | ID, waktu registrasi **sebelum** run, git commit, parameter, seed, versi dataset dan fitur, asumsi biaya |
| trial\_return | ID trial, waktu, return per periode dalam grid waktu yang sama |
| gate\_result | ID trial, gate, metrik, ambang beku, PASS/FAIL |
| artifact | hash .ex5, .set, profil, dataset, laporan |
| lifecycle\_event | status lama, status baru, alasan, penyetuju, waktu |

Percobaan yang gagal atau crash tetap dicatat dan dihitung dalam jumlah trial.

Siklus hidup: DRAFT → CANDIDATE → INCUBATION → ACTIVE → PAUSED → RETIRED, dengan REJECTED dari status mana pun sebelum ACTIVE. Status ACTIVE di databank **tidak** mengubah mode EA; ARMED dan AllowLive tetap manual.

## 10. Portofolio

Untuk strategi kedua dan seterusnya: korelasi PnL harian dan mingguan serta jumlah dan durasi posisi bersamaan. Kandidat berkorelasi tinggi yang tidak memperbaiki Sharpe atau drawdown gabungan ditolak. **Usulan** ambang tinjau: korelasi > 0,50.

## 11. Roadmap

| Fase | Isi | Keluar bila |
| --- | --- | --- |
| 0.1 | Inventaris PIN, perekam, uji repaint, Edge Dossier, kriteria dan holdout disegel | PIN terverifikasi, kriteria beku |
| 0.2 | Diagnostik broker (v1.3) | Spesifikasi terverifikasi |
| 1 | Baseline B0/B1, fungsi referensi, databank, gate G0–G7 | Ada edge setelah biaya, atau proyek berhenti |
| 2 | SHADOW dan engine PIN | Compile bersih, tanpa order |
| 3 | Data maju | Konsisten dengan baseline |
| 4 | Ablation satu per satu: Basket TP, trailing, Lock 5-step, filter jadwal/news, PIN EXIT | Keputusan per komponen |
| 5 | Persistensi dan recovery | Uji restart dan file korup lulus |
| 6 | Sizing, proteksi, basket, guard | Uji risiko lulus |
| 7 | Eksekusi, rekonsiliasi, close manager | Fault-injection dan demo lulus |
| 7b | Retest real-tick konfigurasi final (Model=4, random delay) | Selisih terhadap riset dapat dijelaskan, dalam batas beku |
| 8 | Dashboard penuh | Paritas data dan kontrol lulus |
| 9 | Kesiapan rilis | Semua gate lulus dan persetujuan pemilik |

**Usulan:** komponen yang diterima di Fase 4 membutuhkan data maju baru untuk konfigurasi finalnya sebelum Fase 9, karena data Fase 3 hanya mengonfirmasi baseline.

## 12. Uji tambahan

Di luar matriks v1.3 bagian 16:

- PIN EXIT: nonaktif tidak berefek; menutup arah yang benar; UNKNOWN tanpa aksi; tidak tertahan FILTER BLOCK; bentrok dengan SL atau basket close tidak menghasilkan close ganda.
- Perekam: tidak punya jalur order; restart tidak menduplikasi baris; bar terlewat ditandai.
- Paritas: test vector sama untuk MQL5 dan Python.
- Databank: trial tanpa registrasi ditolak; hash berubah terdeteksi.
- Funnel: data dengan lookahead sengaja disisipkan harus tertangkap.

## 13. Belum diverifikasi dan keputusan terbuka

- Inventaris PIN, buffer, semantik, lisensi, dan perilaku repaint: **DATA NOT AVAILABLE**.
- Belum ada kode, compile, backtest, atau hasil uji.
- Semua parameter v1.3 bagian 17 masih belum ditetapkan.
- Perlu keputusan pemilik: semua butir Usulan, durasi rekaman PIN, batas selisih retest real-tick.
