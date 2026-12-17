# Fase 01 — Validasi Kebutuhan dan Data Aktual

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

Memahami proses kerja Finance dan struktur data nyata sebelum schema, import engine, dan perhitungan dikunci.

## Sumber data awal

Gunakan file spreadsheet yang tersedia di repository sebagai bahan profiling awal:

`REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx`

File tersebut harus diperlakukan sebagai sumber analisis, bukan langsung sebagai data produksi.

## Pekerjaan

- Profilkan workbook, sheet, header, tipe data, nominal, tanggal, dan currency.
- Tentukan apakah setiap sheet summary-level atau transaction-level.
- Identifikasi kandidat transaction identifier.
- Identifikasi kolom budget code, description, document number, dan source reference.
- Tentukan aturan duplicate detection.
- Validasi definisi komitmen dan bukti pendukungnya.
- Validasi tanggal dan proses closing fiscal year.
- Validasi role aktual dan separation of duties.
- Inventarisasi data historis dan tingkat kelengkapannya.
- Validasi klasifikasi dan retention dokumen.

## Acceptance criteria

- [ ] Workbook dan sheet yang relevan telah diprofilkan.
- [ ] Setiap kolom sumber memiliki mapping, status optional, atau alasan tidak digunakan.
- [ ] Summary-level dan transaction-level dapat dibedakan.
- [ ] Kandidat identifier transaksi telah ditentukan.
- [ ] Aturan deduplikasi dan rekonsiliasi terdokumentasi.
- [ ] Currency operasional diketahui atau ditandai sebagai keputusan terbuka.
- [ ] Definisi komitmen dan dokumen buktinya dikonfirmasi atau memiliki owner validasi.
- [ ] Data historis diklasifikasikan complete, partial, atau unknown.
- [ ] Role dan separation of duties memiliki matriks awal.
- [ ] Tidak ada file produksi yang diubah selama profiling.

## Output

- Data dictionary.
- Import mapping profile.
- Duplicate detection rules.
- Commitment validation notes.
- Historical migration inventory.
- Role-permission matrix awal.
- Updated decision log.
