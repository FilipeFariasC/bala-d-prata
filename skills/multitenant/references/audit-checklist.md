# Multitenant Audit Checklist

## Report template

```markdown
## Scope
- System/repo:
- Tenant model:
- Isolation model (Pool/Silo/Hybrid/cell):
- Tier(s):

## Findings
- [severity] area — evidence (file/path/command) — impact — recommendation

## Strengths
- ...

## Migration / rollback
- ...

## Gaps
- What was not inspected / needs runtime evidence
```

Severity: `critical`, `high`, `medium`, `low`, `info`.

## Checklist

### Architecture
- [ ] Tenant model and ownership defined.
- [ ] Control plane and application plane boundaries clear.
- [ ] Tenant registry is source of truth.
- [ ] Isolation model matches compliance/cost/scale needs.

### Tenant context and auth
- [ ] Tenant derived from trusted identity/routing, not untrusted input.
- [ ] Authorization checks tenant + resource + action.
- [ ] Admin/support access least privilege, audited, time-bound.

### Data isolation
- [ ] Tenant key present on tenant-scoped data.
- [ ] Queries/jobs/storage/cache scoped by tenant.
- [ ] Constraints/indexes/RLS/defense-in-depth appropriate.
- [ ] Cross-tenant negative tests exist.

### Routing and onboarding
- [ ] Domain/subdomain routing precedence explicit.
- [ ] Custom domain verification and TLS safe.
- [ ] Provisioning idempotent, observable, reversible.
- [ ] No fallback to wrong/default tenant.

### Noisy neighbor
- [ ] Per-tenant quotas/rate limits/timeouts/concurrency limits.
- [ ] Queue/cache/DB fairness controls.
- [ ] Per-tenant metrics and alerts.
- [ ] Load test covers noisy-tenant scenario.

### Tiers and deployment
- [ ] Tier entitlements/limits/SLA documented.
- [ ] Tier-to-model mapping explicit.
- [ ] Tier migration/cutover/rollback defined.
- [ ] Cost attribution and idle-resource controls.

### Operations
- [ ] Tenant-aware observability with controlled cardinality.
- [ ] Backup/restore/DR tested (tenant scope where offered).
- [ ] Offboarding deletes/revokes/tombstones.
- [ ] Residency and data lifecycle documented.

## Evidence to collect

- schema/migrations for tenant keys/indexes/RLS
- auth middleware/policies
- routing code/config
- queue/job payloads and workers
- cache key format
- storage path/bucket policies
- rate limit/quota config
- tests for cross-tenant access and provisioning
- runbooks/docs for onboarding/offboarding/restore
