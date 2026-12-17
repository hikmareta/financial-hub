# Risk Register

Status: **Active pilot — role-level owner tersedia; formal reviewer optional**

Skala: Probability dan Impact menggunakan `Low`, `Medium`, `High`. Prioritas adalah penilaian awal untuk review, bukan keputusan final.

## Risk scoring dan acceptance

- `Low`: kecil kemungkinan atau dampak terbatas; ditangani dalam workflow normal.
- `Medium`: mungkin terjadi atau berdampak material pada satu workstream; memerlukan owner dan review pada gate terkait.
- `High`: mungkin/kemungkinan besar terjadi atau berdampak serius pada data, authorization, operasi, atau compliance; harus memiliki mitigasi, contingency, dan review sebelum gate.
- `Critical`: kombinasi risiko tinggi yang dapat membuat scope, data, authorization, atau operasi tidak dapat diterima; tidak boleh diterima oleh implementer.
- Prioritas `Critical` digunakan untuk kombinasi `High` probability + `High` impact atau risiko apa pun yang dapat merusak integritas finansial, authorization, security, atau data production. `High` digunakan jika salah satu sisi High; `Medium` untuk dampak/probability yang material tetapi terbatas; `Low` untuk dampak dan probability rendah.
- Untuk pilot, risk acceptance dapat dilakukan oleh pilot decision owner dan harus dicatat pada Decision Log atau Change Request Register. Risiko yang menyangkut production resmi, compliance, atau aturan Finance yang authoritative tidak boleh diklaim accepted hanya karena pilot berjalan.

| ID | Risiko | P | I | Prioritas | Owner peran | Mitigasi/response | Contingency | Trigger | Target review | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R-001 | Pilot decision ownership atau batas role belum jelas | Medium | Medium | Medium | Project team | Tetapkan pilot implementation owner pada level project team dan catat keputusan di Decision Log | Gunakan decision record sementara dan label non-authoritative; tidak menghentikan transisi fase | Dua arah keputusan pilot bertentangan | Setiap phase gate | Open — non-blocking pilot |
| R-002 | Aturan finansial di-hard-code berdasarkan asumsi | High | High | Critical | Finance owner + Lead engineer | Semua keputusan terbuka masuk log; gunakan konfigurasi; blokir feature gate | Hentikan implementasi terdampak dan kembalikan ke review requirement | Requirement memiliki nilai default tanpa decision record | Sebelum desain terkait | Open |
| R-003 | Scope melebar menjadi pengganti sistem resmi atau workflow approval | Medium | High | High | Product Owner | Tegakkan scope baseline dan change control | Tolak/defer permintaan melalui CR sebelum delivery berubah | Permintaan integrasi/approval baru | Setiap scope review | Open |
| R-004 | Data sumber spreadsheet tidak lengkap atau tidak punya identifier stabil | High | High | Critical | Finance owner | Profiling dan data validation di Fase 01; jangan migrasi tanpa reconciliation decision record | Karantina data, hentikan migrasi, dan minta source reconciliation | Duplicate/missing key atau coverage tidak jelas | Fase 01 | Open |
| R-005 | Summary dan transaction-level realization tercampur | Medium | High | High | Finance owner + Lead engineer | Pisahkan model, UI label, dan acceptance test | Block laporan terdampak dan terbitkan ulang setelah basis data dipisahkan | Laporan menyajikan satu angka tanpa basis | Sebelum design/reporting gate | Open |
| R-006 | Commitment dihitung dua kali setelah menjadi realization | Medium | High | High | Finance owner | Definisikan fulfillment/release dan uji perhitungan sebelum implementasi | Freeze remaining report dan lakukan reconciliation manual | Remaining berubah tidak konsisten | Sebelum commitment design | Open |
| R-007 | Akses sensitif hanya dilindungi oleh frontend | Medium | High | High | System Administrator + Lead engineer | Server-side authorization tests dan audit log | Cabut endpoint/permission terdampak dan lakukan security incident review | Endpoint dapat dipanggil tanpa permission | Sebelum build gate | Open |
| R-008 | Data produksi tertukar dengan fixture/demo | Medium | High | High | System Administrator | Pisahkan environment, access, dan data policy; larang seed produksi | Isolasi environment, hentikan deployment, dan restore dari source tervalidasi | Fixture masuk database production | Sebelum environment setup | Open |
| R-009 | Hosting, retention, dan backup belum memiliki keputusan | Medium | High | High | System Administrator | Catat owner/provider/policy sebelum fase foundation dan QA | Block deployment dan gunakan environment dengan decision record yang jelas | Deployment diminta tanpa operational baseline | Sebelum foundation gate | Open |
| R-010 | Fiscal year lock/correction tidak punya hierarchy otorisasi | Medium | High | High | Finance owner + Supervisor | Tetapkan permission, alasan, authorization, dan audit trail | Pertahankan read-only dan arahkan koreksi ke prosedur manual berotorisasi | Ada permintaan edit periode terkunci | Sebelum correction design | Open |
| R-011 | Handoff fase tidak memiliki bukti acceptance | Medium | Medium | Medium | Product Owner + Lead engineer | Gunakan template handoff wajib dan gate | Block phase transition dan eskalasi ke sponsor | Fase berikutnya dimulai tanpa sign-off | Setiap phase gate | Open |
| R-012 | Dokumen privat atau audit record dapat diakses tanpa pembatasan | Low/Medium | High | High | System Administrator | Private storage, least privilege, access logging, retention policy | Revoke access, preserve logs, dan jalankan incident response | Unauthorized download/access | Sebelum production design | Open |
| R-013 | Klasifikasi data atau kewajiban privacy belum diketahui | Medium | High | High | System Administrator + Finance owner | Identifikasi data pribadi/sensitif, access boundary, retention, dan privacy review sebelum design | Hentikan pemrosesan data sensitif dan lakukan privacy/security escalation | Data sensitif ditemukan tanpa policy | Sebelum privacy/security design | Open |
| R-014 | Tidak ada model support, incident response, atau service ownership yang disepakati | Medium | High | High | System Administrator + Product Owner | Tetapkan operator, escalation, severity, SLA, dan runbook sebelum production readiness | Gunakan manual escalation ke sponsor/SysAdmin dan block go-live | Insiden tidak memiliki jalur respons | Sebelum production readiness | Open |
| R-015 | Target continuity, RTO/RPO, dan disaster recovery belum ditentukan | Medium | High | High | System Administrator + Product Owner | Tetapkan target, backup/restore test, DR procedure, dan evidence sebelum production | Block go-live dan gunakan fallback/restore manual yang memiliki decision record | Restore/continuity requirement tidak dapat diuji | Sebelum production readiness | Open |

