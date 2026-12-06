# Spring Cloud and microservices

## When to distribute

- Modular monolith first; split only when independent deployment, scaling, ownership, or failure isolation justifies cost.
- Microservices require contract discipline, observability, automation, and a platform.
- Every network boundary needs timeouts, retries policy, idempotency, and clear failure semantics.

## Spring Cloud building blocks

- **Config:** externalized, versioned config; refresh strategy; secrets never in plain config.
- **Discovery:** registration/lookup with health awareness; avoid hard-coded service addresses.
- **Gateway:** routing, auth, rate limiting, headers; keep business logic out of the gateway.
- **Load balancing / clients:** declarative HTTP clients with timeouts, pooling, and contracts.
- **Circuit breakers:** isolate failures; retries only for idempotent operations with backoff + jitter.
- **Stream / bindings:** event-driven integration with explicit serialization, DLQ, and ordering assumptions.

## Distributed correctness

- Idempotency keys for writes; outbox/inbox patterns; dedupe consumers.
- Eventual consistency explicit in contracts and UI behavior.
- Sagas/workflows with compensating actions; no distributed transactions by assumption.
- Contract tests for HTTP and async messages; schema evolution and compatibility.

## Operations

- RED/USE metrics, traces, structured logs with correlation IDs.
- Bulkheads and concurrency limits; graceful degradation.
- Quotas/rate limits at gateways and clients.
- Rollout/canary, feature flags, rollback path, runbooks.

## Anti-patterns

- Shared database as integration contract.
- Retry storms without backoff/jitter/circuit breakers.
- Gateway as business logic layer.
- Secrets in config server repository.
- Synchronous chains with no timeouts or fallback.
