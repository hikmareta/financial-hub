# State Transitions

Semua transition berikut dilakukan oleh application service yang terautorisasi,
dicatat sebagai event immutable, dan ditolak jika transition tidak ada di tabel.
Frontend tidak boleh menentukan transition yang sah.

## 1. Fiscal year

```text
DRAFT ──activate──> ACTIVE ──begin_close──> CLOSING ──lock──> LOCKED
  ▲                   │                         │                │
  └────reopen─────────┘                         └──reopen─────────┘
                                                   (to CLOSING)
```

| From | To | Actor | Conditions |
| --- | --- | --- | --- |
| `DRAFT` | `ACTIVE` | Supervisor | calendar valid, dimension policy ready |
| `ACTIVE` | `CLOSING` | Supervisor | reason, close checklist, audit |
| `CLOSING` | `ACTIVE` | Supervisor | reason, no final lock |
| `CLOSING` | `LOCKED` | Supervisor | close checks pass, audit |
| `LOCKED` | `CLOSING` | Supervisor | explicit reopen reason, audit, correction/controlled work |

Tidak ada automatic carry-forward. Setelah correction selesai, service wajib
menjalankan relock atau membuat task relock yang tidak dapat dianggap selesai
tanpa audit event. `LOCKED` tetap dapat dibaca, dicari, difilter, dan diekspor.

## 2. Transaction realization

```text
DRAFT → SUBMITTED → UNDER_REVIEW → VERIFIED
  │          │             │
  └──────────┴─────────────┴──> NEEDS_CORRECTION → SUBMITTED
                                      │
                                      └──────────> REJECTED

DRAFT/SUBMITTED/UNDER_REVIEW/NEEDS_CORRECTION/REJECTED
  └──────────────────────────────────────────────────────> CANCELLED
VERIFIED ──create reversal──> VERIFIED reversal transaction
```

| Transition | Allowed actor | Required evidence |
| --- | --- | --- |
| create/edit draft | Staff/Finance Admin | own draft or permitted scope |
| submit | creator | all required template fields valid |
| start review | Finance Admin/Supervisor review queue | no self-verification |
| verify | Supervisor | verification method, actor, timestamp |
| needs correction/reject | Supervisor | reason |
| cancel | creator/Finance Admin per status policy | reason; no hard delete |
| reversal | Finance Admin/Supervisor per policy | link to original, reason |

Only `VERIFIED` realization and verified reversal affect verified realization.
Verification is not an approval to spend.

## 3. Commitment

```text
DRAFT ──verify/commit──> COMMITTED ──fulfill(partial)──> PARTIALLY_FULFILLED
  │                           │                              │
  ├──────────────> CANCELLED  ├────────> RELEASED            └──fulfill(full)──> FULFILLED
  └──────────────> ADJUSTED   └────────> ADJUSTED
```

Pilot semantic:

- `DRAFT` tidak masuk outstanding authoritative.
- `COMMITTED` masuk outstanding setelah verification.
- `PARTIALLY_FULFILLED` masih masuk outstanding sebesar effective dikurangi
  fulfillment/release/cancel.
- `FULFILLED`, `RELEASED`, dan `CANCELLED` tidak memiliki active outstanding.
- Adjustment, release, cancellation, dan fulfillment adalah event/record baru.
- Fulfillment wajib menunjuk transaction atau approved summary coverage.
- Realization tidak otomatis membuat atau menghapus commitment.

## 4. Import batch

```text
UPLOADED → VALIDATING → PREVIEW_READY
                         ├→ NEEDS_REVIEW → READY_TO_CONFIRM
                         └→ REJECTED
READY_TO_CONFIRM → PROCESSING → COMMITTED
                              ├→ PARTIALLY_COMMITTED
                              ├→ FAILED
                              └→ REJECTED
```

`PARTIALLY_COMMITTED` hanya boleh digunakan bila row-level result dan retry
idempotency tersedia. Batch tidak boleh berstatus `COMMITTED` jika ada blocker
yang tidak ditangani atau row target tidak diketahui.

## 5. Reconciliation

```text
CREATED → RUNNING → COMPLETED
                    ├→ HAS_EXCEPTIONS → REVIEWED → ACCEPTED/REJECTED
                    └→ MATCHED
```

Pilot exact-match membandingkan fiscal year, period, budget path, currency, dan
amount. Variance sekecil apa pun adalah exception yang memerlukan disposition
Supervisor; tidak ada tolerance tersembunyi.

## 6. Correction request

```text
REQUESTED → UNDER_REVIEW → AUTHORIZED → APPLYING → APPLIED → RELOCKED
    │            │             │
    ├────────────┴─────────────┴──> REJECTED
    └──────────────────────────────> CANCELLED
```

Correction wajib memiliki target record eksplisit, alasan, before snapshot,
proposed after snapshot, requester, authorizer, executor, scope, timestamp, dan
audit event. Requester tidak boleh menjadi authorizer sekaligus executor untuk
target yang sama. Correction bukan workflow persetujuan pengeluaran.

## 7. Document scan

```text
UPLOADED → QUARANTINED → SCANNING → CLEAN
                                  ├→ REJECTED
                                  └→ SCAN_ERROR
```

Hanya `CLEAN` yang dapat di-download. `QUARANTINED`, `SCANNING`, dan error tetap
memiliki metadata/audit tetapi tidak membuka file content.
