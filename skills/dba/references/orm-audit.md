# ORM Audit

## General

ORMs improve productivity but can hide expensive SQL. Audit generated SQL, query counts, transaction boundaries, and loading behavior.

## Common pitfalls

| Pitfall | Signal | Fix |
|---|---|---|
| N+1 | many similar queries per request | eager load, batch, join fetch, projection |
| Over-fetching | `SELECT *`, large entities | projection/DTO, select needed fields |
| Lazy load in loop/serialization | unexpected queries, N+1 | explicit fetch plan, DTO boundary |
| Missing pagination | unbounded list endpoints | limit/offset or keyset, max page size |
| Cartesian explosion | join fetch multiple collections | separate queries/batch, EntityGraph carefully |
| Long transaction | @Transactional around I/O | narrow tx boundary, outbox |
| Implicit flush/write | extra queries | understand ORM unit of work |
| Migration drift | ORM model != DB schema | migration discipline, CI checks |

## ORM-specific notes

- **JPA/Hibernate:** check `@Transactional`, fetch type, EntityGraph, batch size, `@Version`, N+1 logs/stats, DTO projections, `open-in-view`.
- **Prisma:** review `include/select`, N+1, raw queries, migrations, connection pool.
- **TypeORM/Sequelize:** eager relations, query builder, transaction handling, migrations.
- **ActiveRecord:** `includes/preload/eager_load`, scopes, callbacks in tx, strong_migrations.
- **SQLAlchemy/Django:** `select_related/prefetch_related`, session scope, autoflush, query logging.

## Audit method

- Capture SQL logs in dev/test for key flows.
- Compare ORM query count and shape against expected.
- Verify indexes exist for generated predicates/joins.
- Review migration files for lock/compatibility risk.