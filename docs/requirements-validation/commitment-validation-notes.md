# Fase 01 — Commitment Validation Notes

Status: **Pilot decision adopted — production policy remains out of scope**

## 1. Temuan dari workbook

Workbook hanya menampilkan `PAGU`, `REALISASI`, dan `SISA ANGGARAN`. Tidak ada field commitment, release, fulfillment, outstanding amount, dokumen pengikat, tanggal commitment, atau hubungan commitment-to-realization.

Karena itu:

- tidak boleh membuat commitment dari `SISA ANGGARAN`;
- tidak boleh menganggap pagu yang belum terealisasi sebagai commitment;
- tidak boleh menganggap semua nominal realisasi pernah menjadi commitment;
- tidak boleh menghitung `remaining` sebagai pagu dikurangi realisasi dan commitment tanpa definisi yang telah disetujui;
- tidak ada record commitment production yang dibuat dari workbook ini.

Temuan source ini tidak menyediakan data commitment; definisi pilot ditetapkan terpisah melalui `D-0124` dan tidak diinfer dari workbook.

Keputusan pilot pada `D-0124` sekarang menutup kebutuhan commitment Fase 01 untuk pilot 2027. Status `Q-005`/`D-0103` pada governance telah menjadi `Closed — pilot via D-0124`; catatan di atas menjelaskan keterbatasan source workbook, bukan blocker pilot.

## 2. Aturan commitment pilot 2027

- Commitment adalah kewajiban yang dicatat oleh Finance Admin dan diverifikasi Supervisor.
- Commitment memiliki satu `currency` dari enum `USD`, `IDR`, atau `BAM`; nominal lintas currency tidak digabung.
- Lifecycle pilot: `DRAFT -> COMMITTED -> PARTIALLY_FULFILLED -> FULFILLED`, dengan cabang `RELEASED`, `CANCELLED`, dan `ADJUSTED`.
- `DRAFT` belum masuk outstanding authoritative. `COMMITTED` masuk outstanding setelah verification.
- Fulfillment wajib memiliki link ke realization transaction atau summary coverage yang disetujui.
- Realization tidak otomatis membuat atau menghapus commitment. Fulfillment mengurangi outstanding melalui link/event yang dapat diaudit.
- Adjustment, release, dan cancellation dicatat sebagai event immutable; nilai awal tidak ditimpa.
- Bukti dokumen asli tidak diperlukan untuk menutup Fase 01 pilot. Saat fitur digunakan, minimal simpan metadata reference, actor, timestamp, reason, approval/verification event, dan audit trail.
- Commitment tidak boleh dibuat dari pagu, `SISA ANGGARAN`, atau nominal summary yang tidak memiliki status commitment.

Secara konseptual, untuk satu currency:

```text
outstanding = committed
            + positive_adjustment
            - fulfilled
            - released
            - cancelled
```

Nilai tidak boleh menjadi negatif tanpa adjustment/reversal event yang sah.

## 3. Pertanyaan lanjutan untuk production (bukan blocker pilot)

1. Apa definisi commitment yang berlaku di proses kerja Finance?
2. Peristiwa apa yang membuat commitment valid: kontrak, purchase order, surat perintah kerja, persetujuan internal, atau event lain?
3. Apakah commitment dicatat pada gross amount, net amount, atau nilai lain?
4. Bagaimana commitment dengan multi-line budget, multi-currency, pajak, uang muka, dan perubahan nilai diperlakukan?
5. Kapan commitment dapat direlease, dibatalkan, atau expired?
6. Kapan fulfillment dianggap terjadi?
7. Ketika fulfillment menjadi realization, bagaimana link ke transaction dibuat dan berapa jumlah yang dikurangi dari outstanding commitment?
8. Bagaimana partial fulfillment dan adjustment direpresentasikan?
9. Dokumen apa yang wajib, siapa yang memverifikasi, dan berapa lama evidence disimpan?
10. Siapa yang boleh membuat, mengubah, verify, release, fulfill, dan mengoreksi commitment?

## 4. Evidence yang dapat digunakan untuk pengembangan lanjutan

| Evidence | Tujuan |
| --- | --- |
| SOP/prosedur Finance | Definisi dan lifecycle resmi |
| Contoh commitment yang sudah fulfilled, partial, released, dan cancelled | Uji state transition dan perhitungan |
| Dokumen pengikat yang benar-benar dipakai | Menetapkan document type, number, date, issuer, dan private-storage need |
| Rekonsiliasi commitment terhadap realization | Mencegah double counting |
| Contoh perubahan nilai/adjustment | Menetapkan immutable event dan correction behavior |
| Matriks kewenangan | Menetapkan separation of duties |

Daftar dokumen di atas adalah evidence request, bukan asumsi bahwa seluruh tipe dokumen tersebut selalu digunakan.

## 5. Proposed production validation model

Untuk workshop, gunakan istilah kerja berikut hanya sebagai kandidat yang harus dikonfirmasi:

```text
draft -> validated -> committed -> partially_fulfilled -> fulfilled
                         |             |
                         +-> released  +-> adjusted
                         +-> cancelled
```

State final, transition, dan kewenangan tidak boleh diimplementasikan sebagai business rule authoritative sebelum Finance owner memvalidasinya. Setiap fulfillment harus mempunyai link eksplisit ke realization transaction atau summary coverage yang disetujui, sehingga nominal tidak dihitung dua kali.

## 6. Acceptance

Fase 01 memenuhi acceptance untuk **pilot commitment definition** melalui `D-0124`. Fitur commitment production tetap harus melalui review policy, tetapi implementasi pilot dapat menggunakan aturan configurable di atas tanpa membuat commitment dari workbook 2026.
