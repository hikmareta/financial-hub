# Fase 11 — Fiscal Year Locking dan Controlled Correction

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

Mengunci fiscal year secara otomatis atau melalui closing process yang disetujui dan menyediakan koreksi historis yang terbatas serta dapat diaudit.

## Pekerjaan

- Implementasikan closing state transition.
- Implementasikan automatic/configurable locking.
- Implementasikan read-only enforcement di UI, API, dan database.
- Implementasikan correction request.
- Implementasikan correction target eksplisit.
- Implementasikan correction authorization.
- Implementasikan re-lock setelah koreksi.
- Implementasikan audit lengkap untuk reopening dan correction.

## Acceptance criteria

- [ ] Fiscal year memiliki transisi status yang valid.
- [ ] Fiscal year `LOCKED` tidak dapat menerima perubahan biasa.
- [ ] User tetap dapat melihat, mencari, filter, download, dan export data terkunci.
- [ ] User biasa tidak dapat membuat transaksi pada periode terkunci.
- [ ] User biasa tidak dapat mengubah pagu atau komitmen terkunci.
- [ ] User biasa tidak dapat melakukan import ke periode terkunci.
- [ ] API menolak bypass melalui request manual.
- [ ] Database trigger menolak write yang tidak diotorisasi.
- [ ] Correction request memiliki alasan wajib.
- [ ] Correction request memiliki target record eksplisit.
- [ ] Correction memerlukan permission khusus.
- [ ] Authorizer dan executor dapat dibedakan.
- [ ] Nilai sebelum dan sesudah tercatat.
- [ ] Requester, authorizer, executor, timestamp, dan scope tercatat.
- [ ] Setelah koreksi selesai, fiscal year kembali `LOCKED`.
- [ ] Fitur ini tidak menciptakan workflow persetujuan pengeluaran.

## Output

- Fiscal year closing workflow.
- Lock enforcement.
- Correction request dan authorization module.
- Correction audit report.
