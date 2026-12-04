---
name: java-spring
description: "Senior Java and Spring development guidance for architecture, implementation, review, testing, security, performance, and operations. Use when working on Java/Spring projects, selecting or upgrading Java/Spring versions (Java 8 through current LTS, Spring Boot 2.7/3.x/4.x), reviewing Spring code, or debugging Spring applications."
---

# Java Spring

Senior guidance for Java and Spring work. This skill complements repository
rules; it does not replace them. Apply `core-design-values`,
`engineering-practices`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the stack before advising.** Read `pom.xml`, `build.gradle(.kts)`,
   `settings.gradle(.kts)`, `gradle.properties`, `.java-version`, `.sdkmanrc`,
   wrappers, and CI matrix. Identify Java target (`java.version`,
   `maven.compiler.release`, toolchain, `sourceCompatibility`), Spring Boot
   BOM/parent, Spring Framework, Security, Data, and test library versions.
   `scripts/detect-stack.sh` can help.
2. **Apply the compatibility gate.** Never suggest language or framework APIs
   newer than the project target. Check `javax` vs `jakarta`, Security 5/6/7,
   Boot 2.7/3.x/4.x. Preview features require explicit approval and verified JEP
   status.
3. **Project conventions first.** Follow existing package structure, naming,
   build, test style, and configuration. If none exists, recommend with
   tradeoffs.
4. **Verify with evidence.** Run the project's `./mvnw verify` or
   `./gradlew check`, or targeted tests; report actual results. Never claim
   unchecked success.
5. **Record decisions.** Version choices, migration steps, risks, rollback path,
   and what was not tested.

## Version model

Not Java-version exclusive. Detect the target and apply matching rules.
Detailed guidance covers Java 8 through current LTS; newer non-LTS releases are
project-specific.

| Java | Status | Key features | Spring baseline | Notes |
|---|---|---|---|---|
| 8 | LTS, EOL risk | lambdas, streams, `Optional`, `java.time` | Boot 2.7 / Framework 5 | `javax`; no `var`/records/text blocks |
| 11 | LTS | `var`, `HttpClient`, `String`/`Files` APIs | Boot 2.7 | `javax`; no records |
| 17 | LTS | records, sealed, text blocks, pattern `instanceof` | Boot 3.x / Framework 6 | `jakarta`; Security 6 |
| 21 | LTS | virtual threads, switch/record patterns, sequenced collections | Boot 3.2+ | pinning caveat on 21 |
| 25 | current LTS | scoped values, structured concurrency, compact source, module imports | Boot 4.x / Framework 7 | verify JEP status |
| 26+ | non-LTS | project-specific | Boot 4.x | only if targeted; verify release notes |

| Boot | Java | Framework | Security | Namespace | Notes |
|---|---|---|---|---|---|
| 2.7 | 8+ | 5.3 | 5.7 | `javax` | last 2.x; EOL risk |
| 3.x | 17+ | 6.x | 6.x | `jakarta` | native, observation, RestClient/JdbcClient 3.2+ |
| 4.x | 17+ | 7.x | 7.x | `jakarta` | JSpecify, API versioning, modular starters |

Rules: use the project BOM; never mix `javax`/`jakarta`; upgrade incrementally;
never treat preview features as final. Details: `references/java-version-matrix.md`,
`references/spring-version-matrix.md`, `references/upgrade-playbooks.md`.

## Architecture and design

- Start with a modular monolith; microservices only when independent deployment,
  scaling, or ownership justifies the cost.
- Package by feature/domain; layers inside modules. Avoid package-by-layer
  sprawl.
- Keep domain logic independent of Spring/JPA where practical; ports/adapters;
  dependency rule. Enforce boundaries with ArchUnit.
- DTOs at API boundaries; never expose JPA entities; map explicitly.
- `@ConfigurationProperties` with validation; profiles for environments; fail
  fast on bad config.
- Record significant decisions and tradeoffs; avoid speculative abstraction.

## Java language and code quality

- Target only the configured Java version.
- Prefer immutability; records for data carriers; sealed types for closed
  hierarchies; pattern matching where finalized.
- `Optional` for return types, not fields/parameters; no `Optional.get()`
  without check; return empty collections, not `null`.
- Streams for transformations; no side effects; avoid `parallelStream` over I/O.
- `BigDecimal` for money; `java.time` in UTC with explicit zones; UTF-8
  explicitly.
- Domain-specific exceptions; no broad catches; preserve causes; no exceptions
  for control flow.
- SLF4J parameterized logging; no `System.out`; no secrets/PII.
- No static mutable state; composition over inheritance; small cohesive types.
- Concurrency: immutable data, `java.util.concurrent`, bounded queues, timeouts.

## Spring core and web

- Constructor injection; `final` fields; no field injection.
- `@ConfigurationProperties` for grouped config; validate at startup.
- `@Transactional` at service/use-case boundary; public methods; understand
  self-invocation/proxies; set propagation/isolation/readOnly; no external I/O
  inside a transaction.
- Events: `@TransactionalEventListener`; outbox for reliability.
- REST: validation, RFC 9457 `ProblemDetail`, correct status codes, pagination,
  versioning, idempotency keys, ETags, explicit CORS; no stack traces to clients.
- HTTP clients: `RestClient` (Boot 3.2+), `WebClient` for reactive,
  `@HttpExchange`; timeouts, pooling, observability; never block event loop.
- Reactive only when justified; no blocking/reactive mixing; handle backpressure.
- Caching: TTL, invalidation, stampede protection; never cache secrets or
  user-specific data incorrectly.
- Actuator: expose only what is needed; secure it; readiness/liveness.

## Persistence and transactions

- JPA for aggregates/complex domain; JDBC/`JdbcClient`/jOOQ for simple, bulk, or
  reporting queries. Do not force JPA everywhere.
