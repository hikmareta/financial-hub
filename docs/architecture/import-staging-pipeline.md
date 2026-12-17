# Import Staging Pipeline

## 1. Goals and target separation

Pipeline harus dapat dipreview, diulang, ditolak, dan diaudit tanpa mengubah
record authoritative sebelum confirmation/commit. Setiap row mempertahankan raw
payload, normalized payload, provenance, validation findings, fingerprint, dan
target result.

Ada dua target yang berbeda:

| Source | Target | Policy |
| --- | --- | --- |
| workbook report-level seperti `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` | `realization_summary` / reconciliation evidence | `analysis_only`; tidak ada transaction 2027 |
| template `FH-PILOT-TXN-2027-1` | transaction-level realization | staging → preview → Supervisor commit |

Tidak ada implicit target berdasarkan nama file, nama sheet, atau leaf row.

## 2. Pipeline

```text
Upload
  → File validation
  → Private raw storage + checksum
  → Sheet/header selection
  → Profile/template selection
  → Raw row capture
  → Normalization
  → Row classification
  → Validation
  → Fingerprint/duplicate detection
  → Preview and error review
  → Explicit target confirmation
  → Supervisor authorization
  → Idempotent processing
  → Row target result
  → Import summary and audit
```

## 3. Stage responsibilities

### 3.1 Upload and file validation

Validasi server:

- extension/MIME dan magic bytes;
- size limit configurable;
- filename normalized tanpa menjadi identity;
- checksum SHA-256;
- private object storage;
- malware scan/quarantine;
- parser version/profile ID;
- duplicate file check.

Raw file tidak dapat diakses melalui public path. Checksum dan metadata disimpan
di `data_sources`/`import_batches`; isi file hanya melalui storage adapter.

### 3.2 Sheet and header

Untuk source Fase 01:

- pilih worksheet berdasarkan nama `rencana pergeseran 17`, bukan index;
- baris 2, 3, 5 adalah header/metadata;
- simpan raw cell A–L dan raw XML type, khususnya `B`;
- formula dan cached value disimpan sebagai evidence.

Untuk transaction template, header canonical harus sama dengan:

```text
source_system,source_transaction_id,transaction_date,fiscal_year,
reporting_period,budget_path,currency,amount,description,document_number,
source_reference,function_attribute,document_metadata_reference
```

Mapping yang berbeda harus membuat profile version baru atau ditolak; tidak ada
silent remapping.

### 3.3 Normalization

- kode diperlakukan sebagai semantic string; leading zero dipertahankan;
- whitespace outer dipangkas, evidence raw tetap tersimpan;
- deskripsi mempertahankan raw value dan normalized comparison value;
- nominal menggunakan Decimal; blank menjadi `NULL`, bukan zero;
- date menjadi ISO date;
- formula flag/text/cached value menjadi provenance;
- period/date/fiscal year divalidasi terhadap calendar 2027;
- currency wajib `USD`, `IDR`, atau `BAM` untuk commit pilot.

### 3.4 Classification

Precedence source report:

1. header;
2. total/control;
3. section;
4. hierarchy;
5. account summary;
6. detail summary;
7. context;
8. orphan/unclassified → quarantine.

Row 378 dan 380 tetap quarantine. Inherited hierarchy path wajib menyimpan
`context_source_rows` dan `path_inherited=true`; row 380 tidak boleh silently
inherit key yang hilang.

### 3.5 Validation

Setiap finding menyimpan `row_number`, `field`, `code`, `severity`, `message`,
`raw_value`, `normalized_value`, dan parser/profile version.

| Severity | Effect |
| --- | --- |
| `error` | row tidak dapat menjadi target commit |
| `warning` | dapat staging; perlu review/coverage note |
| `info` | evidence/provenance |
| `quarantine` | source shape tidak aman; tidak ada target domain |

Blocker transaction pilot:

- source identity kosong;
- date di luar 2027;
- fiscal year selain 2027;
- period/date mismatch;
- currency di luar USD/IDR/BAM;
- amount blank atau tidak numeric;
- budget path invalid;
- document number dan source reference sama-sama kosong;
- duplicate business identity;
- summary/subtotal/row tanpa identity diarahkan ke transaction target;
- formula metadata/cached value hilang pada source report.

Blank `E` pada workbook summary menjadi warning/missing, bukan zero.

### 3.6 Duplicate detection

Urutan identity:

1. `source_system + source_transaction_id + fiscal_year`;
2. confirmed composite document identity;
3. canonical composite fingerprint;
4. source checksum + sheet + row sebagai snapshot evidence key.

Canonical fingerprint menggunakan JSON object dengan key tetap, UTF-8, token
eksplisit `NULL` dan `0`; tidak menggunakan delimiter polos. Snapshot row
fingerprint mencakup cell A–L dan formula metadata.

Action:

| Finding | Action |
| --- | --- |
| same file/profile successful | reject atau idempotent no-op + audit |
| same snapshot row within batch | reject second row |
| semantic same, period/source unknown | `duplicate_candidate`, review |
| same detail code only | bukan duplicate |
| source total equals leaf sum | control evidence, bukan transaction |

### 3.7 Preview and confirmation

Preview menampilkan:

- source file/checksum/profile;
- target `summary` atau `transaction`;
- rows total/valid/warning/error/quarantine/duplicate;
- sample normalized rows dan raw provenance;
- selected fiscal year, period, currency scope;
- exact blockers and affected rows;
- predicted domain target count;
- warning jika source analysis-only.

Preview tidak menulis domain authoritative. Finance Admin dapat menyiapkan
mapping/validation; Supervisor melakukan confirmation untuk commit pilot.

### 3.8 Commit

Commit service:

1. lock import batch;
2. verify idempotency key and authorization;
3. re-check fiscal-year state;
4. re-check row blockers, duplicate, and target type;
5. create domain row plus `import_row_target`;
6. append audit/provenance;
7. update row and batch status;
8. commit/rollback as one transaction or explicit idempotent chunk.

Verified records tidak pernah di-overwrite diam-diam. Perubahan source menjadi
new version/event atau exception.

## 4. Staging data contract

`import_rows` minimal memuat:

```text
id
batch_id
source_sheet_name
source_row_number
raw_payload
raw_cell_types
normalized_payload
source_row_type
snapshot_row_fingerprint
semantic_fingerprint
validation_status
coverage_status
findings
target_type
committed_at
```

`import_row_targets` memuat:

```text
import_row_id
target_type        # transaction | realization_summary | quarantine
target_id
result_status      # created | linked | skipped | blocked | duplicate | failed
result_reason
```

## 5. Analysis-only workbook rule

Workbook 2026:

- boleh diregister sebagai immutable source;
- boleh masuk raw/staging dan reconciliation evidence;
- boleh membuat summary coverage jika context pilot dan as-of tersedia dalam
  keputusan terpisah;
- tidak boleh diberi currency/fiscal year 2027 secara diam-diam;
- tidak boleh membuat transaction, commitment, opening balance, atau approved
  budget revision;
- tidak boleh dibuatkan fixture production dari row source.

## 6. Import audit events

Audit minimum:

- upload actor, filename metadata, checksum, parser/profile;
- sheet/header/mapping changes;
- validation run and result counts;
- duplicate decision;
- preview access;
- confirmation actor and reason;
- each row target result;
- retry/idempotency conflict;
- batch final status.
