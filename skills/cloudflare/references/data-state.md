# Data and State

## Choose by semantics, not convenience

| Requirement | Product | Durability | Consistency | Transactions |
|---|---|---|---|---|
| Config/flags/read-heavy | KV | Durable, replicated | Eventual, last-write-wins | None |
| Objects/blobs/backups | R2 | Durable object store | Strong per object | Per-object operations |
| Relational, small/medium | D1 | Durable SQLite | Single primary; optional read replicas | `batch()` atomic; no interactive tx |
| Coordination/realtime | Durable Objects | Durable, replicated | Serialized per object | Storage transactions |
| Async work/fan-out | Queues | Durable message store | At-least-once, unordered | None |
| External SQL acceleration | Hyperdrive | Depends on database | Pooled/cached reads may be stale | Depends on database |

If the requirement does not fit a row, reconsider the boundary or use an external database.

## KV

- Eventually consistent: a write is not immediately visible everywhere. Reads may be stale; propagation is not a
  correctness guarantee.
- Last-write-wins. There is no compare-and-swap, no atomic increment, and no multi-key transaction.
- Good for: feature flags, public configuration, routing tables, read-heavy reference data, denormalized caches.
- Bad for: locks, counters, inventory, rate limits, auth revocation, session invalidation, anything requiring
  read-your-writes.
- Design keys with tenant/environment prefixes; avoid unbounded key scans on hot paths.
- Use metadata for small routing hints, not as a substitute for a database.
- Verify current value/metadata size and write-throughput limits before designing around them.
- Invalidation: delete or overwrite explicitly; do not rely on a short TTL for correctness.

## R2

- S3-compatible object storage with strong consistency for object reads/writes/deletes; verify list behavior and
  conditional-write semantics in current docs.
- Good for: user uploads, media, static artifacts, backups, exports, large payloads, data lakes (with catalog tools).
- Design key prefixes: `env/tenant/type/id/version`. Prefixes drive listing, lifecycle, and access policy.
- Use presigned URLs for direct upload/download; scope method, key, expiry, content type, and size. Never expose
  account-wide credentials to clients.
- Multipart upload for large objects; clean up incomplete uploads.
- Lifecycle rules for retention/expiry; object lock/versioning where compliance requires it.
- Access: public buckets only when intentional; prefer Worker/R2 binding or presigned URLs with authorization.
- Do not use R2 as a low-latency transactional database. Listing and metadata are not a query engine.
- For concurrency-sensitive writes, verify ETag/conditional request support or serialize through a Durable Object.

## D1

- SQLite-based, serverless SQL. One primary writer per database; read replication is opt-in and asynchronous unless
  you use the Sessions API for sequential consistency.
- `batch()` sends multiple statements in one transaction: all succeed or all fail. It is not an interactive
  transaction; you cannot hold a transaction open across requests.
- No cross-database transaction. No distributed transaction with R2/KV/Queues.
- Good for: small/medium relational data, tenant metadata, catalogs, job state, prototype-to-production workloads
  with moderate write rates.
- Bad for: high write concurrency, long analytical scans, large blobs, cross-region strong consistency without a
  read-your-writes strategy.
- Use indexes based on real query plans; avoid unbounded `SELECT`, N+1, and large `IN` lists.
- Use Wrangler migrations, review them, and apply forward-only changes. Keep a backup/time-travel recovery path.
- Foreign keys and constraints: rely on SQLite behavior you have tested; do not assume Postgres features.
- Read replication: obtain a bookmark/session token after writes and route reads with it when the user must see their
  own write. Do not assume replicas are caught up.

## Durable Objects

- One instance per object ID, serialized execution. This is the strong-consistency building block for coordination,
  counters, rate limits, inventory, rooms, and per-entity workflows.
- Storage API provides transactional reads/writes; use `storage.transaction()` or the SQL API for invariants.
- Alarms are at-least-once and may fire late; handlers must be idempotent and bounded.
- `blockConcurrencyWhile()` blocks all events for that object while it runs; keep it short and never wait on slow I/O.
- WebSocket hibernation reduces cost for idle realtime connections; still enforce auth, message size, and backpressure.
- Choose IDs to spread load. A single global counter/room is a throughput bottleneck; shard by tenant/entity.
- New objects should use SQLite-backed classes where supported; migrations declare `new_sqlite_classes`.
- Plan location/jurisdiction if residency matters; verify current placement controls.
- Deleting/renaming classes requires migrations; never delete a class still referenced by live objects.

