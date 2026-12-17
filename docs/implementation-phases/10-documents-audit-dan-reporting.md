# Fase 10 — Documents, Audit, dan Reporting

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

Menyediakan penyimpanan dokumen yang aman, audit trail yang tidak mudah dimanipulasi, dan laporan operasional yang dapat diekspor.

## Pekerjaan

- Implementasikan document container dan document versions.
- Implementasikan file type, size, checksum, dan scan status.
- Implementasikan explicit document links.
- Implementasikan document access logging.
- Implementasikan append-only audit trail.
- Implementasikan report catalog.
- Implementasikan XLSX, CSV, dan PDF export.
- Implementasikan export logging bila diwajibkan security policy.

## Acceptance criteria

- [ ] Dokumen dapat dikaitkan ke transaksi, komitmen, pagu, revisi, import, migrasi, dan fiscal year.
- [ ] File disimpan di private storage.
- [ ] URL publik permanen tidak digunakan.
- [ ] File type dan size divalidasi.
- [ ] File memiliki scan status.
- [ ] File yang belum `CLEAN` tidak dapat di-download.
- [ ] Dokumen memiliki versioning.
- [ ] Versi lama tidak ditimpa.
- [ ] Akses view dan download dapat diaudit.
- [ ] Audit mencatat actor, action, entity, timestamp, dan perubahan jika relevan.
- [ ] Audit log tidak dapat diubah atau dihapus oleh pengguna biasa.
- [ ] Report dapat difilter berdasarkan fiscal year, code, periode, status, source, dan klasifikasi historis.
- [ ] Report tersedia dalam XLSX, CSV, dan PDF sesuai kebutuhan.
- [ ] Export menampilkan title, filter, timestamp, source context, currency, dan total.
- [ ] Currency tidak kompatibel tidak digabungkan.
- [ ] Export fiscal year terkunci tetap tersedia.

## Output

- Document management module.
- Audit trail viewer.
- Report catalog.
- Export services.
- Document access and export logs.
