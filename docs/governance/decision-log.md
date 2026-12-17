# Decision Log

Status log: **Active pilot — open/proposed decisions require a decision record, not formal approval**

## Aturan penggunaan

- Setiap keputusan diberi ID stabil dan tidak dihapus setelah superseded.
- `Confirmed` berarti sudah menjadi baseline yang dirujuk dari dokumen proyek.
- `Baseline instruction` berarti berasal dari Master Prompt dan wajib menjadi constraint implementasi; status ini tidak sama dengan approval organisasi atau penunjukan stakeholder.
- `Proposed` berarti usulan yang belum diputuskan oleh project team.
- `Open` berarti implementasi tidak boleh memilih nilai permanen.
- Keputusan baru atau perubahan dicatat sebelum implementasi yang bergantung padanya.
- Keputusan yang superseded tidak dihapus; decision baru harus merujuk ID yang digantikannya.

## Keputusan baseline

| ID | Keputusan | Status | Sumber/authority | Dampak |
| --- | --- | --- | --- | --- |
| D-0001 | Produk adalah aplikasi internal Finance Hub untuk visibilitas, pencatatan, verifikasi, import, rekonsiliasi, dokumentasi, pelaporan, dan audit anggaran perwakilan | Baseline instruction | Master Prompt | Menentukan tujuan dan batas produk; formal organization approval tidak diperlukan untuk pilot |
| D-0002 | Anggaran menggunakan shared budget pool tingkat perwakilan | Baseline instruction | Master Prompt | Unit/fungsi tidak diperlakukan sebagai pemilik pagu |
| D-0003 | Pagu, transaksi, summary realization, commitment, dan opening balance adalah tipe data terpisah | Baseline instruction | Master Prompt | Mencegah model data dan perhitungan yang ambigu |
| D-0004 | Summary-level tidak boleh diubah menjadi transaksi individual fiktif | Baseline instruction | Master Prompt | Menentukan import, reporting, dan migration behavior |
| D-0005 | Realisasi dan commitment tidak boleh double counted | Baseline instruction | Master Prompt | Menentukan perhitungan remaining dan fulfillment |
| D-0006 | Permission sensitif harus divalidasi di server | Baseline instruction | Master Prompt | Menentukan security acceptance criteria |
| D-0007 | Data produksi tidak boleh dibuat-buat | Baseline instruction | Master Prompt | Non-production fixture harus jelas dan tidak masuk produksi |
| D-0008 | Keputusan yang belum tervalidasi harus configurable dan tidak boleh diasumsikan permanen | Baseline instruction | Master Prompt | Memblokir hard-coded business rules |

## Keputusan terbuka

| ID | Related question | Pertanyaan/keputusan | Owner peran | Target | Status |
| --- | --- | --- | --- | --- | --- |
| D-0101 | Q-001 | Siapa Product Owner dan Finance business owner yang ditetapkan secara formal? | Sponsor/pejabat penunjuk | Gate Fase 00 | Open |
| D-0102 | Q-003/Q-004 | Berapa tanggal mulai/akhir fiscal year dan bagaimana proses closing? | Project team — pilot decision owner; Finance role for production | Sebelum fitur fiscal-year terkait | Confirmed — pilot via D-0122 |
| D-0103 | Q-005 | Apa definisi commitment, fulfillment, release, dan tanggal realisasi? | Project team — pilot decision owner; Finance role for production | Sebelum fitur commitment terkait | Confirmed — pilot via D-0124 |
| D-0104 | Q-006 | Apa currency operasional dan dasar konversi resmi jika multi-currency? | Project team — pilot decision owner; Finance role for production | Sebelum desain data | Confirmed — pilot via D-0123 |
| D-0105 | Q-008/Q-009 | Apa format spreadsheet/CSV resmi, identifier transaksi, dan sumber kebenaran? | Project team — pilot decision owner; Finance role for production | Sebelum desain import | Confirmed — pilot via D-0125/D-0126 |
| D-0106 | Q-010 | Seberapa lengkap data historis dan apa acceptance reconciliation-nya? | Project team — pilot decision owner; Finance role for production | Sebelum migration design | Confirmed — pilot via D-0127 |
| D-0107 | Q-014 | Apa hierarchy kewenangan untuk verification, lock, correction, dan reopening? | Project team — pilot decision owner + Supervisor role | Sebelum RBAC design | Confirmed — pilot via D-0128 |
| D-0108 | Q-012 | Di mana hosting dev/staging/production, bagaimana akses, dan siapa operatornya? | System Administrator | Sebelum foundation engineering | Open |
| D-0109 | Q-011 | Berapa retention dokumen/audit dan bagaimana backup/restore diuji? | System Administrator + Finance owner | Sebelum production design | Open |
| D-0110 | Q-015 | Siapa reviewer internal tiap quality gate dan bagaimana format review record? | Project team | Saat phase gate | Open |
| D-0111 | Q-016 | Apa klasifikasi data, data pribadi, privacy obligation, dan aturan transfer/akses data? | System Administrator + Finance owner | Sebelum privacy/security design | Open |
| D-0112 | Q-017 | Apa model support, incident response, escalation, SLA, dan service ownership? | System Administrator + Product Owner | Sebelum production readiness | Open |
| D-0113 | Q-018 | Apa target business continuity, RTO/RPO, dan prosedur disaster recovery? | System Administrator + Product Owner | Sebelum production readiness | Open |

