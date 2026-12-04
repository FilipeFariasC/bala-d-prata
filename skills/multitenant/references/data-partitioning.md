# Data Partitioning

## Strategies

| Strategy | How | Pros | Cons |
|---|---|---|---|
| Shared schema | `tenant_id` column on tenant tables | simple, cheap, scalable onboarding | requires perfect scoping; noisy neighbor |
| Schema-per-tenant | one schema/namespace per tenant | stronger logical separation | migration complexity, connection/catalog overhead |
| Database-per-tenant | one DB per tenant | strong isolation, easy per-tenant restore | fleet ops, cost, connection limits |
| Instance-per-tenant | dedicated app + DB/runtime | strongest isolation | highest cost/ops |

## Shared-schema rules (default pool)

- `tenant_id` on every tenant-scoped table.
- Primary/unique constraints include tenant where business uniqueness is tenant-local.
- Composite indexes start with `tenant_id` for tenant-filtered queries.
- Foreign keys include tenant key for same-tenant integrity when feasible.
- No unscoped admin query paths exposed to tenant runtime.
- ORM/global scopes are helpers, not the only defense.

## PostgreSQL RLS

- Enable RLS on tenant tables.
- Policy uses trusted session variable set by app (`SET LOCAL app.tenant_id = ...`) inside transaction.
- Use a limited DB role (not table owner/superuser bypass role).
- Test: same-tenant allowed, cross-tenant denied, missing tenant context denied.
- Watch connection pooling: session vars leak across pooled connections if not reset.

## Sharding and partitioning

- Partition by tenant/hash/time when justified.
- Cell/shard key must be present in routing and data access.
- Avoid cross-shard transactions.
- Rebalancing requires tenant placement map and dual-routing window.

## Migrations

- Expand/contract; backward-compatible reads/writes.
- Per-tenant migrations for silo/db-per-tenant: track version per tenant.
- Pool migrations: lock-safe, batched backfills, throttled.
- Rollback plan for schema and data.

## Backup, restore, deletion

- Define RPO/RTO per tier.
- Pool: tenant-scoped restore may require logical export/replay; test it.
- Silo: per-tenant snapshot/restore is easier.
- Deletion/export: locate all tenant data (DB, object storage, search, cache, logs, backups where required).
- Use tombstones to prevent reactivation/routing to deleted tenant.

## Residency

- Store data in required region/cell.
- Control plane metadata may be global; classify and document.
- Cross-region replication must respect residency policy.
