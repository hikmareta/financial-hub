# Fase 00 — Inisiasi dan Tata Kelola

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

Menetapkan fondasi tata kelola proyek sebelum desain dan coding fitur dimulai.

## Pekerjaan

- Tetapkan Product Owner dan Finance business owner.
- Tetapkan perwakilan Staff, Supervisor, dan System Administrator.
- Tetapkan mekanisme persetujuan perubahan requirement.
- Buat decision log, risk register, dan daftar open questions.
- Konfirmasi scope MVP dan out of scope.
- Tetapkan lingkungan development, staging, dan production.
- Tetapkan format handoff antar-fase.
- Tetapkan Definition of Done proyek.

## Acceptance criteria

- [ ] Product Owner dan Finance business owner telah ditetapkan.
- [ ] Kewenangan pengambil keputusan terdokumentasi.
- [ ] Scope MVP dan out of scope disetujui.
- [ ] Daftar keputusan terbuka memiliki owner dan target tanggal.
- [ ] Tidak ada fitur finansial yang akan dibangun berdasarkan asumsi belum tervalidasi.
- [ ] Decision log dan risk register tersedia.
- [ ] Prosedur perubahan scope terdokumentasi.
- [ ] Format laporan akhir setiap fase disepakati.

## Output

- Project charter.
- Stakeholder dan responsibility matrix.
- Scope baseline.
- Decision log.
- Risk register.
- Development workflow.

## Artefak implementasi

Governance pack hasil implementasi fase ini tersedia di [`docs/governance/`](../governance/README.md). Paket tersebut juga memuat open questions dan phase handoff untuk menutup acceptance criteria tanpa mengarang keputusan bisnis yang belum divalidasi.

## Mode pilot proyek

Untuk project ini, Fase 00 berjalan sebagai project percontohan. Formal appointment, approval, dan sign-off stakeholder bukan requirement atau blocker transisi fase. Acceptance criteria yang menyebut kewenangan dipenuhi melalui role-level decision ownership, pilot adoption record, dan decision log. Jika hasil pilot diperluas menjadi production atau dipresentasikan sebagai aturan resmi Finance, authority dan control tambahan harus ditetapkan pada fase perluasan tersebut.
