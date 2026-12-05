# Distributed Systems

## Design assumptions

- The edge is a distributed system with partial failure: a request may reach a different colo, isolate, or replica than
  the previous one.
- There is no distributed transaction across Workers, D1, R2, KV, Queues, Durable Objects, and external APIs. Design
  for convergence, not atomicity across services.
- Every network call can be slow, fail, or succeed while the response is lost. The caller cannot distinguish "not
  applied" from "applied but unacknowledged" without idempotency or a status check.
- Prefer one authoritative writer per invariant. If multiple writers are unavoidable, define conflict resolution.

## Idempotency

- Require an idempotency key for unsafe operations (payments, orders, provisioning, sends).
- Store `key -> result/status` in D1, a Durable Object, or R2 with a uniqueness constraint. Return the original result
  on replay; do not re-execute side effects.
- Scope keys by tenant and operation; reject missing/malformed keys with a safe 4xx.
- Expire keys after a documented window that covers retries and user refreshes.
- For external providers, use their idempotency keys in addition to yours; map outcomes explicitly.
- Test duplicate delivery, concurrent duplicates, and a crash between side effect and result storage.

## Timeouts and retries

- Set a deadline for the whole request and per-dependency timeouts. A retry without a deadline can outlive the client.
- Retry only idempotent or deduplicated operations, on transient/retryable errors (timeouts, 429, 5xx, connection reset).
- Use exponential backoff with jitter; cap attempts and total elapsed time. Respect `Retry-After`.
- Do not retry validation errors, auth failures, or permanent 4xx.
- Avoid retry storms: add circuit breaking, concurrency limits, and server-side rate limiting.
- Log attempt count and final outcome; alert on retry amplification.

## Dead-letter queues

- Configure a DLQ for Queues; a poison message must not retry forever or disappear silently.
- Alert on DLQ depth and message age, not only consumer errors.
- Provide a runbook: inspect metadata safely, classify, fix the cause, replay or discard with an audit record.
- Redact payloads in tooling; do not dump message bodies containing PII into chat or tickets.
- Cap retention and document it; a DLQ is not an archive.

## Ordering

- Queues do not guarantee order. If order matters, partition by entity key and process serially, or use a Durable
  Object/ordered stream.
- Define what "order" means: per user, per tenant, per aggregate, or global. Global ordering is expensive and rarely
  required.
- Handle out-of-order events with version numbers, timestamps from a trusted source, or state reconciliation.
- Late/duplicate events are normal. Make handlers state-based (`set status if version > current`) rather than
  delta-based where possible.

## Concurrency and coordination

- Durable Objects serialize per object; use them for counters, locks, inventory, rate limits, and room state.
- Keep critical sections short. Never hold `blockConcurrencyWhile()` across slow I/O or user think time.
- For lost-update protection, use a version/ETag or a single-writer DO. Do not read-modify-write KV.
- Alarms are at-least-once; make the handler idempotent and guard against overlapping runs.
- Shard hot keys. A global counter or single room object is a throughput ceiling.
- Test concurrent requests, duplicate alarms, and object eviction/restart.

## Outbox and saga

- Outbox: write the domain change and an outbox record in the same D1 transaction (`batch()`), then publish from the
  outbox with a retryable worker. Mark published only after acknowledgement.
- Saga: each step has a compensating action; compensations must be idempotent and safe to retry.
- Persist saga state (step, attempts, deadline, last error) in D1/DO; do not keep it only in memory.
- Use a correlation ID across steps and expose status to operators/users.
- There is no rollback of an external side effect; compensate with a new action and audit it.
- Test partial failure at every step boundary.

## Multi-tenant isolation

- Tenant identity comes from a verified session/token, not a client-supplied header alone.
- Scope every key, row, object, queue message, cache entry, and rate-limit bucket by tenant.
- Centralize tenant resolution and authorization; avoid per-handler checks that drift.
- Test negative cases: cross-tenant read, write, list, cache hit, queue consumption, and presigned URL reuse.
- Define noisy-neighbor controls: per-tenant quotas, concurrency, queue partitions, and cost limits.
- Plan tenant deletion across all stores and backups.

## Cache consistency

- Cache is a derived view. Define the source of truth and the invalidation event.
- Prefer versioned keys (`.../v123/...`) or tag-based purge after writes for correctness-sensitive data.
- TTL is a bound on staleness, not an invalidation mechanism.
- Never cache authorization decisions or tenant-scoped data without a tenant-aware key and bypass rules.
- After a write, decide whether to purge before or after commit; purging before commit can re-cache old data.
- Test read-after-write through the cache, purge propagation, and stale-if-error behavior.

## Rate limiting and backpressure

- Rate limit at the edge (WAF/rate rules) and in the application (per tenant/user/token) where needed.
- Use Durable Objects for precise per-entity limits; accept approximation for coarse abuse controls.
- Define burst vs sustained limits, mitigation (block/challenge/queue), and customer-visible behavior.
- Protect origins and downstream APIs with concurrency limits and queue-based buffering.
- Monitor 429 rates, retry amplification, and queue age; tune with real traffic.

## Failure testing

- Inject timeouts, 5xx, duplicate deliveries, partial writes, and cache purge delays in tests.
- Verify fallbacks: stale cache, read-only mode, queued write, or explicit error. Never silently drop writes.
- Test a dependency outage end to end, including alerts and runbooks.
- Record what was tested locally vs in a sandbox/staging environment.

## Review checklist

- [ ] Idempotency for unsafe operations, scoped and expiring.
- [ ] Deadlines/timeouts on every dependency; retries bounded and jittered.
- [ ] DLQ configured, alerted, and runbooked.
- [ ] Ordering requirement explicit; partitions/serialization designed.
- [ ] Concurrency guarded by DO/transactions/versions; hot keys sharded.
- [ ] Outbox/saga state durable; compensations idempotent.
- [ ] Tenant scope enforced centrally and tested negatively.
- [ ] Cache invalidation tied to writes; TTL not used for correctness.
- [ ] Edge and application rate limits/backpressure defined.
- [ ] Failure injection and rollback/recovery verified.

## Anti-patterns

- Retrying non-idempotent writes without a key.
- Infinite retries or retries without deadlines.
- Queue consumer that assumes exactly-once or ordered delivery.
- Read-modify-write on KV for counters or inventory.
- Global Durable Object for all tenants.
- Outbox records written outside the same transaction as the domain change.
- Cache purge before commit, or relying on TTL for auth/data correctness.
- Cross-tenant keys that rely on naming discipline alone.
