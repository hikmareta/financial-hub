# Final ERD dan Migration Strategy

## 1. Design principles

ERD ini adalah logical/final design untuk pilot. Nama tabel memakai `snake_case`
dan model Prisma dapat menggunakan nama model PascalCase dengan `@map`. Semua
nominal memakai `NUMERIC(24, 6)` atau precision yang dikonfigurasi; kode dan
identifier source memakai `TEXT`, bukan numeric.

Invariant terpenting:

1. `budget_dimensions` memiliki tepat satu fiscal year, canonical budget path,
   dan currency.
2. Tidak ada `function_id` pada pagu, budget line, atau budget dimension.
3. `transactions`, `realization_summaries`, `commitments`, dan
   `opening_balance_records` adalah tabel terpisah.
4. Record authoritative tidak dihapus untuk memperbaiki histori; gunakan event,
   reversal, adjustment, revision, atau correction.
5. Semua mutable financial row yang memiliki fiscal year tunduk pada lock guard.
6. Semua currency aggregation harus memiliki `currency_code` dalam key/grouping.

## 2. Logical ERD

```mermaid
erDiagram
  users ||--o{ user_roles : has
  roles ||--o{ user_roles : grants
  roles ||--o{ role_permissions : grants
  permissions ||--o{ role_permissions : assigned
  users ||--o{ sessions : owns
  users ||--o{ audit_events : acts
  users ||--o{ break_glass_requests : requests

  fiscal_years ||--o{ fiscal_periods : contains
  fiscal_years ||--o{ fiscal_budget_codes : scopes
  fiscal_budget_codes ||--o{ fiscal_budget_codes : parent
  fiscal_years ||--o{ budget_code_paths : scopes
  budget_code_paths ||--o{ budget_dimensions : identifies
  currencies ||--o{ budget_dimensions : denominates
  fiscal_years ||--o{ budget_dimensions : scopes

  budget_dimensions ||--o{ budget_lines : has
  budget_lines ||--o{ budget_revisions : changes
  budget_dimensions ||--o{ opening_balance_records : has
  budget_dimensions ||--o{ budget_reporting_scopes : reports
  data_sources ||--o{ budget_lines : sources
  data_sources ||--o{ budget_revisions : sources
  data_sources ||--o{ opening_balance_records : sources

  data_sources ||--o{ import_batches : registers
  import_batches ||--o{ import_rows : contains
  import_rows ||--o{ import_row_targets : targets
  import_batches ||--o{ historical_migrations : may_create
  import_batches ||--o{ reconciliation_runs : evidence

  budget_dimensions ||--o{ transactions : classifies
  data_sources ||--o{ transactions : sources
  transactions ||--o{ transaction_status_events : changes
  realization_coverages ||--o{ realization_summaries : scopes
  data_sources ||--o{ realization_summaries : sources
  budget_dimensions ||--o{ realization_summaries : classifies
  realization_summaries ||--o{ summary_coverage_links : covers

  budget_dimensions ||--o{ commitments : classifies
  data_sources ||--o{ commitments : sources
  commitments ||--o{ commitment_amount_adjustments : adjusts
  commitments ||--o{ commitment_status_events : changes
  commitments ||--o{ commitment_fulfillments : fulfills
  transactions ||--o{ commitment_fulfillments : realizes
  realization_summaries ||--o{ commitment_fulfillments : summarizes

  reconciliation_runs ||--o{ reconciliation_matches : compares
  reconciliation_matches }o--|| transactions : may_match
  reconciliation_matches }o--|| realization_summaries : may_match

  documents ||--o{ document_versions : versions
  documents ||--o{ document_access_events : accesses
  transactions ||--o{ transaction_documents : links
  documents ||--o{ transaction_documents : attached
  commitments ||--o{ commitment_documents : links
  documents ||--o{ commitment_documents : attached
  budget_lines ||--o{ budget_line_documents : links
  documents ||--o{ budget_line_documents : attached
  budget_revisions ||--o{ budget_revision_documents : links
  documents ||--o{ budget_revision_documents : attached
  import_batches ||--o{ import_documents : links
  documents ||--o{ import_documents : attached
  fiscal_years ||--o{ fiscal_year_documents : links
  documents ||--o{ fiscal_year_documents : attached

  fiscal_years ||--o{ correction_requests : scopes
  correction_requests ||--o{ correction_targets : targets
  users ||--o{ correction_requests : requests
  users ||--o{ correction_requests : authorizes
  users ||--o{ correction_requests : executes
  correction_requests ||--o{ audit_events : records
```

