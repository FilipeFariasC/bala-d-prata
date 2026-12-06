# Spring Web and APIs

## Choose the stack

- Spring MVC for conventional blocking HTTP; WebFlux for reactive, non-blocking, streaming/backpressure needs.
- Never block a reactive event loop; use reactive drivers or bounded elastic with care.
- Virtual threads (Java 21+) can simplify blocking I/O; configure explicitly, limit concurrency, and measure.

## REST contracts

- Validate input at boundaries; return RFC 9457 `ProblemDetail` (Boot 3+) or project-standard error shape.
- Correct status codes, pagination, filtering, sorting, versioning, idempotency keys, ETags where useful.
- DTOs at boundaries; never expose JPA entities.
- Explicit CORS with minimal origins/methods/headers; no wildcard with credentials.

## HTTP clients

- `RestClient` on Boot 3.2+ for synchronous calls; `WebClient` for reactive; `@HttpExchange` for declarative clients.
- Timeouts, connection pooling, retry only for idempotent operations, backoff + jitter.
- Propagate correlation IDs; no secrets in URLs; redact logs.

## Caching

- Cache after measurement; define key, TTL, invalidation, stampede protection, consistency.
- Never cache secrets or incorrectly scoped user-specific data.
- Use cache abstractions at the boundary; document cache topology and purge path.

## Error handling

- No stack traces/internal details to clients.
- Safe error messages; actionable logs with correlation IDs; no PII/secrets.
- Global exception handlers complement, not replace, boundary validation.

## Actuator and health

- Expose only needed endpoints; secure management port/network; no sensitive env endpoints publicly.
- Liveness/readiness/startup probes meaningful and not noisy.
- Graceful shutdown; drain in-flight requests.