## Temuan tervalidasi Fase 01

Temuan berikut adalah hasil profiling/evidence dan bukan business authority baru. Status `Confirmed` hanya menyatakan bahwa temuan tersebut didukung oleh review Fase 01; keputusan bisnis yang dirujuk tetap dapat berstatus `Open`.

| ID | Related question | Finding/decision | Evidence/authority | Dampak | Status |
| --- | --- | --- | --- | --- | --- |
| D-0114 | Fase 01 / Q-008-Q-010 | Workbook `REALISASI PER DETIL 2026 - SIMKEU SAKTI.xlsx` digunakan sebagai sumber analisis/profiling saja; tidak ada otorisasi import atau mutation production | Phase 01 Review + D-0007 | Menetapkan boundary penggunaan sumber | Confirmed — Fase 01 finding |
| D-0115 | Fase 01 / Q-008-Q-009 | Worksheet `rencana pergeseran 17` adalah report-level hierarchical summary dengan subtotal/formula; belum terbukti sebagai transaction-level source | Phase 01 Review | Leaf rows tidak boleh diperlakukan sebagai transaksi | Confirmed — Fase 01 finding |
| D-0116 | Fase 01 / Q-009 | `D`, `E`, dan `F` hanya dapat digunakan sebagai report control; `F` adalah nilai reported/derived dan bukan commitment atau transaction | Data Dictionary + profiling | Mencegah inference commitment/double counting | Confirmed — Fase 01 finding |
| D-0117 | Fase 01 / Q-006/Q-008 | Workbook tidak menyediakan transaction ID, tanggal, document number, source reference, atau currency; workbook tidak eligible untuk import 2027 dan field tersebut ditetapkan pada template pilot | Data Dictionary + D-0123/D-0126 | Import source lama ditahan; source transaction baru memakai template pilot | Confirmed — Fase 01 finding |
| D-0118 | Fase 01 / Q-010 | Coverage historis dari workbook diklasifikasikan `partial/unknown`; hanya ada satu aset yang mengandung hint 2026 dan belum ada bukti seluruh periode | Historical Migration Inventory | Workbook 2026 tetap analysis-only; historical migration bukan prasyarat pilot 2027 sesuai D-0127 | Confirmed — Fase 01 finding |
| D-0119 | Fase 01 / Q-014 | Role-permission matrix Fase 01 menjadi baseline configurable untuk pilot dan bukan authority organisasi production | Initial Role-Permission Matrix + D-0128 | Permission pilot dapat dikonfigurasi; policy production tetap terpisah | Confirmed — Fase 01 finding |
| D-0120 | Fase 01 / Q-008/Q-009 | Pada staging, blank nominal harus dipertahankan berbeda dari numeric zero dan diberi validation status | Import Mapping Profile + D-0126 | Pilot staging menyimpan blank sebagai `NULL` dan zero sebagai `0` | Confirmed — pilot via D-0126 |
| D-0121 | Fase 01 / Q-007/Q-008 | Dua orphan/unclassified rows pada source (378 dan 380) harus dikarantina; inherited hierarchy context wajib memiliki provenance | Import Mapping Profile + Phase 01 Review | Mencegah silent misattribution ke budget path/detail | Confirmed — Fase 01 finding |

