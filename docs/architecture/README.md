# Fase 02 — Architecture and UX Design Pack

Status: **Pilot design baseline — ready for Fase 03 foundation engineering**

Dokumen ini adalah indeks artefak desain teknis dan UX Perwakilan Finance Hub. Artefak
di dalam folder ini menerjemahkan keputusan pilot Fase 01 menjadi kontrak yang dapat
diimplementasikan, tanpa membuat data produksi atau mengklaim policy organisasi
production.

## Baseline yang dikunci untuk pilot

- Fiscal year kalender `2027`, dengan reporting period `Q1`, `Q2`, `Q3`, `Q4`,
  `H1`, `H2`, dan `FY`.
- Currency `USD`, `IDR`, dan `BAM`. Nominal berbeda currency tidak dijumlahkan;
  automatic conversion tidak aktif.
- Shared budget pool tingkat perwakilan. Fungsi/unit adalah atribut pelaporan,
  bukan pemilik pagu.
- `budget_dimension` menjadi pengikat fiscal year, budget path, dan currency.
- Pagu, budget revision, opening balance, transaction realization, summary
  realization, dan commitment adalah model yang berbeda.
- Workbook `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` tetap
  `analysis_only`; tidak ada row yang direlabel sebagai fiscal year 2027.
- Template transaction pilot adalah `FH-PILOT-TXN-2027-1`.
- Permission sensitif diperiksa di server. System Administrator tidak mendapat
  akses financial payload secara default.

## Artefak

| Artefak | Isi |
| --- | --- |
| [Architecture Decision Record](./architecture-decision-record.md) | Keputusan arsitektur, trade-off, dan batas desain |
| [Module Boundaries](./module-boundaries.md) | Boundary modular monolith, dependency, dan ownership |
| [Final ERD](./final-erd.md) | Model data, relasi, invariant, dan migration strategy |
| [Service and API Contracts](./service-and-api-contracts.md) | Kontrak service, endpoint, authorization, dan error |
| [Permission Matrix](./permission-matrix.md) | Permission pilot final dan enforcement server-side |
| [Calculation Specification](./calculation-specification.md) | Formula, grouping currency, dan contoh input/output |
| [State Transitions](./state-transitions.md) | Transition transaksi, commitment, import, fiscal year, dan correction |
| [Import Staging Pipeline](./import-staging-pipeline.md) | Upload, staging, validation, preview, confirmation, dan commit |
| [UX Wireframes](./ux-wireframes.md) | Navigation, halaman utama, responsive behavior, dan UI states |
| [Threat Model](./threat-model.md) | Asset, trust boundary, threat, control, dan residual risk |
| [Operations and Deployment](./operations-and-deployment.md) | Environment, private storage, backup/restore, logging, dan deployment |
| [Phase 02 Review](./phase-02-review.md) | Review terhadap acceptance criteria fase |
| [Phase 02 Handoff](./phase-02-handoff.md) | Handoff lengkap ke Fase 03 |

## Batas fase

Fase ini hanya menghasilkan desain. Implementasi runtime, schema migration yang
dijalankan, endpoint aktif, seed, deployment, dan test aplikasi menjadi scope Fase
03 dan fase implementasi domain berikutnya.

Keputusan production yang masih open (`Q-011`, `Q-012`, `Q-013`, `Q-016`,
`Q-017`, dan `Q-018`) tetap direpresentasikan sebagai konfigurasi atau gate; tidak
ada nilai permanen yang ditebak dari dokumen ini.
