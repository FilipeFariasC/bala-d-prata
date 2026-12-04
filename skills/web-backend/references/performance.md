# Backend Performance

## Budgets

- Define p95/p99 latency, error rate, throughput, query count, queue lag.
- Profile before optimizing; measure after.

## HTTP/app

- Timeouts on inbound/outbound calls; no unbounded waits.
- Connection pooling for DB/HTTP; size with evidence.
- Compression (gzip/Brotli) for text responses.
- Cache-Control/ETag for cacheable resources.
- Avoid synchronous work in request path that belongs in jobs.

## Database

- Prevent N+1 queries; use eager loading/batching.
- Indexes for hot queries; inspect query plans.
- Paginate/limit; avoid `SELECT *` on wide tables when unnecessary.
- Use read replicas/caching only with consistency awareness.

## Async

- Background jobs for email, reports, indexing, external calls where possible.
- Idempotent jobs; retries with backoff/jitter; DLQ.
- Monitor queue depth, age, retry rate.

## Node/Express/NestJS

- Do not block event loop; offload CPU-heavy work.
- Use streaming for large responses/files.
- Cluster/PM2/container scaling based on measured load.

## Rails

- Puma workers/threads tuned with evidence.
- Fragment/low-level caching with invalidation.
- Use `rack-mini-profiler`, `bullet`, query logs in development.
