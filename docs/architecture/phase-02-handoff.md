# Phase 02 Handoff — Arsitektur Teknis dan UX

| Field | Nilai |
| --- | --- |
| Fase | 02 — Arsitektur Teknis dan UX |
| Status | **Complete for pilot design; ready for Fase 03** |
| Tanggal | 2026-12-17 |
| Package version | 0.5-pilot |
| Decision owner | Project team — pilot implementation owner |
| Handoff berikutnya | Fase 03 — Foundation Engineering |

## 1. Ringkasan perubahan

Fase 02 menghasilkan design pack yang menerjemahkan requirement dan data
validation Fase 01 menjadi:

- modular monolith boundary berbasis Next.js/TypeScript/PostgreSQL/Prisma/Zod;
- ERD dengan pemisahan budget, transaction, summary, commitment, opening balance,
  import, reconciliation, document, correction, dan audit;
- migration strategy dengan SQL trigger/constraint untuk locked year, currency,
  idempotency, dan append-only history;
- service/API contract dan permission matrix dengan server-side enforcement;
- state transition untuk fiscal year, transaction, commitment, import,
  reconciliation, document, dan correction;
- calculation specification dengan formula dan worked examples;
- staging import pipeline yang mempertahankan provenance, blank/zero, formula,
  duplicate, quarantine, preview, confirmation, dan row-level result;
- UX wireframes untuk dashboard, explorer, detail, form, import, report, dan
  correction beserta seluruh major UI states;
- threat model serta design operations, private storage, backup/restore,
  logging, dan deployment;
- review evidence dan rekomendasi build gate.

## 2. File/modul yang dibuat

| File | Tujuan |
| --- | --- |
| [Architecture README](./README.md) | index, baseline, dan scope boundary |
| [ADR](./architecture-decision-record.md) | keputusan arsitektur dan trade-off |
| [Module Boundaries](./module-boundaries.md) | ownership dan dependency |
| [Final ERD](./final-erd.md) | model data dan migration strategy |
| [Service/API Contracts](./service-and-api-contracts.md) | endpoint/service policy |
| [Permission Matrix](./permission-matrix.md) | permission dan SoD |
| [Calculation Specification](./calculation-specification.md) | formula dan examples |
| [State Transitions](./state-transitions.md) | lifecycle/state machine |
| [Import Staging Pipeline](./import-staging-pipeline.md) | import contract |
| [UX Wireframes](./ux-wireframes.md) | interaction design |
| [Threat Model](./threat-model.md) | security boundary/control |
| [Operations and Deployment](./operations-and-deployment.md) | operational design |
| [Phase 02 Review](./phase-02-review.md) | acceptance dan residual risk |

## 3. Test dan pemeriksaan

Karena repo belum memiliki application runtime pada awal fase, automated
application test belum dapat dijalankan. Pemeriksaan yang dilakukan:

- cross-read terhadap seluruh governance, requirement validation, dan phase prompt
  yang menjadi dependency;
- model-to-requirement traceability review;
- formula worked-example review untuk single currency, multi-currency, opening
  balance, dan summary/transaction separation;
- permission/SoD review terhadap matrix pilot `D-0128`;
- import policy review terhadap `FH-PILOT-TXN-2027-1`;
- threat/control review terhadap private storage, locked year, audit, dan upload;
- UX state coverage review;
- pemeriksaan bahwa tidak ada data source workbook yang disalin menjadi data
  produksi.

Status: **PASS untuk design review; automated test akan menjadi acceptance Fase 03
dan domain phases.**

## 4. Acceptance criteria

Semua acceptance criteria Fase 02 ditandai **PASS untuk pilot design** pada
[Phase 02 Review](./phase-02-review.md). “Reviewed bersama Product Owner dan
Finance” dipenuhi sebagai pilot project-team review sesuai governance; reviewer
individual dan formal organizational sign-off bersifat optional/non-blocking.

## 5. Asumsi yang digunakan

- Pilot menggunakan keputusan `D-0122`–`D-0128`.
- ID internal memakai UUID yang tidak mudah ditebak; versi library dipilih pada
  Fase 03.
- `NUMERIC(24,6)` adalah design default; precision final harus dikonfigurasi dan
  diuji sesuai data pilot.
- Reversal canonical disimpan sebagai signed Decimal dengan hubungan ke transaksi
  asal.
- Database trigger dan custom SQL migration digunakan untuk invariant lintas
  tabel/locked write.
- Storage, host, retention, dan operational target tetap configurable/TBD.

## 6. Risiko dan keputusan terbuka

Open questions yang tetap berlaku:

- `Q-011` retention dokumen/audit;
- `Q-012` hosting, region, network, operator;
- `Q-013` provisioning, MFA, session, emergency access;
- `Q-016` data classification/privacy;
- `Q-017` support, incident response, escalation, SLA;
- `Q-018` business continuity, RTO/RPO, DR.

Risiko yang harus dibawa ke build gate: `R-002`, `R-007`, `R-008`, `R-009`,
`R-012`, `R-013`, `R-014`, dan `R-015`.

## 7. Rekomendasi Fase 03

1. Buat project skeleton dan environment validation tanpa default credential.
2. Implementasikan migration baseline dari ERD dengan Decimal/Numeric, FK, index,
   append-only guards, dan lock trigger.
3. Implementasikan secure session, authorization context, serializer scope, dan
   negative authorization tests.
4. Buat private storage abstraction dengan quarantine/clean status dan no public
   URL.
5. Buat structured logging/redaction, health/readiness, error envelope, dan
   request/idempotency context.
6. Tambahkan CI untuk lint, typecheck, unit/integration test, migration from
   empty database, dan dependency/security scan.
7. Jangan mengimpor workbook 2026 atau membuat fixture yang tampak sebagai data
   production.
