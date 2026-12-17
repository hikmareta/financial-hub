# Open Questions

Dokumen ini adalah daftar pertanyaan yang dapat dijawab oleh project team atau reviewer domain yang tersedia. `TBD` berarti belum ada fakta yang dapat digunakan untuk membangun perilaku authoritative/permanent.

| ID | Pertanyaan | Owner peran | Target | Evidence yang dibutuhkan | Dampak jika belum dijawab | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Q-001 | Siapa Product Owner dan Finance business owner jika pilot kelak diperluas menjadi production? | Project team | Sebelum production/expanded scope | Formal appointment bila diperlukan | Authority production belum tersedia; tidak memblokir pilot | Deferred — non-blocking pilot |
| Q-002 | Siapa perwakilan Staff, Finance Admin, Supervisor, dan System Administrator jika pilot membutuhkan reviewer khusus? | Project team | Saat reviewer dibutuhkan | Role assignment atau reviewer record | Feedback mungkin terbatas; tidak memblokir pilot | Open — non-blocking pilot |
| Q-003 | Apa tanggal resmi mulai dan akhir fiscal year? | Finance owner | Sebelum fitur fiscal-year terkait | Pilot calendar decision `D-0122`; policy organisasi untuk production bila diperlukan | Lock, reporting, dan query waktu ambigu | Closed — pilot via D-0122 |
| Q-004 | Bagaimana proses closing dan reopening fiscal year? | Finance owner + Supervisor | Sebelum Fase 02 | Pilot lock/reopen/correction rule `D-0122`; SOP production bila diperlukan | Risiko perubahan periode yang salah | Closed — pilot via D-0122 |
| Q-005 | Apa definisi commitment, release, fulfillment, dan kapan commitment menjadi realization? | Finance owner | Sebelum fitur commitment terkait | Pilot lifecycle `D-0124`; contoh produksi dapat ditambahkan kemudian | Risiko double counting | Closed — pilot via D-0124 |
| Q-006 | Apa currency operasional dan apakah multi-currency diizinkan? | Finance owner | Sebelum desain data | Pilot currency enum/conversion rule `D-0123`; kurs resmi hanya bila conversion diaktifkan | Nilai lintas currency tidak boleh dijumlahkan | Closed — pilot via D-0123 |
| Q-007 | Apa struktur budget code/path dan budget dimension yang sah? | Finance owner | Sebelum fitur master data terkait | Pilot hierarchy/code rule `D-0125`; code list organisasi dapat diperluas | Master data tidak konsisten | Closed — pilot via D-0125 |
| Q-008 | Apa format spreadsheet/CSV final dan identifier transaksi? | Finance owner | Sebelum fitur import terkait | Template `FH-PILOT-TXN-2027-1`, data dictionary, sample non-production | Import tidak reproducible | Closed — pilot via D-0126 |
| Q-009 | Sumber mana yang menjadi source of truth untuk tiap jenis data? | Finance owner | Sebelum fitur reconciliation/reporting terkait | Pilot source-of-truth/reconciliation rule `D-0126` | Rekonsiliasi tidak memiliki baseline | Closed — pilot via D-0126 |
| Q-010 | Berapa cakupan dan kualitas data historis yang akan dimigrasikan? | Finance owner | Sebelum fitur migration terkait | Pilot migration scope `D-0127` dan inventory `HIST-001` | Migrasi tidak dapat diterima | Closed — pilot via D-0127 |
| Q-011 | Apa target retention dokumen, audit, dan import evidence? | Finance owner + SysAdmin | Sebelum production design | Retention policy | Risiko compliance dan storage | Open |
| Q-012 | Apa hosting, lokasi data, network boundary, dan operator tiap environment? | System Administrator | Sebelum foundation engineering | Architecture/operations decision | Environment tidak dapat disiapkan dengan aman | Open |
| Q-013 | Bagaimana account provisioning, deprovisioning, MFA/session, dan emergency access? | System Administrator + PO | Sebelum auth design | Access-control policy | Risiko akses tidak terkendali | Open |
| Q-014 | Siapa yang dapat verify, lock, correct, reopen, import, dan approve exception? | Finance owner + Supervisor | Sebelum RBAC design | Pilot permission matrix `D-0128`; individual delegation untuk production bila diperlukan | Authorization tidak dapat diuji | Closed — pilot via D-0128 |
| Q-015 | Siapa reviewer internal setiap phase gate dan format review record? | Project team | Saat phase gate | Handoff/review record | Review dapat dilakukan oleh project team; tidak memblokir pilot | Optional — non-blocking pilot |
| Q-016 | Apa klasifikasi data, data pribadi, privacy obligation, dan aturan transfer/akses data? | System Administrator + Finance owner | Sebelum privacy/security design | Data classification, privacy/security policy, access boundary | Risiko privacy, disclosure, dan retention | Open |
| Q-017 | Apa model support, incident response, escalation, SLA, dan service ownership? | System Administrator + Product Owner | Sebelum production readiness | Support model, severity matrix, escalation roster, runbook | Insiden tidak tertangani atau tidak terukur | Open |
| Q-018 | Apa target business continuity, RTO/RPO, dan prosedur disaster recovery? | System Administrator + Product Owner | Sebelum production readiness | BCP/DR policy dan restore test plan | Operasi/data tidak dapat dipulihkan sesuai kebutuhan | Open |

