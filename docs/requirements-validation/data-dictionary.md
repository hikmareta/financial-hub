# Fase 01 — Data Dictionary dan Workbook Profile

Status: **Confirmed profiling result — pilot, non-production**

## 1. Source identity

| Field | Nilai |
| --- | --- |
| File | `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` |
| SHA-256 | `CEB61F3C30EEA5FC63019E17B0F75024B7CA59AC935238F4049D99A86CC5123E` |
| Ukuran | 50,569 bytes |
| Worksheet | `rencana pergeseran 17` |
| Worksheet dimension | `A1:L476` |
| Worksheet dengan data | 1 |
| Header utama | Baris 3 dan 5 |
| Baris yang memiliki nilai | 417 |
| Formula cell | 801, seluruhnya memiliki cached value |
| Tujuan profiling | Analisis kebutuhan dan data; bukan import atau data produksi |

Nama file mengandung `2026`, tetapi itu belum cukup untuk menetapkan fiscal year resmi, periode laporan, atau tanggal as-of. Untuk pilot, fiscal year 2027 dan reporting period Q/H/FY ditetapkan melalui `D-0122`; workbook 2026 tetap analysis-only dan tidak direlabel menjadi 2027.

## 2. Occupancy dan encoding sumber

`Populated cells` berarti cell memiliki cached value yang terbaca, bukan sekadar style/formatting cell.

| Kolom | Populated cells | Encoding XML pada populated cells | Formula cells | Observasi |
| --- | ---: | --- | ---: | --- |
| `A` | 91 | 91 shared string | 0 | Kode harus diperlakukan sebagai teks |
| `B` | 401 | 304 shared string, 97 numeric cell | 0 | Kode/uraian mixed; numeric-looking code tidak boleh dipromosikan menjadi nominal |
| `C` | 321 | 321 shared string | 0 | Deskripsi/context |
| `D` | 407 | 405 numeric, 2 shared string header | 195 | Nilai dan formula pagu |
| `E` | 400 | 398 numeric, 2 shared string header | 197 | Nilai dan formula realisasi |
| `F` | 407 | 406 numeric, 1 shared string header | 406 | Nilai sisa; banyak formula |
| `G` | 0 | Tidak ada populated value | 0 | Style-only cells |
| `H` | 7 | 7 numeric | 3 | Helper calculation tak berlabel |
| `I` | 0 | Tidak ada populated value | 0 | Style-only cells |
| `J` | 0 | Tidak ada populated value | 0 | Style-only cells |
| `K` | 0 | Tidak ada populated value | 0 | Style-only cells |
| `L` | 0 | Tidak ada populated value | 0 | Style-only cells |

Kolom `B` wajib dinormalisasi sebagai semantic string tanpa mengubah leading zero, sambil menyimpan `raw_cell_type` (`shared_string` atau `numeric`) sebagai provenance. Jangan memakai tipe XML sebagai penentu apakah nilai adalah budget/account/detail code atau nominal.

## 3. Bentuk data yang ditemukan

Workbook adalah laporan realisasi anggaran hierarkis dengan subtotal dan formula, bukan export transaksi. Klasifikasi lengkap atas 417 baris yang memiliki nilai:

| Klasifikasi | Jumlah | Ciri | Perlakuan |
| --- | ---: | --- | --- |
| Kandidat detail/leaf | 209 | `B` berupa kode tiga digit, `C` deskripsi berawalan `-`, dan `D` tersedia | Dapat diprofilkan sebagai summary detail; jangan diperlakukan sebagai transaksi |
| Baris akun | 104 | `B` berupa kode enam digit dan `C` nama akun | Summary/subtotal akun; bukan transaksi |
| Baris hierarki/RO/program dengan nominal | 86 | `A` dan `B` berisi kode/label tingkat atas serta `D/E/F` tersedia | Mapping dimensi/path; bukan transaksi |
| Baris konteks/hierarki tanpa nominal | 5 | Empat baris hanya `C` (28, 34, 410, 412) dan satu baris `A/B` tanpa nominal (415) | Metadata konteks; tidak menjadi record finansial |
| Grand/section total | 5 | Baris 456, 460, 469, 473, dan 475 | Validasi kontrol saja; tidak diimpor sebagai record baru |
| Orphan/unclassified | 2 | Baris 378 hanya memiliki `F`; baris 380 memiliki `C/D/F` tanpa kode `B` | Quarantine dan error review; tidak boleh masuk domain target |
| Header/metadata | 3 | Baris 2, 3, dan 5 | Bukan record domain |
| Section label | 3 | Baris 458, 462, dan 471 hanya memiliki label section pada `A` | Context struktur; bukan record finansial |

Klasifikasi di atas adalah hasil profiling struktur file. Untuk pilot, `D-0126` menetapkan workbook ini sebagai summary-only source; struktur ini cukup untuk mencegah subtotal diperlakukan sebagai transaksi. Perluasan menjadi source transaction-level harus melalui decision baru.