## Metadata decision record Fase 01

Metadata berikut melengkapi temuan di atas sesuai aturan evidence minimum. `TBD` berarti owner individual belum ditetapkan; pilot tetap memakai project team sebagai role-level decision owner.

| ID | Tanggal/iteration | Owner | Alasan | Alternatif yang ditolak | Dokumen terdampak |
| --- | --- | --- | --- | --- | --- |
| D-0114 | 2026-12-17 / Fase 01 review | Project team — TBD | Mencegah workbook analisis diperlakukan sebagai data produksi | Import langsung ke transaction/production | Data Dictionary, Import Mapping, Phase 01 Review |
| D-0115 | 2026-12-17 / Fase 01 review | Project team — TBD | Mencegah summary dan transaction tercampur | Memecah summary menjadi transaksi sintetis | Data Dictionary, Import Mapping, Phase 01 Review |
| D-0116 | 2026-12-17 / Fase 01 review | Project team — TBD | Mencegah inference commitment dari kolom report | Memperlakukan `F` sebagai commitment/transaction | Data Dictionary, Commitment Notes, Phase 01 Review |
| D-0117 | 2026-12-17 / Fase 01 review | Project team — TBD | Field identity, date, dan currency belum ada pada source | Menebak field dari filename/layout | Data Dictionary, Import Mapping, Open Questions |
| D-0118 | 2026-12-17 / Fase 01 review | Project team — TBD | Tidak ada evidence completeness historis | Menganggap satu workbook sebagai seluruh history | Historical Migration Inventory, Phase 01 Review |
| D-0119 | 2026-12-17 / Fase 01 review | Project team — TBD | Authority production dan hierarchy permission belum ditetapkan | Menjadikan matrix awal sebagai permission seed final | Role-Permission Matrix, Phase 01 Review |
| D-0120 | 2026-12-17 / Fase 01 review | Project team + Finance owner | Menjaga perbedaan missing dan zero pada staging | Coerce blank menjadi zero | Import Mapping, Data Dictionary |
| D-0121 | 2026-12-17 / Fase 01 review | Project team — TBD | Mencegah orphan row salah ditempel ke budget path/detail | Attach silent ke ancestor atau membuat key sintetis | Import Mapping, Data Dictionary, Risk Register |

## Pilot decision baseline 2027

Keputusan berikut dibuat oleh project team sebagai baseline pilot berdasarkan arahan terbaru project. Keputusan ini menutup requirement/data validation untuk pilot; ia tidak mengklaim sebagai policy organisasi production.

