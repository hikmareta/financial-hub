# Development Workflow dan Definition of Done

Status: **Pilot baseline — formal approval tidak diperlukan**

Dokumen ini menetapkan cara kerja lintas fase. Ia tidak menetapkan hosting, vendor, atau nilai business rule yang belum diputuskan.

## 1. Environment policy

| Environment | Tujuan | Data yang diizinkan | Akses | Promotion |
| --- | --- | --- | --- | --- |
| Development | Implementasi dan unit/integration test | Fixture sintetis atau data yang sudah dianonimkan | Tim teknis terbatas | Pull request + test |
| Staging | QA, security, migration rehearsal, dan UAT | Salinan terkontrol/anonymized; tidak ada data produksi tanpa documented data-handling decision | Reviewer yang ditunjuk bila tersedia | Release candidate + gate |
| Production | Operasi internal resmi | Data produksi tervalidasi | Least privilege; role resmi | Hanya setelah operational-readiness decision dan rollback/backup plan |

Nama host, provider, region, network boundary, backup target, dan operator masih `TBD` dan dicatat di [Open Questions](./open-questions.md).

## 2. Work item readiness dan perubahan

Work item siap masuk implementasi jika:

- owner atau decision owner requirement sudah ditetapkan pada level role/project team;
- acceptance criteria dan sumber keputusan tercatat;
- dependency/open question yang memengaruhi item sudah ditutup atau memiliki decision record/label configurable;
- dampak terhadap data, security, privacy, operasi, dan migration sudah direview;
- test plan dan rollback/mitigation plan tersedia bila relevan.

1. Setiap pekerjaan memiliki ID dan tautan ke requirement, decision log, atau risk register.
2. Perubahan scope menggunakan change request yang menjelaskan alasan, opsi, dampak, dan decision owner.
3. Perubahan business rule pilot dicatat oleh decision owner dan diberi label pilot/configurable.
4. Perubahan authorization, fiscal-year lock, correction, audit, atau data migration harus memiliki review domain/technical bila reviewer tersedia.
5. Dokumen yang menjadi sumber keputusan diperbarui bersamaan dengan implementasi.
6. Perubahan terhadap data production memerlukan prosedur yang dicatat, decision owner, dan audit trail.
7. Semua perubahan formal dicatat pada [Change Request Register](./change-request-register.md).

## 3. Exception dan escalation

- Pengecualian business rule pilot dicatat oleh pilot decision owner dan diberi batasan penggunaan.
- Pengecualian scope/prioritas pilot dicatat pada Change Request Register.
- Pengecualian security, environment, atau operasi production memerlukan review teknis yang tersedia; jika belum ada, item tetap non-production.
- Pengecualian lintas domain mencatat reviewer yang tersedia dan residual risk.
- Pengecualian tanpa owner, alasan, dan expiry/review date tidak valid; target tanggal kalender bersifat opsional untuk pilot.

## 4. Branch dan review workflow

Konvensi berikut adalah usulan sampai repository policy disahkan:

```text
work item -> feature/<id>-<short-name> -> pull request -> review -> CI -> merge
```

Pull request minimum harus mencantumkan:

- tujuan dan scope;
- keputusan/rule yang digunakan;
- perubahan schema/API/UI/security;
- risiko dan data migration impact;
- test yang dijalankan;
- dokumentasi atau decision log yang diperbarui.

## 5. Quality gates antar-fase

Fase berikutnya pilot dapat dimulai tanpa formal sign-off. Pengecualian dan keputusan transisi dicatat melalui [Change Request Register](./change-request-register.md), dengan decision owner, alasan, mitigasi, dan expiry/review date bila relevan.

| Gate | Minimum evidence |
| --- | --- |
| Requirement gate | Requirement tervalidasi, open question terpetakan, decision log diperbarui |
| Design gate | Architecture/UX review, security impact, data model impact, acceptance criteria |
| Build gate | Code review, automated test, migration review, server-side authorization review |
| Verification gate | QA result, reconciliation/data checks, auditability check, defect disposition |
| Handoff gate | Handoff report, known limitations, risk transfer, dan pilot decision/adoption record |

## 6. Project Definition of Done

Pekerjaan proyek dianggap selesai jika:

- scope dan acceptance criteria disepakati serta terpenuhi;
- aturan bisnis berasal dari keputusan tervalidasi, bukan asumsi diam-diam;
- server-side authorization dan integritas data kritis diuji;
- nominal memakai representasi numeric/decimal yang sesuai;
- data source, import, correction, dan perubahan sensitif dapat ditelusuri;
- tidak ada data produksi fiktif atau fixture yang masuk production;
- test result dan known limitation terdokumentasi;
- security, privacy, backup, monitoring, dan operational impact direview sesuai fase;
- dokumentasi, decision log, risk register, dan handoff diperbarui;
- decision owner mencatat closure/adoption; formal sign-off tidak diperlukan untuk pilot.

## 7. Format handoff wajib

Setiap akhir fase harus menyerahkan:

1. ringkasan perubahan;
2. file/modul yang dibuat atau diubah;
3. test yang dijalankan dan hasilnya;
4. acceptance criteria yang terpenuhi dan yang tertunda;
5. asumsi yang digunakan;
6. risiko dan keputusan terbuka;
7. rekomendasi fase berikutnya.

Gunakan [Phase 00 Handoff](./phase-00-handoff.md) sebagai format referensi.

## 8. Change request template

```text
CR ID:
Tanggal:
Pengusul:
Baseline/requirement terdampak:
Perubahan yang diminta:
Alasan:
Alternatif:
Dampak scope:
Dampak jadwal:
Dampak data/security/operasi:
Rekomendasi:
Decision owner:
Reviewer Product (optional):
Reviewer Finance (optional):
Reviewer Technical/Operations (optional):
Keputusan:
```

Register aktif dan status decision dicatat di [Change Request Register](./change-request-register.md).
