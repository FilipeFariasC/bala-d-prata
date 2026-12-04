# Control Plane and Application Plane

## Separation

| Concern | Control plane | Application plane |
|---|---|---|
| Tenant registry | owns | reads/caches |
| Onboarding/provisioning | owns | executes tenant workload after provisioned |
| Billing/entitlements | owns | enforces granted limits |
| Routing/config | owns source of truth | consumes |
| Tenant data | no direct business-data access by default | owns |
| Admin operations | owns audited workflows | exposes limited tenant-scoped admin features |

## Control-plane responsibilities

- tenant CRUD/lifecycle
- identity federation setup (SSO/SCIM), domain verification
- plan/entitlement/quota management
- resource provisioning (DB/schema/bucket/namespace/cell placement)
- routing table and config distribution
- support/break-glass workflows
- audit log for control actions

## Application-plane responsibilities

- authenticate and authorize within tenant context
- enforce tenant-scoped data access
- apply quotas/rate limits
- emit tenant-aware telemetry
- expose domain APIs/events

## Contracts

- Control plane publishes tenant config/routing as versioned records.
- Application plane caches config with TTL and version checks.
- Fail safe: if config missing/expired, deny access or use last-known-good for bounded time; never route to wrong tenant.
- Use idempotency keys for provisioning APIs.

## Failure domains

- Control-plane outage should not break already-provisioned tenant traffic (degraded mode).
- Application-plane incident in one cell/tenant should not affect control plane.
- Separate credentials: app runtime cannot provision/delete tenants unless explicitly required.

## Admin/support access

- Break-glass role, MFA, short-lived credentials.
- Just-in-time access with ticket/reason.
- Full audit trail (who, tenant, action, time, reason).
- No shared admin accounts.
