---
name: spring
description: "Applies senior-level Spring Framework (5/6/7) and Spring Boot (2/3/4) standards across Spring Web, Spring Data, Spring Security, Spring Cloud, Spring Batch, and messaging subframeworks. Use when designing, implementing, refactoring, or debugging Spring beans, REST/reactive APIs, JPA/JDBC persistence, OAuth2/JWT security, distributed microservices, or JVM/virtual-thread tuning in Spring applications."
---

# Spring

Senior guidance for Spring Framework 5/6/7 and Spring Boot 2/3/4. Load the
`java` skill for Java version, language, JDK, and JVM guidance; this skill owns
Spring-specific mechanics and compatibility. Complements repository rules; does
not replace them.

## Operating contract

1. **Detect the Spring stack before advising.** Read Boot parent/BOM, Spring Framework/Security/Data/Cloud/Batch versions, Java target, build files, configuration, and CI. `scripts/detect-spring-stack.sh` can help.
2. **Apply the compatibility gate.** Boot 2.7/Framework 5/Security 5 use `javax.*`; Boot 3.x/Framework 6/Security 6 use `jakarta.*`; Boot 4.x/Framework 7/Security 7 use `jakarta.*` with JSpecify/null-safety and API versioning. Verify current docs.
3. **Compose the `java` skill.** Never duplicate Java language rules; cross-reference `java/references/*` for version gates, concurrency primitives, and JVM diagnostics.
4. **Project conventions first.** Follow existing package structure, configuration style, test and security conventions.
5. **Keep domain logic independent of Spring where practical.** Ports/adapters, explicit boundaries, no framework leakage into core rules.
6. **Use managed configuration safely.** `@ConfigurationProperties` with validation, profiles per environment, fail fast on invalid config.
7. **Verify with evidence.** Run project commands (`./mvnw verify`, `./gradlew check`, targeted tests); report actual results.
8. **Secure by default.** Deny-by-default authorization, explicit CORS/CSRF, validated input, no secrets/PII in config/logs/tests.
9. **Operate what you build.** Health, metrics, traces, bounded pools, timeouts, idempotency, rollback plan.
10. **Review is read-only by default.** Implementation requires explicit scope and reversible changes.

## Workflow

1. **Inventory.** Spring modules, versions, Java baseline, build/BOM, config, data stores, security, messaging, tests.
2. **Classify.** New design, implementation, review, upgrade, incident, or performance tuning.
3. **Version gate.** `references/spring-version-matrix.md` plus `java` version matrix.
4. **Design/check.** Beans, web, persistence, security, messaging, observability, resilience.
5. **Validate.** Unit/slice/integration/contract tests, migrations, security negative tests.
6. **Document.** Decisions, tradeoffs, evidence, risks, rollback.

## Version model

- **Boot 2.7 / Framework 5 / Security 5.7:** `javax.*`; last 2.x line; EOL risk; `WebSecurityConfigurerAdapter` common.
- **Boot 3.x / Framework 6 / Security 6:** Java 17+, `jakarta.*`; lambda security DSL; `RestClient` on 3.2+; `@MockitoBean` on 3.4+.
- **Boot 4.x / Framework 7 / Security 7:** `jakarta.*`; JSpecify/null-safety, API versioning, modular starters; verify baseline and migration notes.
- Details: `references/spring-version-matrix.md`.

## Core and architecture

- Constructor injection with `final` fields; no field injection.
- `@ConfigurationProperties` with validation; profiles for environments; no scattered magic values.
- `@Transactional` at service/use-case boundary; understand proxies/self-invocation; no external I/O inside transactions.
- Events: `@TransactionalEventListener` for post-commit effects; outbox for reliable messaging.
- Modular monolith first; microservices only with independent deployment/ownership and mature platform.
- DTOs at boundaries; never expose JPA entities.
- Details: `references/core-container.md`.

## Web and APIs

- MVC/WebFlux chosen deliberately; no blocking in reactive event loop.
- REST: validation, RFC 9457 `ProblemDetail`, correct status codes, pagination, versioning, idempotency keys, ETags, explicit CORS.
- Clients: `RestClient` (Boot 3.2+), `WebClient` for reactive, `@HttpExchange`; timeouts, pooling, observability.
- Caching after measurement: key, TTL, invalidation, stampede protection, no secret/user-specific leakage.
- Actuator minimal and secured; liveness/readiness.
- Details: `references/web-api.md`.

## Persistence and transactions

