# Fase 04 — Authentication, RBAC, dan Master Data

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

Membangun identitas pengguna, hak akses, fiscal year, currency, kode anggaran, dan budget dimension.

## Pekerjaan

- Implementasikan user, role, permission, session, dan account status.
- Implementasikan server-side authorization middleware.
- Implementasikan fiscal year dan status transition.
- Implementasikan currencies.
- Implementasikan fiscal budget codes dan parent-child hierarchy.
- Implementasikan budget code paths.
- Implementasikan budget dimensions.
- Implementasikan data source registry.
- Implementasikan audit untuk akun, role, permission, dan master data.

## Acceptance criteria

- [ ] Pengguna aktif dapat login dan logout.
- [ ] Pengguna inactive tidak dapat login.
- [ ] Session dapat dicabut.
- [ ] Permission diperiksa di server.
- [ ] Staff tidak dapat mengelola pagu, import, atau verifikasi.
- [ ] Finance Admin memiliki permission sesuai matriks.
- [ ] Supervisor tidak otomatis memiliki seluruh permission Administrator.
- [ ] Fiscal year mendukung status `DRAFT`, `ACTIVE`, `CLOSING`, dan `LOCKED`.
- [ ] Status fiscal year hanya dapat berpindah melalui transisi valid.
- [ ] Kode anggaran unik dalam satu fiscal year.
- [ ] Parent-child code dapat ditelusuri.
- [ ] Currency wajib berasal dari master currency aktif.
- [ ] Budget dimension unik berdasarkan kode dan currency.
- [ ] Tidak terdapat relasi anggaran yang dimiliki fungsi.
- [ ] Perubahan akun, role, permission, dan master data diaudit.

## Output

- Authentication module.
- RBAC dan permission middleware.
- Fiscal year module.
- Budget code dan currency master.
- Budget dimension module.
- Audit events untuk administrasi.
