# Calculation Specification

## 1. Calculation contract

Semua formula dihitung per kombinasi:

```text
(fiscal_year, budget_dimension, currency)
```

Report yang memilih beberapa currency harus mengeluarkan satu section/total per
currency. Tidak ada default currency, implicit conversion, atau grand total
lintas USD/IDR/BAM.

Nominal memakai Decimal/Numeric. `NULL` berarti missing/unknown dan tidak boleh
ditampilkan sebagai `0` kecuali policy report menyatakan count/coverage secara
terpisah.

## 2. Definitions

### Current Approved Pagu

```text
current_approved_pagu =
  initial_pagu
  + SUM(approved, valid budget_revision.delta)
```

Exclude:

- opening balance;
- reported budget dari workbook analysis-only;
- draft/rejected/unapproved revision;
- nominal summary realization;
- commitment.

### Verified Realization

Canonical transaction storage menyimpan signed amount. `REVERSAL` harus memiliki
relasi ke transaction asal.

```text
verified_realization =
  SUM(transaction.amount)
  WHERE status = VERIFIED
    AND transaction_kind IN (REALIZATION, REVERSAL)
```

Jika source policy menyimpan reversal sebagai magnitude positif, adapter normalizer
harus mengubahnya menjadi signed negative sebelum masuk calculation view. Satu
policy tidak boleh mencampur dua representasi.

### Effective Commitment

```text
effective_commitment =
  committed_initial_amount
  + SUM(valid commitment_amount_adjustment.delta)
```

Hanya commitment yang telah `COMMITTED`, `PARTIALLY_FULFILLED`, atau `FULFILLED`
yang boleh masuk perhitungan lifecycle; `DRAFT` tidak authoritative.

### Outstanding Commitment

```text
outstanding_commitment =
  effective_commitment
  - SUM(valid fulfillment.amount)
  - SUM(valid released.amount)
  - SUM(valid cancelled.amount)
```

`released`, `cancelled`, dan `fulfilled` direkam sebagai event/amount terpisah.
Outstanding tidak boleh negatif. Jika hasil negatif, query mengembalikan
`calculation_error` dan record ditahan untuk reconciliation, bukan di-clamp diam
diam menjadi zero.

### Indicative Remaining

```text
indicative_remaining =
  current_approved_pagu
  - verified_realization
  - active_outstanding_commitment
```

Ini adalah indikator monitoring, bukan persetujuan, otorisasi, atau batas belanja.
Opening balance tidak masuk formula ini kecuali policy future membuat report lain
yang eksplisit dan terpisah.

## 3. Summary realization

`realization_summaries` adalah report-level observation:

```text
reported_summary_realization =
  SUM(summary.reported_realization_amount)
  WHERE coverage_status IN (known, partial)
```

Summary tidak boleh dijumlahkan bersama `verified_realization` dalam satu label.
Dashboard menampilkan keduanya sebagai:

- `Verified transaction realization`;
- `Reported summary realization (coverage: partial/unknown/...)`.

Jika summary dan transaction meliputi scope yang sama, report harus menampilkan
peringatan overlap dan tidak menjumlahkan keduanya.

## 4. Quality and coverage

Setiap KPI membawa:

| Field | Arti |
| --- | --- |
| `amount` | Decimal result, atau null bila tidak computable |
| `currency_code` | currency result |
| `coverage_status` | `complete`, `partial`, atau `unknown` |
| `data_quality_status` | `valid`, `warning`, `exception`, atau `blocked` |
| `source_count` | jumlah source/record yang membentuk value |
| `as_of` | batas waktu report |
| `last_calculated_at` | waktu kalkulasi |

No-data state menampilkan `Belum tersedia`, bukan `0`. Zero yang benar-benar
tersimpan dapat ditampilkan `0`.

## 5. Worked examples

### Example A — single currency, verified transaction and commitment

Input pada dimension `P1/A1/001`, fiscal year 2027, USD:

| Data | Amount |
| --- | ---: |
| Initial pagu | `100,000.00` |
| Approved revision `+10,000.00` | `10,000.00` |
| Verified realization `REALIZATION` | `25,000.00` |
| Verified reversal | `-2,000.00` |
| Commitment initial | `30,000.00` |
| Commitment adjustment | `+5,000.00` |
| Fulfillment linked to verified transaction | `12,000.00` |
| Released amount | `3,000.00` |

Expected:

```text
current_approved_pagu = 100,000 + 10,000 = 110,000 USD
verified_realization = 25,000 - 2,000 = 23,000 USD
effective_commitment = 30,000 + 5,000 = 35,000 USD
outstanding_commitment = 35,000 - 12,000 - 3,000 = 20,000 USD
indicative_remaining = 110,000 - 23,000 - 20,000 = 67,000 USD
```

`67,000 USD` tidak boleh ditampilkan sebagai approval to spend.

### Example B — multi-currency isolation

Input pada path yang sama:

| Currency | Pagu | Verified realization |
| --- | ---: | ---: |
| USD | `100.00` | `20.00` |
| IDR | `100.00` | `20.00` |

Expected:

```text
USD remaining view = 80.00 USD
IDR remaining view = 80.00 IDR
grand total = tidak tersedia / dua currency sections
```

Query yang menghasilkan `200.00` pagu tanpa currency partition adalah invalid.

### Example C — opening balance separation

Input:

| Data | Amount |
| --- | ---: |
| Initial pagu 2027 | `50,000.00 USD` |
| Opening balance record | `4,000.00 USD` |
| Verified realization | `5,000.00 USD` |

Expected:

```text
current_approved_pagu = 50,000.00 USD
opening_balance = 4,000.00 USD (separate card/line)
indicative_remaining = 45,000.00 USD
```

Opening balance tidak otomatis menjadi pagu 2027.

### Example D — summary versus transaction

Input:

- report summary `reported_realization_amount = 80,000`, coverage `partial`;
- verified transaction realization `20,000`;
- source yang sama atau overlap belum dapat dibuktikan.

Expected:

```text
verified transaction realization = 20,000
reported summary realization = 80,000 (partial)
combined realization = tidak dihitung
quality warning = "basis/coverage overlap belum dapat dibuktikan"
```

## 6. Parent/child behavior

Parent explorer menampilkan pilihan mode:

- `leaf-only`: hanya leaf dimensions;
- `roll-up`: aggregate child leaves sekali;
- `source-reported`: angka summary report dari source, tidak dicampur leaf.

Subtotal source dan leaf target tidak boleh dijumlahkan bersamaan. Jika parent
memiliki amount sendiri dan child amount, report harus menandai basisnya dan tidak
melakukan double count.

## 7. Calculation failure behavior

| Kondisi | Output |
| --- | --- |
| currency missing | blocked; no aggregate |
| amount `NULL` pada field required | blocked/partial sesuai source policy |
| outstanding negatif | exception; no silent clamp |
| revision belum approved | excluded with quality note |
| fiscal year locked | read-only calculation tetap tersedia |
| cross-currency request tanpa conversion record | `CROSS_CURRENCY_AGGREGATION` |
| summary overlap transaction | separate values + overlap warning |
