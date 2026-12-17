# Governance Pack — Perwakilan Finance Hub

Status: **Pilot baseline — formal sign-off tidak diperlukan**

Dokumen ini adalah paket tata kelola Fase 00 untuk Perwakilan Finance Hub. Project berjalan sebagai pilot/percontohan, sehingga paket ini dapat diadopsi oleh project team tanpa approval atau sign-off formal dari stakeholder. Review dan decision record tetap digunakan untuk menjaga keterlacakan.

## Isi paket

| Artefak | Tujuan |
| --- | --- |
| [Document Control](./document-control.md) | Kepemilikan dokumen, versi, adoption evidence, dan review cadence |
| [Project Charter](./project-charter.md) | Tujuan, batasan, prinsip, dan indikator keberhasilan proyek |
| [Stakeholder & Responsibility Matrix](./stakeholder-responsibility-matrix.md) | Peran, kewenangan, dan RACI |
| [Scope Baseline](./scope-baseline.md) | Kandidat scope MVP dan out of scope |
| [Decision Log](./decision-log.md) | Keputusan baseline dan keputusan yang masih terbuka |
| [Risk Register](./risk-register.md) | Risiko, pemilik, mitigasi, dan trigger |
| [Open Questions](./open-questions.md) | Pertanyaan yang harus divalidasi sebelum fase berikutnya |
| [Development Workflow](./development-workflow.md) | Lingkungan, perubahan, quality gate, handoff, dan Definition of Done |
| [Change Request Register](./change-request-register.md) | Register perubahan requirement dan scope untuk pilot |
| [Phase 00 Review](./phase-00-review.md) | Temuan evaluasi, perbaikan, dan residual blocker |
| [Phase 00 Handoff](./phase-00-handoff.md) | Ringkasan hasil dan status acceptance criteria |
| [Phase 01 Review](./phase-01-review.md) | Hasil profiling, acceptance criteria, dan residual risk Fase 01 |
| [Phase 01 Handoff](./phase-01-handoff.md) | Handoff hasil validasi kebutuhan dan data ke Fase 02 |
| [Phase 02 Architecture Pack](../architecture/README.md) | Index desain teknis, data, security, operations, dan UX Fase 02 |
| [Phase 02 Review](../architecture/phase-02-review.md) | Review acceptance criteria dan residual risk Fase 02 |
| [Phase 02 Handoff](../architecture/phase-02-handoff.md) | Handoff desain ke Fase 03 |

## Status acceptance criteria Fase 00

| Kriteria | Status | Catatan |
| --- | --- | --- |
| Product Owner dan Finance business owner ditetapkan | **N/A — PILOT** | Penunjukan formal tidak diperlukan; role-level decision ownership tetap terdokumentasi |
| Kewenangan pengambil keputusan terdokumentasi | **PASS** | Struktur kewenangan dan RACI tersedia untuk pilot |
| Scope MVP dan out of scope disetujui | **PASS — PILOT BASELINE** | Scope diadopsi sebagai baseline pilot; formal sign-off tidak diperlukan |
| Keputusan terbuka memiliki owner dan target | **PASS — PILOT** | Owner peran dan target gate tersedia; tanggal kalender bersifat opsional |
| Tidak ada fitur finansial dibangun berdasarkan asumsi belum tervalidasi | **PASS** | Fase ini hanya membuat artefak tata kelola |
| Decision log dan risk register tersedia | **PASS** | Lihat artefak terkait |
| Prosedur perubahan scope terdokumentasi | **PASS** | Lihat Development Workflow |
| Format laporan akhir fase disepakati | **PASS — PILOT** | Template handoff diadopsi oleh project team; formal sign-off tidak diperlukan |

## Cara melanjutkan ke Fase 02

Fase 01 telah ditutup untuk requirement/data validation pilot 2027 melalui keputusan `D-0122`–`D-0128`. Fase 02 dapat melanjutkan desain dengan calendar 2027, period Q1–Q4/H1–H2/FY, currency USD/IDR/BAM, dan role authority pilot. Pertanyaan production yang tidak termasuk pilot tetap mengikuti gate masing-masing.

### Pilot decision context

| Peran | Pemegang peran | Fungsi pilot | Status |
| --- | --- | --- | --- |
| Pilot implementation owner | Project team — TBD | Menetapkan scope pilot dan mencatat keputusan | Active |
| Finance domain reviewer | Optional — TBD | Review aturan/data bila tersedia | Optional |
| Technical/operations reviewer | Optional — TBD | Review security/operations bila tersedia | Optional |

Role formal untuk production atau perluasan scope dapat ditetapkan kemudian; ketiadaannya bukan blocker pilot.

## Status Fase 01

Fase 01 **closed for pilot requirement/data validation**. Deliverable profiling, mapping staging, duplicate/reconciliation rules, historical scope, commitment pilot, currency/calendar baseline, dan role-permission pilot tersedia. Workbook 2026 tetap report-level analysis-only; ia tidak dimigrasikan atau direlabel sebagai data 2027. Lihat [Phase 01 Review](./phase-01-review.md) dan [Phase 01 Handoff](./phase-01-handoff.md).

## Status Fase 02

Fase 02 **complete for pilot design**. Architecture Decision Record, module
boundaries, final ERD, service/API contract, permission matrix, calculation
specification, state transitions, import staging pipeline, UX wireframes, threat
model, dan operations/deployment design tersedia. Fase 03 dapat dimulai untuk
foundation engineering; hosting, retention, privacy, support, dan continuity
production tetap mengikuti open questions `Q-011`, `Q-012`, `Q-013`, `Q-016`,
`Q-017`, dan `Q-018`.
