# Anti-patterns

| Anti-pattern | Why it hurts | Prefer |
|---|---|---|
| Field injection | Hides dependencies, hard to test | Constructor injection with `final` fields |
| `@Transactional` self-invocation | Proxy bypassed, transaction not applied | Separate bean, or explicit transaction template |
| External I/O inside transaction | Long locks, timeouts, inconsistency | Move I/O outside; outbox for messaging |
| `ddl-auto=update` in prod | Uncontrolled schema drift/data loss | Flyway/Liquibase migrations |
| N+1 queries | Performance collapse under load | Fetch join/entity graph/projection/batch |
| Exposing JPA entities | Leaks persistence, lazy-load issues, security risk | DTOs and explicit mapping |
| `@Data` on JPA entities | Broken `equals`/`hashCode`, lazy traps | Careful entity identity; DTOs/records outside persistence |
| `@SpringBootTest` everywhere | Slow, brittle tests | Unit/slice tests; full context only when needed |
| `Thread.sleep` in tests | Flaky, slow | Awaitility, fixed `Clock`, deterministic signals |
| H2 as production parity | False confidence | Testcontainers with real DB |
| Broad `catch (Exception)` | Hides bugs, poor handling | Specific exceptions; preserve cause |
| `Optional.get()` | Runtime failure | `orElseThrow`, `map`, `ifPresentOrElse` |
| Returning `null` collections | NPEs, defensive clutter | Empty collection/`Optional` as appropriate |
| `double` for money | Rounding errors | `BigDecimal` with explicit scale/rounding |
| `Date`/`Calendar` | Mutable, timezone bugs | `java.time` in UTC with explicit zones |
| `System.out`/concatenated logs | No structure, poor performance | SLF4J parameterized logging |
| Secrets/PII in logs | Security/compliance incident | Redaction; structured safe fields |
| Unbounded pools/queues | OOM, latency collapse | Bounded queues, timeouts, rejection policy |
| Blocking reactive event loop | Latency spikes, deadlocks | Reactive drivers or `boundedElastic` with care |
| Retrying non-idempotent ops | Duplicate side effects | Idempotency keys, outbox, dedupe |
| No timeouts | Thread exhaustion, cascading failure | Timeouts on HTTP, DB, messaging, locks |
| `javax`/`jakarta` mix | Runtime/classpath errors | Single namespace matching Boot version |
| Security 5 config on Security 6 | Broken/insecure config | `SecurityFilterChain` lambda DSL |
| Ignoring EOL/deprecations | Security and upgrade debt | Track support windows; migrate incrementally |