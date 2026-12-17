# Fase 06 — Transaction Management dan Verification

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

Membangun pencatatan transaksi manual, workflow verifikasi, explorer transaksi, dan traceability sumber data.

## Status transaksi

```text
DRAFT
SUBMITTED
UNDER_REVIEW
NEEDS_CORRECTION
VERIFIED
REJECTED
CANCELLED
```

## Pekerjaan

- Buat form transaksi manual.
- Buat My Submissions.
- Buat transaction explorer dan detail.
- Implementasikan status transition.
- Implementasikan transaction status events.
- Implementasikan Finance verification.
- Implementasikan correction reason.
- Implementasikan cancellation dan reversal.
- Implementasikan self-verification prevention.
- Hubungkan transaksi dengan source dan budget dimension.

## Acceptance criteria

- [ ] Staff dapat membuat transaksi manual.
- [ ] Transaksi wajib memiliki budget dimension yang valid.
- [ ] Tahun dan currency transaksi mengikuti budget dimension.
- [ ] Staff dapat melihat status transaksi miliknya.
- [ ] Finance Admin dapat meninjau transaksi.
- [ ] Pengembalian untuk koreksi mewajibkan alasan.
- [ ] Finance Admin tidak dapat memverifikasi transaksi sendiri jika terjadi konflik kepentingan.
- [ ] Transaksi belum `VERIFIED` tidak masuk verified realization.
- [ ] Draft, pending, returned, rejected, dan cancelled tidak masuk verified realization.
- [ ] Transaksi terverifikasi tidak dapat dihapus permanen.
- [ ] Reversal mempertahankan relasi ke transaksi asal.
- [ ] Setiap status change memiliki actor, timestamp, dan alasan jika diperlukan.
- [ ] Transaksi verified memiliki verification method.
- [ ] Sumber dan provenance transaksi dapat ditelusuri.
- [ ] Verifikasi tidak dianggap sebagai persetujuan pengeluaran.

## Output

- Manual transaction form.
- Transaction workflow.
- Transaction explorer.
- Transaction detail.
- Finance verification queue.
- Transaction audit events.
