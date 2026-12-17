# Perwakilan Finance Hub — Implementation Phase Prompts

Dokumen di folder ini adalah prompt implementasi bertahap untuk pengembangan Perwakilan Finance Hub.

Hasil implementasi tata kelola Fase 00 tersedia di [Governance Pack](../governance/README.md). Project ini berjalan sebagai pilot, sehingga formal approval/sign-off stakeholder bukan blocker; project team menggunakan pilot adoption record dan decision log.

## Urutan penggunaan

1. [Fase 00 — Inisiasi dan Tata Kelola](./00-inisiasi-dan-tata-kelola.md)
2. [Fase 01 — Validasi Kebutuhan dan Data](./01-validasi-kebutuhan-dan-data.md)
3. [Fase 02 — Arsitektur Teknis dan UX](./02-arsitektur-teknis-dan-ux.md)
4. [Fase 03 — Foundation Engineering](./03-foundation-engineering.md)
   - [Foundation Engineering Handoff](./03-foundation-engineering-handoff.md)
5. [Fase 04 — Authentication, RBAC, dan Master Data](./04-auth-rbac-dan-master-data.md)
6. [Fase 05 — Budget Management dan Monitoring](./05-budget-management-dan-monitoring.md)
7. [Fase 06 — Transaction Management dan Verification](./06-transaction-management-dan-verification.md)
8. [Fase 07 — Commitment Management](./07-commitment-management.md)
9. [Fase 08 — Excel/CSV Import Engine](./08-import-engine.md)
10. [Fase 09 — Historical Migration dan Reconciliation](./09-historical-migration-dan-reconciliation.md)
11. [Fase 10 — Documents, Audit, dan Reporting](./10-documents-audit-dan-reporting.md)
12. [Fase 11 — Fiscal Year Locking dan Correction](./11-fiscal-year-locking-dan-correction.md)
13. [Fase 12 — QA, Security, Performance, dan Backup](./12-qa-security-performance-dan-backup.md)
14. [Fase 13 — UAT dan Pilot Internal](./13-uat-dan-pilot-internal.md)
15. [Fase 14 — Production Deployment dan Handover](./14-production-deployment-dan-handover.md)

## Cara menggunakan file fase

Setiap file fase bersifat self-contained dan memiliki bagian **Master Prompt Global**. Developer atau coding agent harus membaca bagian tersebut terlebih dahulu, lalu menjalankan **Prompt Fase** yang bersangkutan.

Fase tidak boleh dilewati tanpa memenuhi acceptance criteria-nya. Jika ada keputusan bisnis yang belum tervalidasi, implementasikan perilaku configurable dan dokumentasikan keputusan yang masih terbuka. Jangan membuat asumsi permanen pada data produksi.

## Aturan handoff antar-fase

Pada akhir setiap fase, developer wajib menyerahkan:

- Ringkasan perubahan.
- File atau modul yang dibuat/diubah.
- Test yang dijalankan dan hasilnya.
- Acceptance criteria yang terpenuhi.
- Asumsi yang digunakan.
- Risiko dan keputusan yang masih terbuka.
- Rekomendasi untuk fase berikutnya.
