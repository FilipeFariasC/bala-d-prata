# Schema Review

## Keys and integrity

- Every table has a clear primary key (natural or surrogate). Avoid ambiguous composite PKs without reason.
- Foreign keys enforce referential integrity where appropriate; index FK columns used in joins/deletes.
- Unique constraints for business uniqueness; partial unique indexes where needed.
- `NOT NULL` for required fields; defaults explicit.
- Check constraints for invariants (status, ranges, enums where appropriate).

## Types and modeling

- Use correct types: `timestamptz` for instants, `numeric` for money, `uuid`/`bigint` for IDs as appropriate, `jsonb` only when flexible document is needed.
- Avoid overloading columns; avoid EAV unless justified.
- Normalize to reduce inconsistency; denormalize only with measured need and maintenance plan.
- Soft delete: include `deleted_at`/status, partial indexes, and query discipline; consider retention/GDPR.

## Naming and conventions

- Consistent snake_case or project convention; avoid reserved words.
- Name constraints/indexes predictably for migrations and debugging.
- Table/column names reflect domain meaning.

## Multi-tenancy and partitioning

- Tenant key present on tenant-scoped tables; composite indexes start with tenant key when appropriate.
- Enforce tenant isolation at app layer and, where supported, with RLS.
- Partition large tables by time/tenant/hash when justified; document pruning, retention, and migration impact.

## Audit and lifecycle

- `created_at`, `updated_at` as needed; `created_by`/audit trail where required.
- Retention/archive strategy for large/audit tables.
- Avoid unbounded growth: logs/events/sessions need TTL/partitioning/archive.

## Anti-patterns

- Missing FKs/unique constraints for core invariants.
- Using `varchar` for everything; storing money as float.
- No tenant key/index in multi-tenant tables.
- Wide nullable tables with unclear meaning.
- JSON blobs for relational query-heavy data without indexes/constraints.