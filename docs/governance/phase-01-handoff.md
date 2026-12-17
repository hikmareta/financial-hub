# Phase 01 Handoff — Validasi Kebutuhan dan Data Aktual

| Field | Nilai |
| --- | --- |
| Fase | 01 — Validasi Kebutuhan dan Data Aktual |
| Status | **Complete and closed for pilot requirement/data validation 2027; historical migration and authoritative production policy remain out of scope** |
| Tanggal | 2026-12-17 |
| Package version | 0.5-pilot |
| Decision owner | Project team — pilot decision owner |
| Handoff berikutnya | Fase 02 — Arsitektur Teknis dan UX |

## 1. Ringkasan perubahan

Fase ini menghasilkan validation pack berbasis profiling read-only terhadap workbook yang tersedia. Workbook diklasifikasikan sebagai report-level summary dengan hierarchy, account, detail, subtotal, dan formula; bukan transaction-level source. Workbook tersebut dipetakan hanya ke summary staging; baseline transaction-level pilot ditetapkan terpisah melalui template `FH-PILOT-TXN-2027-1`.

Tidak ada schema, API, import commit, transaction production, commitment, budget revision authoritative, atau data produksi yang dibuat.

Dua orphan/unclassified rows (378 dan 380) secara eksplisit dikarantina oleh mapping profile. Hierarchy path untuk row dengan key kosong harus dibangun sebagai inherited provenance context dan tidak boleh dianggap sebagai budget master data final.

Pilot baseline sekarang menetapkan fiscal year kalender 2027, period Q1–Q4/H1–H2/FY, currency USD/IDR/BAM, commitment lifecycle pilot, template transaction `FH-PILOT-TXN-2027-1`, dan role authority melalui `D-0122`–`D-0128`.

## 2. File yang dibuat

- [Data Dictionary](../requirements-validation/data-dictionary.md)
- [Import Mapping Profile](../requirements-validation/import-mapping-profile.md)
- [Pilot 2027 Transaction Template](../requirements-validation/pilot-2027-transaction-template.md)
- [Duplicate Detection Rules](../requirements-validation/duplicate-detection-rules.md)
- [Commitment Validation Notes](../requirements-validation/commitment-validation-notes.md)
- [Historical Migration Inventory](../requirements-validation/historical-migration-inventory.md)
- [Initial Role-Permission Matrix](../requirements-validation/role-permission-matrix.md)
- [Phase 01 Review](./phase-01-review.md)

## 3. File governance yang diperbarui

- [Decision Log](./decision-log.md): temuan profiling dan batas penggunaan sumber dicatat sebagai decision record.
- [Open Questions](./open-questions.md): evidence Fase 01 dan status dependency dipertajam; requirement pilot ditutup dan pertanyaan production yang tersisa tetap open.
- [Risk Register](./risk-register.md): residual risk dan mitigation Fase 01 dicatat.
- [Document Control](./document-control.md): artefak, versi, dan adoption evidence Fase 01 diregistrasikan.
- [Governance README](./README.md): daftar artefak dan status Fase 01 ditambahkan.

## 4. Test dan pemeriksaan

- Profil struktur XLSX secara read-only: lulus.
- Verifikasi worksheet/dimension/header: lulus.
- Verifikasi row classification dan field availability: lulus.
- Verifikasi 417-row taxonomy, termasuk 2 orphan rows yang harus dikarantina: lulus.
- Verifikasi `D - E = F` pada rows dengan tiga nominal numeric: lulus.
- Verifikasi leaf total terhadap grand total yang terlihat: lulus.
- Verifikasi blank `E` tidak dipaksa menjadi zero: lulus secara policy/mapping.
- Verifikasi kontrak template transaction 2027, period calendar, dan currency enum USD/IDR/BAM: lulus.
- Verifikasi SHA-256 source file dan provenance profile: lulus.
- Verifikasi tidak ada perubahan pada workbook dan tidak ada data produksi: lulus.
- Automated application test: N/A; fase ini belum membangun aplikasi.

## 5. Acceptance criteria

Semua kriteria Fase 01 untuk profiling, mapping, deduplikasi, rekonsiliasi, inventory, dan role matrix pilot terpenuhi. Keputusan bisnis yang menjadi dependency requirement gate telah ditutup untuk pilot melalui `D-0122`–`D-0128`. Historical completeness sebelum 2027 tetap `partial/unknown` secara sengaja karena tidak ada historical migration yang diperlukan.

## 6. Asumsi yang digunakan

- Nama file `2026` diperlakukan hanya sebagai filename hint; pilot menggunakan fiscal year kalender 2027.
- Nominal workbook 2026 tidak diberi currency; data pilot baru wajib memakai USD, IDR, atau BAM.
- Kode dan deskripsi dipertahankan sebagai source evidence, bukan dipromosikan otomatis menjadi master data final.
- Row dengan formula diperlakukan sebagai report calculation dan bukan transaksi.
- Blank nominal tidak sama dengan zero.
- Formal sign-off tidak diperlukan untuk pilot sesuai governance Fase 00.

## 7. Risiko dan keputusan lanjutan

Risiko `R-002` dan `R-004` tetap residual untuk perluasan production atau historical migration. Untuk pilot, risiko tersebut dimitigasi dengan summary-only source disposition, fresh start 2027, quarantine orphan rows, dan tidak adanya automatic currency conversion. `R-005` dan `R-006` dimitigasi melalui model terpisah dan commitment lifecycle pilot.

Keputusan pilot yang menjadi dependency desain:

| Decision | Dampak |
| --- | --- |
| `D-0122` | Fiscal year 2027, period Q/H/FY, closing, lock, reopen, correction |
| `D-0123` | USD, IDR, BAM; no automatic conversion |
| `D-0124` | Commitment lifecycle dan double-counting control |
| `D-0125` | Budget hierarchy dan code list configurable |
| `D-0126` | Template, identifier, dan source of truth |
| `D-0127` | No historical migration prerequisite untuk 2027 |
| `D-0128` | Verification, import, lock, correction, dan role authority |

## 8. Rekomendasi untuk Fase 02

1. Desain boundary `raw source -> staging -> validated summary/transaction` dengan provenance dan validation status.
2. Konfigurasikan fiscal year 2027, period Q1–Q4/H1–H2/FY, dan currency USD/IDR/BAM; jangan menjumlahkan lintas currency tanpa conversion record.
3. Rancang UI yang membedakan pagu, realization summary, transaction, commitment, dan opening balance.
4. Rancang error state untuk blank nominal, missing identifier, formula evidence, duplicate candidate, dan unclassified row.
5. Pastikan hierarchy path menyimpan `context_source_rows` dan `path_inherited`, serta mengarantina orphan row.
6. Gunakan template transaction `FH-PILOT-TXN-2027-1` dan jangan memproses workbook 2026 sebagai transaction 2027.
7. Jangan mengklaim pilot baseline sebagai policy organisasi production tanpa decision lanjutan.
