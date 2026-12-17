# Scope Baseline — Perwakilan Finance Hub

| Field | Nilai |
| --- | --- |
| Baseline | SB-00 |
| Versi | 0.5-pilot |
| Status | Pilot baseline — adopted for implementation |
| Decision owner | Project team / pilot implementation owner |

Scope ini diturunkan dari Master Prompt proyek dan diadopsi sebagai baseline pilot. Formal sign-off tidak diperlukan. Perluasan scope ke production atau klaim sebagai aturan resmi harus dicatat sebagai keputusan lanjutan.

## 1. Kandidat scope MVP

| Area | In scope | Batasan |
| --- | --- | --- |
| Identity dan access | Secure session, role Staff/Finance Admin/Supervisor/System Administrator, permission server-side | Role authority pilot ditetapkan `D-0128`; provisioning individual dan production appointment tetap fase lanjutan |
| Master data | Fiscal year 2027, budget code, budget dimension, currency USD/IDR/BAM, data source | Pilot code list configurable; production owner/provisioning tetap fase lanjutan |
| Budget | Initial pagu, budget revision, current approved pagu, monitoring | Shared pool; bukan otorisasi belanja |
| Realization | Pengajuan, verifikasi, status, dan transaction-level realization | Summary realization tetap terpisah |
| Summary | Pencatatan summary-level beserta basis dan coverage | Tidak dibuat menjadi transaksi fiktif |
| Commitment | Pencatatan commitment, adjustment, fulfillment, dan outstanding amount | Lifecycle pilot ditetapkan `D-0124`; policy production tetap terpisah |
| Import | Upload, validasi, row-level error, staging, dan traceability | Template pilot `FH-PILOT-TXN-2027-1`; workbook 2026 summary-only |
| Reconciliation | Run rekonsiliasi, matching, exception, dan hasil yang dapat diaudit | Exact match pada fiscal year/period/path/currency/amount untuk pilot; variance menjadi exception |
| Documents dan audit | Dokumen privat, versioning, audit trail, dan akses berdasarkan permission | Retention dan storage policy menunggu keputusan |
| Fiscal-year control | Lock read-only dan correction flow berotorisasi untuk 2027 | Supervisor pilot authority via `D-0122`/`D-0128`; production hierarchy tetap terpisah |
| Reporting | Monitoring pagu, realisasi, commitment, remaining indikatif, dan export yang diadopsi | Currency berbeda tidak dijumlahkan tanpa basis resmi |
| Migration | Jalur optional import/migrasi historis yang tervalidasi | Tidak ada historical migration 2026 sebagai prasyarat pilot 2027 (`D-0127`) |

## 2. Boundary MVP dan slicing

Daftar area di atas adalah **kandidat workstream MVP**, bukan janji bahwa seluruh area sudah siap dirilis sekaligus. Untuk pilot 2027, requirement baseline di atas diadopsi melalui keputusan `D-0122`–`D-0128`; prioritas `P0/P1` dan perluasan production tetap memerlukan decision owner lanjutan.

| Boundary | Isi yang harus ada | Keputusan yang masih diperlukan |
| --- | --- | --- |
| Minimum operational slice | Identity/access, master data minimum, pagu, transaction verification, audit dasar, dan monitoring yang diadopsi | Acceptance target dan implementasi teknis |
| Controlled domain slice | Summary, commitment, import, reconciliation, documents, migration, fiscal-year control | Retention, privacy, hosting, dan operational controls fase lanjutan |
| Production readiness slice | Security, backup/restore, operations, UAT, support, dan handoff | Hosting, RTO/RPO, operator, UAT sign-off |

Tidak ada slice yang boleh dianggap production-ready hanya karena modulnya telah dibuat. Setiap slice memerlukan acceptance criteria dan evidence yang sesuai.

Definisi prioritas yang digunakan untuk workshop:

- `P0`: wajib tersedia untuk first accepted operational slice.
- `P1`: increment berikutnya setelah P0, atau capability yang sengaja ditunda dengan decision record.
- Belum ada area yang diberi label P0/P1 secara final; assignment tersebut adalah keputusan Product Owner dan Finance business owner.

## 3. Out of scope

Hal berikut tidak dibangun sebagai bagian Finance Hub:

- penggantian SAKTI, SIMKEU, sistem akuntansi pemerintah, sistem pembayaran, atau online banking;
- procurement system;
- workflow persetujuan penggunaan anggaran atau penerbitan otorisasi belanja;
- automatic carry-forward opening balance menjadi pagu tahun berikutnya;
- penciptaan data produksi fiktif untuk demo, seed, atau pelaporan;
- penggabungan nominal lintas currency tanpa basis konversi resmi;
- perubahan business rule yang belum memiliki decision record pilot atau authority yang relevan;
- integrasi eksternal yang belum memiliki owner, kontrak data, dan keputusan keamanan.

## 4. Kandidat post-MVP

Fitur tambahan berikut tidak dijanjikan oleh baseline ini dan harus melalui change request:

- otomasi integrasi dengan sistem eksternal;
- workflow approval tambahan di luar kebutuhan MVP;
- dashboard lintas perwakilan;
- otomasi currency conversion;
- advanced forecasting atau predictive analytics;
- custom reporting di luar format yang disetujui.

## 5. Kriteria scope diterima

Scope baseline dianggap adopted untuk pilot jika:

1. Project team mencatat adoption pada [Document Control](./document-control.md).
2. Pembangunan pilot mematuhi pemisahan data dan batasan bisnis dari Master Prompt.
3. Out of scope dicatat sebagai batas pilot.
4. Semua keputusan yang belum dapat diputuskan tercatat di [Decision Log](./decision-log.md) dan [Open Questions](./open-questions.md).
5. Perubahan setelah acceptance mengikuti [Development Workflow](./development-workflow.md).

## 6. Change control

Perubahan scope harus menyebutkan baseline yang terdampak, alasan, dampak terhadap jadwal/data/security, opsi, rekomendasi, dan decision owner. Catat perubahan pada [Change Request Register](./change-request-register.md). Perubahan tidak boleh diterapkan hanya melalui perubahan kode atau percakapan informal.
