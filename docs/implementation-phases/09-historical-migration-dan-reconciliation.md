# Fase 09 — Historical Migration dan Reconciliation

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

Memasukkan data historis tanpa menciptakan transaksi fiktif, menghilangkan provenance, atau menggandakan data dengan import dan input manual.

## Pekerjaan

- Buat migration batch untuk data historis.
- Dukung historical transaction-level dan summary-level.
- Simpan migration metadata dan completeness status.
- Implementasikan realization coverage.
- Implementasikan reconciliation run dan match decision.
- Implementasikan duplicate/manual-import matching.
- Implementasikan cross-year comparison dengan compatibility check.
- Sediakan historical export.

## Acceptance criteria

- [ ] Historical data memiliki source dan migration timestamp.
- [ ] Data diklasifikasikan migrated, imported, atau contemporaneous.
- [ ] Summary-level tidak diubah menjadi transaksi fiktif.
- [ ] Data parsial ditandai `PARTIAL` atau `UNKNOWN`.
- [ ] Summary dan transaction-level pada periode sama tidak aktif bersamaan tanpa rekonsiliasi.
- [ ] Parent dan child coverage yang overlap ditolak.
- [ ] Import dan manual transaction yang sama dapat ditandai sebagai kandidat duplikat.
- [ ] Hasil rekonsiliasi dapat diterima, ditolak, digabungkan, atau diabaikan dengan alasan.
- [ ] Cross-year comparison hanya berjalan pada definisi dan scope yang kompatibel.
- [ ] Historical data tetap read-only setelah fiscal year terkunci.
- [ ] Historical data dapat dicari dan diekspor.
- [ ] Historical data tidak otomatis menjadi opening balance tahun berikutnya.

## Output

- Historical migration workflow.
- Migration validation report.
- Reconciliation Center.
- Coverage management.
- Historical comparison basis.
