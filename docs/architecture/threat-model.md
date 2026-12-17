# Threat Model

## 1. Scope and trust boundaries

```text
[User browser]
       │ HTTPS / session / CSRF
       ▼
[Next.js application boundary]
  auth + authorization + validation + audit
       ├───────────────┐
       ▼               ▼
[PostgreSQL]     [Private object storage]
       │               │
       └───────┬───────┘
               ▼
       [Logs/monitoring/backup]
```

Production host, provider, region, network boundary, and operator remain open
(`Q-012`). Controls below are design requirements, not proof of deployment
readiness.

## 2. Assets

| Asset | Classification | Required control |
| --- | --- | --- |
| Financial nominal and budget path | Internal sensitive | least privilege, scoped query, encrypted transport/storage |
| Transaction/source identity | Internal sensitive | object authorization, duplicate protection |
| Commitment and fulfillment | Internal sensitive | SoD, immutable event, link integrity |
| Source files and row provenance | Internal sensitive | private storage, checksum, scan, access log |
| Documents/evidence | Private sensitive | clean-only download, explicit links, retention decision |
| User/session/role data | Security sensitive | hashed tokens, revocation, MFA/session policy gate |
| Audit and correction records | Integrity critical | append-only, restricted write, backup/restore |
| Configuration and permission policy | Security critical | change authorization, audit, cache invalidation |

## 3. Actors

- Staff: normal internal user, can create own drafts and request correction.
- Finance Admin: operational finance user, can prepare data and review.
- Supervisor: verifier/authorizer for pilot-sensitive actions.
- System Administrator: identity, configuration, and technical security operator;
  no financial payload default.
- Malicious/compromised user: authenticated actor attempting horizontal or
  vertical privilege escalation.
- Malicious file/source: untrusted XLSX/CSV/document content.
- Infrastructure operator: access depends on future hosting/security policy.

## 4. STRIDE/control matrix

| Threat | Example | Control | Verification |
| --- | --- | --- | --- |
| Spoofing | stolen session token | secure, HttpOnly, SameSite cookie; token hash; expiry/revoke; MFA configurable | auth/session tests |
| Tampering | edit locked transaction via crafted request | server permission + fiscal-year service + DB trigger | API and SQL integration tests |
| Repudiation | deny verification/commit action | immutable audit with actor/request/time/old-new | audit assertions |
| Information disclosure | SysAdmin downloads finance document | scope serializer, private storage, break-glass | role matrix/e2e tests |
| Denial of service | huge workbook or repeated preview | file limits, rate limit, async job, bounded parser | load/security tests |
| Elevation of privilege | client sends role=Supervisor | ignore client role; resolve server session grants | authorization tests |
| IDOR | change URL ID to another transaction | object-level scope on every service | negative tests |
| CSRF/replay | repeat import commit | CSRF, idempotency key, row/batch lock | replay tests |
| Duplicate commit | retry after timeout | checksum/identity/idempotent batch target | import tests |
| Formula injection | exported description starts `=` | neutralize/escape spreadsheet formula cells | export tests |
| Malicious upload | macro/polyglot file | magic-byte validation, sandbox/AV scan, quarantine | file security tests |
| SSRF | remote URL accepted as document | no server-side fetch from user URL; allowlisted storage | request validation |
| SQL injection | filter/path query payload | parameterized Prisma/raw SQL, schema validation | security tests |
| Audit tampering | user deletes event | append-only DB permissions/trigger, separate audit access | DB test |
| Currency corruption | sum USD + IDR | required currency grouping and query guard | calculation tests |
| Double counting | commitment and fulfillment counted as realization | separate tables, explicit formula and link | calculation/reconciliation tests |
| Source misattribution | orphan row inherits wrong path | quarantine and context provenance | staging fixture tests |
| Data leakage in logs | amount/document/secret in error log | structured redaction and allowlisted fields | log inspection |

## 5. Upload and document controls

1. Accept only configured MIME/extension/magic combinations.
2. Store raw file under non-guessable private key; never derive key solely from
   filename.
3. Scan before clean status; do not render or download quarantined content.
4. Parse XLSX/CSV in a bounded worker/context with row and size limits.
5. Strip/neutralize formula execution in exports.
6. Validate archive/path entries to prevent zip-slip.
7. Store checksum and parser version; preserve original evidence.
8. Download requires document permission, entity scope, clean scan, and audit.

## 6. Financial integrity controls

- Decimal/Numeric only; no binary floating point.
- Database foreign keys for dimension, source, fiscal year, status event, and
  explicit document links.
- Trigger rejects locked-year ordinary writes.
- Row locking around revision sequence, verification, fulfillment, and import
  commit.
- No hard delete for verified transactions, commitments, revisions, documents,
  audit events, or correction evidence.
- Every state transition has actor/time/reason where required.
- Reports return quality and coverage state beside amount.

## 7. Security logging

Log allowlist:

- request ID, actor ID, role code, action, route/service;
- target entity type/opaque ID;
- result/error code, latency, correlation ID;
- security events, permission change, session revoke, break-glass, download.

Do not log passwords, raw session tokens, object keys, document content, full
financial payload, or sensitive request body. Logs themselves require access
control and retention decision.

## 8. Residual risks and gates

The following remain open and prevent production security acceptance:

- hosting/network/operator (`Q-012`);
- session/MFA/provisioning policy (`Q-013`);
- data classification/privacy (`Q-016`);
- retention (`Q-011`);
- support/incident ownership (`Q-017`);
- continuity/RTO/RPO/DR (`Q-018`).

Pilot development may proceed with explicit non-production labels and configurable
defaults. Production access must be blocked until the relevant decisions and
tests exist.
