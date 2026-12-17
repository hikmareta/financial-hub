# Fase 01 — Duplicate Detection dan Rekonsiliasi

Status: **Pilot rules adopted — production extension tetap memerlukan review**

## 1. Prinsip

Deduplikasi tidak boleh menghapus baris hanya karena kode, deskripsi, atau nominal sama. Kode tiga digit berulang antar-anggaran dapat mewakili item berbeda, dan dua transaksi yang sah dapat memiliki nominal serta deskripsi yang sama.

Deteksi duplicate harus menghasilkan `duplicate_candidate` dan evidence. Penghapusan atau merge memerlukan keputusan Finance yang dapat diaudit.

## 2. Tingkat identifier

Gunakan urutan identifier berikut ketika sumber transaction-level tersedia:

1. `source_system + source_transaction_id + fiscal_year` bila identifier diterbitkan oleh source dan stabil.
2. `source_system + document_number + document_date + budget_path + currency` bila Finance mengonfirmasi kombinasi ini unik.
3. Deterministic composite fingerprint yang mencakup minimal fiscal year, budget path, transaction date, document number/source reference, currency, signed amount, dan line sequence.
4. Bila seluruh field tersebut tidak tersedia, row hanya boleh diidentifikasi oleh `source_file_sha256 + sheet_name + source_row_number` sebagai **snapshot evidence key**, bukan transaction identifier.

Source workbook Fase 01 hanya memenuhi tingkat 4. `A`, `B`, atau kode detail saja tidak boleh dipromosikan menjadi transaction ID.

## 2a. Identity versus snapshot versus version

Tiga konsep berikut harus dipisahkan:

| Konsep | Fungsi | Perlakuan |
| --- | --- | --- |
| Import identity | Mengidentifikasi file/run yang sama | `source_file_sha256` + `profile_id=FH-REQ-01-MAP-0.5`; idempotent |
| Snapshot row identity | Mengidentifikasi row pada snapshot tertentu | Snapshot row fingerprint; tidak menjadi transaction ID |
| Business transaction identity | Menghubungkan transaksi lintas snapshot | Source transaction ID atau composite yang telah divalidasi |

Business transaction yang sama pada dua report period/as-of berbeda tidak otomatis duplicate; itu dapat merupakan versi/observation baru. Sistem harus menyimpan lineage dan membandingkan perubahan amount/status, bukan menghapus salah satu row.

Currency adalah bagian dari identity/comparison context. Nominal `100` USD dan `100` IDR bukan duplicate yang dapat di-merge, dan tidak boleh dibandingkan sebagai amount yang sama tanpa conversion decision.

## 3. Fingerprint staging

Canonicalization:

- kode: string, Unicode normalized, trim outer whitespace, leading zero dipertahankan;
- deskripsi: trim outer whitespace dan normalisasi whitespace berulang, tanpa lowercasing yang menghilangkan evidence asli;
- nominal: decimal canonical scale, blank tetap token `NULL`, zero tetap `0`;
- formula: simpan flag `has_formula`, formula text/shared-formula metadata, dan cached value;
- posisi: `source_file_sha256`, worksheet name, dan source row number.

Serialisasi fingerprint harus unambiguous: gunakan object dengan field name tetap, key terurut, UTF-8, dan JSON separators tanpa whitespace sebelum hashing. Jangan menggabungkan nilai dengan delimiter polos karena delimiter dapat muncul di description atau source reference. Gunakan token eksplisit `NULL` untuk missing dan `0` untuk zero.

Untuk sumber report-level, buat dua fingerprint:

### Snapshot row fingerprint

```text
sha256(canonical_json({
  "file_sha256": "...",
  "profile_id": "FH-REQ-01-MAP-0.5",
  "sheet_name": "...",
  "row_number": 123,
  "cells": {
    "A": {"value": "...", "type": "string", "has_formula": false},
    "...": "..."
  }
}))
```

`cells` harus mencakup kolom `A` sampai `L`, termasuk missing cells dan formula metadata. Fingerprint ini dipakai untuk mendeteksi file yang sama diimpor ulang atau row source yang sama masuk dua kali pada staging.

### Semantic summary fingerprint

```text
sha256(canonical_json({
  "fiscal_year": NULL,
  "report_as_of": NULL,
  "source_row_type": "...",
  "budget_path_raw": "...",
  "account_code_raw": "...",
  "detail_code_raw": "...",
  "description_raw": "...",
  "reported_budget_amount": "0",
  "reported_realization_amount": NULL,
  "reported_remaining_amount": "0",
  "currency": NULL
}))
```

Fingerprint ini hanya untuk menandai kandidat duplicate antar-file. Ia tidak cukup untuk auto-merge karena periode, currency, source reference, dan transaction identity belum tersedia. `NULL` dan zero harus tetap berbeda.

## 4. Keputusan duplicate

| Kondisi | Tindakan |
| --- | --- |
| File SHA-256 sama dan import run sebelumnya berhasil | Tolak sebagai `duplicate_file` atau gunakan idempotent no-op dengan audit |
| Snapshot row fingerprint sama dalam run yang sama | Tolak row kedua sebagai `duplicate_source_row` |
| Semantic fingerprint sama antar-snapshot tetapi period/source reference berbeda atau tidak diketahui | Flag `duplicate_candidate`; tahan untuk review |
| Hanya `detail_code` sama | Bukan duplicate; lanjutkan dengan warning bila path/context sama |
| Row subtotal/total sama dengan jumlah leaf rows | Bukan duplicate transaksi; exclude dari transaction target dan gunakan sebagai control total |
| Blank `E` dan zero `E` pada otherwise identical row | Bukan duplicate otomatis; flag perbedaan kualitas data |
| Formula cached value dan literal value sama | Flag provenance difference; jangan merge tanpa bukti source equivalence |

## 5. Rekonsiliasi source report

Untuk setiap snapshot report:

1. Rekam total `D`, `E`, dan `F` pada baris kontrol yang disetujui.
2. Rekam jumlah hierarchy, account, detail, context, dan total rows.
3. Verifikasi `D - E = F` pada setiap row yang memiliki ketiga nilai.
4. Bandingkan total leaf rows dengan grand total source; jangan menjumlahkan subtotal bersama leaf rows.
5. Laporkan blank nominal terpisah dari zero nominal.
6. Cocokkan jumlah dan nilai terhadap source owner; hasil rekonsiliasi harus memiliki status `matched`, `partial`, atau `exception`.
7. Simpan exceptions, reviewer, waktu review, dan evidence file; jangan overwrite source.

Untuk pilot 2027, rekonsiliasi memakai exact match pada fiscal year, reporting period, budget path, currency, dan amount; variance sekecil apa pun menjadi `exception` yang harus disetujui Supervisor. Pada workbook ini, total 209 kandidat leaf rows sama dengan grand total yang terlihat dan `D - E = F` konsisten saat ketiga field tersedia. Temuan itu adalah kontrol profiling, bukan bukti completeness atau approval.
