# Phase 01 Review dan Evaluasi

| Field | Nilai |
| --- | --- |
| Fase | 01 — Validasi Kebutuhan dan Data Aktual |
| Tanggal review | 2026-12-17 |
| Reviewer | Project team / coding agent — reviewer domain individual TBD |
| Source analyzed | `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` |
| Outcome | **Passed and closed for pilot requirement/data validation; authoritative production policy remains out of scope** |
| Pilot status | Formal organizational sign-off tidak diperlukan |

## 1. Metode review

Review mencakup:

- pembacaan dokumen Fase 01 dan handoff Fase 00;
- profiling struktur XLSX secara read-only, termasuk workbook, worksheet, dimension, headers, cached values, formula cells, row shapes, dan metadata sumber;
- profiling occupancy cell, raw XML encoding (`shared_string` versus numeric), formula cache, dan missingness per kolom;
- pemeriksaan tipe/pola kode pada kolom `A` dan `B`;
- pemeriksaan nominal dan kontrol `D - E = F`;
- klasifikasi lengkap header/section/hierarchy/account/detail/context/total/orphan;
- identifikasi field transaction-level yang hilang;
- penyusunan mapping, duplicate rules, commitment evidence request, historical inventory, dan role-permission matrix;
- pemeriksaan bahwa workbook sumber tidak diubah dan tidak ada record produksi dibuat.

## 2. Temuan utama

1. Workbook hanya memiliki satu worksheet (`rencana pergeseran 17`) dan berbentuk laporan hierarkis. Taxonomy lengkap 417 rows: 209 detail, 104 account, 86 hierarchy-summary, 5 context, 3 section, 5 total, 2 orphan, dan 3 header.
2. Terdapat 209 kandidat detail-summary rows dan 104 account-summary rows.
3. Terdapat 801 formula cells; `F` merupakan nilai laporan turunan pada banyak rows.
4. Total leaf rows yang terlihat adalah `D=30,927,782,000`, `E=27,638,265,215`, dan `F=3,289,516,785`.
5. Tidak tersedia transaction ID, tanggal, nomor dokumen, source reference, currency, commitment, atau dokumen bukti.
6. Nama file memberi hint tahun `2026`, tetapi belum membuktikan fiscal year atau reporting as-of.
7. Ada 7 rows dengan `E` kosong dan `D/F` tersedia; blank tidak boleh dipaksa menjadi zero.
8. Nilai helper tak berlabel pada kolom `H` tidak memiliki mapping aman dan dikeluarkan dari import profile.
9. Terdapat 2 orphan/unclassified rows (378 dan 380) yang harus dikarantina; tidak boleh dipaksa menjadi detail atau di-attach ke hierarchy secara diam-diam.
10. Path hierarchy untuk row tanpa `A` harus dibangun dengan forward-filled provenance context dan ditandai sebagai inherited, bukan dipetakan dari `A` row tersebut saja.
11. Akses default System Administrator dibatasi ke metadata teknis/security; akses payload finansial memerlukan break-glass yang ter-audit.

## 3. Remediasi hasil evaluasi mendalam

| Temuan evaluasi | Perbaikan | Status |
| --- | --- | --- |
| Taxonomy awal menyebut 5 context rows tanpa memisahkan orphan rows | Diperbaiki menjadi taxonomy lengkap 417 rows: 5 context, 3 section, 5 total, 2 orphan, dan 3 header; row 378/380 dikarantina | Fixed |
| Encoding XML kolom `B` belum terdokumentasi | Ditambahkan occupancy profile: 304 shared-string dan 97 numeric cells; semantic normalization wajib menjadi string dengan raw type provenance | Fixed |
| `budget_path_raw` berisiko hanya membaca `A` row saat ini | Ditambahkan forward-filled inherited context, `context_source_rows`, dan `path_inherited`; silent attachment dilarang | Fixed |
| Fingerprint delimiter dapat ambigu dan identity snapshot bercampur dengan business identity | Diganti canonical JSON dengan `NULL` versus zero yang eksplisit serta pemisahan import/snapshot/business identity | Fixed |
| Akses System Administrator pada matrix awal terlalu luas | Default financial payload/document access dicabut; `R*` dibatasi pada technical/security metadata dan break-glass ter-audit | Fixed |
| Formula presence sebelumnya tercantum sebagai validation error, padahal source memang memiliki 801 formula cells | Diubah menjadi warning/evidence; blocker hanya jika cached value, formula provenance/fingerprint, atau hasil validasi tidak tersedia | Fixed |
| Decision record temuan belum memuat seluruh metadata evidence minimum | Ditambahkan tanggal/iteration, owner, alasan, alternatif yang ditolak, dan dokumen terdampak untuk D-0114 sampai D-0121 | Fixed |
| Bukti struktur dokumen perlu diverifikasi ulang | 81 relative links, seluruh tabel Markdown, hash source, row taxonomy, totals, formula count, dan occupancy profile diverifikasi | Fixed |
| Kontrak transaction pilot masih hanya tersirat di decision record | Ditambahkan `FH-PILOT-TXN-2027-1` dengan header, period, currency, duplicate, staging, dan approval rules | Fixed |

