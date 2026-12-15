---
name: cloudflare
description: "Design, review, and audit Cloudflare edge architectures with Cloudflare CLI (cf) as the default for new projects and API resources, and Wrangler retained only for existing wrangler.toml/wrangler.jsonc projects. Covers Workers, Pages, D1, R2, KV, Durable Objects, Queues, Zero Trust, Terraform/OpenTofu, cloudflare.config.ts, caching/WAF, isolate limits, and distributed state. Trigger when designing serverless edge apps, choosing cf or Wrangler, reviewing Cloudflare configs, optimizing caching/WAF rules, or troubleshooting isolate limits and distributed state."
---

# Cloudflare Edge Architecture

Senior guidance for Cloudflare edge design and review: DNS, CDN/cache, WAF, Workers, Pages, data, Zero Trust,
and a cf-first delivery path with Wrangler retained for projects that already use it. This skill complements
repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`,
`project-discipline`, `quality-assurance`, `local-first`, `docs`.

**Local-first exception.** Wrangler/`workerd`/Miniflare validate Workers routing, bindings, and parts of
KV/R2/D1/DO/Queues locally. `cf` resource commands target the Cloudflare API and are not an offline emulator; only
`--dry-run` and a few `--local` KV/D1/R2 paths avoid remote calls. Cloudflare has no full local emulator: WAF, bot
management, Access, Gateway, cache hierarchy, Tiered Cache, Cache Reserve, Argo, DNS/TLS, plan limits, and production
traffic need a sandbox account and real edge validation, which is out of scope for local tests. Never use production
credentials or mutate production.

## Operating contract

1. **Model the request path first.** DNS -> TLS -> WAF/rate limit/bot -> Access -> cache -> Worker/Pages -> binding
   -> origin; name the trust boundary, data owner, and failure mode at each hop.
2. **Edge-first, data-gravity aware.** Run stateless latency-sensitive work at the edge; keep authoritative state
   near its owner. Do not move a database to the edge just because compute is there.
3. **Stateless isolates by default.** Instances may be reused, evicted, or run concurrently anywhere; memory and
   local files are caches, never truth.
4. **Weakest consistency that meets the requirement.** State eventual, read-your-writes, or strong behavior per
   path; never assume undocumented guarantees.
5. **Cache deliberately.** Every cacheable response has an explicit key, TTL, authorization rule, purge strategy,
   and owner. "Cache everything" is an incident.
6. **Security at edge and origin.** WAF, rate limiting, bot controls, Turnstile, TLS, origin lock-down, scoped
   tokens, secrets, and Access are layers; none replaces input validation or origin authorization.
7. **Performance budget plus measurement.** Track TTFB, cache hit ratio, Worker CPU, origin latency, errors, and
   Core Web Vitals at p75/p95.
8. **Design for failure and limits.** Assume binding errors, origin timeouts, Queue redelivery, isolate eviction,
   failover, and quota exhaustion.
9. **Configuration is code.** Wrangler or `cf` project config and OpenTofu/Terraform are the source of truth; console
   changes are drift.
10. **Review is read-only by default.** Implementation needs explicit scope, local validation, staging plan, rollback.
11. **CLI selection is cf-first.** New projects use `cf init` and `cloudflare.config.ts`. Wrangler remains only for
    existing projects that already define it as their project tool; `cf` handles account/resource operations everywhere.

## Workflow

1. **Inventory.** Zones, accounts, Workers/Pages, bindings, data, DNS, cache/WAF, Access, tunnels, IaC, CLI/config,
   CI, owners. `scripts/detect-cloudflare-stack.sh` inventories local signals offline.
2. **Classify.** New design, change, review, migration, incident, or cost work; identify personal/sensitive data.
3. **Model.** Request path, trust boundaries, read/write paths, consistency, tenancy, failure domains, residency.
4. **Select.** Workers vs Pages, state products, cache tiers, and Zero Trust components.
5. **Design controls.** Validation, authz, cache policy, WAF/rate rules, secrets, observability, quotas, rollback.
6. **Validate.** Vitest/Miniflare, `wrangler dev`, `cf ... --dry-run`, type checks, IaC plan, policy scans, sandbox
   smoke test; record gaps.
7. **Document.** Diagram, consistency table, cache/purge policy, controls, runbook, rollback, and cost notes.

## Architecture blueprint

| Layer | Responsibilities | Review focus |
|---|---|---|
| DNS/edge | Zone, records, DNSSEC, TLS, HTTP/3, DDoS | Delegation, TTLs, proxied records, certs |
| Policy | WAF, rate limiting, bot, Turnstile, Access | Rule order, false positives, bypasses, logs |
| Cache | Cache Rules, keys, TTLs, Tiered Cache, Reserve, Argo | Auth leakage, purge, origin shield, hit ratio |
| Compute | Workers, Pages Functions, service bindings, cron, Queues | Statelessness, limits, timeouts, deploys |
| State | KV, R2, D1, DO, Queues, Hyperdrive | Consistency, durability, transactions, migrations |
| Origin | APIs, databases, private networks, tunnels | TLS validation, auth, egress, failover |

- Separate environments by account/zone and credentials; never share production secrets, data, or tokens with
  preview/dev. Define tenant boundaries before choosing Workers for Platforms, DO, D1, or R2 prefixes. Record
  residency, jurisdiction, retention, and deletion; treat DNS/IaC/tokens/Access as production.

## Product selection

**Compute:** Pages for static/JAMstack with Functions and Git previews; Workers for new HTTP APIs, SSR, gateways, and
full-stack apps; Workers for Platforms for multi-tenant dispatch; Containers or external origins for heavy native
workloads. Isolates are not a general container runtime.

| Need | Product | Core semantics |
|---|---|---|
| Config, flags, read-heavy data | KV | Eventually consistent, last-write-wins, no CAS |
| Objects, assets, backups | R2 | Strong object consistency, S3 API, no egress fees |
| Small/medium relational data | D1 | SQLite, single primary writer, atomic `batch()` |
| Coordination, counters, realtime | Durable Objects | Serialized per object, transactional storage |
| Async jobs, fan-out, buffering | Queues | At-least-once, unordered, retries, DLQ |
| External Postgres/MySQL | Hyperdrive | Pooling and query caching, not storage |

**Edge network:** Cache Rules, Tiered Cache, Cache Reserve, Argo, Load Balancing, Access, Gateway + WARP, Tunnel,
Turnstile; choose by measured hit ratio, origin latency, access model, and cost, and verify current plan availability.

## Workers

- ES modules: `export default { async fetch(request, env, ctx) }`; keep handlers thin and policy in testable modules.
- Bind explicitly (`env.KV`, `env.DB`, `env.BUCKET`, `env.QUEUE`) with least privilege per Worker and environment.
- Pin `compatibility_date`; add `compatibility_flags` only with a documented reason and removal plan (`nodejs_compat`).
- No process-level mutable state, local filesystem, or single-instance assumptions. Budget CPU, wall-clock, subrequests,
  and connections; verify current limits and offload long work to Queues, DO, Containers, or origin.
- Stream bodies/responses; avoid buffering. `waitUntil()` is bounded background work, not durable jobs.
- Service bindings/RPC avoid public ingress but do not replace authz or validation. Smart Placement helps origin-bound
  work but can hurt edge-local latency; measure both. Cron Triggers are UTC, may invoke more than once: make jobs
  idempotent, lock with DO where needed, emit metrics.
- Test routing, bindings, authz, errors, and streaming with `vitest-pool-workers`/Miniflare. Local success is not
  WAF/cache/limit proof.

## Pages

- Pages fits static/JAMstack with Git previews and Functions; for new full-stack projects, compare Workers static assets
  and Workers Builds.
- Pin build command, output directory, Node version, and env vars. No secrets in public build variables. Bind data per
  environment so previews cannot write production; protect or disable previews that expose data.
- `functions/` is file-based routing; `_middleware.js` wraps matches. Use `context.next()`, `context.env`, and
  `context.waitUntil()` deliberately.
- `_routes.json` limits Function invocations; exclude static assets. `_headers`/`_redirects` are static config:
  review redirect loops, open redirects, and header injection.
- Validate custom domains/TLS/DNS; roll back through deployment history and verify build, bindings, and cache state.

## Data and state

- Write a consistency table per feature: read path, write path, staleness tolerance, conflict rule, recovery.
- KV: global reads, eventual writes, last-write-wins, no CAS. Never use for auth revocation, inventory, counters, locks.
- R2: durable object store; design prefixes, lifecycle, multipart, presigned URL scope, and access policy. Verify
  conditional-write support before relying on it for concurrency.
- D1: single primary writer; `batch()` is atomic, but interactive transactions across requests are unsupported. Use read
  replication/Sessions API only with a read-your-writes plan.
- Durable Objects: serialized per object, transactional storage, alarms. Choose keys that avoid hot spots; prefer
  SQLite-backed classes for new work where supported.
- Queues: at-least-once, unordered. Consumers idempotent and bounded; configure retries and a DLQ.
- Hyperdrive pools/caches external Postgres/MySQL; not durable storage, and cached reads may be stale. Cache API is
  per-colo and ephemeral.

## Distributed systems

- Idempotency keys stored in D1/DO/R2 with uniqueness; return the original result on replay.
- Retries: exponential backoff, jitter, max attempts, deadline; retry only idempotent or deduplicated operations. DLQs
  for poison messages and an operator path to inspect, replay, or discard.
- Ordering: partition by key into a DO or ordered stream; never assume Queue order.
- Concurrency: DO alarms/`blockConcurrencyWhile` for short critical sections, not long I/O; guard lost updates with
  transactions/versions/single writer. Outbox/saga for cross-service consistency; no distributed transaction spans
  Workers, D1, R2, and APIs.
- Multi-tenant: tenant from trusted token/session, scope every key/query/object, test cross-tenant denial. Version keys
  or purge by tag after writes; TTL alone is not correctness.

## CDN and caching

- Model the hierarchy: browser -> edge -> Tiered Cache -> Cache Reserve -> origin; know which layer can serve stale.
- Classify routes: public static, public dynamic, per-tenant, authenticated, never-cache. Sensitive responses bypass.
- Cache keys: host, path, normalized query, justified headers/cookies, device or language. Extra components lower hit
  ratio and raise poisoning risk.
- Use `Cache-Control`, `CDN-Cache-Control`, and `Cloudflare-CDN-Cache-Control` deliberately; stale-while-revalidate and
  stale-if-error only when stale content is acceptable.
- Tiered Cache/Cache Reserve improve hit ratio; they do not fix bad keys or auth leakage. Argo improves path selection,
  not correctness. Purge targeted URL/tag/prefix; purge-all only for emergencies with approval.
- Poisoning: never reflect unkeyed headers/cookies into cached responses; normalize paths/queries; validate `Host` and
  forwarded headers at origin.
- Deception: never cache authenticated/personalized pages under static-looking paths; enforce `private`/`no-store` and
  edge bypass for session requests. Origin protection: authenticated origin pulls/mTLS, Tunnel or allowlisted ingress,
  no public bypass, rate limits at both layers.

## Edge security

- TLS Full (strict) with valid origin certs; never Flexible in production. Enforce minimum TLS, HSTS after HTTPS is
  proven, DNSSEC where supported.
- WAF: managed rules, tuned exceptions, custom abuse rules; review order and bypasses. Rate limiting: correct key
  (IP/token/tenant/route), realistic threshold and mitigation, monitor collateral damage.
- Bot management/Turnstile: risk scores and server-side siteverify; never trust client success alone; provide accessible
  fallbacks.
- Origin: authenticated pulls/mTLS, Tunnel, IP allowlists, firewall; direct origin bypass defeats edge controls.
- API tokens scoped, expiring, IP-restricted; no global API key; rotate and audit; separate CI and human tokens.
- Secrets in Workers secrets/Secrets Store, never `[vars]`, source, logs, or Terraform state; `.dev.vars` local and
  gitignored.
- Headers/CORS/CSRF: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`; explicit CORS
  allowlists; CSRF for cookie sessions. Alert on WAF blocks, rate-limit spikes, Access denials, and origin 5xx.

