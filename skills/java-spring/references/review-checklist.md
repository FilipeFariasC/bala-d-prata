# Review checklist

Use during implementation and PR review. Apply only relevant items.

## Compatibility
- [ ] Java target respected; no APIs newer than configured version.
- [ ] Spring Boot/Framework/Security versions compatible.
- [ ] `javax`/`jakarta` namespace correct; no mix.
- [ ] Preview features not used without explicit approval.

## Architecture
- [ ] Boundaries clear; dependencies point inward; no cycles.
- [ ] DTOs at boundaries; no JPA entities exposed.
- [ ] Configuration validated; no scattered magic values.
- [ ] Tradeoffs and significant decisions recorded.

## Spring
- [ ] Constructor injection; no field injection.
- [ ] `@Transactional` at service/use-case boundary; self-invocation understood.
- [ ] No external I/O inside transactions.
- [ ] Async/caching/proxy behavior understood.
- [ ] Error handling returns `ProblemDetail` or project standard; no stack traces.

## Persistence
- [ ] N+1 checked; pagination/projections used where needed.
- [ ] Optimistic locking/isolation/rollback rules considered.
- [ ] Migrations present; no `ddl-auto=update` in prod.
- [ ] Queries parameterized; indexes considered.

## Security
- [ ] Authn/authz enforced; negative and object-level tests exist.
- [ ] Input validated; output encoded; CSRF/CORS correct.
- [ ] No secrets/PII in code, config, logs, tests.
- [ ] Actuator secured; dependency/SBOM scanning considered.

## Testing
- [ ] Changed behavior covered: happy path, edges, failures, regressions.
- [ ] Appropriate test level used; `@SpringBootTest` not overused.
- [ ] Deterministic; no sleeps; isolated data.
- [ ] Real dependencies tested with Testcontainers where parity matters.
- [ ] Tests can fail; no weakening/skipping.

## Observability / operations
- [ ] Logs structured; no secrets/PII; correlation IDs where useful.
- [ ] Metrics/traces/health signals for new failure modes.
- [ ] Timeouts, retries, idempotency, rollback considered.
- [ ] Config/secrets sourced safely; graceful shutdown ok.