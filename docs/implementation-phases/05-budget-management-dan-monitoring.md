# Fase 05 — Budget Management dan Monitoring

## Master Prompt Global

Anda adalah lead software engineer dan product implementation partner untuk membangun **Perwakilan Finance Hub**, aplikasi web internal untuk KBRI Sarajevo.

Tujuan aplikasi adalah menyediakan satu platform internal untuk visibilitas, monitoring, pencatatan, verifikasi, import, rekonsiliasi, dokumentasi, pelaporan, dan audit data anggaran perwakilan. Aplikasi ini bukan pengganti SAKTI, SIMKEU, sistem akuntansi pemerintah, sistem pembayaran, online banking, procurement system, atau workflow persetujuan penggunaan anggaran.

Prinsip wajib: shared budget pool tingkat perwakilan; kode anggaran dan fiscal year sebagai dimensi utama; fungsi hanya atribut pelaporan; pagu, transaksi, summary, komitmen, dan opening balance terpisah; summary tidak boleh menjadi transaksi fiktif; realisasi dan komitmen tidak boleh double counted; carry-forward tidak otomatis; locked fiscal year read-only; koreksi terkunci wajib berotorisasi dan diaudit; currency berbeda tidak boleh dijumlahkan; tidak boleh ada data produksi fiktif.

Role utama: Staff, Finance Admin, Supervisor, dan System Administrator. Permission sensitif wajib diperiksa di server.

Model inti mencakup fiscal year, budget code, budget dimension, budget line/revision, opening balance, data source, realization coverage, transaction, summary realization, commitment, import, reconciliation, migration, document version, correction, dan audit.

Gunakan modular monolith berbasis Next.js, TypeScript, PostgreSQL, Prisma, Zod, secure sessions, private storage, dan Decimal/Numeric. Gunakan SQL migration untuk trigger serta constraint lanjutan.

Tanggal fiscal year, definisi komitmen, format spreadsheet, identifier transaksi, mata uang, kelengkapan historis, hosting, retention, dan hierarki kewenangan tidak boleh diasumsikan sebelum divalidasi.

Kerjakan hanya scope fase ini. Jangan mengubah business rules tanpa persetujuan. Pada akhir fase laporkan perubahan, test, acceptance criteria, asumsi, risiko, dan keputusan terbuka.

## Tujuan fase

Membangun pagu, revisi pagu, opening balance terpisah, reporting scope, dan monitoring dashboard berbasis kode anggaran.

## Pekerjaan

- Implementasikan budget initialization.
- Implementasikan budget lines dan initial pagu.
- Implementasikan append-only budget revisions.
- Implementasikan opening balance records.
- Implementasikan budget reporting scopes.
- Implementasikan parent-child subtotal behavior.
- Implementasikan dashboard KPI.
- Implementasikan Budget Code Explorer dan detail.
- Implementasikan data quality states.

## Acceptance criteria

- [ ] Finance Admin dapat memasukkan pagu awal.
- [ ] Pagu memiliki sumber, currency, tanggal berlaku, dan penginput.
- [ ] Revisi menyimpan nilai sebelum, nilai sesudah, delta, alasan, sumber, dan timestamp.
- [ ] Revisi tidak menghapus atau menimpa histori.
- [ ] Koreksi pagu dibuat sebagai compensating revision.
- [ ] Opening balance tidak masuk otomatis ke initial pagu.
- [ ] Dashboard menampilkan pagu aktif per fiscal year.
- [ ] Dashboard memisahkan pagu, verified realization, active commitments, dan indicative remaining.
- [ ] Parent-child tidak dihitung ganda.
- [ ] Currency berbeda tidak dijumlahkan.
- [ ] Pagu nol tidak menyebabkan pembagian dengan nol.
- [ ] Saldo negatif ditampilkan sebagai warning.
- [ ] Data kosong atau tidak lengkap tidak ditampilkan sebagai angka fiktif.
- [ ] Setiap KPI dapat ditelusuri ke detail dan source.
- [ ] Dashboard menampilkan waktu pembaruan dan kualitas data.

## Output

- Budget management module.
- Budget revision module.
- Opening balance module.
- Dashboard.
- Budget explorer dan detail.
- Monitoring calculation views.