## Zero Trust

- **Access** is an identity-aware proxy: IdP, policies, groups, session duration, service tokens. Avoid
  `everyone`/`bypass` without documented compensating controls.
- **Gateway** enforces DNS/HTTP/egress policy for enrolled devices; **WARP** steers traffic. Neither covers unenrolled
  users or arbitrary server workloads without a deployment plan.
- **Tunnel** (`cloudflared`) uses outbound-only connectors: HA, non-root, restricted egress, rotated tokens; no direct
  origin fallback. mTLS/service tokens are scoped per app and rotated; posture/session length are policy inputs.
- Export Access/Gateway logs; alert on policy changes, denials, connector down. **Teleport distinction:** Teleport adds
  certificate-based SSH/Kubernetes/database access with protocol-aware RBAC and session recording; it complements
  Cloudflare's edge SSO/egress/private connectivity and is not a substitute.

## Tool selection

| Situation | Default tool | Rule |
|---|---|---|
| New Cloudflare project | `cf` | Run `cf init .` or `cf init <name>`; commit `cloudflare.config.ts`. |
| `cloudflare.config.ts` exists | `cf` | Use `cf dev`, `cf build`, `cf deploy`, and `cf previews deploy`. |
| `wrangler.jsonc`/`wrangler.toml` exists, no `cf` config | Wrangler for the project; `cf` for resources | Keep the existing project tool. Do not migrate silently. |
| Wrangler config plus `cf` dependency, or both configs | Manual review | Confirm the intended migration owner before changing the deploy path. |
| Account, zone, DNS, storage, security, or Access operations | `cf` | Use `cf` in every project, including Wrangler projects. |
| Terraform/OpenTofu-managed resources | IaC owner | One manager per resource; do not let `cf` drift from reviewed plans. |

