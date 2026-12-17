# Permission Matrix — Pilot Technical Baseline

Permission code adalah contract server-side. Label UI dapat berubah, tetapi code
dan enforcement test tidak boleh bergantung pada tombol yang terlihat.

Legenda: `✓` boleh pada scope yang diberikan; `R` read-only/review; `—` tidak
diberikan. Semua aksi tetap tunduk pada fiscal-year, object scope, status, dan
separation-of-duties guard.

## 1. Matrix

| Capability/permission | Staff | Finance Admin | Supervisor | System Administrator |
| --- | ---: | ---: | ---: | ---: |
| `dashboard.read` | ✓ | ✓ | ✓ | — |
| `budget.read` | ✓ | ✓ | ✓ | — |
| `budget.dimension.manage` | — | ✓ | R | — |
| `budget.manage` | — | ✓ | R | — |
| `budget.revision.create` | — | ✓ | R | — |
| `opening_balance.manage` | — | ✓ | R | — |
| `fiscal_year.read` | ✓ | ✓ | ✓ | — |
| `transaction.read` | ✓ | ✓ | ✓ | — |
| `transaction.create` | ✓ | ✓ | R | — |
| `transaction.edit_own` | ✓ | ✓ | R | — |
| `transaction.edit_returned` | — | ✓* | R | — |
| `transaction.submit` | ✓ | ✓ | R | — |
| `transaction.review` | — | ✓ | ✓ | — |
| `transaction.verify` | — | R | ✓ | — |
| `transaction.return` | — | R | ✓ | — |
| `transaction.reverse` | — | ✓ | ✓ | — |
| `summary.read` | ✓ | ✓ | ✓ | — |
| `summary.manage` | — | ✓ | R | — |
| `commitment.read` | ✓ | ✓ | ✓ | — |
| `commitment.create` | — | ✓ | R | — |
| `commitment.verify` | — | R | ✓ | — |
| `commitment.adjust` | — | ✓ | ✓ | — |
| `commitment.fulfill` | — | R | ✓ | — |
| `commitment.release` | — | R | ✓ | — |
| `import.create` | — | ✓ | R | — |
| `import.read` | — | ✓ | ✓ | — |
| `import.map` | — | ✓ | R | — |
| `import.validate` | — | ✓ | R | — |
| `import.confirm` | — | R | ✓ | — |
| `import.commit` | — | R | ✓ | — |
| `reconciliation.run` | — | ✓ | R | — |
| `reconciliation.exception.approve` | — | R | ✓ | — |
| `document.upload` | ✓ | ✓ | R | — |
| `document.read` | scope | scope | scope | — |
| `document.download` | scope | scope | scope | — |
| `report.read` | ✓ | ✓ | ✓ | — |
| `report.export` | ✓ | ✓ | ✓ | — |
| `fiscal_year.activate` | — | R | ✓ | — |
| `fiscal_year.close` | — | R | ✓ | — |
| `fiscal_year.lock` | — | R | ✓ | — |
| `fiscal_year.reopen` | — | R | ✓ | — |
| `correction.request` | ✓ | ✓ | R | — |
| `correction.authorize` | — | R | ✓ | — |
| `correction.apply` | — | R | ✓ | — |
| `audit.financial.read` | R | R | ✓ | — |
| `audit.technical.read` | — | — | R | ✓ |
| `admin.identity.manage` | — | — | — | ✓ |
| `admin.permission.manage` | — | — | R | ✓ |
| `system.configuration.manage` | — | — | R | ✓ |
| `break_glass.request` | — | — | — | ✓ |
| `break_glass.review` | — | — | ✓ | ✓* |

`scope` berarti hanya entity yang secara policy boleh dilihat oleh actor.
`✓*` berarti record returned/rejected yang belum diverifikasi atau emergency
review dengan case dan expiry. Matrix ini adalah baseline pilot dari `D-0128`,
bukan penunjukan personel production.

## 2. Server-side authorization algorithm

```text
authorize(actor, permission, resource, command):
  require active session
  require role -> permission grant
  require actor scope allows resource
  require resource fiscal-year state allows command
  require command status transition is valid
  require separation-of-duties policy passes
  require break-glass context if technical/security exception
  append security/audit event for sensitive command
  allow
```

Permission cache harus memiliki invalidation ketika role, grant, user status, atau
session berubah. Cache miss tidak boleh berubah menjadi allow.

## 3. Separation of duties

Minimum controls:

1. actor yang membuat atau mengubah record tidak dapat memverifikasi record yang
   sama;
2. actor yang mengunggah/import source tidak dapat menyetujui commit authoritative
   batch yang sama;
3. actor yang mengelola permission tidak dapat memakai permission baru itu untuk
   menyetujui transaksi/commitment sendiri;
4. requester correction tidak dapat authorize/apply correction target yang sama;
5. lock/reopen/correction selalu memerlukan Supervisor permission, reason, dan
   audit;
6. System Administrator hanya melihat technical/security metadata, bukan nominal,
   dokumen privat, atau payload Finance dalam akses rutin.

Jika pilot terpaksa memakai orang yang sama, exception harus memiliki scope,
alasan, reviewer, expiry/review date, dan audit event. Exception tidak menjadi
default role permission.

## 4. Object and field-level scope

Server serializer harus menyaring:

- Staff hanya melihat financial record yang diizinkan oleh visibility policy dan
  submission miliknya untuk detail sensitif;
- Finance Admin melihat domain finance sesuai operational scope;
- Supervisor melihat data yang diperlukan untuk review, lock, correction, dan
  audit;
- System Administrator menerima status teknis, health, session, configuration,
  dan security metadata; nominal/document content memerlukan break-glass yang
  ter-audit.

Tidak boleh ada endpoint "admin all records" yang melewati serializer scope.
