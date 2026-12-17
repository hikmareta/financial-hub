# UX Wireframes dan Interaction Contract

## 1. UX principles

1. Financial grain selalu terlihat: `Pagu`, `Verified realization`,
   `Summary realization`, `Active commitment`, `Opening balance`, dan
   `Indicative remaining` tidak digabung dalam satu angka ambigu.
2. Currency wajib terlihat pada setiap nominal. Filter multi-currency menghasilkan
   section terpisah, bukan grand total palsu.
3. Badge `Verified`, `Summary / partial`, `Draft`, `Locked`, `Warning`, dan
   `Blocked` memakai label teks, bukan warna saja.
4. Setiap data memiliki source/coverage/as-of dan link ke detail.
5. `Indicative remaining` selalu diberi keterangan bahwa ia bukan approval to spend.
6. SysAdmin tidak melihat financial payload pada navigation default.
7. Semua halaman utama memiliki loading, empty, error, dan denied state.
8. Form memvalidasi field di client untuk feedback, tetapi server tetap menjadi
   authority.

## 2. Application shell

```text
┌──────────────────────────────────────────────────────────────────────┐
│ Finance Hub | FY 2027 ▾ | Currency ▾ | Search | Notifications | User │
├───────────────┬───────────────────────────────────────────────────────┤
│ Dashboard     │                                                       │
│ Budget        │                  Page title + breadcrumbs              │
│ Transactions  │                                                       │
│ Summaries     │                  Page content                         │
│ Commitments   │                                                       │
│ Import Center │                                                       │
│ Reconciliation│                                                       │
│ Documents     │                                                       │
│ Reports       │                                                       │
│ Audit         │                                                       │
│ Admin*        │                                                       │
└───────────────┴───────────────────────────────────────────────────────┘
* hanya jika permission tersedia
```

Global filter:

- fiscal year (default 2027 untuk pilot);
- reporting period;
- currency (single currency default; `All` hanya dengan separated cards);
- budget path/dimension;
- data basis (`verified transaction`, `summary`, `commitment`);
- as-of date.

## 3. Dashboard wireframe

```text
┌─ Dashboard / FY 2027 / USD ──────────────────────────────────────────┐
│ Data as of: 31 Mar 2027 | Last calculated: ... | Quality: Partial     │
├─────────────┬──────────────┬───────────────┬─────────────────────────┤
│ Approved    │ Verified     │ Active        │ Indicative              │
│ Pagu        │ Realization  │ Commitment    │ Remaining               │
│ $ —         │ $ —          │ $ —           │ $ —                     │
│ View source │ View detail  │ View detail   │ Not approval to spend   │
├─────────────┴──────────────┴───────────────┴─────────────────────────┤
│ Coverage / quality banner                                             │
│ [Summary partial] [Missing amount] [Quarantine] [Reconciliation]       │
├───────────────────────────────────────────────────────────────────────┤
│ Budget utilization by path (leaf-only | roll-up | source-reported)    │
├───────────────────────────────────────────────────────────────────────┤
│ Recent verification | Pending import | Commitment exceptions           │
└───────────────────────────────────────────────────────────────────────┘
```

Dashboard tidak menampilkan data kosong sebagai nol. KPI card menampilkan `—`,
`Belum tersedia`, atau `Blocked` sesuai quality state.

## 4. Budget explorer and detail

### Explorer

```text
Budget Explorer
[FY] [Currency] [Path search] [Roll-up mode] [Quality] [Export]

Path                         Pagu       Realisasi    Commitment  Remaining
Program / Component / ...    USD —      USD —        USD —       USD —
  └─ Account / Detail        USD —      USD —        USD —       USD —

[Pagu] [Verified] [Summary] [Commitment] [Opening balance] [Sources]
```

Row expansion melakukan lazy query ke child path. Parent roll-up menampilkan
basis dan source count. Link function hanya menjadi filter/reporting attribute,
bukan kolom owner pagu.

### Detail

```text
Budget Dimension: <canonical path> | FY 2027 | USD
[Overview] [Budget history] [Transactions] [Summary] [Commitments] [Documents]

Approved pagu ─ Initial + revisions (expand)
Opening balance ─ separate
Verified realization ─ transaction links
Summary realization ─ coverage/as-of/source
Active commitment ─ effective/fulfilled/released
Quality and provenance timeline
```

## 5. Transaction explorer, detail, and form

### Explorer

```text
Transactions
[FY] [Period] [Currency] [Status] [Budget path] [Source] [Search]

ID/source ID | Date | Path | Currency | Amount | Status | Verification | Source
...
```

Kolom `Status` tidak diganti dengan label approval pengeluaran. Filter `Verified`
secara eksplisit berarti transaksi masuk calculation view.

### Manual form

