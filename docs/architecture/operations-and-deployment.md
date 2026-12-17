# Operations, Backup, Restore, Logging, dan Deployment

## 1. Environment model

| Environment | Data | Access | Promotion |
| --- | --- | --- | --- |
| Development | synthetic fixture atau anonymized data | technical team limited | tests + review |
| Staging | controlled/anonymized rehearsal data | named reviewers when available | release candidate + gate |
| Production | validated internal data only | least privilege roles | operational readiness decision |

Development, staging, dan production memakai database, storage bucket, credential,
session secret, dan observability scope yang terpisah. Tidak ada seed production
atau workbook 2026 dalam image/fixture production.

Host/provider/region/network/operator tetap `TBD` sampai `Q-012` ditutup.

## 2. Deployment model

Target pilot:

```text
Reverse proxy / TLS
        │
Next.js modular monolith
        ├── PostgreSQL (private network)
        ├── private object storage
        └── logging/metrics/tracing
```

Deployment requirements:

- immutable application artifact;
- config/secrets injected at runtime, never source code;
- TLS at ingress and encrypted database/storage connections;
- health/readiness endpoints;
- migration step gated before application traffic;
- rollback procedure compatible with expand/contract migrations;
- no default production credential;
- image/package dependency scanning;
- restricted egress from application runtime;
- admin and database access separately controlled and audited.

## 3. Release sequence

```text
Pull request
  → lint/typecheck/unit test
  → migration/schema review
  → build immutable artifact
  → staging deploy
  → integration/security/access tests
  → pilot gate
  → backup verification
  → production deploy (only after readiness decision)
  → smoke test + monitor
```

Migration deployment:

1. backup/restore point verified according to environment policy;
2. apply additive migration;
3. run schema/data invariant checks;
4. deploy application compatible with old/new schema;
5. backfill controlled and observable;
6. enable constraints/triggers after validation;
7. remove deprecated structure only after explicit review.

## 4. Private storage model

Object key format is opaque and does not expose identifier/nominal:

```text
<environment>/<random-prefix>/<document-id>/<version-id>/payload
```

Database stores object key, checksum, size, MIME, scan status, version, and
classification. Storage bucket is private. Access flow:

```text
authorized request → permission/object scope → CLEAN check → audit event
→ short-lived stream/signed URL → expiry
```

No public permanent URL, public bucket listing, or direct client upload without
server-issued constrained upload session.

File size limits, retention, AV provider, and legal hold behavior are configurable
pending `Q-011`/`Q-016`; absence of a decision keeps files in non-production scope.

## 5. Logging and monitoring

Structured logs:

- request ID/correlation ID;
- actor/session classification;
- module/action/result/error code;
- latency and resource timing;
- batch/run/job identifiers;
- security events and permission denial;
- database/storage availability.

Metrics:

- request success/error/latency by route class;
- authentication failures and session revocations;
- import rows by validation status;
- duplicate candidates and reconciliation exceptions;
- calculation blocked/quality warnings;
- document scan failures/download denials;
- database connection/lock/query latency;
- backup and restore test results.

Sensitive payload is redacted. Alert thresholds and escalation ownership remain
operational decisions (`Q-017`).

## 6. Backup and restore design

Backup policy is a configurable contract, not an invented schedule.

Required backup layers:

1. PostgreSQL logical/physical backup according to provider capability;
2. point-in-time/WAL recovery if supported;
3. private object storage versioning/replication;
4. configuration and migration artifact registry;
5. audit evidence preservation.

Every backup record must state timestamp, source environment, scope, checksum,
encryption state, retention class, and restore test reference. Database backup
alone is incomplete without referenced document objects.

Restore runbook:

```text
declare incident → freeze affected writes
→ identify last valid backup/PITR
→ restore database to isolated target
→ restore object versions and verify checksums
→ run FK/calculation/audit invariants
→ reconcile row counts and source references
→ security review
→ decision to resume or fallback
```

`RTO`, `RPO`, backup frequency, off-site location, and retention are not claimed
until `Q-011`, `Q-018`, and hosting decision `Q-012` are closed. A deployment
request without those decisions remains non-production.

## 7. Health checks

| Check | Readiness meaning |
| --- | --- |
| `/api/health/live` | process is alive; no dependency payload |
| `/api/health/ready` | config loaded, DB reachable, migration compatible |
| storage probe | private adapter credential/connectivity, no public URL |
| migration version | expected schema version applied |
| audit write probe | append-only audit path available |

Health responses do not disclose connection strings, secrets, financial data, or
raw exception details.

## 8. Operational access

- production shell/database access is break-glass, time-bound, case-bound, and
  audited;
- SysAdmin technical access does not imply Finance payload access;
- migrations run through controlled deployment identity, not personal shared
  credentials;
- secret rotation revokes old sessions where applicable;
- incident response preserves audit and document evidence before remediation.

## 9. Foundation handoff

Fase 03 harus mengimplementasikan skeleton, config schema, migration pipeline,
health checks, logger/redactor, storage abstraction, and CI from this document.
Nilai open question yang belum diputuskan harus menggunakan explicit `TBD`/blocked
configuration, bukan default production yang diam-diam.