## 4. Pilot closure decision

Dengan `D-0122` sampai `D-0128`, requirement/data validation Fase 01 dinyatakan **closed untuk pilot 2027**. Closure ini menetapkan behavior configurable pilot, bukan klaim bahwa workbook 2026 adalah data transaction production atau bahwa pilot baseline sudah menjadi policy organisasi.

## 5. Acceptance criteria Fase 01

| Kriteria | Hasil | Evidence |
| --- | --- | --- |
| Workbook dan sheet relevan diprofilkan | **PASS** | [Data Dictionary](../requirements-validation/data-dictionary.md) |
| Setiap kolom memiliki mapping/status/alasan | **PASS** | Data dictionary dan [Import Mapping Profile](../requirements-validation/import-mapping-profile.md) |
| Summary-level dan transaction-level dapat dibedakan | **PASS** | Row classification; workbook ini summary/report-level, sedangkan transaction-level pilot memakai template `FH-PILOT-TXN-2027-1` |
| Kandidat transaction identifier ditentukan | **PASS — PILOT TEMPLATE** | [Duplicate Detection Rules](../requirements-validation/duplicate-detection-rules.md) dan `FH-PILOT-TXN-2027-1`; source workbook tetap memakai summary snapshot key |
| Deduplikasi dan rekonsiliasi terdokumentasi | **PASS** | Duplicate rules |
| Currency operasional diketahui atau ditandai open | **PASS — PILOT DECISION** | USD, IDR, BAM via `D-0123`; automatic conversion tidak aktif |
| Definisi commitment dan evidence dikonfirmasi atau memiliki owner | **PASS — PILOT DECISION** | [Commitment Validation Notes](../requirements-validation/commitment-validation-notes.md); lifecycle via `D-0124` |
| Historis diklasifikasikan complete/partial/unknown | **PASS — PILOT SCOPE** | [Historical Migration Inventory](../requirements-validation/historical-migration-inventory.md); migration 2026 tidak diperlukan |
| Role dan separation of duties memiliki matriks awal | **PASS — PILOT DECISION** | [Initial Role-Permission Matrix](../requirements-validation/role-permission-matrix.md); authority via `D-0128` |
| Tidak ada file produksi diubah selama profiling | **PASS** | Workbook hanya dibaca; tidak ada import atau mutation |

## 6. Gate dan pembatasan

Fase 01 lulus untuk melanjutkan ke desain arsitektur/data dengan perilaku configurable dan non-authoritative. Fase berikutnya tidak boleh:

- membuat transaction production dari 209 leaf rows;
- menganggap `2026` sebagai fiscal year resmi;
- memberi label currency pada nominal;
- membuat commitment dari `F` atau outstanding budget;
- menganggap `A/B` sebagai transaction identifier;
- menyemai permission organisasi production final dari matrix pilot;
- menyatakan data historis lengkap;
- mengubah orphan rows 378/380 menjadi detail valid tanpa source correction;
- merelabel workbook 2026 sebagai fiscal year 2027;
- melakukan automatic currency conversion tanpa rate record.

Pilot dependency untuk desain telah ditetapkan melalui `D-0122`–`D-0128`. Q-011–Q-013 dan Q-016–Q-018 tetap menjadi dependency fase teknis/production readiness.

## 7. Residual risk

Risiko utama tetap `R-002`, `R-004`, `R-005`, `R-006`, `R-007`, dan `R-010`. Mitigasi Fase 01 adalah menahan commit workbook 2026, memakai template/validation pilot 2027, menyimpan provenance, menggunakan validation status, dan membawa perluasan production ke decision log. Risiko belum dianggap accepted untuk policy production.
