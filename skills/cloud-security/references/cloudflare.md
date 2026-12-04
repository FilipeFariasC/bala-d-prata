# Cloudflare Security Baseline

## Access and identity

- SSO/MFA for dashboard; least privilege roles.
- API tokens scoped by permission and resources; never global API key.
- Audit logs enabled; Logpush to SIEM/storage.

## Zero Trust / Tunnel

- Cloudflare Access for internal apps; identity-aware policies.
- `cloudflared` tunnel instead of public origin exposure where possible.
- Run `cloudflared` as non-root with hardened systemd:
  `NoNewPrivileges=true`, `ProtectSystem=strict`, `ProtectHome=true`,
  `PrivateTmp=true`, `CapabilityBoundingSet=` (empty), restrict network egress as needed.

## Edge

- TLS Full/Strict; HSTS as appropriate; modern cipher/TLS settings.
- WAF managed + custom rules; rate limiting; bot controls as needed.
- DDoS protections; cache rules mindful of sensitive content.
- DNSSEC; restrict zone transfers; monitor DNS changes.

## Apps/Workers

- Secrets in Workers secrets/bindings; no secrets in code.
- Least privilege bindings (KV/R2/D1/Queues).
- Separate dev/staging/prod environments and tokens.

## FinOps

- Monitor plan/usage limits: requests, WAF/bot features, Workers invocations/CPU, R2 storage/operations/egress, Logpush volume, Zero Trust seats.
- Set billing alerts and review usage dashboards before enabling high-cardinality features.
- Control log volume: sample/filter Logpush, tune WAF/rate-limit logging, avoid unnecessary verbose events.
- Clean up unused zones, DNS records, tunnels, Access apps, tokens, Workers/KV/R2 resources.
- Document cost impact of always-on WAF/bot/analytics features and data egress patterns.
