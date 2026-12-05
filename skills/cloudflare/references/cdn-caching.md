# CDN and Caching

## Cache hierarchy

```
client cache -> Cloudflare edge (per-colo) -> Tiered Cache upper tier -> Cache Reserve -> origin
```

- Browser cache honors its own `Cache-Control`; a Cloudflare purge does not clear client caches.
- Edge cache is per-colo unless Tiered Cache/Cache Reserve extends reuse.
- Cache Reserve persists eligible content; it is not a database and has its own eligibility and purge behavior.
- Argo Smart Routing changes the network path to origin; it is not a cache and does not fix cache keys.
- Know which layer can serve stale and for how long. A stale-if-error response is still a product decision.

## Classify every route

| Class | Example | Default policy |
|---|---|---|
| Public immutable | Hashed assets, fonts, media | Long TTL, immutable, cache everything |
| Public dynamic | Catalog, marketing HTML | Short TTL/SWR with purge on publish |
| Per-tenant | Tenant dashboard/API | Cache only with tenant key + strict auth |
| Authenticated | Account, checkout, admin | Bypass cache; origin `private`/`no-store` |
| Never cache | Tokens, secrets, webhooks, health | Bypass; no store at any layer |

Write the classification into Cache Rules and origin headers. Do not leave it implicit.

## Cache key design

- Start with host + path. Add only components that change the response.
- Normalize query strings: strip tracking parameters, sort keys where supported, reject unknown/unbounded params.
- Add headers/cookies deliberately (language, device, tenant) and document why each is in the key.
- Do not rely on `Vary` alone; Cloudflare does not treat every `Vary` value as a cache key. Configure explicit key
  components where the product supports it.
- Include tenant/version in the key for per-tenant or rollout-sensitive content.
- Every key component lowers hit ratio and increases the poisoning surface. Prefer fewer, validated components.
- Never include raw `Authorization`, cookies, or user-controlled headers in a cache key unless the platform feature is
  designed for it and tested.

## TTL and directives

- `Cache-Control: public, max-age=..., s-maxage=..., stale-while-revalidate=..., stale-if-error=...`
- `CDN-Cache-Control` and `Cloudflare-CDN-Cache-Control` can target edge caches separately from browsers; use them when
  browser and edge freshness differ.
- `private`/`no-store` for authenticated or sensitive responses; `no-cache` means revalidate, not "do not store".
- `immutable` only for content-addressed/versioned assets.
- `stale-while-revalidate` improves latency but serves stale content by design; pair with purge and monitoring.
- `stale-if-error` can mask origin outages; define the maximum acceptable staleness.
- Do not use very long TTLs on HTML/API responses without a purge path.

## Cache Rules

- Cache Rules are ordered; first match wins. Review order as carefully as the rules themselves.
- Use explicit `cache eligibility`, key, TTL, and bypass actions. Avoid a broad "cache everything" rule.
- Exclude auth/session paths, `/api/*` unless proven cacheable, admin, preview, and health endpoints.
- Add a bypass for cookies that indicate a session unless the response is explicitly tenant-keyed and safe.
- Test with `curl -I` and `cf-cache-status`; rule changes can take time to propagate.
- Keep rules in IaC where possible; console-only rules drift.

## Tiered Cache, Cache Reserve, Argo

- Tiered Cache reduces origin load by using an upper tier. It works best for content with regional reuse.
- Cache Reserve persists eligible content for long-tail assets; it can reduce origin egress but adds cost and purge
  considerations.
- Argo improves path selection and reliability; it is not a substitute for origin latency work or caching.
- Measure hit ratio by tier and content class before and after enabling. A higher tier can hide a bad key.
- Verify current plan eligibility and pricing; do not hardcode assumptions.

## Auth and cookies

- Cache only public content or content keyed by a verified tenant/user dimension with strict authorization.
- Bypass cache for requests carrying session cookies unless the route is explicitly designed for shared caching.
- Never cache `Set-Cookie`, `Authorization` echoes, or personalized fragments.
- Access-protected apps should generally bypass cache for private responses; ensure Access cannot be bypassed by a
  cached copy.
