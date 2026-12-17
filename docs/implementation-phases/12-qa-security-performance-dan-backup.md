# Fase 12 — QA, Security, Performance, dan Backup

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

Memastikan sistem aman, konsisten, cepat pada volume MVP, dan dapat dipulihkan.

## Pekerjaan

- Lengkapi unit, integration, dan end-to-end test.
- Uji calculation dan status transition.
- Uji RBAC dan server-side authorization.
- Uji locked fiscal year dan correction.
- Uji import, duplicate, reconciliation, dan migration.
- Uji file access dan upload security.
- Jalankan security review.
- Jalankan performance test untuk kurang dari 20 pengguna awal.
- Implementasikan database dan document backup.
- Lakukan restore test.

## Acceptance criteria

- [ ] Semua business calculation memiliki automated test.
- [ ] Semua status transition memiliki test.
- [ ] Permission tanpa akses menghasilkan `403`.
- [ ] Frontend manipulation tidak dapat melewati authorization.
- [ ] Locked fiscal year terlindungi pada UI, API, dan database.
- [ ] Self-verification ditolak.
- [ ] Currency berbeda tidak dapat dijumlahkan.
- [ ] Summary dan transaction overlap terdeteksi.
- [ ] Duplicate import terdeteksi.
- [ ] Tidak ada critical atau high security issue yang belum ditangani.
- [ ] Dashboard dan filtered table mencapai target sekitar 3 detik pada volume MVP.
- [ ] Database backup berhasil.
- [ ] Document storage backup berhasil.
- [ ] Restore test berhasil.
- [ ] Error logging dan monitoring tersedia.
- [ ] Deployment tidak menghapus data.
- [ ] Test report dan defect report tersedia.

## Output

- Automated test suite.
- Security review report.
- Performance report.
- Backup and restore report.
- Release candidate build.
