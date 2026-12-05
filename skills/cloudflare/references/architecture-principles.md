# Architecture Principles

## Start from the request path

Write the path before choosing products. Every hop changes latency, trust, and failure behavior.

| Hop | Questions |
|---|---|
| Client | Browser, mobile, service, or bot? Auth state? Retry behavior? |
| DNS | Proxied or DNS-only? DNSSEC? TTL and delegation owner? |
| TLS | Edge certificate, origin certificate, mTLS, minimum version? |
| Edge policy | WAF, rate limit, bot score, Turnstile, Access applied before cache? |
| Cache | Cacheable? Key? TTL? Auth bypass? Purge owner? |
| Compute | Worker/Pages? CPU, wall time, subrequests, streaming? |
| Binding | KV, R2, D1, DO, Queue, Hyperdrive, service binding? |
| Origin | TLS validation, authentication, timeout, retry, failover? |
| Response | Compress, cache, stream, set headers, log, meter? |

If a hop has no owner or failure mode, the design is incomplete.

## Edge-first, data-gravity aware

- Put stateless, latency-sensitive work at the edge: auth checks, routing, headers, normalization, personalization
  that does not need a round trip, image/HTML transforms, and cache policy.
- Keep authoritative state near the system that owns it. A database does not become edge-native because a Worker can
  call it.
- Measure the real path. A Worker in every region calling one primary database is still a centralized architecture.
- Choose Smart Placement, Hyperdrive, read replicas, or regional shards only after measuring origin latency and query
  cost.
- Document data gravity: where writes land, where reads are served, replication lag, andfailover.

## Consistency ladder

Choose the weakest level that satisfies the product requirement.

| Level | Example | Acceptable when |
|---|---|---|
| Eventual | KV config, public catalog, analytics | Stale reads are harmless and bounded |
| Read-your-writes | D1 Sessions API, sticky session | A user must see their own write |
| Strong per entity | Durable Object | Counters, locks, coordination, ordering |
| Strong per object | R2 object read/write | Durable blobs and artifacts |
| Transactional | D1 `batch()`, DO storage transaction | Invariants must hold within one scope |
| External ACID | Postgres/MySQL via Hyperdrive | Cross-row/Cross-table invariants exceed edge store fit |

Rules:
- "Eventually consistent" needs a bound, a user-visible behavior, and a reconciliation path.
- Never use KV for locks, counters, inventory, rate limits, or auth revocation.
- Never claim cross-service transactions. Use idempotency, outbox, saga, and compensation.
- Cache is not a consistency mechanism; it is a performance layer with an invalidation contract.

## Stateless compute by default

- Treat every isolate as ephemeral and concurrent. Global scope may be reused or evicted without notice.
- No in-memory sessions, counters, queues, or locks. Use Durable Objects or a durable store.
- Do not assume requests from one user hit the same isolate or colo.
- Keep request handlers deterministic; put time, randomness, network, and storage behind injectable boundaries.
- Test with concurrency and cold-start assumptions, not just a single local request.

## Boundaries and tenancy

- Define trust boundaries: public edge, authenticated user, tenant, internal service, origin database.
- Tenant identity comes from a verified token/session or a trusted routing key, never from a client header alone.
- Scope keys, queries, objects, queues, and caches by tenant. Test cross-tenant denial.
- For Workers for Platforms, define per-tenant limits, dispatch rules, secret isolation, and observability.
- Decide whether tenants share a D1/DO/R2 namespace or get dedicated resources. Shared is cheaper; dedicated reduces
  blast radius. State the tradeoff.
- Keep environments separate by account/zone and credentials where feasible; preview must not write production.

## Failure domains

- List dependencies and their failure behavior: binding unavailable, origin timeout, D1 overload, DO hot spot, Queue
  backlog, cache purge delay, IdP outage, Tunnel connector down.
- Define timeouts, retries with backoff/jitter, circuit breaking, fallbacks, and user-visible degradation.
- Prefer graceful degradation over silent failure: stale cache, read-only mode, queued write, or explicit error.
- Design for regional failover and quota exhaustion; verify current platform limits rather than hardcoding them.
- Run game days or failure injection where the product risk justifies it.

## Control plane and data plane

- Control plane: DNS, zones, certificates, WAF/cache rules, Access policies, tokens, IaC, deployments.
- Data plane: requests, cache hits, Workers, bindings, queues, storage.
- Protect the control plane with least privilege, MFA/SSO, audit logs, change review, and break-glass procedures.
- A control-plane mistake can bypass every data-plane control. Review rule order, `everyone`/`bypass` policies, and
  token scope first.

## Decision record

For non-trivial designs, record:

- Problem and constraints (latency, consistency, residency, cost, team skills).
- Request and data flow with trust boundaries.
- Product choices and rejected alternatives.
- Consistency, durability, and failure behavior.
- Security, privacy, and tenancy controls.
- Observability, SLOs, rollback, and cost model.
- Known limitations and validation still required (sandbox/staging).

## Review questions

- What is the user-visible behavior when each dependency is slow, unavailable, or inconsistent?
- Which data is authoritative, which is derived, and which is cached?
- Can a tenant or anonymous user reach another tenant's data through a key, cache, or binding?
- Which limit is closest, and what happens at 2x traffic?
- What is the rollback, and does it preserve data?
- What can only be validated in a real Cloudflare account?

## Anti-patterns

- Drawing "global" because Workers run globally while all writes hit one origin.
- Choosing KV because it is simple, then discovering it cannot enforce a lock or counter.
- Treating cache as durable storage or as a consistency boundary.
- Spreading tenant checks across handlers instead of one policy boundary.
- Ignoring control-plane drift and console edits.
- Hardcoding platform limits or prices without verifying current docs.
