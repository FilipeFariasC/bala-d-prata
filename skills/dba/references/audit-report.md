# DBA Audit Report Template

## Report structure

```markdown
## Executive summary
- Scope:
- Engine/version/environment:
- Overall risk:
- No files modified. No database state mutated.

## Evidence inspected
- Repo/config/migrations/ORM files:
- Runtime checks run (read-only):
- Runtime checks not run (reason):

## Findings

| ID | Severity | Area | Finding | Evidence | Impact | Recommendation |
|---|---|---|---|---|---|---|
| DB-001 | High | Indexing | Missing index on ... | EXPLAIN shows seq scan ... | p95 latency, CPU | Add composite index ... |

Severity: Critical (data loss/security/outage), High, Medium, Low, Info.

## Optimization recommendations

For each recommendation:
- **What:** change proposed.
- **Why:** evidence and expected impact.
- **Risk:** lock/write amplification/compatibility.
- **Effort:** small/medium/large.
- **Prerequisites:** stats, backup, staging test, peak window.

## Zero-downtime migration plan

| Phase | Change | App compatibility | Lock risk | Backfill | Verification | Rollback/stop |
|---|---|---|---|---|---|---|

Include expand/contract sequencing, batching/throttling, and observation window.

## Operational health

- Backups/PITR:
- Replication/failover:
- Bloat/vacuum/stats:
- Connections/pool:
- Monitoring/alerts:
- Cost/capacity:

## Security and tenancy

- Access control:
- Encryption/secrets:
- PII/audit:
- Tenant isolation:

## Assumptions and open questions

## Handoff

- Suggested owner: `dev` for app/query/migration code, `sysadmin` for DB infra/config.
- Required before implementation: ...
``` 

## Quality bar

- Findings cite evidence (file, query, plan node, metric, catalog view).
- Recommendations include risk and rollback.
- No vague "add index" without columns/order/why.
- No mutation performed.