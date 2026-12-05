# Workers

## Runtime model

- Workers run as V8 isolates, not Node processes or containers. Startup is fast but not zero; global scope may be
  reused across requests and evicted at any time.
- No local filesystem, no native modules, no long-lived process state. Use bindings for storage, queues, and services.
- `nodejs_compat` covers a subset of Node APIs; verify the specific API and compatibility date before relying on it.
- Isolates may run concurrently for the same user. Shared mutable globals are a correctness bug unless they are
  read-only configuration.

## Module shape

```js
export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (request.method !== "GET") return new Response("Method Not Allowed", { status: 405 });
    const value = await env.CONFIG.get(url.pathname);
    ctx.waitUntil(env.ANALYTICS.writeDataPoint({ blobs: [url.pathname] }));
    return new Response(value ?? "not found", {
      headers: { "content-type": "text/plain; charset=utf-8" },
    });
  },
};
```

- Keep `fetch` thin: validate, authorize, delegate, and shape the response.
- Put domain policy in plain modules that can be unit-tested without the Workers runtime.
- Use `ctx.waitUntil()` only for bounded work that may be lost; durable work belongs in Queues or Durable Objects.
- Use `ctx.passThroughOnException()` only with a deliberate origin fallback and monitoring; it can hide failures.

## Bindings

| Binding | Use | Guardrail |
|---|---|---|
| KV | Config, flags, read-heavy cache | Eventual writes; no CAS/locks |
| R2 | Objects, assets, backups | Prefix and presigned URL scope |
| D1 | Relational data | Single writer; `batch()` only |
| Durable Object | Coordination, counters, realtime | Key design to avoid hot objects |
| Queue | Async work, fan-out | Idempotent consumer; DLQ |
| Hyperdrive | External Postgres/MySQL | Not storage; cache may be stale |
| Service | Worker-to-Worker/RPC | Still authorize and validate |
| AI/Vectorize | Inference and vectors | Quotas, data handling, model limits |
| Assets | Static files | Cache/header policy; not secrets |

- Bind least privilege per Worker and environment. Do not share one omni-Worker token or binding set across tenants.
- Name bindings by purpose (`ORDERS_DB`, `MEDIA_BUCKET`) not type (`DB`, `BUCKET`) when multiple exist.

## Compatibility

- Pin `compatibility_date` in Wrangler. It changes runtime behavior; treat it like a dependency upgrade.
- Add `compatibility_flags` only with a reason and removal plan. Re-run tests after changing date or flags.
- A missing compatibility date is a review finding: behavior becomes unpredictable across deploys.
- Test on the same compatibility date locally (`wrangler dev`) and in the deployed environment.

## Limits and budgets

- Verify current limits in Cloudflare docs; do not hardcode numbers in design docs or alarms.
- CPU time is the enforceable budget. Wall-clock is bounded by the client, platform, and trigger type.
- Subrequest and simultaneous-connection limits vary by plan and binding. Batch, cache, or move work to Queues/DO.
- Isolate memory is fixed by the platform. Avoid loading large JSON, images, or datasets into memory; stream instead.
- Queue consumers, cron jobs, and DO alarms have their own execution budgets; design for retry and idempotency.
- Set `limits.cpu_ms` only with a measured need; a higher limit does not fix inefficient code.

## Request and response handling

- Use the Web `Request`/`Response` APIs. Clone a request body only once; streams are single-use.
- Stream large responses with `ReadableStream` or `TransformStream`; do not buffer whole objects.
- Set explicit `content-type`, cache headers, and security headers. Do not let the origin's headers leak unchanged.
- Normalize and validate URL, method, headers, cookies, and body at the boundary. Enforce body size limits.
- Use `AbortSignal.timeout()` or an `AbortController` for every `fetch` to an origin or third party.
- Return safe errors; log details with a request ID, never secrets or PII.

## Service bindings and RPC

- Service bindings call another Worker without public ingress; they are not a trust boundary by themselves.
- Use named entrypoints/RPC for typed internal APIs; still validate inputs and enforce caller authorization.
- Avoid recursive or cyclic service calls. Set timeouts and handle downstream failure explicitly.
- Service bindings are ideal for shared auth, tenancy, rate limiting, and internal API gateways.

## Smart Placement and routing

- Smart Placement moves execution closer to the origin/database. It helps origin-bound Workers but can add latency for
  edge-local work.
- Measure user TTFB and origin latency before and after. Do not enable it by default for static/edge-only responses.
- Routes and custom domains define which requests invoke the Worker. Review precedence and ensure static assets are
  not needlessly routed through code.
- Workers static assets can serve files with `_headers`/`_redirects`; use `run_worker_first` only for paths that need
  auth or dynamic behavior.

## Cron Triggers

- Cron expressions are UTC. Account for DST and business time zones in the job, not the cron expression.
- Invocations may be duplicated or missed during incidents; jobs must be idempotent and observable.
- Use a Durable Object lock or a database uniqueness constraint for singleton work.
- Emit start/end/duration/result metrics and alert on missed runs, not only errors.

## Testing

- `vitest-pool-workers` runs tests inside the Workers runtime with bindings; prefer it over mocking the runtime.
- Miniflare/`wrangler dev` are for local integration: routing, KV/R2/D1/DO/Queues behavior, and binding wiring.
- Test: authz, tenant isolation, validation, error mapping, streaming, timeouts, retries, and idempotency.
- Local emulation does not prove WAF, bot management, Access, cache hierarchy, Argo, Tiered Cache, or plan limits.
- Add a sandbox smoke test for deployment wiring; never point tests at production.

## Deployment and rollback

- `wrangler deploy` for direct releases; `wrangler versions upload` plus deployments for gradual rollout where available.
- Review the config diff (bindings, routes, vars, migrations) before deploy.
- Keep the previous version deployable. Roll back code and config together; migrations must be backward-compatible.
- Do not run destructive migrations in the same step as a code rollback. Use expand/migrate/contract.

## Review checklist

- [ ] ESM handler; thin routing; domain logic testable.
- [ ] Bindings least privilege and named by purpose.
- [ ] Compatibility date/flags pinned and tested.
- [ ] CPU/wall/subrequest/memory budgets measured; long work offloaded.
- [ ] Streaming used; fetch timeouts and body limits set.
- [ ] Service calls authorized, timed out, and non-cyclic.
- [ ] Smart Placement justified by measurement.
- [ ] Cron/Queue/DO work idempotent and observable.
- [ ] Tests run in the Workers runtime; local limitations documented.
- [ ] Rollback and migration plan verified.

## Anti-patterns

- Global mutable state, in-memory sessions, or local file assumptions.
- Using `waitUntil()` for durable jobs or billing-critical work.
- Unbounded `fetch` calls without timeouts or response size limits.
- Logging full requests, tokens, cookies, or PII.
- One omnibus Worker with every binding and no tenant boundary.
- Changing compatibility date in the same release as a risky feature.
- Treating local Miniflare success as production security/performance proof.