`scripts/detect-cloudflare-stack.sh` reports local signals and a recommended tool. If detection is ambiguous,
stop and ask instead of guessing.

## Wrangler

Wrangler is the compatibility path for existing `wrangler.jsonc`/`wrangler.toml` projects. Do not introduce it
into new Cloudflare projects; use `cf init` and `cloudflare.config.ts` instead.

- Prefer versioned `wrangler.jsonc`/`wrangler.toml`; define name, main, compatibility date, bindings, routes, vars.
- `wrangler dev` (local workerd), `wrangler types`, `wrangler deploy`/`versions upload`, deployments/rollback.
- Pre-deploy: type check, tests, `--dry-run`, config diff, migrations. CI uses scoped tokens from a secret manager.
- Use `cf` for account/resource commands even while Wrangler owns the project deploy path.
- Do not use `wrangler dev --remote` with production data or secrets; never commit secrets in config.

## Cloudflare CLI (`cf`)

- `cf` is the default CLI for Cloudflare work: the public API, account/resource operations, and new Workers/Pages
  projects using `cloudflare.config.ts`.
- Default to `cf` for new projects, API/resource work, and `cloudflare.config.ts` projects. Keep Wrangler only for
  existing `wrangler.jsonc`/`wrangler.toml` projects; `cf` does not read that config or reuse `wrangler login`.