- JPA for aggregates/complex domain; JDBC/`JdbcClient`/jOOQ for simple, bulk, reporting, and performance-sensitive paths.
- Entities are persistence models, not API DTOs.
- Watch N+1, lazy loading, unbounded reads; use projections, fetch joins/entity graphs, pagination, batching.
- Flyway/Liquibase migrations; no `ddl-auto=update` in production; expand -> migrate -> contract.
- HikariCP sizing/timeouts/leak detection; measure, do not guess.
- Testcontainers for real DB parity; H2 only for simple slices with documented differences.
- Details: `references/persistence-checklist.md`.

## Security

- `SecurityFilterChain` (Security 6+), lambda DSL, `@PreAuthorize` where needed; no `WebSecurityConfigurerAdapter` on 6+.
- OAuth2/OIDC resource server: validate issuer, audience, expiry, signature, clock skew; map scopes/authorities deliberately.
- CSRF for browser sessions; stateless APIs only with justification; explicit minimal CORS.
- BCrypt/Argon2 for passwords; secrets from env/secret manager; no secrets in code/config/logs/tests.
- Negative and object-level authorization tests.
- Details: `references/security-checklist.md`.

## Cloud, batch, and messaging

- Spring Cloud Config/Discovery/Gateway/LoadBalancer/CircuitBreaker/OpenFeign/Stream where the platform justifies them.
- Graceful degradation, timeouts, retries only for idempotent operations, backoff + jitter, bulkheads.
- Spring Batch: chunk-oriented steps, restartability, idempotent writers, job repository, partitioning where justified.
- Spring Integration / Kafka / AMQP / JMS: explicit channels, serializers, DLQ, ordering/idempotency assumptions, transactional outbox.
- Details: `references/cloud-microservices.md`, `references/batch-messaging.md`.

## Testing

- Test pyramid: fast unit tests, slices (`@WebMvcTest`, `@DataJpaTest`, `@JsonTest`, `@WebFluxTest`), targeted integration, minimal e2e.
- `@SpringBootTest` only when full context is required; Testcontainers for real dependencies.
- Boot 3.4+: `@MockitoBean`; older versions may use `@MockBean`.
- Determinism: injected `Clock`, no sleeps, isolated data, Awaitility for async.
- Never weaken/skip tests.
- Details: `references/testing-recipes.md`.

## Observability and operations

- Micrometer metrics with bounded tags; tracing via Micrometer Tracing/OTel; structured logs with correlation IDs.
- No secrets/PII in logs/traces/metrics.
- Liveness/readiness, graceful shutdown, secured Actuator, actionable alerts and runbooks.
- Virtual threads in Spring: explicit opt-in and limits; measure before enabling broadly; check Java pinning caveats via `java` skill.
- Details: `references/observability-checklist.md`.

## Decision guides

See `references/decision-guides.md`: JPA vs JDBC/jOOQ, monolith vs microservices, virtual threads vs reactive, DTO vs entity, Testcontainers vs H2, caching. Java record/class guidance lives in the `java` skill.

## Review checklist and anti-patterns

See `references/review-checklist.md` and `references/anti-patterns.md`.

High-signal anti-patterns: field injection, `@Transactional` self-invocation, external I/O in transactions, `ddl-auto=update` in prod, N+1, exposing entities, `@Data` on entities, `@SpringBootTest` everywhere, blocking reactive event loop, `javax`/`jakarta` mix, Security 5 config on Security 6, EOL versions.

## References

| File | Purpose |
|---|---|
| `references/spring-version-matrix.md` | Boot/Framework/Security/Cloud version compatibility. |
| `references/core-container.md` | Beans, DI, configuration, transactions, events, profiles. |
| `references/web-api.md` | MVC/WebFlux, REST, clients, error handling, caching. |
| `references/persistence-checklist.md` | JPA/JDBC, transactions, migrations, query performance. |
| `references/security-checklist.md` | Security 6/7, OAuth2/JWT, CSRF/CORS, secrets. |
| `references/cloud-microservices.md` | Spring Cloud, resiliency, distributed config/gateway. |
| `references/batch-messaging.md` | Batch, Integration, Kafka/AMQP/JMS, outbox/DLQ. |
| `references/testing-recipes.md` | Slices, Testcontainers, security tests, determinism. |
| `references/observability-checklist.md` | Metrics, traces, health, Actuator, runbooks. |
| `references/upgrade-playbooks.md` | Boot 2.7 -> 3.x -> 4.x migrations. |
| `references/decision-guides.md` | Spring-specific architecture and tooling decisions. |
| `references/review-checklist.md` | Spring-specific review checklist. |
| `references/anti-patterns.md` | Spring-specific anti-patterns. |
