# Fase 02 — Arsitektur Teknis dan UX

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

Menghasilkan desain teknis, model data, kontrak modul, dan rancangan UX yang siap diimplementasikan.

## Pekerjaan

- Finalisasi modular monolith architecture.
- Finalisasi ERD dan migration strategy.
- Finalisasi budget dimensions, coverage, reporting scope, dan provenance.
- Definisikan calculation views.
- Definisikan RBAC dan permission matrix.
- Definisikan status transition transaksi dan fiscal year.
- Definisikan import staging pipeline.
- Buat wireframe dashboard, explorer, detail, form, dan report.
- Buat threat model dan document access model.
- Definisikan backup, restore, logging, dan deployment model.

## Acceptance criteria

- [ ] ERD telah direview bersama Product Owner dan Finance.
- [ ] Tidak ada model alokasi pagu per fungsi.
- [ ] Pagu, transaksi, summary, komitmen, dan opening balance terpisah.
- [ ] Formula finansial memiliki contoh input dan expected output.
- [ ] Permission sensitif memiliki definisi dan server-side enforcement plan.
- [ ] Locked fiscal year memiliki desain enforcement pada API dan database.
- [ ] Import memiliki staging, preview, confirmation, dan row-level error design.
- [ ] Dokumen menggunakan private storage.
- [ ] Semua halaman utama memiliki loading, empty, error, dan denied state.
- [ ] Tidak ada workflow persetujuan pengeluaran dalam desain MVP.

## Output

- Architecture decision record.
- Final ERD.
- Module boundaries.
- API/service contract.
- Permission matrix.
- UX wireframes.
- Calculation specification.
- Threat model.
