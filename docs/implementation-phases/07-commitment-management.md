# Fase 07 — Commitment Management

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

Membangun pencatatan komitmen yang terpisah dari realisasi dan mendukung fulfillment sebagian maupun penuh.

## Pekerjaan

- Implementasikan commitment entry dan detail.
- Implementasikan recognition basis atau commitment policy.
- Implementasikan commitment lifecycle.
- Implementasikan amount adjustments.
- Implementasikan status events.
- Implementasikan fulfillment dan release.
- Hubungkan fulfillment dengan transaksi.
- Implementasikan commitment documents.
- Integrasikan outstanding commitment ke dashboard.

## Acceptance criteria

- [ ] Komitmen memiliki budget dimension dan source.
- [ ] Komitmen memiliki recognition basis atau policy yang digunakan.
- [ ] Komitmen tidak disimpan sebagai transaksi realisasi.
- [ ] Status komitmen mendukung Draft, Active, Partially Fulfilled, Fulfilled, Cancelled, dan Released.
- [ ] Partial fulfillment dapat dicatat.
- [ ] Fulfillment dapat dikaitkan ke transaksi.
- [ ] Commitment dan transaction memiliki dimension serta currency yang sama.
- [ ] Total fulfillment tidak melebihi effective commitment.
- [ ] Satu transaksi tidak dapat dialokasikan melebihi nominalnya.
- [ ] Perubahan nominal menggunakan adjustment record.
- [ ] Fulfillment tidak dapat dihapus atau diedit langsung.
- [ ] Hanya outstanding commitment aktif yang mengurangi indicative remaining.
- [ ] Relasi komitmen-realisasi mencegah double counting.
- [ ] Pencatatan komitmen tidak dianggap sebagai persetujuan pengeluaran.
- [ ] Sumber dan dokumen komitmen dapat ditelusuri.

## Output

- Commitment module.
- Fulfillment module.
- Commitment calculation view.
- Commitment detail dan monitoring.
- Commitment audit events.
