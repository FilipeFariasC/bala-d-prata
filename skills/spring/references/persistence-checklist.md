# Persistence checklist

## Modeling
- [ ] Entities are persistence models, not API DTOs.
- [ ] Aggregate boundaries clear; avoid giant entity graphs.
- [ ] `equals`/`hashCode` correct for entity identity; no Lombok `@Data` on entities.
- [ ] Use records/DTOs outside persistence layer.

## Queries and performance
- [ ] N+1 identified and fixed (fetch join/entity graph/projection/batch).
- [ ] Pagination for unbounded reads; no `findAll` on large tables.
- [ ] Indexes exist for frequent filters/joins/sorts; query plan checked for hot paths.
- [ ] Bulk operations use JDBC/batch where appropriate.

## Transactions
- [ ] `@Transactional` at service/use-case boundary.
- [ ] Propagation/isolation/readOnly set intentionally.
- [ ] No external I/O inside transaction.
- [ ] Optimistic locking (`@Version`) for concurrent updates where needed.
- [ ] Rollback rules understood.

## Migrations and data
- [ ] Flyway/Liquibase migrations versioned and tested.
- [ ] No `ddl-auto=update/create-drop` in production.
- [ ] Expand -> migrate -> contract for breaking schema changes.
- [ ] Backfill/idempotency/rollback considered.

## Testing
- [ ] Testcontainers for real DB parity.
- [ ] H2 only for simple slices with documented differences.
- [ ] Migration tests run in CI.