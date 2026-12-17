# Fase 01 — Import Mapping Profile

Status: **Pilot mapping baseline — belum menjadi kontrak import organisasi production**

| Field | Nilai |
| --- | --- |
| Profile ID | `FH-REQ-01-MAP-0.5` |
| Profile version | `0.5-pilot` |
| Source scope | Workbook `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx`, worksheet `rencana pergeseran 17` |

## 1. Tujuan dan batas

Profile ini memetakan workbook `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` ke staging non-produksi. Ia tidak menyetujui format CSV/XLSX final, tidak menetapkan source of truth, dan tidak mengubah workbook.

Target mapping yang aman untuk sumber ini adalah **summary realization snapshot** dengan coverage dan evidence file. Sumber tidak boleh diproses sebagai transaction-level import tanpa export lain yang memuat identifier, tanggal, nomor dokumen, dan source reference.

Baseline pilot yang sekarang berlaku:

- fiscal year: kalender 2027;
- reporting period: `Q1`, `Q2`, `Q3`, `Q4`, `H1`, `H2`, dan `FY`;
- currency yang valid: `USD`, `IDR`, dan `BAM`;
- automatic currency conversion dan agregasi lintas currency tidak dilakukan;
- workbook bernama `...2026...` tetap analysis-only dan tidak boleh direlabel menjadi fiscal year 2027.

Kontrak transaction-level tersedia di [Pilot 2027 Transaction Template](./pilot-2027-transaction-template.md). Profile ini tetap memetakan workbook 2026 sebagai summary-only.

## 2. Aturan pembacaan workbook

1. Baca worksheet berdasarkan nama `rencana pergeseran 17`; jangan bergantung pada index sheet.
2. Baris 2, 3, dan 5 adalah metadata/header laporan, bukan data.
3. Pertahankan seluruh nilai kode sebagai semantic string, termasuk leading zero (`001`, `051`, dan seterusnya); kolom `B` memiliki XML numeric dan shared-string cells sehingga raw XML type tidak boleh menjadi semantic type.
4. Simpan `source_row_number`, `source_sheet_name`, file SHA-256, dan versi parser pada setiap staged row.
5. Simpan formula presence dan cached value sebagai metadata evidence. Cached formula value tidak boleh dianggap sebagai transaksi terpisah.
6. Kenali baris subtotal/total dan exclude dari record finansial. Nilai subtotal hanya dipakai untuk kontrol rekonsiliasi.
7. Blank berbeda dari numeric zero. Parser tidak boleh melakukan coercion blank menjadi zero.
8. Nominal harus masuk ke tipe decimal/numeric pada sistem; jangan memakai floating-point binary.
9. Untuk pilot 2027, currency, fiscal year, dan reporting period wajib diisi. Workbook 2026 yang tidak memiliki field tersebut tetap berstatus `analysis_only`; template pilot baru dapat berstatus `needs_validation` dan lanjut ke commit setelah seluruh blocker tertutup.
10. Proses baris dari atas ke bawah dengan context hierarchy yang eksplisit; kode/label pada baris detail yang kosong harus mewarisi path ancestor yang terdeteksi, bukan dianggap sebagai `null` tanpa pemeriksaan.

## 3. Mapping ke summary staging