## Evidence Fase 01

Profiling Fase 01 memperbarui evidence tanpa menutup pertanyaan bisnis berikut:

| Question | Evidence/hasil profiling | Status setelah Fase 01 |
| --- | --- | --- |
| `Q-003` fiscal year dan tanggal periode | Pilot menetapkan fiscal year kalender 2027 dan period Q1–Q4/H1–H2/FY; filename `2026` tetap bukan authority | Closed — pilot via D-0122 |
| `Q-004` closing/reopening | Pilot menetapkan Supervisor lock/reopen/correction dengan alasan dan audit trail; production SOP tetap fase lanjutan | Closed — pilot via D-0122 |
| `Q-005` commitment | Pilot menetapkan lifecycle dan link fulfillment-to-realization; workbook tidak dipakai untuk membuat commitment | Closed — pilot via D-0124 |
| `Q-006` currency | Pilot mendukung `USD`, `IDR`, dan `BAM`; tidak ada automatic conversion/agregasi lintas currency | Closed — pilot via D-0123 |
| `Q-007` budget code/dimension | Pilot memakai hierarchical string path dan configurable code list dengan inherited provenance | Closed — pilot via D-0125 |
| `Q-008` format dan identifier | Template `FH-PILOT-TXN-2027-1` dan source transaction ID ditetapkan; workbook report-level tetap summary-only | Closed — pilot via D-0126 |
| `Q-009` source of truth | Finance Hub pilot menjadi source of truth untuk data yang telah diverifikasi; external report menjadi reconciliation input | Closed — pilot via D-0126 |
| `Q-010` historical coverage | Historical migration tidak menjadi prasyarat; pilot 2027 dimulai fresh dan workbook 2026 tetap analysis-only | Closed — pilot via D-0127 |
| `Q-014` hierarchy kewenangan | Matrix pilot menetapkan Staff/Finance Admin/Supervisor/SysAdmin dan server-side permission | Closed — pilot via D-0128 |

Temuan lengkap dan provenance ada di [Phase 01 Review](./phase-01-review.md), [Data Dictionary](../requirements-validation/data-dictionary.md), dan [Historical Migration Inventory](../requirements-validation/historical-migration-inventory.md). Status `Open` yang tersisa tidak boleh diubah menjadi business rule hanya karena mapping staging telah dibuat; status `Closed — pilot` hanya berlaku pada baseline pilot yang tercatat di Decision Log.

## Evidence Fase 02

Desain teknis Fase 02 telah menyediakan boundary dan gate tanpa menutup keputusan
production yang belum memiliki owner/evidence:

| Question | Design response | Status |
| --- | --- | --- |
| `Q-011` retention dokumen/audit | Private storage, versioning, access log, dan retention hook didesain; durasi/retention class tetap configurable | Open |
| `Q-012` hosting/network/operator | Environment topology, deployment gate, dan readiness check didesain; provider/region/operator tetap TBD | Open |
| `Q-013` provisioning/MFA/session/emergency access | Secure session, revoke, break-glass scope/expiry/audit contract didesain; policy identity belum ditutup | Open |
| `Q-016` privacy/data classification | Threat model dan least-privilege boundary tersedia; klasifikasi resmi dan privacy obligation belum ditetapkan | Open |
| `Q-017` support/incident/SLA | Structured logging, monitoring, dan escalation hook didesain; owner/severity/SLA belum ditetapkan | Open |
| `Q-018` continuity/RTO/RPO/DR | Backup/restore runbook dan invariant checks didesain; target numerik dan DR procedure resmi belum ditetapkan | Open |

## Gate dependency

Pertanyaan berikut memengaruhi fitur atau readiness tertentu. Tidak ada yang memblokir transisi fase pilot secara otomatis:

| Gate | Blocking questions |
| --- | --- |
| Gate Fase 00 | Tidak ada formal blocker; Q-001/Q-002/Q-015 bersifat optional/deferred |
| Requirement/data validation Fase 01 | Q-003, Q-005, Q-007, Q-008, Q-009, Q-010 — closed for pilot via D-0122–D-0127 |
| Architecture/RBAC design | Q-004, Q-006, Q-012, Q-013, Q-014 — Q-004/Q-006/Q-014 closed for pilot; Q-012/Q-013 remain later-phase |
| Production readiness | Q-011, Q-012, Q-013, Q-016, Q-017, Q-018 |

Target gate bukan target tanggal. Target tanggal kalender bersifat opsional untuk pilot dan hanya wajib jika dibutuhkan oleh koordinasi atau operational commitment.

## Aturan penutupan pertanyaan

Sebuah pertanyaan hanya dapat ditutup jika:

1. jawaban berasal dari project team atau reviewer domain yang tersedia;
2. evidence atau rujukan dicatat;
3. keputusan terkait masuk ke [Decision Log](./decision-log.md);
4. dokumen, requirement, dan test yang terdampak diperbarui;
5. decision owner menandai status `Closed` dan tanggal/iteration penutupan.
