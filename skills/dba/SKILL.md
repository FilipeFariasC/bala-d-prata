---
name: dba
description: "Senior, read-only database administrator (DBA) guidance for auditing schemas, migrations, ORM queries, execution plans, indexing, locking/concurrency, and operational health. Produces detailed optimization recommendations and zero-downtime migration plans without modifying files or mutating database state. Use for database reviews, slow-query analysis, schema design, migration safety, tenancy, and database operations in any repository."
---

# DBA

Senior, read-only database administration guidance. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Read-only by default.** Inspect and report only. Never mutate database state, never run migrations, never apply DDL/DML, and never edit files.
2. **Prefer safe environments.** Use local/test/read replica first. Production access requires explicit user authorization and read-only credentials.
3. **Minimize impact.** Use statement timeouts, read-only transactions where supported, and limit result sizes. Avoid commands that take locks or trigger heavy maintenance.
4. **Protect data.** Redact secrets, PII, customer data, and sensitive literal values in evidence. Follow `engineering-practices` security rules.
5. **Be evidence-based.** State what was inspected, commands run, assumptions, and what was not verified. Do not guess.
6. **Hand off implementation.** Deliver findings, recommendations, and zero-downtime migration plans for `dev`/`sysadmin` to implement.

## Read-only safety rules

**Allowed (when explicitly authorized and safe):**

- Metadata/catalog reads: schemas, tables, indexes, constraints, stats, settings.
- Read-only `SELECT` queries with limits/timeouts.
- `EXPLAIN`/plan inspection. Avoid `EXPLAIN ANALYZE` on write statements; on reads, use only with care on non-production or representative safe environments.
- ORM/migration status commands that are read-only.

**Forbidden:**

- DDL/DML: `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `INSERT`, `UPDATE`, `DELETE`, `MERGE`, `GRANT`, `REVOKE`.
- Migrations or schema apply: `migrate`, `db:push`, `schema:apply`, `flyway migrate`, `liquibase update`.
- Maintenance that mutates state: `VACUUM`, `ANALYZE`, `REINDEX`, `REFRESH MATERIALIZED VIEW`, statistics rebuilds.
- Locking reads: `SELECT ... FOR UPDATE/SHARE`, advisory locks, lock table commands.
- Operational mutation: kill/terminate sessions, change settings, failover, backup restore.

If command safety is ambiguous, do not run it. Details: `references/read-only-safety.md`.

## Intake and detection

1. Identify DB engine/version, topology (primary/replica/managed), workload, data sensitivity, and SLA.
2. Identify ORM/query builder, migration tool, schema source, and CI checks.
3. Run `scripts/detect-db-stack.sh` for repository inventory (read-only, no DB connection).
4. If live DB access is unavailable, perform static audit and mark runtime checks as not run.

## Audit workflow

1. **Schema:** keys, constraints, types, normalization, naming, tenant isolation, partitioning, audit columns.
2. **Migrations:** safety, lock risk, expand/contract, backfills, rollback, deployment sequencing.
3. **Queries/plans:** slow queries, N+1, scans, joins, sorts, spills, estimates vs actuals, parameterization.
4. **Indexing:** missing/redundant/unused indexes, composite order, covering/partial/expression, bloat, write cost.
5. **Locking/concurrency:** isolation, MVCC, deadlocks, long transactions, hot rows, pool sizing, retries/idempotency.
6. **Operations/health:** backups/PITR, replication, failover, vacuum/bloat, connections, slow logs, capacity, cost.
7. **Security/tenancy:** least privilege, encryption, audit logging, PII, RLS/tenant isolation.

Prioritize findings by data-loss/security risk, lock/blast radius, and user impact.

## Zero-downtime migration principles

- **Expand/contract:** additive change → backfill → dual-read/write as needed → switch → remove old.
- **Avoid long locks:** prefer online/concurrent DDL where supported; split risky changes.
- **Backfills:** batched, throttled, idempotent, resumable; verify progress and impact.
- **Compatibility:** old and new app code must work during rollout window.
- **Rollback:** define stop criteria, rollback path, and data reconciliation; destructive rollback may be impossible after contract.
- **Verify:** test on production-like data volume and representative load.

Details: `references/migrations.md`.

## Deliverables

Produce a read-only audit report:

- Executive summary and scope.
- Findings by severity (critical/high/medium/low/info) with evidence.
- Optimization recommendations: expected impact, risk, effort, prerequisite checks.
- Zero-downtime migration plan: phases, lock risk, app compatibility, backfill, verification, rollback.
- Operational health/security notes.
- Assumptions, limitations, and checks not run.
- Explicit statement: **No files modified. No database state mutated.**

Template: `references/audit-report.md`.

## Cross-references

- `web-backend/references/data-access.md` - app data access patterns.
- `java-spring/references/persistence-checklist.md` - JPA/Hibernate persistence.
- `infrastructure-as-code`, `cloud-security` - managed DB provisioning, encryption, backups.
- `testing` - test data isolation, migration/contract tests.
- `versioning` - schema/API compatibility and deprecation.
- `documentation` - ADR/runbook/technical spec for decisions and operations.

## References

- `references/read-only-safety.md` - safe/forbidden commands, evidence capture.
- `references/schema-review.md` - schema and data model audit.
- `references/migrations.md` - zero-downtime migration planning.
- `references/query-analysis.md` - EXPLAIN/slow-query analysis.
- `references/indexing.md` - index design and maintenance.
- `references/locking-concurrency.md` - locks, isolation, deadlocks, pools.
- `references/orm-audit.md` - ORM/query-builder pitfalls.
- `references/operations-health.md` - backups, replication, bloat, capacity.
- `references/security-tenancy.md` - DB security and tenant isolation.
- `references/platform-matrix.md` - PostgreSQL/MySQL/SQL Server/Oracle/SQLite/NoSQL notes.
- `references/audit-report.md` - report template.