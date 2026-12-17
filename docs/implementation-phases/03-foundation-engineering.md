# Fase 03 — Foundation Engineering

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

Membangun kerangka teknis yang stabil untuk seluruh fase berikutnya.

## Pekerjaan

- Buat struktur repository dan module boundaries.
- Konfigurasi Next.js, TypeScript, PostgreSQL, Prisma, dan Zod.
- Buat migration pipeline.
- Buat secure session authentication foundation.
- Buat environment configuration dan secret management.
- Buat private storage abstraction.
- Buat logging, error handling, dan health checks.
- Buat CI pipeline dan automated test foundation.
- Siapkan development dan staging deployment.

## Acceptance criteria

- [ ] Aplikasi berjalan di environment development dan staging.
- [ ] Database dapat dibuat dari kondisi kosong menggunakan migration.
- [ ] Health check aplikasi dan database tersedia.
- [ ] Secret tidak disimpan di source code.
- [ ] Route sensitif tidak dapat diakses tanpa autentikasi.
- [ ] Error tercatat tanpa membocorkan password atau data sensitif.
- [ ] Migration dapat dijalankan secara repeatable.
- [ ] Test suite dasar berjalan di CI.
- [ ] Private storage tidak menghasilkan URL publik permanen.
- [ ] Tidak ada default credential production.

## Output

- Project skeleton.
- Database migration baseline.
- Environment documentation.
- CI pipeline.
- Logging dan health check.
- Storage abstraction.
