# Stakeholder dan Responsibility Matrix

Status: **Pilot baseline — role-level assignment**

Karena project ini adalah pilot dan tidak memerlukan formal sign-off, matrix ini menggunakan role-level ownership. Nama, unit, kontak, dan tanggal penetapan bersifat opsional untuk pilot, tetapi dapat ditambahkan bila dibutuhkan untuk koordinasi.

## 1. Stakeholder register

| ID | Stakeholder/role | Nama pemegang peran | Kepentingan | Kewenangan | Status |
| --- | --- | --- | --- | --- | --- |
| S-01 | Sponsor/pejabat penunjuk | TBD | Mandat dan dukungan organisasi | Menetapkan PO dan owner bisnis | OPEN |
| S-02 | Product Owner | TBD | Nilai produk dan prioritas | Menerima scope, prioritas, dan acceptance fase | OPEN |
| S-03 | Finance business owner | TBD | Kebenaran proses dan data finansial | Menyetujui definisi bisnis dan validasi data | OPEN |
| S-04 | Staff representative | TBD | Kebutuhan pengguna harian | Memberi masukan workflow dan usability | OPEN |
| S-05 | Finance Admin representative | TBD | Operasi Finance dan verifikasi | Memberi masukan operasional dan uji proses | OPEN |
| S-06 | Supervisor representative | TBD | Pengawasan dan otorisasi | Mengonfirmasi kewenangan supervisi dan otorisasi khusus | OPEN |
| S-07 | System Administrator | TBD | Akun, keamanan, dan operasi | Menyetujui kontrol teknis dan administrasi sistem | OPEN |
| S-08 | Lead engineer | TBD | Delivery teknis | Memimpin desain, implementasi, dan quality gate teknis | OPEN |

## 2. RACI

Legenda: `R` Responsible, `A` Accountable/decision owner, `C` Consulted, `I` Informed. Dalam pilot, `A` berarti pemilik keputusan kerja dan bukan formal approver organisasi.

| Aktivitas/keputusan | Sponsor | PO | Finance owner | Staff/Finance Admin | Supervisor | SysAdmin | Lead engineer |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Menunjuk PO dan Finance owner | A/R | I | I | I | C | I | I |
| Menyetujui project charter | A | R | C | I | C | C | C |
| Menetapkan scope dan prioritas | C | A/R | C | C | C | I | C |
| Menetapkan definisi data finansial | I | C | A/R | R/C | C | I | C |
| Menetapkan hierarki kewenangan | A | C | R | C | C | I | I |
| Menetapkan security dan operasi teknis | I | C | I | I | I | A/R | R/C |
| Menyusun desain/implementasi | I | C | C | C | I | C | A/R |
| UAT dan business acceptance | I | A | R | R | C | C | C |
| Menyetujui perubahan scope | A | R | C | C | C | C | C |
| Menerima handoff antar-fase | C | A | C | C | C | C | R |

## 3. Aturan keputusan

- Keputusan pilot yang mengubah definisi finansial dicatat oleh pilot decision owner dan diberi label configurable/non-authoritative.
- Keputusan yang mengubah scope atau prioritas memerlukan Product Owner.
- Keputusan pilot yang memengaruhi authorization, lock, correction, atau audit harus mencatat reviewer domain bila tersedia dan tidak boleh dipresentasikan sebagai authority production hanya karena diputuskan oleh implementer.
- Keputusan yang berdampak pada security atau operasi produksi harus melibatkan System Administrator.
- Jika role `A` belum terisi nama, project team dapat mencatat keputusan pilot atas nama role tersebut; keputusan tidak boleh dipresentasikan sebagai aturan resmi production.

## 4. Daftar yang harus dilengkapi

| Item | Owner pengisian | Target gate | Target tanggal | Status |
| --- | --- | --- | --- | --- |
| Nama dan mandat Product Owner | Sponsor | Sebelum Gate Fase 00 | TBD | OPEN |
| Nama dan mandat Finance business owner | Sponsor/pejabat berwenang | Sebelum Gate Fase 00 | TBD | OPEN |
| Nama perwakilan Staff, Finance Admin, dan Supervisor | PO + Finance owner | Sebelum Fase 01 | TBD | OPEN |
| Nama System Administrator dan jalur eskalasi | Sponsor/SysAdmin | Sebelum desain teknis | TBD | OPEN |
| Kontak dan mekanisme rapat keputusan | PO | Sebelum Fase 01 | TBD | OPEN |

## 5. Minimum pilot ownership record

Untuk keputusan pilot yang sensitif, record ownership sebaiknya memiliki:

- nama dan unit;
- konteks keputusan dan tanggal/iteration;
- mandat atau dasar penunjukan jika tersedia;
- area keputusan yang boleh diambil;
- delegate dan batas delegasi;
- jalur eskalasi;
- target tanggal pengisian dan status verifikasi.

Role-level assignment sudah cukup untuk memulai pilot. Formal appointment hanya diperlukan jika project masuk production atau memerlukan kewenangan organisasi.

## 6. Decision protocol

1. Keputusan dicatat pada [Decision Log](./decision-log.md) sebelum menjadi requirement atau pilot behavior.
2. Project team dapat menjadi decision owner untuk pilot; tidak perlu formal approver.
3. Perubahan scope menggunakan [Change Request Register](./change-request-register.md).
4. Bila keputusan lintas domain, reviewer domain terdampak dicatat bila tersedia.
5. Konflik keputusan dicatat sebagai open question atau risk; tidak diselesaikan dengan asumsi diam-diam.