- Entities are persistence models, not API models.
- Watch lazy loading and N+1; fetch joins/entity graphs, projections, pagination.
- Transactions: boundaries, rollback rules, optimistic locking (`@Version`),
  isolation, read-only.
- HikariCP sizing/timeouts/leak detection; do not guess pool size.
- Migrations with Flyway/Liquibase; no `ddl-auto=update` in production;
  expand -> migrate -> contract.
- Indexes and query plans; avoid full scans; batch writes.
- Test against the real database (Testcontainers); H2 only for simple slices
  with documented differences. Details: `references/persistence-checklist.md`.

## Security

- `SecurityFilterChain` (Security 6+), lambda DSL, `authorizeHttpRequests`,
  `@EnableMethodSecurity`/`@PreAuthorize`. No `WebSecurityConfigurerAdapter` on
  Security 6+.
- OAuth2/OIDC resource server; validate JWT issuer, audience, expiry, signature;
  map scopes/authorities correctly.
- CSRF for browser sessions; stateless APIs only with justification; explicit
  CORS.
- Password hashing with BCrypt/Argon2; never MD5/SHA.
- Secrets from environment/secret manager; never in code, config, logs, tests.
- Security headers; HTTPS; validate input; encode output; prevent SSRF,
  deserialization, file-upload, path-traversal issues; rate limit.
- Authorization tests, including negative and object-level (IDOR) cases.
- Secure Actuator; dependency scanning/SBOM. Details:
  `references/security-checklist.md`.

## Testing

- Test pyramid: fast unit tests, slices, integration, contract, minimal e2e.
- JUnit 5, AssertJ, Mockito; parameterized/nested tests; tags for slow tests.
- Slices: `@WebMvcTest`, `@DataJpaTest`, `@JsonTest`, `@WebFluxTest`;
  `@SpringBootTest` only when full context is required.
- Boot 3.4+: `@MockitoBean`; `@MockBean` is deprecated.
- Testcontainers for real dependencies; `@ServiceConnection` (Boot 3.1+);
  document Docker/offline image requirements per `local-first`.
- WireMock/MockWebServer for external APIs; contract tests where boundaries
  matter.
- Determinism: fixed `Clock`, Awaitility instead of sleeps, isolated data.
- Cover changed behavior per `quality-assurance`; include negative authz and
  regression tests.
- Never weaken/skip tests to make code pass. Details:
  `references/testing-recipes.md`.

## Observability and operations

- Micrometer metrics with bounded tags; traces via Micrometer Tracing/OTel;
  structured logs with correlation IDs.
- No secrets/PII in logs; meaningful levels.
- Health: liveness/readiness, dependency checks, startup probes, graceful
  shutdown.
- Alerts/SLOs: error rate, latency, saturation; actionable runbooks.
- Deployment: zero-downtime migrations, feature flags, canary/blue-green,
  rollback plan. Details: `references/observability-checklist.md`.

## Performance and resilience

- Measure first: JFR, async-profiler, Micrometer, representative load tests.
- JVM: container awareness, `MaxRAMPercentage`; do not guess GC flags.
- Pools/timeouts everywhere; HikariCP sizing; HTTP client timeouts.
- Caching only after measurement; TTL, invalidation, stampede, consistency.
- Database: indexes, N+1, batching, pagination, query plans.
- Resilience: retries only for idempotent operations, backoff + jitter, circuit
  breakers, bulkheads, rate limits, graceful degradation.
- Idempotency; outbox/inbox; DLQ; schema evolution.
- Virtual threads (Java 21+): blocking I/O, do not pool, limit concurrency with
  semaphores; pinning caveat on 21 (JEP 491 fixed in 24+); structured
  concurrency final in 25. Decide virtual threads vs reactive explicitly.

## Build and dependency hygiene

- Maven/Gradle wrapper; toolchains; reproducible builds.
- Import the Spring Boot BOM; avoid overriding versions without reason.
- Use starters deliberately; exclude unused transitive dependencies.
- Compiler flags: `-parameters`, `-Xlint`; preview features off unless approved.
- Annotation processors aligned; avoid Lombok `@Data` on entities.
- SBOM, vulnerability scanning, license checks.
- CI: build, tests, static analysis, security scans.

## Decision guides

- **JPA vs JDBC/jOOQ:** aggregates/domain -> JPA; simple/bulk/reporting -> JDBC/jOOQ.
- **Monolith vs microservices:** modular monolith first; split only with clear justification.
- **Virtual threads vs reactive:** blocking I/O/moderate concurrency -> virtual threads; high fan-out/streaming/backpressure -> reactive.
- **Records vs classes:** records for immutable data; classes for behavior/mutable state; never records as JPA entities.
- **DTO vs entity:** always separate at boundaries.
- **`@Transactional` location:** service/use-case boundary.
- **Testcontainers vs H2:** Testcontainers for parity; H2 only for simple slices with documented limits.
- **Caching:** only after measurement; define TTL, invalidation, consistency.
- **Native image:** only when startup/memory justifies cost.
- Details: `references/decision-guides.md`.

## Review checklist and anti-patterns

See `references/review-checklist.md` and `references/anti-patterns.md`.

High-signal anti-patterns: field injection; `@Transactional` self-invocation;
long transactions with external calls; `ddl-auto=update` in prod; N+1; exposing
entities; `@Data` on entities; `@SpringBootTest` for everything; sleeps/flaky
tests; broad catches; `Optional.get()`; `null` collections; `double` for money;
`Date`/`Calendar`; secrets/PII in logs; unbounded pools; blocking event loop;
retrying non-idempotent ops; no timeouts; `javax`/`jakarta` mix; Security 5 on
Security 6; staying on EOL versions.