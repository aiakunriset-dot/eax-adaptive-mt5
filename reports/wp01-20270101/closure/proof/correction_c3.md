## C3 · ALLOW → BLOCK pada penolakan profil

Dokumentasi kontrak dari MDR S5.3, 18.4 dan TS-01. ALLOW di bawah adalah hasil gerbang profil hipotetis ketika syarat lain terpenuhi. Dalam fixture, izin operasional selalu DISARMED.

| Kejadian | Profil aktif | Gerbang untuk tambahan risiko terdampak | Kewajiban yang terbukti |
| --- | --- | --- | --- |
| Sebelum pengajuan | P0 valid | ALLOW jika seluruh syarat lain terpenuhi | Pertahankan CLOSE dan proteksi P0 yang sah |
| P1 ditolak | P0 tetap utuh. Catat alasan dan sasaran penolakan | BLOCK pada penolakan yang sama, sebelum keputusan tambahan berikutnya | Lanjutkan CLOSE dan proteksi yang sah atas identitas, sasaran dan otoritas terverifikasi |
| P1 diajukan ulang dan lolos | Aktivasi terkendali sesuai MDR | Evaluasi kembali seluruh syarat termasuk otorisasi | Rekonsiliasi kewajiban sesuai mandat yang berlaku |

Contoh dokumen. P0 memuat batas risiko lebih longgar. P1 mengajukan batas lebih rendah tetapi override Trail membuat A ≤ L. Tolak P1 secara atomik. Batas P0 tidak dapat dipakai untuk mengizinkan tambahan risiko setelah penolakan. CLOSE/proteksi yang sudah sah tetap berjalan sesuai kewenangan.

R2 menyimpan profil lama dan penanda kewajiban, serta menetapkan additions=False sebelum resolve. R2 berawal dari False. Transisi operasional ALLOW → BLOCK di sini didokumentasikan, dengan R2 sebagai bukti offline untuk postcondition penolakan saja. C3 tidak menjalankan ulang suite atau mengubah source validator.
