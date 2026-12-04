# Read-Only Safety

## Default posture

Assume no permission to mutate. Inspect only. When live DB access is involved, require explicit user authorization, read-only credentials, and a safe target (local/test/read replica preferred).

## Allowed checks (with care)

| Check | Notes |
|---|---|
| Schema/catalog metadata | `information_schema`, `pg_catalog`, `sys.*`, `SHOW` commands; read-only |
| Query plans | `EXPLAIN` preferred. `EXPLAIN ANALYZE` only for read-only SELECT on safe environment; never on INSERT/UPDATE/DELETE/MERGE |
| Read-only SELECT | Use `LIMIT`, timeouts, and narrow projections; avoid full table scans on prod |
| Migration status | `flyway info`, `liquibase status/history`, `rails db:migrate:status`, `prisma migrate status` (verify command is read-only in tool version) |
| DB settings/stats views | Read-only; may expose sensitive info - redact |

## Forbidden

- Any DDL: `CREATE/ALTER/DROP/TRUNCATE/RENAME/COMMENT` that mutates.
- Any DML: `INSERT/UPDATE/DELETE/MERGE/UPSERT/COPY FROM`.
- Migration apply: `migrate`, `db:migrate`, `db:push`, `schema sync`, `liquibase update`.
- Maintenance: `VACUUM`, `ANALYZE`, `REINDEX`, `CLUSTER`, `REFRESH MATERIALIZED VIEW`.
- Locking: `SELECT ... FOR UPDATE/SHARE/NOWAIT/SKIP LOCKED`, `LOCK TABLE`, advisory locks.
- Session/control mutation: `pg_terminate_backend`, `KILL`, `SET GLOBAL/PERSIST`, failover commands.
- Privilege/data export mutation: `GRANT/REVOKE`, writes to files/tables.

## Safe session practices

- Use read-only transaction where supported: `BEGIN READ ONLY; ... ROLLBACK;` or `SET TRANSACTION READ ONLY`.
- Set statement timeout: PostgreSQL `SET LOCAL statement_timeout='5s'`; MySQL `MAX_EXECUTION_TIME`; SQL Server `SET LOCK_TIMEOUT`.
- Set transaction read-only/replica connection if available.
- Limit rows and columns; avoid `SELECT *` on large tables.
- Redact literals, PII, secrets, tokens, and customer identifiers in reports.

## Evidence

For every runtime check record: environment, engine/version, command, timestamp, read-only confirmation, result summary, and redactions. If not run, state why (no access, not authorized, unsafe, missing tool).