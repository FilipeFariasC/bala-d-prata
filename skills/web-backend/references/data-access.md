# Data Access

## Queries

- Parameterized queries/ORM bindings always; no string interpolation.
- Select only needed fields for hot/large queries.
- Paginate lists; enforce max limits.
- Detect N+1 queries in dev/test (`bullet`, logs, query counters).

## Indexes and plans

- Add indexes based on real query patterns and `EXPLAIN`.
- Avoid over-indexing write-heavy tables; measure.
- Watch full table scans, sort spills, and slow queries.

## Transactions and consistency

- Use transactions for invariants; keep them short.
- Set isolation level intentionally; understand anomalies.
- Optimistic locking (`version`/`lock_version`) for concurrent updates where needed.
- Avoid external HTTP calls inside DB transactions.

## Migrations

- Expand/migrate/contract for zero-downtime changes.
- Backward-compatible code before destructive schema removal.
- Back up and test rollback/restore for risky migrations.
- Never edit applied migrations in shared environments; create new migrations.

## Multi-tenancy

- Scope every query by tenant/org; enforce at data access layer.
- Test cross-tenant access (IDOR) explicitly.
- Index tenant keys; consider row-level security where supported.