## 4. Data dictionary per kolom sumber

| Kolom | Header/observasi | Tipe sumber | Mapping kandidat | Status | Catatan validasi |
| --- | --- | --- | --- | --- | --- |
| `A` | `KODE` | String campuran | `budget_code` atau bagian `budget_dimension_path` | Conditional | Berisi program, program component, activity, RO/section, dan kode lain. Leading zero wajib dipertahankan. Bukan transaction identifier. |
| `B` | `Uraian RO/Komponen/Akun/Detil` | Semantic string; XML mixed shared string/numeric | `budget_dimension_label`, `account_code`, atau `detail_code` sesuai pola | Conditional | 304 shared string dan 97 numeric cell. Kode 6 digit tampak seperti akun; kode 3 digit tampak seperti detail. Pilot memakai configurable code list dan hierarchy rule `D-0125`. |
| `C` | Deskripsi tanpa header eksplisit | String | `description` atau context label | Optional/conditional | Deskripsi tidak unik dan tidak boleh menjadi identifier. Baris yang hanya berisi `C` adalah konteks, bukan nominal. |
| `D` | `PAGU` / `PAGU REVISI 17` | Numeric integer | `budget_amount` pada summary staging | Conditional | Nilai mencerminkan pagu pada laporan, tetapi nomor revisi, tanggal revisi, approval, dan status current approved belum tersedia. Jangan langsung memetakan sebagai `budget_line` authoritative. |
| `E` | `REALISASI` / `Laporan Realisasi Program` | Numeric integer | `realization_amount` pada summary staging | Conditional | Beberapa nilai merupakan formula; beberapa baris memiliki nilai kosong. Kosong tidak boleh otomatis diubah menjadi nol tanpa aturan source owner. |
| `F` | `SISA ANGGARAN` | Numeric integer/formula | `reported_remaining_amount` sebagai evidence | Conditional | Pada leaf rows, nilai konsisten dengan `D - E` bila `E` tersedia. Ini field laporan turunan, bukan transaksi dan bukan commitment. |
| `G` | Tidak ada header/nilai | Formatting only | Tidak digunakan | Excluded | Tidak ada nilai sumber yang terbaca. |
| `H` | Tidak ada header; 7 nilai pada area samping | Numeric/formula helper | Tidak digunakan sampai dikonfirmasi | Excluded pending validation | Memuat kalkulasi tak berlabel pada baris 125–132. Tidak ada semantic mapping yang aman. |
| `I` | Tidak ada header/nilai | Formatting only | Tidak digunakan | Excluded | Tidak ada nilai sumber yang terbaca. |
| `J` | Tidak ada header/nilai | Formatting only | Tidak digunakan | Excluded | Tidak ada nilai sumber yang terbaca. |
| `K` | Tidak ada header/nilai | Formatting only | Tidak digunakan | Excluded | Tidak ada nilai sumber yang terbaca. |
| `L` | Tidak ada header/nilai | Formatting only | Tidak digunakan | Excluded | Tidak ada nilai sumber yang terbaca. |

## 5. Profil nominal dan kontrol internal

Pada 209 kandidat leaf rows:

| Ukuran | Nilai |
| --- | ---: |
| Total `D` | 30,927,782,000 |
| Total `E` yang tersedia | 27,638,265,215 |
| Total `F` | 3,289,516,785 |
| Grand total yang terlihat pada baris 475 | `D = E + F` dengan nilai yang sama |

`D - E = F` konsisten untuk seluruh baris yang memiliki ketiga nilai numerik, berdasarkan cached values workbook. Terdapat 7 baris dengan `D` dan `F` tetapi `E` kosong: 5 kandidat leaf rows (447, 449, 451, 453, 454), satu baris akun (379), dan satu orphan detail-like row (380). Nilai kosong tersebut harus disimpan sebagai missing pada staging sampai Finance mengonfirmasi apakah maknanya nol atau tidak tersedia. Baris orphan 378 dan 380 harus masuk quarantine, bukan dipaksa menjadi detail yang valid.

Nominal memakai representasi integer di workbook. Unit dan currency tidak ditulis eksplisit pada source ini. Pilot mendukung `USD`, `IDR`, dan `BAM` untuk data baru melalui `D-0123`, tetapi nominal workbook ini tetap tidak boleh diberi label currency atau dijumlahkan lintas currency.

## 6. Field yang tidak tersedia

Workbook tidak menyediakan kolom eksplisit untuk:

- tanggal transaksi atau tanggal laporan/as-of;
- fiscal year resmi selain indikasi pada nama file;
- currency;
- transaction identifier/source system identifier;
- nomor dokumen;
- source reference;
- vendor/counterparty;
- commitment, release, fulfillment, atau status verifikasi;
- dokumen bukti;
- status lock/correction;
- revision approval atau effective date.

Ketiadaan field tersebut adalah alasan sumber ini hanya dipetakan ke summary staging dan tidak boleh langsung dimigrasikan menjadi transaction, commitment, atau budget revision authoritative.
