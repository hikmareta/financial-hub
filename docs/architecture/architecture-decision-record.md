# Architecture Decision Record — Pilot Design Baseline

| Field | Nilai |
| --- | --- |
| ADR ID | `FH-ADR-02-001` |
| Versi | `0.5-pilot` |
| Fase | 02 — Arsitektur Teknis dan UX |
| Status | Adopted for pilot design |
| Decision owner | Project team — pilot implementation owner |
| Tanggal | 2026-12-17 |
| Scope | Desain teknis, data, security, UX, dan operational boundary |

## 1. Context

Fase 01 membuktikan bahwa workbook yang tersedia adalah hierarchical report-level
summary dengan subtotal dan formula, bukan sumber transaction-level. Pilot 2027
membutuhkan platform internal yang dapat memisahkan pagu, realization, summary,
commitment, opening balance, import evidence, dan audit tanpa mengarang data yang
belum tersedia.

Desain juga harus tetap dapat digunakan ketika pertanyaan production tentang
hosting, retention, privacy, provisioning, support, dan RTO/RPO belum ditutup.

## 2. Decisions

### ADR-02-01 — Modular monolith

Gunakan satu aplikasi modular monolith berbasis Next.js App Router dan TypeScript.
Route handler/server action hanya menjadi transport layer; aturan domain berada di
application service dan domain policy; repository/database adapter menjadi satu
boundary persistence.

**Alasan:** satu deployment dan satu transaction boundary mengurangi kompleksitas
pilot, sedangkan boundary modul mencegah model data bercampur. Pemisahan modul
memungkinkan ekstraksi service di masa depan tanpa mengunci pilot pada distributed
systems.

### ADR-02-02 — PostgreSQL sebagai source of truth

PostgreSQL menjadi source of truth untuk record authoritative, status transition,
audit event, provenance, dan idempotency. Prisma digunakan untuk typed access;
SQL migration tambahan digunakan untuk trigger, check constraint, partial unique
index, `DATERANGE`, row locking, dan constraint yang tidak dapat diekspresikan
lengkap melalui Prisma.

### ADR-02-03 — Immutable evidence and append-only history

Data sumber, import row, transaction status event, commitment event, budget
revision, correction, document version, dan audit event tidak ditimpa secara
destruktif. Perubahan authoritative dilakukan sebagai event/version/revision baru.

### ADR-02-04 — Explicit financial grain

`budget_dimension` mengikat fiscal year, canonical budget path, dan currency.
Semua budget line, transaction, summary realization, commitment, dan opening
balance mengacu ke dimension yang sesuai. Tidak ada relasi pagu ke function
attribute.

### ADR-02-05 — Separate summary and transaction pipelines

Summary source masuk ke `realization_summaries` dengan coverage, basis, as-of,
fingerprint, dan source disposition. Transaction source hanya boleh masuk ke
`transactions` jika memenuhi contract `FH-PILOT-TXN-2027-1`. Summary tidak pernah
dipecah menjadi transaction fiktif.

### ADR-02-06 — Server-first authorization and database lock guard

Setiap command memerlukan authenticated session, permission, object-level scope,
fiscal-year guard, dan separation-of-duties check di server. UI hiding hanya
menjadi usability behavior. Trigger/database guard menolak write ke locked fiscal
year yang tidak membawa correction context berotorisasi.

### ADR-02-07 — Numeric amounts and currency partition

Semua nominal disimpan sebagai PostgreSQL `NUMERIC` dan dipetakan ke Decimal di
TypeScript. Semua calculation view melakukan grouping minimal pada
`fiscal_year_id`, `budget_dimension_id`, dan `currency_code`. Tidak ada `SUM` lintas
currency. Conversion hanya dapat ditambahkan melalui record rate eksplisit pada
scope baru.

### ADR-02-08 — Private document storage

Isi file disimpan di private object storage melalui storage abstraction. Database
hanya menyimpan metadata, checksum, object key, scan status, dan version. Download
menghasilkan short-lived authorized stream atau URL; tidak ada URL publik permanen.

### ADR-02-09 — Configurable pilot policy

Calendar, code list, permission policy, retention, file limits, report policy,
commitment recognition basis, dan operational targets disimpan sebagai konfigurasi
atau deployment setting yang tervalidasi. Nilai yang belum diputuskan oleh
`D-0122`–`D-0128` tidak di-hard-code sebagai policy production.

## 3. Consequences

Keuntungan:

- integritas financial grain dapat diuji di service dan database;
- source evidence dan perubahan dapat direkonstruksi;
- report dapat menyatakan coverage dan quality state secara jujur;
- import dapat diulang secara idempotent tanpa overwrite silent;
- modul berikutnya memiliki kontrak yang jelas.

Biaya:

- schema lebih besar karena history/event model;
- sebagian constraint membutuhkan SQL migration custom;
- read model dan query harus disiplin memisahkan currency serta grain;
- production deployment belum dapat dipilih sebelum `Q-012`, `Q-011`,
  `Q-016`–`Q-018` ditutup.

## 4. Decisions explicitly not made

- vendor, region, network topology, dan operator production;
- target retention, RTO, RPO, dan jadwal backup numerik;
- automatic currency conversion;
- historical migration workbook 2026;
- workflow persetujuan pengeluaran;
- final organization-wide role appointment atau delegation;
- external integration atau replacement untuk SAKTI/SIMKEU.

## 5. Traceability

ADR ini merujuk pada `D-0001`–`D-0008`, `D-0114`–`D-0121`,
`D-0122`–`D-0128`, `Q-011`–`Q-018`, serta artefak Fase 01:

- Data Dictionary;
- Import Mapping Profile;
- Pilot 2027 Transaction Template;
- Duplicate Detection Rules;
- Commitment Validation Notes;
- Initial Role-Permission Matrix.
