# Module Boundaries

## 1. Topology

```text
Browser
  │ HTTPS + secure session cookie
  ▼
Next.js route handlers / server actions
  │ authentication + authorization + input schema
  ▼
Application services
  ├── Identity & Access
  ├── Fiscal Calendar
  ├── Budget & Master Data
  ├── Realization
  ├── Commitment
  ├── Import & Staging
  ├── Reconciliation
  ├── Documents
  ├── Reporting & Calculation Views
  ├── Correction & Lock Control
  └── Audit & Platform
  │
  ├── Prisma repositories
  ├── SQL views/functions/triggers
  ├── PostgreSQL
  └── Private storage adapter
```

Tidak ada browser yang mengakses database atau object storage secara langsung.
Tidak ada module UI yang boleh memanggil repository module lain secara langsung.

## 2. Module catalog

| Module | Owns | Exposes | Must not own |
| --- | --- | --- | --- |
| Identity & Access | user, role, permission, session, break-glass request | `authorize`, session lifecycle, actor context | financial payload |
| Fiscal Calendar | fiscal year, period, lock/reopen state | period resolution, write guard | transaction totals |
| Budget & Master Data | currency, budget code, path, dimension, budget line, revision, opening balance | dimension lookup, budget commands | transaction verification |
| Realization | manual transaction, status, verification, reversal | transaction commands/query | commitment balance |
| Summary Coverage | report-level summary, coverage, source evidence | summary query/read model | transaction identity |
| Commitment | commitment, adjustments, events, fulfillment | outstanding query, fulfillment command | budget revision |
| Import & Staging | batch, rows, mapping, validation, target result | preview, confirm, commit orchestration | direct arbitrary domain writes |
| Reconciliation | run, match, exception, disposition | reconciliation result | source mutation |
| Documents | document metadata, versions, links, scan/access events | authorized upload/download stream | permission policy |
| Reporting | calculation views, filters, export job | read-only reports | authoritative writes |
| Correction & Lock | correction request/target, apply/relock | controlled correction command | ordinary edits |
| Audit & Platform | immutable audit, health, idempotency, outbox if needed | audit append/query, health | business ownership |

## 3. Dependency rules

Dependency direction:

```text
Platform → Identity → Fiscal Calendar → Master Data
                                      ├→ Budget
                                      ├→ Realization
                                      └→ Commitment
Import → {Master Data, Fiscal Calendar, Realization, Summary Coverage,
          Commitment, Reconciliation, Documents, Audit}
Reporting → read-only calculation views
Correction & Lock → all mutable domain modules + Audit
```

Aturan:

1. `Reporting` tidak menulis ke domain table.
2. `Import` tidak boleh membuat domain record tanpa target type yang eksplisit,
   validation result, authorization, dan idempotency key.
3. `Commitment` boleh membaca transaction verification dan summary coverage untuk
   fulfillment link, tetapi tidak boleh mengubah transaction amount.
4. `Realization` tidak boleh membuat commitment otomatis dari pagu, remaining,
   atau summary.
5. `Budget` tidak mengenal function ownership; `function_attribute` hanya berada
   pada transaction/reporting dimension.
6. `Documents` mengembalikan authorized metadata/stream, bukan public object key.
7. `Correction & Lock` adalah satu-satunya path untuk perubahan pada locked
   fiscal year.
8. Cross-module command menggunakan application service/orchestrator, bukan
   cross-module SQL mutation dari UI.

## 4. Transaction boundary

### Single-domain command

Contoh: submit transaction, verify transaction, add budget revision.

1. resolve actor/session;
2. validate input dengan Zod;
3. authorize permission dan object scope;
4. lock row yang relevan;
5. cek fiscal-year state dan invariant;
6. tulis aggregate + immutable event + audit event;
7. commit database transaction;
8. return typed result.

### Cross-domain command

Contoh: commit import, fulfill commitment, apply correction.

Semua target dan side effect diproses dalam satu PostgreSQL transaction bila
ukurannya memungkinkan. Jika pemrosesan batch besar memerlukan job, tiap chunk
memiliki idempotent result, row-level target, audit event, dan status batch yang
monotonik. Tidak ada partial success yang disamarkan sebagai success penuh.

## 5. Read models

Read model utama:

- `budget_monitoring_v`;
- `transaction_verification_queue_v`;
- `commitment_outstanding_v`;
- `summary_coverage_v`;
- `reconciliation_exception_v`;
- `audit_timeline_v`;
- `import_batch_summary_v`.

Read model wajib membawa `currency_code`, `data_quality_status`, `coverage_status`,
`as_of`, `last_calculated_at`, dan source lineage. Query parent/child tidak boleh
menjumlahkan leaf dan subtotal pada level yang sama.

## 6. Naming and ID policy

- Primary key internal: UUID yang tidak berurutan secara mudah ditebak
  (UUIDv7/random UUID sesuai library yang dipilih pada Fase 03).
- Source identity tetap menyimpan `source_system` dan `source_transaction_id`.
- Snapshot evidence key tidak pernah dipromosikan menjadi business transaction ID.
- Semua command yang dapat diulang menerima `idempotency_key` per actor/scope.
- Timestamp disimpan dalam UTC; period boundary memakai tanggal calendar pilot.
- Enum database hanya dipakai untuk status yang sudah menjadi pilot baseline;
  policy yang masih open disimpan sebagai configuration terkontrol.
