# Routing and Onboarding

## Tenant routing

### Resolution sources

| Source | Use | Risk |
|---|---|---|
| Verified custom domain | enterprise vanity domain | domain takeover if unverified |
| Subdomain (`tenant.example.com`) | common SaaS default | wildcard DNS/cert mistakes |
| Path (`/t/{tenant}/...`) | legacy/internal | cache/proxy confusion |
| Token/session claim | APIs/mobile | stale claim after tenant move/suspension |
| Server-side lookup | canonical | lookup latency/availability |

Rules:
- Precedence is explicit and tested.
- Do not accept untrusted `X-Tenant-Id`/query param as authority.
- For APIs, tenant comes from authenticated token/session bound to tenant.
- For web, resolve host -> tenant, bind to session, revalidate on sensitive actions.
- Cache routing decisions with TTL and invalidation on change.

### DNS/TLS

- Automate cert issuance (ACME) for custom domains.
- Verify domain ownership before activation.
- Prevent dangling CNAME takeover (remove routing on delete).
- Separate internal/admin domains from tenant domains.

## Onboarding workflow

1. **Request:** validate input, plan, idempotency key.
2. **Create tenant:** control-plane record `pending`.
3. **Provision:** identity, DB/schema/namespace/bucket, secrets refs, limits.
4. **Configure:** feature flags, routing, admin user/invite.
5. **Verify:** health check, isolation smoke test, billing/entitlement check.
6. **Activate:** status `active`, emit audit event.
7. **Notify:** welcome/invite with no secrets.

### Idempotency

- Provisioning API requires idempotency key.
- Each step stores completion state and external resource IDs.
- Retries resume from last safe step.
- Compensation for partial failures (delete orphan resources or mark failed with manual repair path).

## Offboarding

1. Suspend access.
2. Export data if contractually required.
3. Delete/anonymize per retention policy.
4. Revoke credentials/keys/domains.
5. Tombstone tenant ID/routing.
6. Emit audit event.

Never reuse tenant IDs or domain mappings without explicit safety checks.
