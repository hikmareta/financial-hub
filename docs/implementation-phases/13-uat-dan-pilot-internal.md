# Fase 13 — User Acceptance Test dan Pilot Internal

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

Memastikan aplikasi dapat digunakan oleh pengguna sebenarnya dan sesuai proses kerja Finance.

## Pekerjaan

- Susun UAT scenario berdasarkan acceptance criteria MVP.
- Gunakan data uji yang representatif atau telah dianonimkan.
- Libatkan Staff, Finance Admin, Supervisor, dan System Administrator.
- Uji dashboard, budget, transaksi, komitmen, import, historis, dokumen, report, locking, dan correction.
- Jalankan pilot internal terbatas.
- Kumpulkan feedback dan klasifikasikan defect.
- Siapkan user guide dan admin guide.

## Acceptance criteria

- [ ] Semua acceptance criteria MVP telah diuji.
- [ ] Finance menyetujui hasil perhitungan.
- [ ] Staff dapat melihat dashboard dan budget code.
- [ ] Staff dapat mengajukan transaksi.
- [ ] Finance Admin dapat memverifikasi atau mengembalikan transaksi.
- [ ] Finance Admin dapat mencatat komitmen.
- [ ] Import file aktual berhasil melalui preview dan validation.
- [ ] Data historis dapat ditampilkan dengan label kelengkapan.
- [ ] Report dapat diekspor.
- [ ] Fiscal year locking dan correction berhasil diuji.
- [ ] Tidak ada defect kategori critical.
- [ ] Defect high memiliki solusi atau workaround yang disetujui.
- [ ] Data uji dapat direkonsiliasi terhadap sumber.
- [ ] Product Owner dan Finance memberikan UAT sign-off.
- [ ] User guide dan admin guide tersedia.

## Output

- UAT plan.
- UAT test report.
- Defect log.
- UAT sign-off.
- User guide.
- Administrator guide.
- Pilot feedback report.