Summary tidak memiliki foreign key ke `transactions` atau
`transaction_status_events`; summary bukan transaction event. Fulfillment memakai salah satu
dari `transaction_id` atau `summary_id`, bukan keduanya tanpa policy yang eksplisit.

## 3. Entity catalog

### Identity and platform

| Table | Key fields | Invariant |
| --- | --- | --- |
| `users` | `id`, `username/email`, `status` | inactive/revoked user tidak dapat membuat session |
| `roles` | `id`, `code` | role code unik |
| `permissions` | `id`, `code` | permission code immutable setelah dipakai |
| `user_roles` | `user_id`, `role_id`, validity | no duplicate active assignment |
| `role_permissions` | `role_id`, `permission_id` | unique pair |
| `sessions` | `id`, `user_id`, `expires_at`, `revoked_at` | token hash only; raw token tidak disimpan |
| `break_glass_requests` | actor, case, reason, scope, expiry | scoped, expiring, reviewer, and audited |

### Calendar and dimensions

| Table | Key fields | Invariant |
| --- | --- | --- |
| `fiscal_years` | `year`, `start_date`, `end_date`, `status` | one year range; no overlap untuk calendar yang sama |
| `fiscal_periods` | `code`, `start_date`, `end_date` | Q/H/FY adalah views, bukan transaction |
| `currencies` | `code`, `name`, `active` | pilot seed hanya USD/IDR/BAM; seed tidak membuat financial data |
| `fiscal_budget_codes` | `fiscal_year_id`, `code`, `parent_id`, `level` | code unique per fiscal year |
| `budget_code_paths` | canonical path, raw path, provenance | path version dapat berubah tanpa mengubah source evidence |
| `budget_dimensions` | fiscal year, path, currency | unique `(fiscal_year_id, path_id, currency_code)` |

`budget_code_paths` menyimpan level configurable seperti program, component,
activity, RO, subcomponent, account, dan detail. Panjang kode tidak menjadi
authority level. Inherited path menyimpan `context_source_rows` dan
`path_inherited`.

### Budget

| Table | Key fields | Invariant |
| --- | --- | --- |
| `data_sources` | checksum, kind, disposition, provenance | source file registry immutable |
| `budget_lines` | dimension, initial amount, effective date, source | initial amount terpisah dari revisions |
| `budget_revisions` | before, after, delta, reason, approval, source | append-only; approved revision sequence |
| `opening_balance_records` | dimension, amount, as-of, source, status | tidak otomatis menambah initial pagu |
| `budget_reporting_scopes` | dimension/period/filter definition | report scope tidak membuat budget allocation |

`budget_lines` adalah initial approved baseline setelah validasi policy. `current
approved pagu` dihitung dari initial amount plus valid revisions, bukan dari
opening balance atau reported remaining.

### Realization and summary

| Table | Key fields | Invariant |
| --- | --- | --- |
| `transactions` | fiscal year, source identity, date, dimension, currency, signed amount, status | unique source identity; verified only after verification |
| `transaction_status_events` | transaction, from/to, actor, reason | append-only transition evidence |
| `realization_coverages` | source, period/as-of, basis, completeness, scope | coverage is explicit and versioned |
| `realization_summaries` | snapshot ID, coverage, as-of, dimension, amounts | report-level; never transaction |
| `summary_coverage_links` | summary, coverage scope, source row | lineage and completeness evidence |

`transactions` menyimpan `fiscal_year_id`, `transaction_kind` `REALIZATION` atau `REVERSAL`,
`amount` sebagai signed Decimal mengikuti contract template. Jika reversal
memakai amount negatif, kind dan original transaction relation tetap wajib
ditulis agar report tidak ambigu.

### Commitment

| Table | Key fields | Invariant |
| --- | --- | --- |
| `commitments` | dimension, currency, initial amount, lifecycle status | no creation from pagu/remaining/summary |
| `commitment_amount_adjustments` | before, delta, after, reason, event | amount change append-only |
| `commitment_status_events` | from/to, actor, reason | valid transition only |
| `commitment_fulfillments` | commitment, transaction OR summary, amount | one explicit realization link; no over-fulfillment |

`commitment_fulfillments` memiliki check bahwa tepat satu target linkage terisi.
Summary fulfillment hanya boleh digunakan jika summary coverage disetujui dan
report menandai basisnya; ia tidak mengubah summary menjadi transaction.

### Import and reconciliation

