# Spring anti-patterns

For Java-only anti-patterns (`Optional.get()`, `double` money, unbounded threads, etc.), load the `java` skill.

| Anti-pattern | Why it hurts | Prefer |
|---|---|---|
| Field injection | Hides dependencies, hard to test | Constructor injection with `final` fields |
| `@Transactional` self-invocation | Proxy bypassed, transaction not applied | Separate bean or explicit transaction template |
| External I/O inside transaction | Long locks, timeouts, inconsistency | Move I/O outside; outbox for messaging |
| `ddl-auto=update` in prod | Uncontrolled schema drift/data loss | Flyway/Liquibase migrations |
| N+1 queries | Performance collapse under load | Fetch join/entity graph/projection/batch |
| Exposing JPA entities | Leaks persistence, lazy-load issues, security risk | DTOs and explicit mapping |
| `@Data` on JPA entities | Broken `equals`/`hashCode`, lazy traps | Careful entity identity; DTOs outside persistence |
| `@SpringBootTest` everywhere | Slow, brittle tests | Unit/slice tests; full context only when needed |
| `Thread.sleep` in tests | Flaky, slow | Awaitility, fixed `Clock`, deterministic signals |
| H2 as production parity | False confidence | Testcontainers with real DB |
| Blocking reactive event loop | Latency spikes, deadlocks | Reactive drivers or bounded elastic with care |
| Retrying non-idempotent ops | Duplicate side effects | Idempotency keys, outbox, dedupe |
| No timeouts | Thread exhaustion, cascading failure | Timeouts on HTTP, DB, messaging, locks |
| `javax`/`jakarta` mix | Runtime/classpath errors | Single namespace matching Boot version |
| Security 5 config on Security 6 | Broken/insecure config | `SecurityFilterChain` lambda DSL |
| Gateway as business logic | Hidden coupling, hard to test | Keep gateway thin |
| Shared DB as integration contract | Tight coupling, schema breakage | Explicit APIs/events with contracts |
| Ignoring EOL/deprecations | Security and upgrade debt | Track support windows; migrate incrementally |