## Queues

- At-least-once delivery: a message can be delivered more than once. Consumers must be idempotent.
- No ordering guarantee. If order matters, partition by key and serialize in a Durable Object or use an ordered stream.
- Batching: consumers receive batches; size work against downstream capacity and timeout budgets.
- Retries: configure max attempts and backoff; use a dead-letter queue for poison messages.
- Explicit `ack`/`retry` where supported; implicit ack only when the handler cannot fail after the side effect.
- Delays and retention are bounded; do not use Queues as a long-term database or scheduler with unbounded horizon.
- Monitor backlog, age, retries, and DLQ depth. A DLQ without an operator playbook is just a quieter outage.
- Message payloads are not a secret store; encrypt sensitive payloads or store a reference.

## Hyperdrive

- Connection pooling and query caching in front of external Postgres/MySQL. It is not a database and does not own
  durability.
- Reads may be served from cache and can be stale. Configure cache age/stale behavior per environment and query class.
- Writes are not cached; they go to the database. Do not assume read-after-write consistency through Hyperdrive.
- Use it to reduce connection overhead and cross-region latency, not to avoid schema/index work.
- Keep database credentials in secrets; use TLS and least-privilege database users.
- Watch connection limits, query timeouts, and cache hit ratio; a low hit ratio may mean the cache is useless or the
  query is too dynamic.
- Do not put session state or per-request writes behind a cache without an explicit consistency design.

## Cache API

- Per-data-center, ephemeral, and not shared globally. It is not a durable store and may disappear at any time.
- Useful for short-lived micro-caching inside a Worker (for example, a token/JWKS response) with explicit keys and TTLs.
- Do not use it for tenant data unless the key includes tenant and the TTL is safe for all readers.
- Prefer Cache Rules for edge HTTP caching; use the Cache API only when you need programmatic per-colo caching.

## Migrations

- D1: versioned SQL migrations, reviewed and applied before code that depends on them. Expand -> migrate -> contract.
- Durable Objects: class migrations are ordered; add before use, rename/transfer with care, delete only after data is
  gone.
- R2/KV/Queues: schema is your key/prefix/message contract; version it and support dual-read during rollout.
- Keep migrations idempotent where possible and always have a rollback/restore plan. A code rollback does not undo data.
- Test migrations against a copy or local emulator, then a sandbox; never first-run in production.

## Tenancy

- Prefix every key, object, row, message, and cache entry with a trusted tenant ID.
- Enforce tenant scope in one policy layer, not scattered handlers.
- Test cross-tenant reads/writes, cache collisions, and Queue message routing.
- Decide shared vs dedicated resources per tenant tier; document blast radius and cost.
- Deleting a tenant must cover KV, R2, D1, DO, Queues, caches, and logs/backups per retention policy.

## Review checklist

- [ ] Consistency/durability requirement documented per feature.
- [ ] Product choice matches semantics, not convenience.
- [ ] KV not used for locks/counters/auth decisions.
- [ ] R2 keys, presigned URLs, lifecycle, and access policy scoped.
- [ ] D1 queries indexed/bounded; `batch()` used correctly; no fake transactions.
- [ ] DO keys avoid hot spots; alarms/idempotency handled; migrations defined.
- [ ] Queues idempotent, retried, DLQ monitored.
- [ ] Hyperdrive cache staleness understood; credentials secret.
- [ ] Migrations reviewed, reversible/restorable, tested locally and in sandbox.
- [ ] Tenant isolation tested negatively.

## Anti-patterns

- KV as a lock, counter, inventory ledger, or auth revocation list.
- D1 `BEGIN`/`COMMIT` across separate requests or assuming Postgres isolation.
- R2 public bucket with sensitive objects and no authorization.
- One Durable Object for a global counter/room.
- Queue consumer that is not idempotent or has no DLQ.
- Hyperdrive treated as a database or as strongly consistent cache.
- Unversioned key/prefix changes that break old readers during rollout.