- New projects use `cf init .` or `cf init <name>`, commit `cloudflare.config.ts`, pin `cf` as a development
  dependency, and use `cf dev`/`cf build`/`cf deploy`. Do not scaffold new Cloudflare projects with Wrangler.
- `cloudflared` remains the Tunnel/WARP daemon CLI. `cf`, Wrangler, `cloudflared`, and Terraform have different
  jobs; one owner per resource and per project deploy path.
- Install and pin `cf` (project dev dependency in CI, global locally), verify `cf --version`, and use
  `cf self-update` deliberately. Node LTS is required.
- Discover commands with `cf cli search "<task>"`, inspect with `cf schema <command>` and `--help`, and use
  `cf docs search` for documentation. Never guess generated command names or flags.
- Authenticate interactively with `cf auth login` or named profiles; in CI use scoped `CLOUDFLARE_API_TOKEN` and
  `CLOUDFLARE_ACCOUNT_ID` from a secret manager. No Global API Key, no committed tokens.
- Read/list/get before mutation; preview with `--dry-run`, pass explicit account/zone IDs, test in a sandbox, and
  require approval for DNS, WAF, Access, billing, deletes, and production deploy.
- Non-interactive destructive commands abort without `--force`; `--force` can do more than skip a prompt, so read
  `--help` and never add it blindly.
- `cf` API results are JSON on stdout; messages and pagination metadata go to stderr. Scripts must not merge streams
  when parsing JSON, and must handle missing `total_pages` and cursor pagination defensively.
