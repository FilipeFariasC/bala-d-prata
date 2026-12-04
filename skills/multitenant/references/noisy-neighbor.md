# Noisy Neighbor Mitigation

## Contention points

CPU, memory, disk I/O, network, DB connections/locks, cache capacity, queue workers, external API quotas, log/metric cardinality.

## Controls

| Layer | Control |
|---|---|
| Edge/API | per-tenant rate limit, burst, request size/body timeout, auth throttling |
| App | concurrency limits, bulkheads, timeouts, circuit breakers, fair scheduling |
| DB | per-tenant query timeout, pool limits, tenant indexes, statement timeout, read replicas, workload isolation |
| Queue | per-tenant queue/partition, max in-flight, weighted fair dispatch, DLQ, backoff |
| Cache | tenant-prefixed keys, quotas/TTL, avoid hot shared keys |
| Storage | per-tenant prefix/bucket policy, upload limits, bandwidth controls |
| Control plane | separate from tenant traffic, protected admin rate limits |

## Quotas and tiers

- Define quotas per tier: RPS, concurrency, storage, users, jobs, export size.
- Hard limits for safety; soft limits for warnings.
- Return clear errors (`429`/`503`) with retry-after and no sensitive detail.
- Quotas are server-side and auditable.

## Fairness

- Avoid one tenant monopolizing shared workers.
- Use per-tenant token buckets / leaky buckets.
- For queues, round-robin or weighted fair scheduling across tenants.
- Cap per-tenant batch size.

## Detection

Per-tenant metrics:
- request rate, latency, error rate, saturation
- DB query time/rows/locks
- queue depth/wait time
- cache hit/miss/evictions
- storage throughput/errors

Alerts:
- tenant exceeds quota repeatedly
- tenant consumes disproportionate shared capacity
- shared SLO degraded with tenant correlation

## Remediation

- throttle tenant
- move tenant to dedicated cell/silo (Hybrid)
- add indexes/optimize hot queries
- split cell/shard
- apply temporary circuit breaker

## Testing

- Load test with one noisy tenant and many normal tenants.
- Verify fairness, error isolation, and control-plane availability.
- Test quota reset/expiry and idempotent retries.
