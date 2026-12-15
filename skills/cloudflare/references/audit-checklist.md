# Cloudflare Audit Checklist

## Scope
- Zones, accounts, hostnames, origins, Workers/Pages, D1/R2/KV/DO/Queues, Zero Trust, Terraform/cf (default),
  Wrangler (exception), owners.
- Evidence: cf/Wrangler config, Terraform plan, DNS/WAF/cache rules, logs/analytics, token scopes.

## DNS and TLS
- [ ] DNS records minimal; proxy status intentional.
- [ ] DNSSEC enabled where appropriate; no accidental exposure of origin IPs.
- [ ] TLS mode Full (strict) where origin cert is valid; no Flexible for authenticated apps.
- [ ] HSTS, minimum TLS version, cert coverage reviewed.

## CDN and caching
- [ ] Cache keys explicit; auth/cookie/vary behavior safe.
- [ ] No caching of personalized/authenticated responses.
- [ ] TTL/s-maxage/stale-while-revalidate aligned to correctness.
- [ ] Cache Rules/Tiered Cache/Cache Reserve/Argo justified.
- [ ] Purge strategy documented (tag/path/surrogate key).

## WAF and edge security
- [ ] WAF managed rules enabled/tuned; custom rules versioned.
- [ ] Rate limiting for login/API/expensive endpoints.
- [ ] Bot management/Turnstile where abuse risk exists.
- [ ] Origin restricted to Cloudflare/Tunnel/mTLS where possible.
- [ ] Security headers, CORS, CSRF controls reviewed.

## Workers / Pages
- [ ] `compatibility_date` set and reviewed; flags intentional.
- [ ] Bindings least privilege (KV/R2/D1/DO/Queues/Secrets).
- [ ] CPU/subrequest/memory limits and timeouts considered.
- [ ] No secrets in code/config; use `wrangler secret`/bindings.
- [ ] Error handling, retries, idempotency, DLQ for queues.
- [ ] Pages routes/functions/_headers/_redirects reviewed.

## Data and consistency
- [ ] KV used for eventual/read-heavy data only.
- [ ] R2 for objects; D1 for relational needs with migrations.
- [ ] DO for strong per-object coordination/state; no global-state assumptions.
- [ ] Queues consumers idempotent; DLQ configured.

## Zero Trust
- [ ] Access policies least privilege; no broad bypass/everyone for sensitive apps.
- [ ] Service tokens/mTLS scoped and rotated.
- [ ] Tunnel runs non-root with restricted egress; ingress rules minimal.
- [ ] Gateway/DNS/logging policies reviewed.

## IaC and operations
- [ ] New projects use `cf init`/`cloudflare.config.ts`; Wrangler use is an approved exception.
- [ ] `cf`/Wrangler/Terraform ownership clear; no drift/conflicting managers; API mutations previewed.
- [ ] Tokens scoped by account/zone/permissions; no global API key.
- [ ] Observability: logs, analytics, alerts, SLOs.
- [ ] Rollback plan: versions/rollbacks, DNS/WAF rule rollback.

## Findings format
- Severity, evidence (file/zone/resource), impact, recommendation, verification.
