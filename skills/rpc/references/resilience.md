# Resilience

## Retries

- Retry only idempotent/safe operations.
- Retryable candidates: `UNAVAILABLE`, sometimes `RESOURCE_EXHAUSTED`/`DEADLINE_EXCEEDED` per policy.
- Never retry non-idempotent mutations without idempotency key.
- Exponential backoff + jitter, max attempts, retry budget.

## Hedging

- Only for safe reads.
- Limit hedge count and delay; cancel losers.
- Avoid amplification during outages.

## Circuit breakers / bulkheads

- Break on sustained failures/latency.
- Isolate pools per dependency.
- Limit concurrency and queue size.

## Load balancing

- Understand client-side vs proxy/LB behavior.
- Reuse channels; avoid per-request channel creation.
- Use health checks/outlier detection.

## Failure handling

- Fail fast when budget exhausted.
- Degrade gracefully where safe.
- Return actionable but safe errors.
