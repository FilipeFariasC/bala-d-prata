# Pages

## When Pages fits

- Static sites and JAMstack frameworks with Git-integrated builds and previews.
- Existing Pages projects with Pages Functions.
- Marketing sites, docs, blogs, and frontends that call APIs elsewhere.
- For a new full-stack app with heavy bindings, streaming, or gradual deployments, compare Workers with static assets
  and Workers Builds before choosing Pages.

## Project configuration

- Pin the build command, output directory, root directory, Node version, and environment variables.
- Keep build-time public variables free of secrets; anything shipped to the browser is public.
- Use separate Pages projects or environments for production and previews where data or integrations differ.
- Store secrets as Pages environment secrets, scoped to the environment that needs them.
- Review build logs for accidental secret printing and dependency confusion.
- Keep a lockfile and reproducible install; pin framework adapters.

## Build and deploy

- Git integration: every push builds; production branch deploys production, other branches create previews.
- Direct upload: `wrangler pages deploy <directory>` for CI-built artifacts; pin Wrangler and use scoped tokens.
- Review the diff of `_headers`, `_redirects`, `_routes.json`, Functions, and bindings before deploy.
- Build output is immutable per deployment; do not patch uploaded assets in place.
- Validate the build locally where possible (`wrangler pages dev`), then smoke-test the deployed preview.
- Keep the previous deployment available for rollback.

## Preview deployments

- Previews are public URLs unless protected. Treat them as internet-facing environments.
- Protect previews with Cloudflare Access or disable them when they can expose private data, admin tools, or integrations.
- Never let previews write production D1/R2/KV/Queues. Bind preview data stores separately.
- Do not put production API tokens in preview variables.
- Add `X-Robots-Tag: noindex` or robots rules for non-public previews; do not rely on obscurity.
- Clean up stale preview deployments and branches to reduce attack surface and cost.

## Functions

- `functions/` maps files to routes: `functions/api/hello.js` -> `/api/hello`; `[[path]].js` catches segments.
- `_middleware.js` runs for matching routes; call `context.next()` and handle its response deliberately.
- `context.env` exposes bindings; `context.waitUntil()` is bounded background work.
- Keep Functions small; share logic with Workers-compatible modules.
- Validate inputs, enforce authz, set timeouts, and return safe errors just like Workers.
- Avoid catch-all Functions that route every request through code; static assets should be served statically.
- Type bindings with generated types where supported; test with `wrangler pages dev`.

## Bindings

- Bind KV, R2, D1, Durable Objects, Queues, service bindings, and AI per environment.
- Prefer least privilege: one binding per purpose, not one token with account-wide access.
- Pages Functions bindings can be configured in the dashboard or Wrangler config depending on project setup; keep one
  source of truth and document it.
- Preview and production must not share mutable state.
- Verify binding availability at runtime and fail clearly; do not silently fall back to an insecure default.

## `_headers`

- Static header rules; syntax is path + header lines. Applies to Pages/Workers static assets when supported.
- Set security headers: CSP, HSTS (after HTTPS is proven), `X-Content-Type-Options`, `Referrer-Policy`,
  `Permissions-Policy`, and frame ancestors as appropriate.
- Set cache headers for immutable assets and HTML separately. Do not cache HTML with user-specific content.
- Avoid header injection from untrusted values; `_headers` is static, so dynamic headers belong in Functions.
- Test with `curl -I` on preview and production; confirm redirects do not drop headers.

## `_redirects`

- Static redirect rules with status codes (301/302/303/307/308). Order matters; first match wins.
- Avoid open redirects: never build a destination from an unvalidated query parameter.
- Prevent loops and chains; test old URLs, trailing slashes, and locale paths.
- Use 301 only for permanent moves; use 302/307 for temporary behavior.
- Keep redirects in version control; large redirect sets are code and need review.

## `_routes.json`

- Controls which paths invoke Functions. `include` and `exclude` patterns determine invocation.
- Exclude static assets explicitly to reduce invocations, latency, and cost.
- Keep the rule set small and test it: a wrong exclude can bypass auth middleware.
- Review changes with the Functions routes; a catch-all include plus auth middleware is a common safe pattern, but it
  costs invocations for every request.
- Document why each include/exclude exists.

## Custom domains, TLS, and DNS

- Add custom domains in Pages, then create the required DNS records. Proxied records get Cloudflare edge TLS/WAF.
- Validate certificate status, redirects, HSTS, and canonical host before cutover.
- Keep one canonical host; redirect aliases deliberately.
- For apex domains, confirm the DNS setup supported by Cloudflare and the project.
- Remove unused domains and DNS records after migration.

## Rollback

- Roll back to a previous deployment in the Pages dashboard or via the deployment API/CLI where supported.
- Verify the build artifact, Functions, bindings, environment variables, and cache behavior after rollback.
- Purge cache only for changed assets; purging everything can cause an origin stampede.
- If a bad release wrote data or ran migrations, rollback code is not enough: use a data recovery plan.
- Record the rollback deployment ID and reason.

## Limits and operations

- Verify current Pages limits (builds, Functions, file size, routes) in Cloudflare docs; do not hardcode them.
- Monitor build failures, Function errors, 5xx, cache hit ratio, and Core Web Vitals.
- Alert on repeated build failures and preview deployments exposing private routes.
- Control build minutes and storage; clean old deployments and branches.
- Log Functions with request IDs; do not log secrets or PII.

## Migrating Pages to Workers

- Workers static assets support `_headers`, `_redirects`, and SPA fallback; map Pages behavior explicitly.
- Move Functions to Worker routes/handlers; preserve auth middleware order and binding names.
- Re-test previews, custom domains, redirects, headers, and cache rules.
- Run both in parallel behind DNS/canary where feasible; keep rollback to Pages until verified.
- Do not migrate only for fashion; migrate for capabilities, limits, or operational consolidation.

## Review checklist

- [ ] Pages still the right fit vs Workers.
- [ ] Build command/output/Node/env pinned; no secrets in public vars.
- [ ] Previews protected or disabled; separate data stores.
- [ ] Functions routes, middleware, authz, and timeouts reviewed.
- [ ] Bindings least privilege and per environment.
- [ ] `_headers` security/cache headers correct.
- [ ] `_redirects` free of loops/open redirects.
- [ ] `_routes.json` excludes static assets and preserves auth.
- [ ] Custom domains/TLS/DNS and canonical host verified.
- [ ] Rollback and cache purge plan tested.
- [ ] Build/Function limits and cost monitored.

## Anti-patterns

- Secrets in build-time public variables.
- Previews sharing production databases or tokens.
- Catch-all Functions for static assets.
- Open redirects or redirect loops.
- Caching HTML with user-specific content.
- No rollback path or no post-rollback verification.
- Pinning nothing (Node, Wrangler, framework adapter) and calling builds reproducible.
