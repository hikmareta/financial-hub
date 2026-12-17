# Project Charter — Perwakilan Finance Hub

| Field | Nilai |
| --- | --- |
| Versi | 0.4-pilot |
| Tanggal dokumen | 2026-12-16 |
| Status | Pilot baseline — adopted |
| Sponsor proyek | TBD |
| Product Owner | TBD |
| Finance business owner | TBD |
| Lingkup organisasi | Internal KBRI Sarajevo |
| Mode proyek | Pilot/percontohan |
| Formal sign-off | Tidak diperlukan |

## 1. Latar belakang dan tujuan

Perwakilan Finance Hub adalah aplikasi web internal untuk menyediakan visibilitas, monitoring, pencatatan, verifikasi, import, rekonsiliasi, dokumentasi, pelaporan, dan audit data anggaran perwakilan.

Aplikasi ini membantu Finance dan pihak berwenang memahami posisi anggaran berdasarkan fiscal year dan kode anggaran, tanpa menggantikan sistem resmi pemerintah atau proses otorisasi pengeluaran.

## 2. Batasan produk

Finance Hub **bukan**:

- pengganti SAKTI, SIMKEU, sistem akuntansi pemerintah, sistem pembayaran, online banking, atau procurement system;
- workflow persetujuan penggunaan anggaran;
- sumber otorisasi untuk membelanjakan sisa pagu indikatif;
- generator data produksi atau pengganti sumber data resmi.

## 3. Prinsip yang mengikat

Prinsip berikut berasal dari Master Prompt proyek dan menjadi baseline yang tidak boleh diubah melalui implementasi teknis biasa:

1. Anggaran dikelola sebagai satu shared budget pool tingkat perwakilan.
2. Kode anggaran dan fiscal year adalah dimensi utama.
3. Fungsi atau unit adalah atribut pelaporan transaksi, bukan pemilik pagu.
4. Pagu, transaksi realisasi, summary realization, komitmen, dan opening balance adalah jenis data yang terpisah.
5. Realisasi terverifikasi hanya berasal dari data yang memenuhi kebijakan verifikasi.
6. Summary-level tidak boleh diubah menjadi transaksi individual fiktif.
7. Komitmen disimpan terpisah dari realisasi dan tidak boleh dihitung dua kali ketika telah terealisasi.
8. Carry-forward atau opening balance tidak otomatis menjadi pagu tahun berikutnya.
9. Fiscal year terkunci bersifat read-only secara default.
10. Koreksi periode terkunci memerlukan permission, alasan, otorisasi, dan audit trail.
11. Mata uang berbeda tidak boleh dijumlahkan tanpa basis konversi resmi.
12. Data produksi tidak boleh dibuat-buat.

## 4. Hasil yang diharapkan

- Satu platform visibilitas internal yang membedakan pagu, realisasi terverifikasi, summary, komitmen, dan opening balance.
- Jejak audit untuk perubahan sensitif dan proses verifikasi.
- Import dan rekonsiliasi yang dapat ditelusuri ke sumbernya.
- Penggunaan yang aman berdasarkan role dan permission server-side.
- Handoff antar-fase yang memiliki acceptance criteria dan keputusan eksplisit.

## 5. Struktur kewenangan awal

Rincian nama dan mandat formal dapat diisi kemudian pada [Stakeholder & Responsibility Matrix](./stakeholder-responsibility-matrix.md). Untuk pilot, tabel ini menetapkan role-level decision model tanpa menunjuk kewenangan production resmi.

| Area keputusan | Pemilik keputusan yang diusulkan | Konsultasi minimum |
| --- | --- | --- |
| Scope produk dan prioritas | Product Owner | Finance business owner, perwakilan pengguna |
| Definisi dan aturan data finansial | Finance business owner | Supervisor, Finance Admin, Product Owner |
| Otorisasi khusus dan fiscal-year lock | Pejabat berwenang yang ditetapkan Finance | Supervisor, Finance business owner |
| Security, akun, dan operasi teknis | System Administrator | Product Owner, lead engineer |
| Implementasi dan quality gate teknis | Lead engineer | Product Owner, System Administrator |

Dalam pilot, struktur di atas adalah role-level decision model. Formal appointment dan sign-off tidak diperlukan untuk melanjutkan pilot. Jika pilot diperluas menjadi production atau mengklaim aturan resmi Finance, authority terkait harus ditetapkan sebelum perluasan tersebut.

## 6. Indikator keberhasilan proyek

Indikator berikut harus memiliki target numerik, metode pengukuran, owner, dan periode pengukuran sebelum hasil pilot diklaim sebagai evidence operasional. Nilai target belum diisi karena belum ada baseline operasional yang dipilih.

| Indikator | Definisi pengukuran | Target | Owner |
| --- | --- | --- | --- |
| Traceability coverage | Persentase record yang memiliki data source/dokumen pendukung | TBD | Finance owner |
| Double-count prevention | Hasil test case yang memastikan realization dan fulfilled commitment tidak dihitung dua kali | TBD | Finance owner + Lead engineer |
| Server-side authorization | Test sensitif yang ditolak tanpa permission yang sah | TBD | System Administrator + Lead engineer |
| Locked-period control | Perubahan periode terkunci yang memiliki reason, authorization, dan audit trail | TBD | Finance owner + Supervisor |
| Phase handoff quality | Handoff yang memuat decision, risk, test, acceptance, dan recommendation | TBD | Product Owner + Lead engineer |

## 7. Milestone tata kelola

| Milestone | Exit condition |
| --- | --- |
| Fase 00 | Governance pack diadopsi sebagai baseline pilot dan seluruh pengecualian diberi owner |
| Fase 01 | Kebutuhan, data source, dan aturan bisnis terbuka tervalidasi |
| Fase 02 | Arsitektur dan UX direview/adopted tanpa melanggar baseline bisnis |
| Fase 03+ | Setiap fase memenuhi gate dan handoff sebelum fase berikutnya |

## 8. Assumption dan constraint proyek

- Identitas stakeholder, tanggal target, hosting, retention, dan business rule yang belum divalidasi bukan bagian dari fakta proyek.
- Setiap nilai `TBD` harus memiliki owner role dan target gate pada [Open Questions](./open-questions.md).
- Tidak ada implementasi production sebelum scope, authority, data source, dan operational control yang relevan memiliki decision record.
- Adoption governance menggunakan [Document Control](./document-control.md) dan [Change Request Register](./change-request-register.md).
- Pilot tidak diblokir hanya karena tidak ada formal approver; keputusan pilot dicatat oleh project team.

## 9. Pilot adoption

Charter ini diadopsi sebagai baseline pilot melalui [Document Control](./document-control.md). Formal sign-off stakeholder tidak diperlukan. Setiap perubahan material dicatat pada Decision Log atau Change Request Register.