| Field staging | Source | Transformasi | Required | Status |
| --- | --- | --- | --- | --- |
| `source_file_name` | File metadata | Nama file asli | Ya | Safe |
| `source_file_sha256` | File metadata | SHA-256 bytes file | Ya | Safe |
| `source_sheet_name` | Worksheet | Nama worksheet | Ya | Safe |
| `source_row_number` | Row index | Nomor baris Excel | Ya | Safe evidence; bukan business key |
| `parser_version` | Import profile | Konstan `FH-REQ-01-MAP-0.5` untuk profile ini | Ya | Safe provenance |
| `raw_cell_types` | Cell XML | Simpan raw type untuk populated cells, khususnya `B` numeric/shared-string | Ya | Provenance; bukan semantic type |
| `source_disposition` | Source decision | `analysis_only` untuk workbook 2026; `pilot_import_candidate` untuk template 2027 | Ya | Mencegah source lama direlabel menjadi 2027 |
| `source_row_type` | Pola `A/B/C` dan posisi baris | `hierarchy`, `account_summary`, `detail_summary`, `context`, `section`, `total`, `orphan`, `unclassified`, atau `header` | Ya | Proposed/configurable |
| `budget_path_raw` | Current inherited `A/B` hierarchy context | Simpan raw ancestor path dan raw row values; forward-fill hanya dalam source snapshot dan tandai hasil turunan | Conditional | Pilot rule `D-0125`; jangan hanya membaca `A` pada row saat ini |
| `budget_code_raw` | `A`/`B` | Decode sebagai teks semantic; pertahankan lexical value dan leading zero | Conditional | Validasi melalui configurable code list pilot `D-0125` |
| `account_code_raw` | `B` | Isi bila pola enam digit setelah semantic-string normalization | Conditional | Mapping kandidat |
| `detail_code_raw` | `B` | Isi bila pola tiga digit setelah semantic-string normalization | Conditional | Mapping kandidat; bukan transaction ID |
| `description_raw` | `C` atau label `B` | Trim outer whitespace; jangan menghapus isi | Optional | Safe descriptive field |
| `reported_budget_amount` | `D` | Decimal integer; blank tetap null | Conditional | Pagu report-level, bukan approved budget otomatis |
| `reported_realization_amount` | `E` | Decimal integer; blank tetap null | Conditional | Summary realization report-level |
| `reported_remaining_amount` | `F` | Decimal integer; blank tetap null | Conditional | Reported/derived evidence; bukan commitment |
| `source_formula_flags` | Cell XML | Catat kolom yang memiliki formula | Ya | Evidence |
| `source_formula_text` | Cell XML | Simpan formula text dan shared-formula attributes; `null` bila cell bukan formula | Conditional required for formula cells | Provenance/fingerprint; tidak dieksekusi ulang sebagai business rule |
| `currency` | Pilot import context | Enum `USD`, `IDR`, atau `BAM`; workbook 2026 tidak memiliki nilai dan tetap `analysis_only` | Ya untuk pilot commit | Satu nominal tidak boleh memiliki lebih dari satu currency |
| `fiscal_year` | Pilot import context | Nilai pilot `2027`; filename hint tidak digunakan sebagai authority | Ya untuk pilot commit | Workbook 2026 tidak boleh dipindah periode secara diam-diam |
| `reporting_period` | Pilot calendar | Enum `Q1`, `Q2`, `Q3`, `Q4`, `H1`, `H2`, atau `FY` | Ya | Derived/validated dari date atau snapshot scope |
| `period_start_date` | Pilot calendar | Derived dari reporting period dan fiscal year 2027 | Ya untuk summary | Tidak boleh overlap secara ambigu |
| `period_end_date` | Pilot calendar | Derived dari reporting period dan fiscal year 2027 | Ya untuk summary | Menjadi report as-of default |
| `report_as_of_date` | Pilot calendar/source snapshot | `period_end_date` untuk report pilot; current workbook tidak memiliki as-of dan tidak dapat commit | Ya untuk summary commit | Blocker bila tidak tersedia |
| `transaction_id` | System/source | System ID untuk domain record; bukan pengganti source identity | Ya untuk transaction target | Tidak dibuat dari summary row |
| `source_transaction_id` | Transaction source | ID stabil dari source transaction-level | Ya untuk transaction import | Idempotency/business identity |
| `summary_snapshot_id` | Summary source | ID snapshot untuk report-level source | Ya untuk summary | Menggantikan transaction ID pada summary |
| `transaction_date` | Transaction source | ISO date, wajib untuk transaction-level import | Ya untuk transaction | Menentukan period view |
| `document_number` | Transaction source | String; wajib salah satu dengan `source_reference` | Conditional one-of | Metadata, bukan upload asli |
| `source_reference` | Transaction source | String; wajib salah satu dengan `document_number` | Conditional one-of | Metadata, bukan upload asli |
| `coverage_status` | Validation result | `unknown`/`partial` sampai source owner confirms | Ya | Safe default |
| `validation_status` | Validation result | `needs_validation` | Ya | Safe default |

### Pilot calendar

| Reporting period | Start | End |
| --- | --- | --- |
| `Q1` | 2027-01-01 | 2027-03-31 |
| `Q2` | 2027-04-01 | 2027-06-30 |
| `Q3` | 2027-07-01 | 2027-09-30 |
| `Q4` | 2027-10-01 | 2027-12-31 |
| `H1` | 2027-01-01 | 2027-06-30 |
| `H2` | 2027-07-01 | 2027-12-31 |
| `FY` | 2027-01-01 | 2027-12-31 |

`Q`, `H`, dan `FY` adalah reporting views atas periode yang sama, bukan transaksi tambahan. Satu transaction source ID dapat terlihat pada Q1, H1, dan FY tanpa dianggap duplicate jika lineage dan report snapshot berbeda.

### Pilot currency rule

`USD`, `IDR`, dan `BAM` adalah currency code yang valid. Setiap amount disimpan bersama currency-nya, dan report tidak menjumlahkan nominal lintas currency. Conversion hanya dapat dilakukan pada report terpisah jika rate, rate date, source, dan rounding dicatat eksplisit; automatic conversion tidak aktif pada pilot.

