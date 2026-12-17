# Fase 14 — Production Deployment dan Handover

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

Menjalankan aplikasi di environment resmi yang disetujui dan menyerahkan operasionalnya kepada pihak perwakilan.

## Pekerjaan

- Validasi hosting, storage, domain, SSL, backup, dan data residency.
- Jalankan final security review.
- Deploy migration database production.
- Konfigurasi private document storage.
- Buat akun dan role pengguna.
- Migrasikan data historis yang telah disetujui.
- Jalankan rekonsiliasi sebelum data dipublikasikan.
- Jalankan production smoke test.
- Siapkan monitoring, backup, restore, rollback, dan incident procedure.
- Lakukan training dan handover.

## Acceptance criteria

- [ ] Hosting telah disetujui oleh pihak yang berwenang.
- [ ] Storage dokumen memenuhi kebijakan keamanan internal.
- [ ] HTTPS aktif.
- [ ] Tidak ada default credential production.
- [ ] Database migration production berhasil.
- [ ] Backup database dan dokumen terjadwal.
- [ ] Restore procedure tersedia dan telah diuji.
- [ ] Data historis telah direkonsiliasi sebelum dipublikasikan.
- [ ] Semua pengguna memiliki role dan permission yang benar.
- [ ] Tidak ada data finansial produksi fiktif.
- [ ] Dashboard menampilkan timestamp dan source context.
- [ ] Production smoke test berhasil.
- [ ] Rollback plan tersedia.
- [ ] Support owner dan incident procedure ditetapkan.
- [ ] Product Owner dan Finance memberikan go-live approval.
- [ ] Dokumentasi teknis dan operasional telah diserahkan.

## Output

- Production deployment.
- Go-live checklist.
- Production smoke test report.
- Backup and restore runbook.
- Incident response procedure.
- Technical handover.
- Operations handover.
