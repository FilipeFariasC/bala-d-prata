# Edge Security

## Shared responsibility

Cloudflare secures the edge network; you secure configuration, origin, identity, application logic, and data. WAF
rules do not replace input validation, authorization, or secure defaults. Apply `cloud-security`,
`engineering-practices`, and `devsecops` for cross-cutting policy.

## TLS and certificates

- Use **Full (strict)**: Cloudflare validates the origin certificate and hostname. Never use Flexible in production.
- Prefer a Cloudflare Origin CA certificate or a publicly trusted certificate on the origin; automate renewal.
- Enforce a modern minimum TLS version; disable legacy protocols/ciphers where the plan allows.
- Enable HSTS only after HTTPS works for all subdomains; start with a short max-age and no preload.
- Enable Always Use HTTPS and Automatic HTTPS Rewrites; avoid mixed content.
- Enable DNSSEC where the registrar supports it; monitor DS/DNSKEY changes.
- CAA records restrict who can issue certificates; review them with DNS changes.
- mTLS/Authenticated Origin Pulls for origin authentication; do not rely on IP allowlists alone.

## WAF

- Enable the Cloudflare Managed Ruleset and OWASP Core Ruleset where appropriate; tune false positives with logged
  exceptions and an expiry/review date.
- Custom rules for known abuse: admin paths, suspicious methods, bad user agents, geographies, ASNs, and high-risk
  routes. Keep expressions readable and documented.
- Rule order matters. A broad allow/skip can bypass later rules; review skips and their scope.
- Use managed challenge/JS challenge rather than block for ambiguous traffic; ensure accessibility and API behavior.
- Log matched rules and request IDs; sample high-volume rules to control cost.
- Test changes in log/Simulate mode where available; never tighten rules blindly on production.

## Rate limiting

- Choose the counting characteristic that matches abuse: IP, API token, tenant, path, header, cookie, ASN, country.
- Set thresholds from observed traffic, not guesses. Separate burst and sustained limits.
- Define mitigation: block, managed challenge, JS challenge, or log. Challenges can break non-browser clients.
- Scope rules narrowly; a global low limit can cause outages during launches or retries.
- Monitor 429/block rates and customer impact; add allowlists for health checks and trusted integrations.
- Combine edge rate limits with application-level per-tenant quotas and queue backpressure.

## Bot management and Turnstile

- Bot scores are signals, not verdicts. Combine with route sensitivity, auth state, and behavior.
- Allow verified bots (search engines, monitors) explicitly; do not block all automated traffic.
- Turnstile: server-side `siteverify` is mandatory; validate token, secret, remote IP where appropriate, and
  single-use/expiry behavior.
- Provide accessible fallbacks and clear errors; CAPTCHAs are not an accessibility strategy.
- Do not use Turnstile as the only defense for sensitive actions; combine with auth, rate limits, and validation.
- Avoid fingerprinting or tracking beyond stated privacy policy and consent requirements.

## DDoS and traffic surge

- Cloudflare DDoS protection is automatic for proxied records; keep records proxied where protection is required.
- Origin must still handle cache-miss stampedes, retry storms, and application-layer floods.
- Use rate limits, cache shielding, connection limits, and queue-based buffering.
- Pre-warm caches before launches; validate origin capacity at expected miss rates.
- Define escalation: status page, customer communication, on-call, and origin failover.

## Origin protection

- Block direct-to-origin traffic with firewall rules; allow only Cloudflare IP ranges or Tunnel/mTLS.
- Prefer Cloudflare Tunnel for private origins; no inbound ports, outbound-only connectors.
- Authenticated Origin Pulls/mTLS validates Cloudflare as the client; configure the origin to require it.
- Do not publish origin IPs in DNS history, certificates, error pages, or public repositories.
- Separate public cacheable origins from private/admin origins where practical.
- Patch origin software and monitor origin logs for requests that bypass the edge.

## API tokens and secrets

- Use scoped API tokens with least privilege, expiry, and IP restrictions. Never use the global API key for automation.
- Separate tokens by environment, purpose, and team; rotate on schedule and on suspicion.
- Store tokens in a secret manager/CI vault; never in source, logs, URLs, or Terraform state.
- Workers secrets/Secrets Store for runtime secrets; `.dev.vars` local only and gitignored.
- Do not print secret values in errors, debug logs, or CI output. Redact at the logging boundary.
- Audit token creation/use; alert on anomalous API activity.

## Headers, CORS, and CSRF

- Set a strict CSP; prefer nonces/hashes over `unsafe-inline`. Test with report-only before enforcing.
- `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`, and frame protections as appropriate.
- HSTS on HTTPS only; `includeSubDomains`/preload only when every subdomain is ready.
- CORS: explicit allowlist of origins, methods, and headers; no wildcard with credentials; validate `Origin` server-side.
- CSRF: tokens and/or SameSite cookies for cookie-based sessions; protect all state-changing methods; verify Origin.
- Do not rely on edge-injected headers for authorization; the origin must validate.
- Strip client-supplied forwarding/rewrite headers at the edge and origin.

## Logging and incident response

- Log WAF actions, rate-limit events, Access/Gateway decisions, origin 5xx, and token changes to a durable sink.
- Include Ray ID, rule ID, route, status, and a redacted client identifier; never secrets/PII.
- Alert on block spikes, rate-limit spikes, origin bypass attempts, and configuration changes.
- Keep an incident runbook: identify, contain (rule/token/origin), eradicate, recover, review.
- Preserve evidence before changing rules; coordinate with `incident` for RCA and postmortems.
- Test restore/rollback of security rules; a bad WAF rule can be an outage.

## Review checklist

- [ ] TLS Full (strict); valid origin cert; modern minimum; HSTS safe.
- [ ] DNSSEC/CAA reviewed; proxied records intentional.
- [ ] WAF managed/custom rules reviewed; skips scoped and expiring.
- [ ] Rate limits keyed/scoped and tuned; challenge UX acceptable.
- [ ] Bot/Turnstile server-side validation; accessible fallback.
- [ ] Origin direct access blocked; Tunnel/mTLS/AOP configured.
- [ ] API tokens scoped/expiring; secrets outside code/state/logs.
- [ ] CSP/HSTS/CORS/CSRF/headers reviewed at origin.
- [ ] Logs exported, alerts configured, incident runbook current.
- [ ] Security changes have rollback and verification.

## Anti-patterns

- Flexible TLS or TLS Off "to make it work".
- Wildcard CORS with credentials or reflecting any origin.
- WAF rule with a broad skip/allow and no owner.
- Global rate limit that breaks launches, retries, or health checks.
- Trusting client headers (`X-Forwarded-For`, `X-Original-URL`) for auth or routing.
- API tokens in CI logs, Terraform state, or frontend bundles.
- Turnstile token accepted without server-side verification.
- Public origin reachable directly, bypassing WAF/cache/Access.