## 4. Row classification rule

Rule berikut adalah aturan parser untuk staging, bukan definisi resmi struktur anggaran:

Evaluasi dilakukan dengan urutan precedence berikut agar satu row tidak mendapat dua klasifikasi:

| Kondisi | `source_row_type` | Jumlah pada workbook |
| --- | --- | ---: |
| Baris 2, 3, atau 5; atau label header yang cocok setelah normalisasi | `header` | 3 |
| Label `TOTAL...`, atau row kontrol tanpa dimension key dengan `D/E/F` dan formula | `total` | 5 |
| Hanya label section pada `A` tanpa nominal | `section` | 3 |
| `A` dan `B` berisi hierarchy/RO/program serta nominal tersedia | `hierarchy` | 86 |
| `B` cocok `^\d{6}$`, `C` tersedia, nominal tersedia | `account_summary` | 104 |
| `B` cocok `^\d{3}$`, `C` diawali `-`, `D` tersedia | `detail_summary` | 209 |
| Hanya `C`, atau `A/B` context tanpa nominal | `context` | 5 |
| Ada nominal tetapi tidak memiliki key/shape yang valid | `orphan`/`unclassified` dan masuk quarantine | 2 |

Klasifikasi tidak boleh menyimpulkan bahwa `detail_summary` adalah transaksi. Ia hanya menunjukkan level terendah yang terlihat pada laporan.

## 5. Hierarchy context construction

`budget_path_raw` harus dibangun sebagai provenance path, bukan sebagai tebakan master data:

1. Simpan raw cell `A` sampai `L` sebelum transformasi.
2. Iterasi row secara berurutan dan simpan stack ancestor terakhir yang memiliki key/label.
3. Saat row hierarchy atau section baru muncul, update stack dan catat `context_source_rows`.
4. Saat `A`/key kosong pada account/detail row, inherit ancestor context yang masih aktif dan tandai `path_inherited=true`.
5. Jangan infer arti level hanya dari panjang kode; pola tiga/enam digit tetap disimpan sebagai candidate type.
6. Saat section boundary, orphan row, atau kode tidak dikenali ditemukan, reset/hold context sesuai aturan parser dan keluarkan warning; jangan silently attach row ke ancestor yang salah.
7. Untuk row 380, jangan inherit `B` secara diam-diam karena `C/D/F` tersedia tetapi key detail hilang; quarantine row dan minta review.

Hasil inherited path adalah metadata transformasi untuk staging. Ia bukan keputusan bahwa hierarchy tersebut adalah budget dimension resmi.

## 6. Validation findings dan severity

Setiap finding harus menyimpan row/run provenance dan severity. `needs_validation` boleh masuk staging rehearsal, tetapi tidak boleh berubah menjadi `ready_to_commit` selama blocker belum ditutup.

### Quarantine

- worksheet/header tidak ditemukan;
- row type tidak dapat diklasifikasikan;
- orphan row atau detail-like row kehilangan budget/account/detail key;
- row total/subtotal akan masuk ke transaction target;
- duplicate file atau duplicate source row fingerprint yang sudah terbukti.

### Blocking untuk commit, tetapi boleh tetap berada di staging

- kode berubah tipe atau leading zero hilang;
- nominal bukan numeric atau melebihi precision yang diizinkan;
- `D`, `E`, dan `F` tidak memenuhi `D - E = F` jika ketiganya tersedia;
- currency, fiscal year resmi, atau report as-of tidak tersedia;
- formula-backed nominal tidak memiliki cached value;
- formula metadata tidak dapat dipertahankan untuk source evidence/fingerprint;
- import mencoba commit tanpa source-of-truth decision.

### Warning/evidence review

- `E` blank, bukan zero;
- formula terdeteksi pada field nominal;
- inherited hierarchy path digunakan (`path_inherited=true`);
- raw cell type kolom kode berbeda antara shared-string dan numeric.

Formula presence sendiri bukan error pada workbook ini karena memang merupakan bagian dari report source. Formula hanya menjadi blocker bila provenance/cached value tidak dapat disimpan atau hasilnya gagal divalidasi.

## 7. Acceptance boundary

Profile ini dapat diterima untuk **profiling dan staging rehearsal**. Workbook 2026 tetap tidak dapat di-commit sebagai transaction 2027; template pilot `FH-PILOT-TXN-2027-1` dapat digunakan setelah validation blocker tertutup sesuai `D-0122`–`D-0128`. Historical migration production tetap di luar scope `D-0127`.
