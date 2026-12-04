# Security and Isolation

## Threat model

| Threat | Control |
|---|---|
| Cross-tenant IDOR/BOLA | tenant-scoped authorization on every object/action |
| Tenant spoofing | derive tenant from trusted auth/routing; ignore untrusted tenant headers |
| Missing tenant filter | ORM scoping + DB constraints/RLS + tests |
| Routing hijack / domain takeover | domain verification, cert management, tombstones |
| Cache/queue key collision | tenant namespace in keys/partitions |
| Admin abuse | least privilege, JIT access, MFA, audit, approval |
| Tenant enumeration | uniform responses, rate limits, no existence leaks |
| Data residency violation | placement controls, storage policies, audited replication |
| Noisy-neighbor DoS | quotas, bulkheads, rate limits, cells |

## Authorization

- Authenticate principal.
- Resolve tenant membership and role.
- Bind tenant context to request.
- Authorize action on tenant and resource (`tenant_id` + resource owner + permission).
- Deny by default.

## Data isolation controls

- App-layer tenant filter on every query/command.
- DB-layer constraints and RLS where supported.
- Tenant-scoped object storage prefixes/policies.
- Tenant-scoped search indexes/filters.
- Encryption in transit and at rest.
- Per-tenant keys for regulated/silo tiers when required.

## Testing

- Positive: tenant A can access tenant A resources.
- Negative: tenant A cannot read/write/delete tenant B resources by ID tampering.
- Routing: wrong host/domain cannot access another tenant.
- Jobs/queues: worker cannot process payload for wrong tenant context.
- Cache: keys are tenant-namespaced.
- Admin: support actions audited and scoped.

## Audit and privacy

- Log tenant ID, actor, action, target, result, correlation ID.
- No secrets/PII in logs.
- Data subject requests must locate tenant-scoped data across stores.
- Retention/deletion policy documented and tested.