| Table | Key fields | Invariant |
| --- | --- | --- |
| `import_batches` | checksum, profile/template, target, actor, counts, status | file/profile duplicate dapat idempotent no-op/reject |
| `import_rows` | raw payload, normalized payload, row number, fingerprints | blank tetap NULL; raw provenance tidak hilang |
| `import_row_targets` | row, target type/id, result | target explicit; no silent overwrite |
| `historical_migrations` | inventory, scope, completeness, decision | workbook 2026 analysis-only by default |
| `reconciliation_runs` | source, scope, basis, status | exact-match pilot rule |
| `reconciliation_matches` | source key, target key, variance, disposition | variance non-zero becomes exception |

### Documents, correction, and audit

| Table | Key fields | Invariant |
| --- | --- | --- |
| `documents` | classification, owner, current version | private metadata container |
| `document_versions` | object key, checksum, size, MIME, scan status | old version never overwritten |
| `*_documents` | explicit entity/document link | FK prevents dangling link |
| `correction_requests` | fiscal year, reason, status, requester, authorizer, executor | requester cannot self-authorize/apply |
| `correction_targets` | target type/id, before/after snapshot | explicit target and evidence |
| `audit_events` | actor, action, entity, old/new, request ID | append-only; no user delete/update |
| `document_access_events` | document/version, action, actor | view/download audit |

## 4. Critical constraints and indexes

SQL migration custom harus menyediakan:

```sql
-- Nominal non-negative magnitude pada commitment adjustment/fulfillment.
CHECK (commitment_amount >= 0)

-- Transaction signed amount tetap Decimal dengan precision yang dibatasi.
CHECK (amount = round(amount, 6))

-- Satu sumber transaction identity tidak dapat di-commit dua kali.
UNIQUE (source_system, source_transaction_id, fiscal_year_id)

-- Satu fulfillment memilih tepat satu target realization.
CHECK (
  (transaction_id IS NOT NULL)::int +
  (summary_id IS NOT NULL)::int = 1
)

-- Reporting period tidak boleh melewati fiscal year.
CHECK (period_start >= fiscal_year.start_date AND period_end <= fiscal_year.end_date)
```

Beberapa `CHECK` di atas membutuhkan trigger atau generated validation karena
PostgreSQL tidak mengizinkan referensi table lain dalam check biasa. Implementasi
harus memakai:

- trigger `assert_fiscal_year_write_allowed()` untuk semua financial table;
- trigger `assert_dimension_scope_consistent()` untuk year/currency;
- partial unique index untuk satu active budget line per dimension;
- exclusion constraint dengan `DATERANGE` untuk fiscal year range jika terdapat
  lebih dari satu calendar definition;
- `SELECT ... FOR UPDATE` saat sequence revision, verification, fulfillment,
  import commit, dan correction apply.

Index minimum:

- `budget_dimensions(fiscal_year_id, currency_code, path_id)`;
- `transactions(fiscal_year_id, transaction_date, status, currency_code)`;
- `transactions(dimension_id, status, transaction_date)`;
- `commitments(dimension_id, status, currency_code)`;
- `import_rows(batch_id, validation_status, source_row_number)`;
- `audit_events(entity_type, entity_id, occurred_at)`;
- `document_access_events(document_id, occurred_at)`.

## 5. Migration strategy

### Migration ordering

1. Extensions, enum/config tables, and timestamp helper.
2. Identity/session/RBAC.
3. Fiscal year, periods, currencies, code/path/dimension.
4. Source registry and budget tables.
5. Transaction, summary, commitment, and event tables.
6. Import, reconciliation, migration inventory.
7. Documents and explicit link tables.
8. Correction and audit tables.
9. Views, indexes, triggers, and lock guards.

### Safe migration policy

- Fase 03 memakai expand/contract: add nullable/table/index → backfill in a
  controlled rehearsal → validate → enforce constraint.
- Migration tidak melakukan import workbook 2026 dan tidak membuat transaction,
  budget, commitment, atau opening balance production.
- Semua migration harus repeatable pada empty database dan memiliki down/rollback
  strategy yang aman untuk environment non-production.
- Production migration tidak boleh drop/overwrite column yang berisi evidence;
  deprecation dilakukan dua release cycle atau policy yang disetujui.
- Trigger lock guard diaktifkan sebelum domain write endpoint dibuka.

## 6. Prisma boundary

Prisma schema mendefinisikan model, relation, index, dan basic scalar constraint.
Custom SQL migration menjadi authority untuk trigger, views, exclusion,
row-level lock helper, append-only protection, dan cross-table invariant. Raw SQL
harus parameterized dan berada di repository/service yang direview.