```text
New realization
Source system*                 [                         ]
Source transaction ID*         [                         ]
Transaction date*              [ YYYY-MM-DD              ]
Fiscal year*                   [2027                      ]
Reporting period*              [Q1 ▾]
Budget dimension*              [path search ▾]
Currency*                      [USD ▾]
Amount*                        [Decimal                  ]
Description*                  [                         ]
Document number / reference*   [one-of                   ]
Function attribute             [optional reporting field ]
Evidence metadata             [optional/reference       ]

[Save draft] [Submit]
```

Form menampilkan warning bahwa entry/verifikasi bukan workflow persetujuan
pengeluaran. Locked year membuat form read-only/denied dan server tetap menolak
request manual.

## 6. Summary explorer and detail

Summary UI harus selalu memiliki banner:

```text
REPORT-LEVEL SUMMARY
Coverage: Partial | As of: unknown/required | Source: <file/checksum>
This is not an individual transaction and is not a commitment.
```

Kolom missing amount menampilkan `Missing`, bukan `0`. Formula evidence, inherited
path, orphan/quarantine, dan source row number dapat dibuka dalam provenance
drawer.

## 7. Commitment detail

```text
Commitment <ID> | USD | <dimension> | Status: PARTIALLY_FULFILLED

Effective commitment      $35,000
Fulfilled                -$12,000  [linked transaction]
Released                  -$3,000  [event]
Outstanding               $20,000

[Timeline] [Adjustments] [Fulfillments] [Documents] [Audit]
[Add fulfillment] [Release] [Request correction]
```

UI menolak fulfillment di atas outstanding dan menampilkan target link sebelum
submit. Commitment tidak digenerate dari pagu/remaining.

## 8. Import Center

```text
Import Center
1 Upload → 2 Map → 3 Validate → 4 Preview → 5 Confirm → 6 Result

Batch: <checksum> | Profile: FH-PILOT-TXN-2027-1
Target: [Transaction ▾]  Source disposition: [pilot_import_candidate]

Rows  Total | Valid | Warning | Error | Quarantine | Duplicate candidate
---------------------------------------------------------------------------
Row | Raw | Normalized | Findings | Target | Action

[Download validation report] [Review errors] [Confirm/Commit]
```

Finance Admin dapat menyiapkan staging; tombol confirm/commit hanya muncul
berdasarkan permission, tetapi server tetap memvalidasi Supervisor authority.
Analysis-only workbook menampilkan target summary/evidence dan pesan bahwa
transaction commit tidak tersedia.

## 9. Reconciliation and report

Reconciliation screen menampilkan source total, target total, variance, match
basis, currency, coverage, exception rows, reviewer, dan disposition. Variance
sekecil apa pun bukan disembunyikan oleh rounding.

Report screen menampilkan:

- title;
- filter dan as-of;
- source/coverage;
- currency section;
- quality state;
- totals per grain;
- export action dan audit notice.

## 10. Fiscal year lock and correction

```text
Fiscal year 2027: LOCKED
Read-only browsing/search/export tetap tersedia.

[Request correction]
Target record* [explicit lookup]
Reason*        [required]
Before         [read-only]
Proposed after [form]
Evidence       [private document/reference]

Requester → Supervisor authorize → executor apply → relock
```

Tidak ada tombol edit biasa pada locked page. Correction page menampilkan
requester/authorizer/executor dan audit timeline.

## 11. Loading, empty, error, denied contract

| Page/area | Loading | Empty | Error | Denied |
| --- | --- | --- | --- | --- |
| Dashboard | skeleton cards + filter shell | `Belum ada data terverifikasi` | retry + request ID | no financial payload, permission guidance |
| Budget explorer | row skeleton | `Belum ada dimension/pagu` | filter-preserving retry | denied page |
| Transaction explorer | table skeleton | `Belum ada transaksi` | retry + export incident | no rows/detail |
| Transaction form | disabled submit + config load | n/a | field/server errors | redirect denied |
| Summary | source/coverage skeleton | `Belum ada summary coverage` | source error | denied |
| Commitment | cards/timeline skeleton | `Belum ada commitment` | retry + calculation warning | denied |
| Import | step skeleton | `Belum ada batch` | batch error + row report | denied |
| Reconciliation | run skeleton | `Belum ada run` | retry + run ID | denied |
| Documents | metadata skeleton | `Belum ada dokumen` | scan/storage error | no document metadata |
| Reports/export | preview skeleton | `Tidak ada record sesuai filter` | export failure logged | denied |
| Audit | timeline skeleton | `Belum ada event pada scope` | retry | SysAdmin sees technical metadata only |

## 12. Accessibility and interaction requirements

- keyboard navigable menus, tables, dialogs, and form;
- visible focus state and semantic headings;
- errors associated with fields and summarized at top;
- status conveyed by text/icon plus color;
- tables usable at mobile width through horizontal scroll/card fallback;
- decimal and currency formatting uses locale configured by application, while
  stored value remains canonical Decimal;
- confirmation dialogs state exact target, amount, currency, and irreversible/
  append-only effect;
- no sensitive amount appears in browser console, URL query, or analytics event.