| ID | Related question/decision | Keputusan pilot | Owner | Tanggal/iteration | Status |
| --- | --- | --- | --- | --- | --- |
| D-0122 | Q-003/Q-004/D-0102 | Fiscal year pilot adalah tahun kalender 2027 (`2027-01-01` s.d. `2027-12-31`). Reporting period resmi: `Q1` Jan–Mar, `Q2` Apr–Jun, `Q3` Jul–Sep, `Q4` Okt–Des, `H1` Jan–Jun, `H2` Jul–Des, dan `FY` Jan–Des. Lock, reopen, dan correction hanya melalui Supervisor dengan alasan dan audit trail. Tidak ada automatic carry-forward. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |
| D-0123 | Q-006/D-0104 | Currency yang didukung adalah `USD`, `IDR` (Rupiah), dan `BAM` (Bosnia and Herzegovina convertible mark). Setiap nominal wajib memiliki satu currency. Pilot tidak melakukan automatic conversion atau agregasi lintas currency; laporan lintas currency harus dipisahkan atau memakai kurs eksplisit yang dicatat per report. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |
| D-0124 | Q-005/D-0103 | Commitment pilot adalah kewajiban yang dicatat Finance Admin dan diverifikasi Supervisor. Lifecycle: `DRAFT -> COMMITTED -> PARTIALLY_FULFILLED -> FULFILLED`, dengan cabang `RELEASED`, `CANCELLED`, dan `ADJUSTED`. Fulfillment wajib memiliki link ke realization; commitment tidak dibuat dari pagu atau sisa anggaran. Bukti dokumen asli tidak menjadi prasyarat penutupan Fase 01, tetapi metadata reference dan audit event tetap dicatat saat fitur digunakan. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |
| D-0125 | Q-007/D-0105 | Budget dimension pilot mempertahankan path hierarkis sebagai string: program, component, activity, RO, subcomponent, account, dan detail. Kode disimpan sebagai teks, validasi kombinasi dilakukan melalui configurable code list, dan blank ancestor pada row detail diwariskan dengan provenance. Shared budget pool tetap berlaku. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |
| D-0126 | Q-008/Q-009/D-0105 | Import transaction pilot menggunakan template versioned `FH-PILOT-TXN-2027-1` dengan `source_system`, `source_transaction_id`, `transaction_date`, `fiscal_year=2027`, `reporting_period`, `budget_path`, `currency`, `amount`, `description`, serta `document_number` atau `source_reference`. Summary report memakai `summary_snapshot_id` dan tidak menjadi transaction. Source of truth: approved budget dan commitment/transaction yang telah diverifikasi di Finance Hub pilot; source report eksternal menjadi evidence/reconciliation input. Rekonsiliasi pilot memakai exact match pada fiscal year, period, budget path, currency, dan amount; variance sekecil apa pun menjadi exception yang harus disetujui Supervisor. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |
| D-0127 | Q-010/D-0106 | Tidak ada historical migration authoritative sebagai prasyarat pilot 2027. Workbook 2026 tetap analysis-only dengan status partial/unknown. Pilot dimulai fresh pada 2027; opening balance, bila diperlukan, harus dimasukkan sebagai tipe data terpisah dan tidak otomatis berasal dari workbook 2026. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |
| D-0128 | Q-014/D-0107 | Staff membuat draft dan mengajukan correction; Finance Admin membuat draft, import staging, menjalankan reconciliation, dan mengelola commitment draft; Supervisor memverifikasi/approve, commit import authoritative, approve exception, lock/reopen/correct fiscal year, dan approve commitment state; System Administrator hanya mengelola identity/system dan technical audit metadata, tanpa akses financial payload default. Semua permission sensitif server-side. | Project team — pilot decision owner | 2026-12-17 / Fase 01 closure | Confirmed — pilot |

## Pilot design decisions Fase 02

| ID | Related question/decision | Keputusan desain | Owner | Tanggal/iteration | Status |
| --- | --- | --- | --- | --- | --- |
| D-0201 | D-0001–D-0008 | Pilot memakai modular monolith Next.js/TypeScript dengan PostgreSQL/Prisma/Zod. Route hanya transport; domain policy berada pada service boundary; custom SQL migration dipakai untuk trigger, view, locking, dan constraint lanjutan. | Project team — pilot implementation owner | 2026-12-17 / Fase 02 design | Confirmed — pilot design |
| D-0202 | D-0002–D-0005, D-0125 | `budget_dimension` mengikat fiscal year, canonical budget path, dan currency. Pagu, budget revision, opening balance, transaction, summary, dan commitment disimpan terpisah. Tidak ada budget ownership per fungsi. | Project team — pilot implementation owner | 2026-12-17 / Fase 02 design | Confirmed — pilot design |
| D-0203 | D-0114–D-0121, D-0126 | Import selalu melalui private raw registry, staging, row validation, duplicate detection, preview, explicit target, Supervisor confirmation, idempotent commit, row result, dan audit. Workbook 2026 tetap analysis-only; template `FH-PILOT-TXN-2027-1` adalah target transaction pilot. | Project team — pilot implementation owner | 2026-12-17 / Fase 02 design | Confirmed — pilot design |
| D-0204 | D-0122, D-0128 | Fiscal-year lock ditegakkan di UI sebagai state, API/service sebagai authorization guard, dan database sebagai trigger/row-lock guard. Correction adalah satu-satunya controlled write path pada periode terkunci dan wajib memiliki requester, authorizer, executor, reason, before/after, serta audit. | Project team — pilot implementation owner | 2026-12-17 / Fase 02 design | Confirmed — pilot design |
| D-0205 | D-0006, D-0128, Q-016 | Permission object/field scope, separation of duties, private storage, clean-only download, dan break-glass ter-audit menjadi design requirement. System Administrator tidak memiliki financial payload default. | Project team — pilot implementation owner | 2026-12-17 / Fase 02 design | Confirmed — pilot design |
| D-0206 | D-0003–D-0005, D-0123, D-0124 | Calculation view memakai Decimal/Numeric, partition currency wajib, current approved pagu terpisah dari opening balance, verified realization terpisah dari summary, dan outstanding commitment dikurangi melalui fulfillment/release/cancel event untuk mencegah double counting. | Project team — pilot implementation owner | 2026-12-17 / Fase 02 design | Confirmed — pilot design |

