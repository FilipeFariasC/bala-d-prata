# Performance

## Measure first

- Define budgets per route and device class: TTFB, LCP, INP, CLS, cache hit ratio, Worker CPU p95, origin latency,
  error rate, and Queue lag.
- Use field data (RUM/Web Analytics) for user experience, edge analytics for cache/origin behavior, and synthetic
  tests for controlled comparisons.
- Measure at p50/p75/p95/p99; averages hide tail latency and cold starts.
- Establish a baseline before changing code/config; record the command, date, region, and traffic shape.
- Separate edge latency, Worker execution, binding latency, and origin latency. Optimize the dominant term.

## Caching

- Correct cache keys and TTLs are the biggest performance lever. Measure hit ratio by content class.
- Pre-warm critical caches before launches; a cold cache can stampede the origin.
- Use Tiered Cache for regional reuse, Cache Reserve for long-tail persistent assets, and Argo for path quality only
  after measuring.
- Avoid caching HTML/API responses with short useful lifetimes unless purge/versioning is reliable.
- Serve immutable assets with long TTLs and versioned URLs.
- Compress text (Brotli/Gzip); serve modern image formats and responsive sizes.
- Use `stale-while-revalidate` to hide origin latency while refreshing; bound staleness.

## Workers

- Keep CPU work small and synchronous work bounded. Move heavy transformation, PDF/media, and long jobs to Queues,
  Containers, or an origin.
- Stream responses (`ReadableStream`, `TransformStream`, `HTMLRewriter`) instead of buffering.
- Avoid unnecessary subrequests; batch, cache, or use service bindings.
- Reuse connections where the runtime supports it; set timeouts and abort slow requests.
- Reduce bundle size and cold-start work; avoid large top-level initialization.
- Use Smart Placement only when origin latency dominates; measure user TTFB before/after.
- Cache JWKS/config in memory with a short TTL and a refresh path; do not fetch on every request.

## Pages and static delivery

- Keep the critical path small: preload key assets, defer non-critical JS, and avoid render-blocking third parties.
- Use SSR/SSG/prerender appropriately; do not ship a large hydration bundle for static content.
- Set long-lived cache headers for hashed assets and short/no-cache for HTML that changes.
- Optimize fonts (subset, `font-display`, preload) and images (dimensions, `srcset`, lazy below fold).
- Protect Core Web Vitals budgets in CI (Lighthouse/bundle size); monitor field CWV after deploy.

## D1

- Index for actual query patterns; use `EXPLAIN QUERY PLAN` to verify index use.
- Bound queries with `LIMIT`, pagination, and selective filters; avoid full scans and large `IN` lists.
- Batch writes with `batch()` only when atomicity is acceptable; do not create oversized transactions.
- Avoid N+1 across Workers; join/aggregate in SQL when it reduces round trips.
- Read replicas help read-heavy workloads but add lag; use Sessions API/bookmarks for read-your-writes.
- Keep rows small; store blobs in R2 and references in D1.

## Durable Objects

- One object per hot key is a bottleneck. Shard counters/rooms by tenant/entity.
- Keep critical sections short; avoid slow I/O inside `blockConcurrencyWhile()`.
- Use alarms instead of polling; batch work where possible.
- For realtime, use hibernation and enforce message size/backpressure.
- Monitor request duration, storage latency, and object count; alert on hot objects.

## Queues and Hyperdrive

- Queues: size batch/concurrency to downstream capacity; monitor backlog age and DLQ. Throughput is bounded by the
  consumer and downstream, not only the queue.
- Hyperdrive: measure query latency and cache hit ratio; tune cache age per query class. Do not cache writes.
- Connection pooling reduces handshake cost; still optimize indexes and query shape.
- Add timeouts and circuit breakers; a slow dependency should not exhaust Worker concurrency.

## Load testing

- Test realistic traffic: cache hit/miss mix, auth, tenant distribution, payload sizes, and geographic spread.
- Include origin/database limits and Queue consumers; testing only the Worker isolates misses the bottleneck.
- Ramp gradually; watch error rate, p95/p99, CPU, origin saturation, and cost.
- Test cache purge/cold-start and failover scenarios separately from steady state.
- Do not load test production without approval and coordination; use a sandbox/staging environment.

## Review checklist

- [ ] Route budgets defined and measured with field data.
- [ ] Cache hit ratio and key design reviewed.
- [ ] Worker CPU/subrequests/bundle measured; streaming used.
- [ ] Origin/database latency is the dominant term addressed.
- [ ] D1 queries indexed/bounded; no N+1.
- [ ] DO hot keys sharded; alarms not polling.
- [ ] Queue backlog/lag and DLQ monitored.
- [ ] Hyperdrive cache behavior measured.
- [ ] Load test includes cache/origin/tenant mix.
- [ ] Regressions gated in CI and monitored after deploy.

## Anti-patterns

- Optimizing without a baseline or only testing a warm cache.
- Buffering large responses in a Worker.
- Smart Placement enabled by default for edge-only work.
- Unbounded D1 queries or N+1 subrequests.
- One Durable Object for a global counter.
- Ignoring origin saturation because "the edge is fast".
- Load testing production without approval.
