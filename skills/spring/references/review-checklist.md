# Spring review checklist

Use during implementation and PR review. For Java target/language/concurrency/JVM items, also apply the `java` skill checklist.

## Compatibility

- [ ] Spring Boot/Framework/Security versions compatible.
- [ ] `javax`/`jakarta` namespace correct; no mix.
- [ ] Security 5 config not used on Security 6/7.
- [ ] Java baseline aligned with the `java` skill.

## Core and architecture

- [ ] Constructor injection; no field injection.
- [ ] `@ConfigurationProperties` validated; profiles clean; no secrets.
- [ ] `@Transactional` at service/use-case boundary; self-invocation understood.
- [ ] No external I/O inside transactions.
- [ ] Async/caching/proxy behavior understood.
- [ ] Boundaries clear; DTOs at boundaries; no JPA entities exposed.

## Web and APIs

- [ ] Validation present; errors safe (`ProblemDetail` where applicable).
- [ ] Pagination/versioning/idempotency where needed.
- [ ] HTTP clients have timeouts/pooling; no blocking in reactive paths.
- [ ] CORS/CSRF explicit; Actuator minimal and secured.

## Persistence

- [ ] N+1 checked; pagination/projections used where needed.
- [ ] Optimistic locking/isolation/rollback rules considered.
- [ ] Migrations present; no `ddl-auto=update` in prod.
- [ ] Queries parameterized; indexes considered.

## Security

- [ ] Authn/authz enforced; negative and object-level tests exist.
- [ ] OAuth2/JWT issuer, audience, expiry, signature validated.
- [ ] Input validated; output encoded; no secrets/PII in code/config/logs/tests.
- [ ] Dependencies scanned; SBOM considered.

## Testing

- [ ] Changed behavior covered: happy path, edges, failures, regressions.
- [ ] Appropriate test level used; `@SpringBootTest` not overused.
- [ ] Deterministic; no sleeps; isolated data.
- [ ] Real dependencies tested with Testcontainers where parity matters.
- [ ] Tests can fail; no weakening/skipping.

## Observability / operations

- [ ] Logs/metrics/traces/health signals for new failure modes.
- [ ] Bounded tags; no PII/secret telemetry.
- [ ] Timeouts, retries, idempotency, rollback considered.
- [ ] Graceful shutdown ok; runbook for alerts.