### Pilot decision rationale dan impact

| ID | Alasan | Alternatif yang ditolak | Dampak/dokumen terdampak |
| --- | --- | --- | --- |
| D-0122 | Pilot membutuhkan kalender operasional yang dapat diuji dan tidak boleh bergantung pada filename source | Membiarkan period open atau menjadikan filename `2026` sebagai fiscal year | Calendar, lock/correction, Import Mapping, Phase 01 Handoff |
| D-0123 | Pilot harus menyimpan nominal USD, IDR, dan BAM tanpa kehilangan currency context | Memilih satu currency atau melakukan automatic conversion tanpa rate record | Currency enum, reporting, Data Dictionary, Import Mapping |
| D-0124 | Commitment harus terpisah dari pagu/realisasi dan mencegah double counting | Membuat commitment dari `SISA ANGGARAN` atau mengubah fulfillment menjadi transaksi baru | Commitment Notes, transaction/commitment design, audit |
| D-0125 | Hierarchy source perlu dipertahankan sebagai configurable string path | Flattening atau casting code menjadi numeric nominal | Data Dictionary, Import Mapping, master-data design |
| D-0126 | Import pilot harus reproducible dan memiliki source-of-truth yang jelas | Memproses summary report sebagai transaction-level source | Import Mapping, Pilot 2027 Transaction Template, Duplicate Rules, reconciliation |
| D-0127 | Tidak ada historical transaction source yang layak dan pilot dimulai 2027 | Merelabel workbook 2026 atau membuat opening balance otomatis | Historical Inventory, opening-balance boundary, migration scope |
| D-0128 | Permission sensitif memerlukan separation of duties dan server-side enforcement | Mengandalkan frontend atau memberi SysAdmin akses financial payload default | Role-Permission Matrix, RBAC, audit/security |
| D-0201 | Pilot memerlukan satu transaction boundary dengan module boundary yang dapat diuji | Microservices tanpa operational readiness | ADR, Module Boundaries, Operations |
| D-0202 | Mencegah allocation-by-function, summary/transaction mixing, dan currency ambiguity | Satu tabel nominal generik dengan function owner | Final ERD, Calculation Specification |
| D-0203 | Source evidence belum lengkap dan commit harus dapat direproduksi | Upload langsung ke domain atau overwrite silent | Import Pipeline, Service/API Contract |
| D-0204 | Locked-year integrity membutuhkan defense in depth | Hanya disable tombol frontend | State Transitions, Final ERD, Threat Model |
| D-0205 | Financial/document access dan role technical harus least privilege | SysAdmin full access atau public object storage | Permission Matrix, Threat Model |
| D-0206 | KPI harus dapat direkonsiliasi dan tidak double count | SUM lintas currency/summary/commitment | Calculation Specification |

## Evidence minimum untuk keputusan

Setiap keputusan baru yang bukan baseline instruction harus memiliki tanggal/iteration, decision owner, alasan, alternatif bila relevan, dampak, dokumen terdampak, dan status. Reviewer domain atau evidence authority dicatat bila tersedia; formal approval tidak diperlukan untuk pilot. Adoption evidence disimpan atau ditautkan melalui [Document Control](./document-control.md).

## Template keputusan baru

```text
ID:
Tanggal/iteration:
Judul:
Keputusan:
Status: Baseline instruction | Proposed | Confirmed | Superseded | Rejected
Alasan:
Alternatif yang dipertimbangkan:
Dampak terhadap bisnis/data/security/operasi:
Owner:
Reviewer (optional):
Dokumen atau requirement terdampak:
```
