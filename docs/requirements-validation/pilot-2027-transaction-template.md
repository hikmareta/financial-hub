# Pilot 2027 — Transaction Import Template Contract

Status: **Pilot baseline adopted — no production data included**

| Field | Nilai |
| --- | --- |
| Template ID | `FH-PILOT-TXN-2027-1` |
| Scope | Transaction-level realization import untuk pilot tahun 2027 |
| Source grain | Satu baris = satu transaction line dari source transaction-level |
| Supported fiscal year | `2027` |
| Supported currency | `USD`, `IDR`, `BAM` |
| Encoding | UTF-8 |
| Amount type | Decimal/Numeric; bukan floating-point |
| Approval | D-0126 dan D-0128 |

Template ini berbeda dari workbook `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx`. Workbook tersebut adalah summary report analysis-only dan tidak dapat diunggah menggunakan kontrak transaction ini.

## 1. Header contract

Urutan header canonical:

```text
source_system,source_transaction_id,transaction_date,fiscal_year,reporting_period,budget_path,currency,amount,description,document_number,source_reference,function_attribute,document_metadata_reference
```

| Kolom | Tipe | Required | Aturan |
| --- | --- | --- | --- |
| `source_system` | String | Ya | Identifier sistem sumber; tidak boleh kosong |
| `source_transaction_id` | String | Ya | Stabil dalam source system; menjadi business identity bersama source system |
| `transaction_date` | ISO date | Ya | `YYYY-MM-DD`; harus berada dalam fiscal year 2027 |
| `fiscal_year` | Integer | Ya | Harus `2027` |
| `reporting_period` | Enum | Ya | Salah satu `Q1`, `Q2`, `Q3`, `Q4`, `H1`, `H2`, `FY` |
| `budget_path` | String | Ya | Hierarchical path; divalidasi terhadap configurable code list |
| `currency` | Enum | Ya | Hanya `USD`, `IDR`, atau `BAM` |
| `amount` | Decimal | Ya | Signed decimal sesuai aturan realization/reversal; zero valid bila source mengizinkan |
| `description` | String | Ya | Deskripsi transaction line; bukan identifier |
| `document_number` | String | One-of | Salah satu `document_number` atau `source_reference` wajib ada |
| `source_reference` | String | One-of | Salah satu `source_reference` atau `document_number` wajib ada |
| `function_attribute` | String | Tidak | Atribut pelaporan; tidak memiliki pagu sendiri |
| `document_metadata_reference` | String | Tidak | Metadata/private-document reference; bukan file content publik |

## 2. Period validation

| Period | Date range 2027 |
| --- | --- |
| `Q1` | 2027-01-01 sampai 2027-03-31 |
| `Q2` | 2027-04-01 sampai 2027-06-30 |
| `Q3` | 2027-07-01 sampai 2027-09-30 |
| `Q4` | 2027-10-01 sampai 2027-12-31 |
| `H1` | 2027-01-01 sampai 2027-06-30 |
| `H2` | 2027-07-01 sampai 2027-12-31 |
| `FY` | 2027-01-01 sampai 2027-12-31 |

`reporting_period` adalah reporting view, bukan transaction baru. Sistem dapat menampilkan transaction yang sama dalam Q, H, dan FY tanpa menganggapnya duplicate.

## 3. Currency validation

- Currency disimpan pada setiap amount; tidak ada default currency.
- `USD`, `IDR`, dan `BAM` diperlakukan sebagai currency berbeda.
- Nominal lintas currency tidak dijumlahkan.
- Automatic conversion tidak aktif.
- Jika conversion report diperlukan, rate, rate date, rate source, rounding, dan base currency harus tersedia dalam record conversion terpisah.

## 4. Import acceptance rules

1. File masuk ke staging dan preview terlebih dahulu.
2. Duplicate key minimum adalah `source_system + source_transaction_id`; perubahan line/path/amount harus menghasilkan exception atau version event, bukan silent overwrite.
3. `fiscal_year` selain `2027` ditolak untuk template ini.
4. Currency selain `USD`, `IDR`, dan `BAM` ditolak.
5. `transaction_date` di luar 2027 ditolak.
6. Period/date mismatch menjadi row-level error.
7. Blank amount berbeda dari zero dan menjadi row-level error.
8. Missing `document_number` dan `source_reference` menjadi row-level error.
9. Invalid `budget_path` menjadi row-level error.
10. Summary rows, subtotal rows, dan rows tanpa transaction identity tidak boleh di-commit sebagai transaction.
11. Finance Admin dapat menyiapkan import; Supervisor menyetujui commit authoritative sesuai `D-0128`.
12. Setiap commit menghasilkan import batch, row result, audit event, dan source provenance.

## 5. Non-production header example

File contoh untuk pengembangan hanya boleh menggunakan header contract di atas dan fixture sintetis yang ditandai non-production. Tidak ada nilai dari workbook 2026 yang boleh disalin ke fixture production.
