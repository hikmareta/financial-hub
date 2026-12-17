# Fase 08 — Excel/CSV Import Engine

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

Membangun import XLSX/CSV yang fleksibel, dapat ditinjau, dapat direkonsiliasi, dan tidak merusak data valid.

## Alur import

```text
Upload
→ File Validation
→ Sheet Selection
→ Header Detection
→ Column Mapping
→ Preview
→ Row Validation
→ Duplicate Detection
→ Error Review
→ Confirmation
→ Processing
→ Import Summary
→ Audit
```

## Pekerjaan

- Dukung XLSX dan CSV.
- Implementasikan file validation dan private storage.
- Implementasikan sheet/header detection.
- Implementasikan configurable column mapping.
- Implementasikan staging row dan normalized row.
- Implementasikan preview dan row-level validation.
- Implementasikan duplicate detection.
- Implementasikan explicit import row target.
- Implementasikan confirmation dan import result.
- Implementasikan import history.
- Implementasikan source provenance.

## Acceptance criteria

- [ ] XLSX dan CSV dapat diunggah.
- [ ] File type dan ukuran divalidasi.
- [ ] File asli disimpan aman.
- [ ] Sheet dan header dapat dipilih atau dideteksi.
- [ ] Mapping kolom dapat dikonfigurasi.
- [ ] Preview tersedia sebelum confirmation.
- [ ] Baris invalid tidak mengubah data resmi.
- [ ] Error dapat dilihat per baris.
- [ ] Duplicate candidate ditandai.
- [ ] File dan mapping yang sama tidak otomatis menggandakan data.
- [ ] Existing verified record tidak dapat di-overwrite diam-diam.
- [ ] Summary import tidak membuat transaksi individual.
- [ ] Current-year transaction import mengikuti kebijakan verifikasi.
- [ ] Batch menyimpan filename, checksum, mapping, source year, target year, uploader, timestamp, dan row counts.
- [ ] Setiap imported row dapat ditelusuri ke target record.
- [ ] Import yang gagal tidak mengubah record valid.
- [ ] Seluruh proses import diaudit.

## Output

- Import Center.
- Import staging pipeline.
- Mapping interface.
- Preview dan validation report.
- Import history.
- Duplicate warning dan confirmation workflow.
