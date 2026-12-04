# Zero-Downtime Migrations

## Principles

- **Expand/contract:** additive schema → compatible code → backfill → switch reads/writes → remove old.
- **Small batches:** avoid large transactions and long locks.
- **Idempotent/resumable:** backfills and scripts can be safely retried.
- **Observable:** measure lock waits, replication lag, error rate, query latency.
- **Rollback-aware:** define stop criteria and rollback before execution.

## Risky operations

| Operation | Risk | Safer pattern |
|---|---|---|
| Add column with volatile default | table rewrite/lock on some engines | add nullable/defaultless, backfill, set default/NOT NULL later |
| Change column type | rewrite/lock/cast failure | add new column, dual write, backfill, switch, drop old |
| Rename column/table | app break | add new, dual write/read, remove old after deploy window |
| Add NOT NULL | full scan/failure | add check constraint NOT VALID then validate; or backfill then constrain |
| Add index on large table | write lock | `CREATE INDEX CONCURRENTLY` (PG) / online/algorithm options where supported |
| Drop column/table | app/runtime break | remove code references first; drop after observation window |
| Large backfill | load/locks/replication lag | batched by PK range/time, throttled, idempotent |

## Deployment sequencing

1. Deploy DB-compatible additive change.
2. Deploy app that writes new+old (if needed).
3. Backfill in batches.
4. Deploy app that reads new.
5. Stop writing old; observe.
6. Contract/remove old in later release.

## Rollback

- Additive expand is usually reversible.
- Backfill/data transform may be irreversible; take backup/snapshot and define reconciliation.
- Contract phase is hard to roll back; only after confidence window.
- Never edit applied migrations in shared environments; create forward fix.

## Tooling notes

- **Flyway/Liquibase:** versioned migrations, checksums, status/info, out-of-order policy explicit.
- **Rails/ActiveRecord:** strong_migrations style checks, `db:migrate:status`, avoid unsafe `change`.
- **Prisma:** `migrate status/deploy`, watch shadow DB and drift; review generated SQL.
- **Alembic/Django:** autogenerate review; explicit data migrations; reversible where possible.

## Checklist

- [ ] Lock/rewrites assessed per engine/version.
- [ ] App compatibility during rollout.
- [ ] Backfill batched, idempotent, throttled.
- [ ] Verification query/metrics defined.
- [ ] Rollback/stop criteria defined.
- [ ] Tested on production-like volume.