- `--local` covers only supported KV/D1/R2 operations. Use Wrangler/`workerd`/Miniflare for Worker tests and never
  treat `cf` as a full local emulator.

## Terraform and OpenTofu

- Pin provider/lock; review major upgrades; keep state remote, encrypted, locked, and access-controlled.
- Manage zones, DNS, rulesets, Workers, Pages, KV, R2, D1, Queues, Access, and Logpush as code.
- One owner per resource: Terraform for infrastructure, `cf` for Worker releases by default, Wrangler only for
  existing Wrangler-configured projects, or a composed pipeline.
- Review plans for DNS/routes, WAF/security, Access, and stateful destroys; `prevent_destroy` critical stores.
- No secrets in `.tf`/`.tfvars`/plans/outputs; use a secret manager and a deploy step; detect drift in code.

## Performance

- Budget per route: TTFB, LCP/INP/CLS, cache hit ratio, Worker CPU p95, origin latency, errors, Queue lag.
- Measure real users (RUM) and edge analytics; synthetic tests miss geography, devices, cache distribution.
- Reduce origin work: correct caching, compression, streaming, connection reuse, fewer subrequests.
- Workers: stream SSR/`HTMLRewriter`, avoid buffering, set timeouts. D1: index/bound queries, avoid scans/N+1.
- DO: shard by tenant/entity and use alarms, not polling. Queues: size concurrency/batch; watch backlog/DLQ.
- Re-measure each change; keep a baseline and roll back regressions.

## Observability and operations

- Structured logs: request ID, route, status, duration, cache status, colo, tenant, Ray ID; no secrets/tokens/PII.
- Workers Logs/Tail Workers for debugging, Logpush for durable export, Analytics Engine for metrics, GraphQL Analytics.
- Alert on 5xx/1101/1102, origin 52x, WAF/rate limits, Access denials, Tunnel down, Queue DLQ, D1 errors.
- SLOs/error budgets; dashboards/runbooks linked to alerts; sample/redact/retain; control Logpush cost.
- Practice rollback: Worker version, Pages deployment, DNS, WAF rule, cache purge; verify after rollback.

## Troubleshooting

- Start with Ray ID and request path; compare `cf-cache-status`, headers, origin logs, and Worker logs.
- Separate edge, Worker, binding, and origin failures; reproduce locally only where emulation covers the path.
- Classes: 52x origin/TLS, 1101 Worker exception, 1102 resource limit, 1015 rate limit, 1020 Access, 1033 Tunnel.
- Cache: rule order, key, TTL, `Vary`, cookies, purge propagation. Access/Tunnel: IdP, policy, connector, DNS, origin.
- Record timestamps, Ray IDs, commands, headers, logs, ruled-out causes; never disable security controls to "fix".

## Diagrams

`references/diagrams.md` has Mermaid request-path, compute, state, cache, Zero Trust, and write-flow diagrams. Adapt to
the real architecture; do not present an unverified diagram as truth.

## Anti-patterns

- Global mutable state or in-memory caches in Workers.
- KV for locks, counters, inventory, or authorization.
- `Cache Everything` on HTML, APIs, or authenticated routes; caching `Set-Cookie`.
- Flexible/disabled TLS, weak minimum TLS, direct public origin, wildcard CORS.
- Secrets in Wrangler vars, source, logs, Terraform state, or CI output.
- Access `everyone`/`bypass` without documented exception.
- Workers without compatibility date; DO/D1 without migrations; Queues without DLQ.
- `cf`, Wrangler, and Terraform owning the same resource or Worker deploy path without a boundary.
- Scaffolding a new Cloudflare project with `wrangler init` instead of `cf init`, or keeping Wrangler after a
  verified `cf migrate`.
- Running `cf` mutations without a dry-run/approval, or adding `--force` to silence prompts.
- Treating `cf` as an offline/full emulator or assuming it reuses the Wrangler login.
- Dashboard-only changes, no drift detection, no rollback; quoting volatile limits/prices.

## Audit checklist

