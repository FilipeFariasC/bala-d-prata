# Decision guides

## JPA vs JDBC/JdbcClient/jOOQ
- **JPA:** rich aggregates, domain relationships, caching, optimistic locking, moderate query complexity.
- **JDBC/JdbcClient/jOOQ:** simple CRUD, bulk operations, reporting, complex SQL, performance-sensitive paths.
- **Rule:** pick per use case; do not force one tool everywhere.

## Monolith vs microservices
- **Modular monolith first:** one deployable, strong module boundaries, simpler ops.
- **Microservices:** only with independent deployment/scaling/ownership needs, mature platform, observability, and contract discipline.
- **Cost:** network, data consistency, testing, deployment, debugging.

## Virtual threads vs reactive
- **Virtual threads (Java 21+):** blocking I/O, simpler code, existing imperative stack, moderate/high concurrency with limits.
- **Reactive:** streaming, backpressure, high fan-out, non-blocking end-to-end stack.
- **Caveats:** do not pool virtual threads; limit concurrency; Java 21 pinning; avoid blocking reactive event loop.

## Records vs classes
- **Records:** immutable data carriers, DTOs, value objects.
- **Classes:** behavior-rich domain objects, mutable state, JPA entities, inheritance.
- **Never:** JPA entities as records.

## DTO vs entity
- **DTO:** API/input/output boundaries, versioning, security shaping.
- **Entity:** persistence model.
- **Rule:** always map explicitly at boundaries.

## Testcontainers vs H2
- **Testcontainers:** production-like DB behavior, migrations, constraints, queries.
- **H2:** simple slice tests only, with documented differences.
- **Rule:** do not claim production parity with H2.

## Caching
- Cache only after measurement.
- Define key, TTL, invalidation, consistency, stampede protection.
- Never cache secrets or incorrectly scoped user data.