- Clear/purge caches on logout or permission change where tenant data could persist.
- Test with two users/tenants: one must never receive the other's cached response.

## Purge strategy

- Prefer targeted purge by URL, tag, hostname, or prefix (plan-dependent). Use `Cache-Tag` to group related objects.
- Purge after the write commits, not before; otherwise a concurrent read can re-cache old data.
- Purge-all only for emergencies: it causes origin load, cost, and a cold cache. Require approval and monitor.
- Keep a purge audit trail: who, what, why, when, and verification.
- Browser caches are outside Cloudflare purge; use versioned URLs for critical assets.
- Test purge propagation in staging and document expected delay.

## Cache poisoning

- Never reflect unkeyed request input (headers, cookies, query params, path segments) into a cached response.
- Validate and normalize `Host`, `X-Forwarded-Host`, `X-Forwarded-Proto`, and forwarded headers at the origin.
- Reject ambiguous paths, encoded separators, duplicate parameters, and parameter cloaking.
- Do not trust `X-Original-URL`/rewrite headers from the client; strip them at the edge.
- Use a strict content type and charset; prevent HTML/JS sniffing of user content.
- Cache only successful, expected status codes; do not cache errors with user data.
- Test with cache-busting and poisoning probes in a staging zone; never test on production traffic.

## Cache deception

- Attackers request a personalized page under a static-looking path (`/account.css`, `/profile.jpg`) to make a cache
  store it.
- Origin must set `Cache-Control: private/no-store` on authenticated responses; edge rules must bypass session paths.
- Normalize extensions and paths; do not let a suffix alone decide cacheability.
- Ensure auth middleware runs before cache/static handling for protected prefixes.
- Test authenticated pages with static extensions and confirm `cf-cache-status: BYPASS`/`DYNAMIC`.

## Origin protection

- Authenticated Origin Pulls/mTLS between Cloudflare and origin; validate the client cert at the origin.
- Cloudflare Tunnel or allowlisted ingress; block direct-to-origin traffic with firewall rules.
- Do not expose origin IPs in DNS, certificates, error pages, or public repos.
- Rate limit at the edge and origin; cache stampedes can look like attacks.
- Use separate origins/hostnames for public cacheable and private traffic where practical.
- Monitor origin 5xx, cache hit ratio, and purge events; a sudden miss storm is an incident.

## Debugging cache behavior

- `cf-cache-status`: `HIT`, `MISS`, `EXPIRED`, `STALE`, `BYPASS`, `DYNAMIC`, `REVALIDATED`.
- Check response `Cache-Control`, `CDN-Cache-Control`, `Age`, `Vary`, `Set-Cookie`, and `cf-ray`.
- Confirm the request matches the intended Cache Rule (path, method, query, headers, cookies).
- Check origin headers; an origin `private`/`no-store` overrides an edge "cache everything" intent.
- For purge issues, verify tag/URL exactness and propagation; do not assume instant global purge.
- Record evidence before changing rules; cache bugs are often key/rule mismatches, not CDN failures.

## Review checklist

- [ ] Route classification and cache eligibility explicit.
- [ ] Cache key minimal, normalized, tenant-safe.
- [ ] TTL/SWR/stale-if-error justified by product staleness tolerance.
- [ ] Cache Rules ordered; auth/admin/API/preview bypassed.
- [ ] No `Set-Cookie`/personalized/authenticated data cached.
- [ ] Tiered Cache/Cache Reserve/Argo measured and costed.
- [ ] Purge by tag/URL, post-commit, audited.
- [ ] Poisoning/deception probes and negative tenant tests done.
- [ ] Origin locked down; direct bypass blocked.
- [ ] `cf-cache-status` and hit ratio monitored.

## Anti-patterns

- `Cache Everything` on HTML, APIs, or authenticated routes.
- Caching responses that set cookies or vary by user without a tenant key.
- Using TTL as the only invalidation mechanism for correctness-sensitive data.
- Trusting client `Host`/forwarded headers in cached responses.
- Purge-all as a routine deployment step.
- Enabling Tiered Cache/Cache Reserve/Argo without measuring hit ratio or cost.
- Testing cache poisoning against production.
