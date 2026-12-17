# Service and API Contracts

## 1. Contract conventions

Base path pilot: `/api/v1`. Semua response JSON memakai envelope:

```json
{
  "data": {},
  "meta": {
    "request_id": "req_01...",
    "as_of": "2026-12-17T00:00:00Z"
  },
  "error": null
}
```

Error:

```json
{
  "data": null,
  "meta": { "request_id": "req_01..." },
  "error": {
    "code": "FISCAL_YEAR_LOCKED",
    "message": "Periode terkunci tidak menerima perubahan biasa.",
    "field_errors": []
  }
}
```

Message aman untuk pengguna tidak boleh memuat secret, SQL, stack trace, object
storage key, atau financial payload di luar scope actor.

Command contract:

- `Authorization: session cookie` dengan CSRF protection untuk browser mutation;
- `Idempotency-Key` wajib untuk import commit, verification, lock/reopen,
  correction apply, fulfillment, dan revision;
- input divalidasi Zod di server;
- response tidak mengembalikan raw database model tanpa serializer;
- timestamp UTC dan opaque ID;
- pagination cursor-based untuk explorer dan audit.

## 2. Service contract

| Service | Commands | Queries | Main invariants |
| --- | --- | --- | --- |
| `AccessService` | login, logout, revoke session, assign role, request break-glass | current actor, effective permissions | inactive user denied; no client-provided role trust |
| `FiscalYearService` | activate, begin close, lock, reopen | years, periods, lock status | valid transition; Supervisor; audit |
| `BudgetService` | create dimension, initialize line, add revision, create opening balance | explorer, line history, revision history | shared pool; append-only; no cross-currency |
| `TransactionService` | create draft, submit, return, reject, verify, cancel, reverse | explorer, detail, queue | dimension/year/currency match; self-verification denied |
| `SummaryService` | register summary snapshot, approve coverage | summary explorer/detail | report-level only; missing != zero |
| `CommitmentService` | create, verify, adjust, fulfill, release, cancel | detail, outstanding | explicit evidence/link; no double count |
| `ImportService` | upload, map, preview, validate, confirm, commit | batch, row errors, history | staged first; target explicit; idempotent |
| `ReconciliationService` | create run, execute, disposition exception | run, matches, exceptions | exact pilot match; variance visible |
| `DocumentService` | create version, scan callback, authorized download | metadata, versions, access log | private storage; clean-only download |
| `CorrectionService` | request, authorize, apply, relock | request/detail/history | locked writes only via authorized path |
| `ReportingService` | create export job | dashboard, monitoring, report catalog | read only; currency partition |
| `AuditService` | append audit event | timeline, security metadata | append-only; scope-aware read |

## 3. Endpoint catalog

### Identity and access

| Method | Path | Permission | Result |
| --- | --- | --- | --- |
| `GET` | `/me` | authenticated | actor, roles, effective permissions |
| `POST` | `/auth/login` | public | secure session; generic failure message |
| `POST` | `/auth/logout` | authenticated | current session revoked |
| `POST` | `/sessions/:id/revoke` | `admin.identity.manage` or self policy | session revoked and audited |

### Fiscal year and master data

| Method | Path | Permission | Result |
| --- | --- | --- | --- |
| `GET` | `/fiscal-years` | `fiscal_year.read` | years and status |
| `POST` | `/fiscal-years/:id/activate` | `fiscal_year.activate` | transition event |
| `POST` | `/fiscal-years/:id/close` | `fiscal_year.close` | `CLOSING` event |
| `POST` | `/fiscal-years/:id/lock` | `fiscal_year.lock` | `LOCKED` event |
| `POST` | `/fiscal-years/:id/reopen` | `fiscal_year.reopen` | `CLOSING` event with reason |
| `GET` | `/currencies` | authenticated | active currency catalog |
| `GET` | `/budget-dimensions` | `budget.read` | filtered dimensions, currency required when aggregate |
| `POST` | `/budget-dimensions` | `budget.dimension.manage` | configurable path, no function owner |
| `POST` | `/budget-lines` | `budget.manage` | initial pagu and source |
| `POST` | `/budget-lines/:id/revisions` | `budget.revision.create` | append-only revision |
| `POST` | `/opening-balances` | `opening_balance.manage` | separate opening balance |

### Realization and commitment

| Method | Path | Permission | Result |
| --- | --- | --- | --- |
| `GET` | `/transactions` | `transaction.read` | paginated explorer |
| `POST` | `/transactions` | `transaction.create` | `DRAFT` |
| `POST` | `/transactions/:id/submit` | `transaction.submit` | `SUBMITTED` |
| `POST` | `/transactions/:id/return` | `transaction.return` | `NEEDS_CORRECTION` with reason |
| `POST` | `/transactions/:id/verify` | `transaction.verify` | `VERIFIED` with method |
| `POST` | `/transactions/:id/reverse` | `transaction.reverse` | linked reversal |
| `GET` | `/realization-summaries` | `summary.read` | summary-only explorer |
| `POST` | `/commitments` | `commitment.create` | `DRAFT` |
| `POST` | `/commitments/:id/verify` | `commitment.verify` | `COMMITTED` |
| `POST` | `/commitments/:id/adjust` | `commitment.adjust` | immutable adjustment |
| `POST` | `/commitments/:id/fulfillments` | `commitment.fulfill` | explicit transaction/summary link |
| `POST` | `/commitments/:id/release` | `commitment.release` | release event |