## Risk review cadence

- Review minimum pada setiap phase gate.
- Review segera jika muncul keputusan bisnis baru, perubahan sumber data, insiden akses, atau perubahan hosting.
- Risiko `Critical` yang belum memiliki owner tidak boleh dianggap accepted.
- `Target review` di atas adalah milestone; tanggal kalender bersifat opsional untuk pilot.
- Risiko `High`/`Critical` yang belum memiliki contingency dan target review tidak boleh melewati gate terkait.

## Fase 01 review notes

| Risiko | Evidence Fase 01 | Tindakan/status |
| --- | --- | --- |
| `R-002` aturan finansial di-hard-code | Pilot kini memiliki explicit calendar, currency, commitment, source-of-truth, dan authority decisions; production authority tetap belum diklaim | Gunakan konfigurasi `D-0122`–`D-0128`; review ulang bila scope production/organization berubah; residual production risk |
| `R-004` source tidak lengkap/identifier tidak stabil | Workbook tidak memiliki transaction ID, tanggal, dokumen, source reference, atau currency; coverage historis unknown. Row 378/380 orphan dan row tanpa `A` membutuhkan inherited context | Tidak ada migration 2026; source analysis-only, transaction 2027 wajib memakai template baru, orphan tetap quarantine; residual historical risk |
| `R-005` summary dan transaction tercampur | Sumber memiliki 209 leaf-summary, 104 account-summary, subtotal, dan formula | `D-0126` menetapkan source summary-only; transaction wajib berasal dari template transaction-level; mitigated for pilot |
| `R-006` commitment double counted | Source tidak memiliki commitment field; pilot lifecycle dan fulfillment link telah ditetapkan | Terapkan `D-0124`, immutable event, dan link fulfillment–realization; test pada fase commitment; residual implementation risk |
| `R-010` fiscal-year authority tidak jelas | Filename hint 2026 bukan authority, tetapi pilot calendar 2027 dan Supervisor authority telah ditetapkan | Terapkan `D-0122`, lock/reopen/correction server-side dengan audit; mitigated for pilot |

Fase 01 menurunkan ketidakpastian struktur sumber, tetapi tidak menerima risiko untuk production. Lihat [Phase 01 Handoff](./phase-01-handoff.md).

## Fase 02 design notes

| Risiko | Evidence Fase 02 | Tindakan/status |
| --- | --- | --- |
| `R-002` aturan finansial di-hard-code | Calendar/currency/commitment/source-of-truth tetap configurable; open production questions tidak diberi default permanen | Mitigation design tersedia; tetap open untuk production |
| `R-005` summary dan transaction tercampur | ERD, separate staging target, calculation view, dan UX label memisahkan grain | Mitigated in design; wajib automated test pada build |
| `R-006` commitment double counted | Fulfillment link eksplisit, immutable event, dan formula outstanding terpisah dari verified realization | Mitigated in design; wajib domain test Fase 07 |
| `R-007` frontend-only authorization | Service contract, permission matrix, object scope, DB lock trigger, dan negative test contract | Mitigated in design; enforcement implementation wajib Fase 03/04 |
| `R-008` fixture/demo tertukar dengan production | Environment boundary dan no-production-seed rule didesain; workbook 2026 tetap analysis-only | Mitigated for design; environment test wajib Fase 03 |
| `R-009` hosting/retention/backup belum diputuskan | Operations design memberi gate/configuration tanpa mengarang provider, RTO/RPO, atau retention | Residual; Q-011/Q-012/Q-018 tetap open |
| `R-010` locked year bypass | UI/API/database defense-in-depth dan correction context server-side didesain | Mitigated in design; SQL/API tests wajib Fase 11 |
| `R-012` private document leakage | Private object key, clean-only download, scope check, access audit, break-glass | Mitigated in design; storage/security test wajib |
| `R-013` privacy classification belum tersedia | Threat model menahan production acceptance dan meminta data classification | Residual; Q-016 tetap open |
| `R-015` DR target belum ditentukan | Backup/restore runbook dan invariant checks tersedia tanpa target numerik | Residual; Q-018 tetap open |

## Template risiko

```text
ID:
Tanggal ditemukan:
Deskripsi:
Penyebab:
Probability:
Impact:
Owner:
Mitigasi:
Contingency:
Trigger:
Target review:
Status:
```
