# Security and Tenancy

## Access control

- Least privilege DB users/roles; separate app, migration, read-only, admin.
- No shared superuser credentials; rotate credentials; prefer managed identity/IAM auth where supported.
- App runtime should not have DDL/superuser unless strictly required.

## Encryption and secrets

- Encryption in transit (TLS) and at rest.
- Secrets in secret manager/vault; never in code, logs, migrations, or CI output.
- Backup encryption and access control.

## Data protection

- Classify PII/sensitive data; mask/redact in logs/exports.
- Audit logging for sensitive reads/writes/admin actions where required.
- Retention/deletion policy; GDPR/right-to-erasure considerations.

## Tenant isolation

- Every tenant-scoped query filtered by tenant key; enforce at data access layer.
- Consider PostgreSQL RLS for defense in depth.
- Test cross-tenant access (IDOR) explicitly.
- Index tenant keys; avoid cross-tenant reporting paths without controls.

## Injection and safety

- Parameterized queries/ORM bindings always.
- Least privilege prevents blast radius from SQL injection.
- Validate/allowlist dynamic identifiers (table/column/order) - never interpolate user input.

## Checklist

- [ ] DB roles least privilege and separated.
- [ ] TLS and at-rest encryption enabled.
- [ ] PII handling/masking/retention defined.
- [ ] Tenant isolation enforced and tested.
- [ ] Audit logging for sensitive/admin operations.
- [ ] Backups protected.