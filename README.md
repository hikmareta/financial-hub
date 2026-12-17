# Perwakilan Finance Hub

Foundation Engineering baseline (Fase 03) untuk modular monolith Next.js,
TypeScript, PostgreSQL, Prisma, dan Zod.

## Prasyarat

- Node.js 22+
- PostgreSQL 17+ untuk development/staging
- Docker Desktop aktif jika memakai compose

Development Compose mempublikasikan PostgreSQL pada `127.0.0.1:55432` agar
tidak bertabrakan dengan PostgreSQL lokal pada port `5432`.

Salin `.env.example` menjadi `.env.local`, lalu ganti `SESSION_SECRET` dengan
nilai acak minimal 32 karakter. Tidak ada user, role, financial fixture, atau
credential default yang dibuat oleh migration.

## Menjalankan development

```powershell
$env:POSTGRES_PASSWORD = "local-only-password"
docker compose up -d postgres
npm.cmd install
npm.cmd run db:migrate:deploy
npm.cmd run dev
```

Untuk menjalankan artifact production lokal setelah `npm.cmd run build`, set
`PORT` lalu jalankan `npm.cmd start`; script tersebut memakai standalone server.

Jika Docker tidak digunakan, arahkan `DATABASE_URL` ke PostgreSQL yang sudah
tersedia. Migration bersifat additive dan dapat dijalankan berulang dengan
`prisma migrate deploy`.

Endpoint dasar:

- `GET /api/health/live` — proses hidup, tanpa payload dependency.
- `GET /api/health/ready` — config, PostgreSQL, dan private storage siap.
- `GET /api/v1/me` — route sensitif yang membutuhkan session aktif.

## Verifikasi

```powershell
npm.cmd run db:validate
npm.cmd run db:generate
npm.cmd run lint
npm.cmd run typecheck
npm.cmd test
npm.cmd run db:verify
```

`db:verify` membutuhkan PostgreSQL yang sudah menerima migration. CI menjalankan
seluruh pemeriksaan tersebut, migration dari database kosong, dan `npm audit`.

## Staging

Staging menggunakan image immutable, secret runtime, database terpisah, dan
private storage terpisah. Set environment wajib di shell/secret manager lalu:

```powershell
docker compose -f docker-compose.staging.yml up --build
```

Service `migrate` selesai lebih dahulu dan application traffic baru dimulai
setelah migration berhasil. `STORAGE_ROOT` staging harus berupa path private
eksplisit, misalnya `/var/lib/finance-hub/private`; tidak ada public URL untuk
object storage.

## Batasan keamanan foundation

- Session cookie `HttpOnly`, `Secure` pada staging/production, `SameSite=Strict`;
  database hanya menyimpan hash token.
- Login gagal memakai pesan generik; password memakai `scrypt`.
- Mutasi browser memerlukan CSRF token; command sensitif berikutnya wajib
  menambahkan idempotency key sesuai service contract.
- Permission ditentukan server dari session role, bukan input client.
- System Administrator tidak memperoleh financial payload melalui role policy.
- Log hanya mengizinkan correlation/security metadata dan meredaksi secret,
  token, object key, document content, serta financial payload.
- File private dimulai dengan status `QUARANTINED`, memakai key acak, dan tidak
  pernah menghasilkan permanent public URL.
- Migration menambahkan numeric precision, currency/dimension guards,
  locked-fiscal-year trigger, fulfillment one-target constraint, append-only
  trigger, dan monitoring view.

## Scope yang belum diklaim

Fase 03 belum menetapkan hosting/provider/region, MFA/provisioning production,
retention, AV vendor, privacy policy, support/SLA, RTO/RPO, atau assignment
personel. Nilai tersebut tetap configurable/TBD sampai keputusan governance
ditutup; workbook 2026 tidak di-seed dan tidak dipromosikan menjadi data
production.
