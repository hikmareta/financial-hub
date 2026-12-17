# Fase 01 — Historical Migration Inventory

Status: **Pilot scope closed — no authoritative historical migration required for 2027**

## 1. Inventory sumber

| Inventory ID | Sumber | Periode indikatif | Struktur | Isi | Coverage status | Rekomendasi |
| --- | --- | --- | --- | --- | --- | --- |
| HIST-001 | `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` | `2026` dari nama file saja | 1 worksheet, `A1:L476`, 417 rows dengan nilai | 209 detail-summary, 104 account-summary, 86 hierarchy-summary, 5 context, 3 section, 5 total, 2 orphan, 3 header, 801 formula cells | Partial untuk struktur; unknown untuk kelengkapan periode/source | Analysis-only; tidak dimigrasikan sebagai data authoritative 2027 |

## 2. Profil completeness

| Dimensi | Hasil | Status |
| --- | --- | --- |
| Ada nominal pagu/realisasi/sisa | Ya, pada sebagian besar report rows | Partial |
| Ada level detail terendah pada report | 209 kandidat leaf rows | Partial; bukan transaction detail |
| Ada transaction identifier | Tidak | Tidak diperlukan untuk source analysis-only; wajib pada template transaction 2027 |
| Ada tanggal transaction/report as-of | Tidak | Tidak tersedia pada source; wajib pada source pilot baru |
| Ada nomor dokumen/source reference | Tidak | Tidak tersedia pada source; one-of wajib pada transaction template |
| Ada currency | Tidak | Tidak tersedia pada source; pilot enum ditutup via `D-0123` |
| Ada fiscal year authoritative | Tidak; hanya hint `2026` pada nama file | Source tidak authoritative; pilot 2027 ditutup via `D-0122` |
| Ada commitment history | Tidak | Tidak dimigrasikan; lifecycle pilot ditutup via `D-0124` |
| Ada dokumen pendukung | Tidak | Tidak diperlukan untuk analysis-only source; metadata runtime mengikuti pilot rule |
| Ada seluruh fiscal year sebelumnya | Workspace hanya menyediakan satu kandidat asset; ini bukan bukti inventory organisasi lengkap | Unknown dan out of scope untuk pilot 2027 |
| Rekonsiliasi internal `D-E=F` | Konsisten jika ketiga field tersedia | Control passed; bukan completeness proof |
| Blank versus zero teridentifikasi | Ada 7 rows dengan `E` blank dan `D/F` tersedia | Exception terdokumentasi; source tidak diimpor authoritative |

`Partial` berarti sebagian struktur atau nominal tersedia. `Unknown` berarti tidak ada evidence yang cukup untuk menyimpulkan lengkap atau tidak lengkap. Dua orphan row (378 dan 380) tetap dikarantina. Status ini tidak menghalangi pilot karena `D-0127` menetapkan bahwa historical migration bukan prasyarat 2027.

## 3. Pilot historical scope 2027

- Pilot dimulai pada `2027-01-01` dan tidak mengklaim kelengkapan history sebelum tanggal tersebut.
- Workbook 2026 hanya menjadi analysis/reference asset; tidak ada row yang direlabel menjadi fiscal year 2027.
- Tidak ada automatic migration dari 2026 ke opening balance 2027.
- Jika opening balance diperlukan, ia dimasukkan sebagai tipe data `opening_balance` terpisah dengan currency dan nilai eksplisit.
- Data 2027 yang masuk melalui template pilot dinilai complete hanya untuk records yang diterima dan diverifikasi sejak pilot start; status itu tidak berlaku surut untuk history sebelum 2027.
- Historical migration optional dapat dibuka kembali melalui change/decision record baru tanpa mengubah keputusan pilot ini.

## 4. Target migration yang diizinkan untuk HIST-001

Untuk source `HIST-001`, hanya target berikut yang aman:

- immutable source file registry;
- raw/staging snapshot dengan row provenance;
- summary realization coverage yang jelas dilabeli sebagai report-level;
- reconciliation evidence dan exception list.

Target berikut ditahan:

- transaction;
- commitment;
- opening balance;
- budget revision/current approved pagu;
- fiscal-year closing state;
- production document record.

Summary tidak boleh dipecah menjadi transaksi fiktif untuk mengisi field yang tidak tersedia.

Pembatasan ini tidak melarang transaction baru pada 2027 yang masuk melalui template `FH-PILOT-TXN-2027-1`; pembatasan hanya berlaku pada migrasi workbook 2026 ini.

## 5. Exit criteria untuk optional historical migration

Jika project kelak meminta historical migration, migration baru dapat dirancang setelah tersedia:

1. inventory seluruh workbook/CSV historis dan owner masing-masing;
2. keputusan fiscal year, reporting period, dan as-of date;
3. source-of-truth matrix per jenis data;
4. currency dan unit nominal;
5. mapping/code list budget yang disetujui;
6. definisi transaction identifier atau persetujuan bahwa sumber hanya summary;
7. target reconciliation dan exception disposition;
8. aturan blank/zero dan missing field;
9. target completeness `complete`, `partial`, atau `unknown` per periode;
10. pilot adoption/decision record dari decision owner dan review Finance bila tersedia; formal organizational sign-off tidak diperlukan untuk mode pilot.

Dependency optional tersebut adalah `D-0105` dan `D-0106` dalam scope baru; `D-0127` menutup kebutuhan migration untuk pilot 2027.