### Import and reconciliation

| Method | Path | Permission | Result |
| --- | --- | --- | --- |
| `POST` | `/imports` | `import.create` | private upload + `UPLOADED` batch |
| `POST` | `/imports/:id/mapping` | `import.map` | versioned mapping |
| `POST` | `/imports/:id/validate` | `import.validate` | row-level results |
| `GET` | `/imports/:id/preview` | `import.read` | preview; no domain mutation |
| `POST` | `/imports/:id/confirm` | `import.confirm` | Supervisor confirmation |
| `POST` | `/imports/:id/commit` | `import.commit` | idempotent domain commit |
| `GET` | `/imports/:id/rows` | `import.read` | rows/errors/provenance |
| `POST` | `/reconciliations` | `reconciliation.run` | run created |
| `POST` | `/reconciliations/:id/execute` | `reconciliation.run` | exact-match result |
| `POST` | `/reconciliations/:id/exceptions/:exceptionId` | `reconciliation.exception.approve` | disposition event |

### Documents, reporting, correction, audit

| Method | Path | Permission | Result |
| --- | --- | --- | --- |
| `POST` | `/documents` | `document.upload` | metadata + quarantined version |
| `GET` | `/documents/:id` | `document.read` | metadata only |
| `GET` | `/documents/:id/download` | `document.download` | authorized clean stream |
| `GET` | `/dashboard` | `dashboard.read` | read models with quality/currency |
| `GET` | `/reports/:code` | `report.read` | filtered report |
| `POST` | `/exports` | `report.export` | export job, logged |
| `POST` | `/corrections` | `correction.request` | correction request |
| `POST` | `/corrections/:id/authorize` | `correction.authorize` | authorized target |
| `POST` | `/corrections/:id/apply` | `correction.apply` | controlled write + audit |
| `GET` | `/audit-events` | scope-specific audit permission | redacted timeline |

## 4. Validation and policy examples

### Transaction create

Server must verify:

1. session active and actor has `transaction.create`;
2. `budget_dimension_id` exists and is active;
3. fiscal year and transaction date agree;
4. currency equals dimension currency;
5. 2027 pilot template fields and one-of document/source reference;
6. source identity/fingerprint not already committed;
7. fiscal year not `LOCKED`;
8. function attribute is reporting-only;
9. no source workbook summary row is used as transaction identity;
10. audit event after successful write.

### Import commit

Server must verify:

1. batch ownership/scope and checksum;
2. mapping/profile version;
3. all blocker rows resolved or explicitly excluded;
4. Supervisor confirmation and separation of duties;
5. target type is transaction or summary, never implicit;
6. duplicate/idempotency status;
7. fiscal-year lock guard;
8. each target result and audit event;
9. no overwrite of verified record.

### Locked fiscal year

Every mutation carries a fiscal-year scope. The service checks status before
writing, then the database trigger checks the same state under row lock. A normal
client request cannot set a trusted `correction_context`; that context is created
server-side only after an authorized correction transaction.

## 5. Error code catalog

| Code | Meaning |
| --- | --- |
| `AUTHENTICATION_REQUIRED` | no active session |
| `FORBIDDEN` | permission/scope denied |
| `BREAK_GLASS_REQUIRED` | technical/security access needs audited emergency case |
| `VALIDATION_FAILED` | request/schema invalid |
| `FISCAL_YEAR_LOCKED` | ordinary write to locked year |
| `INVALID_STATE_TRANSITION` | transition not allowed |
| `SELF_VERIFICATION_DENIED` | actor conflict of interest |
| `CURRENCY_MISMATCH` | dimension and amount currency differ |
| `CROSS_CURRENCY_AGGREGATION` | attempted incompatible sum |
| `DUPLICATE_FILE` | same source file/profile already processed |
| `DUPLICATE_SOURCE_ID` | business source identity already exists |
| `DUPLICATE_CANDIDATE` | possible duplicate requires review |
| `IMPORT_ROW_BLOCKED` | row has blocking validation error |
| `TARGET_NOT_EXPLICIT` | import/correction target missing |
| `DOCUMENT_NOT_CLEAN` | file cannot be downloaded before clean scan |
| `CORRECTION_AUTHORIZATION_REQUIRED` | correction not authorized |
| `IDEMPOTENCY_CONFLICT` | same key used for a different payload |
| `CONCURRENCY_CONFLICT` | version/lock changed before write |

## 6. Server enforcement test contract

Fase 03+ must provide automated tests proving that:

- direct HTTP calls cannot bypass hidden UI permission;
- Staff cannot verify/import-commit/lock/apply correction;
- System Administrator cannot read financial payload by default;
- Finance Admin cannot self-verify;
- locked year rejects transaction, budget, commitment, and import writes;
- same idempotency key cannot create two authoritative records;
- cross-currency report query is rejected or partitioned;
- document download fails until scan status is `CLEAN`.
