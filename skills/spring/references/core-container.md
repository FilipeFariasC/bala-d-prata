# Spring core and container

## Dependency injection

- Constructor injection with `final` fields; no field injection.
- Inject interfaces/abstractions; keep beans focused and small.
- Avoid circular dependencies; they indicate boundary/design problems.
- Use qualifiers sparingly; prefer named, role-specific beans.

## Configuration

- `@ConfigurationProperties` with validation for grouped config; prefer records (Java 17+) or immutable classes.
- Profiles for environments; fail fast on invalid/missing required config.
- Secrets from environment/secret manager, never code or committed config.
- Externalize environment-specific values; no magic constants in code.

## Bean lifecycle and scopes

- Understand singleton default; no mutable request/user state in singletons.
- Use request/session/prototype scope only when lifecycle requires it; document it.
- `@PostConstruct`/`InitializingBean` for initialization; avoid heavy work in constructors.
- Graceful shutdown and disposal callbacks for resources.

## Proxies and AOP

- `@Transactional`, `@Async`, `@Cacheable`, and security annotations rely on proxies.
- Self-invocation bypasses proxies; separate bean or use explicit template/API.
- Keep aspect behavior explicit; hidden retries/caching create surprising semantics.

## Transactions

- Boundary at service/use-case method; public methods; set propagation/isolation/readOnly intentionally.
- No external I/O (HTTP, messaging, file) inside a transaction; use outbox for reliability.
- Understand rollback rules and exception translation.

## Events

- Application events for in-process decoupling; `@TransactionalEventListener` for post-commit effects.
- Bounded listeners; explicit error handling; no unbounded in-memory queues.
- Durable async work belongs on a broker with idempotency and DLQ.

## Profiles and environments

- Separate dev/test/staging/prod config; no shared secrets or data.
- No production data in non-production tests; use synthetic/anonymized fixtures.
- Document required env vars with `.env.example` placeholders only.
