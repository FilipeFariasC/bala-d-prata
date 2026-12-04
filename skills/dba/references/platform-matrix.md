# Platform Matrix

## PostgreSQL

- Strong MVCC; watch bloat/vacuum/autovacuum.
- `EXPLAIN (ANALYZE, BUFFERS)` for read-only in safe env.
- Online index: `CREATE INDEX CONCURRENTLY` (cannot run inside transaction block).
- Lock risk: `ALTER TABLE` can take `ACCESS EXCLUSIVE`; use expand/contract.
- RLS for tenant isolation; `pg_stat_statements` for query stats.
- Settings: `statement_timeout`, `lock_timeout`, `idle_in_transaction_session_timeout`.

## MySQL / MariaDB

- InnoDB engine; understand clustered index/PK behavior.
- Online DDL varies by version/operation (`ALGORITHM=INPLACE/INSTANT`, `LOCK=NONE`).
- Metadata locks can block; keep transactions short.
- `EXPLAIN ANALYZE` available in newer versions; check safety.
- Replication modes and lag matter for read scaling.

## SQL Server

- Lock escalation possible; monitor waits/deadlocks.
- Online index operations (`ONLINE=ON`) edition/version dependent.
- Isolation levels include RCSI/Snapshot; understand tempdb impact.
- Query Store useful for plan regression.

## Oracle

- Mature optimizer/statistics; plan management/stability important.
- Online DDL/index operations available in many cases; check edition/licensing.
- Undo/redo and long-running transactions have operational impact.
- Partitioning and RLS/VPD powerful but require care.

## SQLite

- Simple/local/embedded; single-writer limitations.
- Good for tests/local; beware production concurrency assumptions.
- Limited ALTER TABLE; migrations often require table rebuild pattern.

## NoSQL / NewSQL caveats

- Data model/query patterns are primary; denormalization common.
- Consistency model varies (eventual/strong); understand read/write guarantees.
- Indexing and partition keys critical; avoid hot partitions.
- Migrations are application/data-shape migrations; plan compatibility.
- Use engine-specific docs/tools; do not apply relational assumptions blindly.