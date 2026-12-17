# Fase 03 — Foundation Engineering Handoff

| Field | Nilai |
| --- | --- |
| Fase | 03 — Foundation Engineering |
| Status | Foundation implemented; CI execution gate remains |
| Baseline | `0.1.0` |
| Handoff berikutnya | Fase 04 — Authentication, RBAC, dan Master Data |

## Perubahan

- Project skeleton Next.js App Router + TypeScript dengan standalone production
  artifact.
- Environment schema Zod dengan secret validation, production guard, upload
  limit, dan explicit storage configuration.
- Prisma schema dan migration baseline dari database kosong untuk identity,
  fiscal calendar, budget, realization, summary, commitment, import,
  reconciliation, documents, correction, dan audit.
- Custom PostgreSQL SQL untuk `NUMERIC(24,6)`, foreign key/index, currency dan
  dimension scope, locked fiscal-year guard, fulfillment one-target guard,
  append-only evidence guard, dan `budget_monitoring_v`.
- Secure session foundation: scrypt password verification, random token,
  token-hash-only persistence, expiry/revocation, secure cookie, CSRF, dan
  server-side role/permission policy.
- Private storage abstraction dengan random object key, quarantine status,
  size limit, path traversal protection, dan tanpa public URL.
- Structured API envelope, request/correlation ID, safe error handling,
  allowlisted logging/redaction, live/readiness endpoint, login/logout, dan
  protected `/api/v1/me`.
- Docker development database, staging migration gate, immutable image setup,
  dan GitHub Actions CI.

## Acceptance criteria

| Kriteria | Evidence/status |
| --- | --- |
| Aplikasi development dan staging dapat berjalan | PASS — `next dev` health smoke dan standalone staging smoke |
| Database dari kondisi kosong menggunakan migration | PASS — migration applied from empty PostgreSQL container; second deploy reported no pending migrations |
| Health check aplikasi dan database tersedia | PASS — `/api/health/live` and `/api/health/ready` returned `200`; readiness reported database/storage `ok` |
| Secret tidak disimpan di source code | PASS — runtime env wajib; placeholder ditolak; tidak ada seed credential |
| Route sensitif tanpa autentikasi ditolak | PASS — `/api/v1/me` smoke mengembalikan `401 AUTHENTICATION_REQUIRED` |
| Error tercatat tanpa membocorkan secret/payload sensitif | PASS — structured redaction test dan safe error envelope |
| Migration repeatable | PASS — first `migrate deploy` applied one migration; second deploy reported no pending migrations |
| Test suite dasar berjalan di CI | PASS — [GitHub Actions run #2](https://github.com/hikmareta/financial-hub/actions/runs/50054396629) completed successfully |
| Private storage tidak menghasilkan URL publik permanen | PASS — adapter menolak `publicUrl`, object dimulai `QUARANTINED` |
| Tidak ada default credential production | PASS — tidak ada seed; production config menolak memory/placeholder secret |

## Test evidence

Local checks yang berhasil:

- `npm run lint`
- `npm run typecheck`
- `npm test` — 6 test files, 10 tests passed
- `npm run build`
- `npm audit --audit-level=high` — 0 vulnerabilities
- `npm run db:migrate:deploy` — migration applied from empty PostgreSQL
- second `npm run db:migrate:deploy` — no pending migrations
- `npm run db:verify` — status `ok`, one migration, 12 checked tables
- development `/api/health/live` — HTTP 200
- staging standalone `/api/health/live` — HTTP 200
- staging `/api/health/ready` — HTTP 200, database/storage `ok`
- unauthenticated `/api/v1/me` — HTTP 401
- GitHub Actions run #2 (`b6e09fa`) — PASS; migration, database verification,
  lint, typecheck, test, build, and audit all succeeded

Database development menggunakan host port `127.0.0.1:55432` untuk menghindari
konflik dengan PostgreSQL host pada port `5432`. CI menjalankan migration dua kali
untuk membuktikan repeatability sebelum test dan build.

## Asumsi dan residual risk

- PostgreSQL adalah target database; `pgcrypto` diperlukan oleh migration.
- Storage local hanya untuk development/staging private volume; production
  storage provider, AV scan, retention, dan legal hold tetap TBD sesuai Q-011,
  Q-012, dan Q-016.
- MFA, provisioning, emergency access, support/SLA, dan RTO/RPO belum ditetapkan
  dan tidak di-hard-code.
- Login/session foundation tersedia; assignment user/role dan domain command
  lengkap menjadi scope Fase 04+.

Tidak ada workbook 2026, fixture financial, budget, transaction, commitment,
opening balance, atau production user yang dibuat oleh fase ini.