- [ ] Request path, DNS, TLS, cache, Worker, bindings, origin, owners mapped.
- [ ] Compute and state choices match workload limits, consistency, durability, transactions, tenancy.
- [ ] Workers stateless; compatibility date/flags pinned; limits budgeted.
- [ ] Pages build, previews, Functions, `_routes.json`, `_headers`, `_redirects`, domains, rollback reviewed.
- [ ] Cache keys/TTLs/auth/purge explicit; poisoning/deception controls present.
- [ ] WAF, rate limiting, bot/Turnstile, TLS, DNSSEC, origin lock-down reviewed.
- [ ] Tokens scoped; secrets outside config/state/logs; headers/CORS/CSRF sound.
- [ ] Access/Gateway/WARP/Tunnel least privilege; logs exported.
- [ ] `cf`-first decision recorded; new projects use `cf init`/`cloudflare.config.ts`; Wrangler exception justified.
- [ ] `cf`/Wrangler/OpenTofu ownership clear; CLIs pinned; API mutations previewed and drift-free.
- [ ] `cf` account/zone selection explicit; `--force` reviewed; scripting separates stdout/stderr.
- [ ] Performance budgets and observability signals measured.
- [ ] Migrations, DLQs, retries, idempotency, rollback, runbooks, local-test limits documented.

## Review output format

1. **Scope and evidence.** Files, zones, accounts, commands, inaccessible areas; state that the review is read-only.
2. **Findings.** Severity-ordered (Critical/High/Medium/Low/Note): title, location, evidence, impact, fix, verification.
3. **Architecture and security.** Request path, product fit, consistency, tenancy, failure domains; edge controls,
   origin protection, secrets, identity, data handling, logging, compliance, cost.
4. **Performance and operations.** Budgets, cache behavior, limits, observability, runbooks, rollback.
6. **Verification and residual risk.** Local/sandbox/IaC checks, acceptance criteria, accepted risks, owners, expiry.

## Scripts

- `scripts/detect-cloudflare-stack.sh` — read-only local stack/risk detector with a cf-first tool recommendation.
- `scripts/check-cloudflare-skill.sh` — offline structural check and detector fixtures for the cf-first contract.

## References

- `references/architecture-principles.md` - request path, data gravity, consistency, boundaries, tenancy, ADRs.
- `references/workers.md` - runtime, bindings, limits, streaming, service bindings, cron, testing.
- `references/pages.md` - builds, previews, Functions, headers, redirects, routes, domains, rollback.
- `references/data-state.md` - KV, R2, D1, DO, Queues, Hyperdrive semantics, migrations, consistency.
- `references/distributed-systems.md` - idempotency, retries, DLQ, ordering, concurrency, outbox/saga, tenancy.
- `references/cdn-caching.md` - hierarchy, keys, TTLs, purge, Tiered Cache, Cache Reserve, Argo, poisoning.
- `references/edge-security.md` - WAF, rate limiting, bot/Turnstile, TLS, origin protection, secrets, headers.
- `references/zero-trust.md` - Access, Gateway, WARP, Tunnel, mTLS, service tokens, IdP, posture, Teleport.
- `references/wrangler.md` - config, environments, secrets, commands, CI, deployment, rollback.
- `references/cloudflare-cli.md` - `cf` vs Wrangler/`cloudflared`, auth, discovery, safe mutations, CI, limits.
- `references/terraform.md` - provider, state, resources, ownership, plan review, drift, CI.
- `references/performance.md` - budgets, measurement, caching, Workers, D1, DO, Queues, load testing.
- `references/observability-operations.md` - logs, metrics, traces, alerts, SLOs, runbooks, privacy, cost.
- `references/troubleshooting.md` - Ray IDs, cache/Worker/origin triage, error classes, evidence, escalation.
- `references/diagrams.md` - Mermaid request-path, selection, cache, Zero Trust, and write-flow diagrams.
- `references/audit-checklist.md` - full checklist, severity model, report template.
- `scripts/detect-cloudflare-stack.sh` - read-only local stack/risk detector with tool recommendation.
- `scripts/check-cloudflare-skill.sh` - offline cf-first contract and detector verification.

## Related skills

- `cloud-security`, `infrastructure-as-code`, `network` for identity, IaC state/plans, DNS/TLS/routing.
- `web-frontend`, `web-backend`, `pwa`, `identity-auth-architect` for app behavior, headers, CWV, auth sessions.
- `zero-trust-access`, `incident`, `devsecops`, `testing`, `documentation` for Teleport, RCA, privacy, tests, ADRs.
