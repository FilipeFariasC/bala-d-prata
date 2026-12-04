# Tenant Model

## Core concepts

| Term | Meaning |
|---|---|
| Tenant | Isolation and billing boundary (top-level for SaaS ownership) |
| Account/Organization | Business/customer container; may map 1:1 to tenant |
| Workspace/Project | Sub-scope inside tenant; inherits tenant isolation |
| User | Identity; may belong to multiple tenants with different roles |
| Membership | User + tenant + role/permissions + status |

Do not conflate user identity with tenant identity.

## Tenant registry

Control-plane record (source of truth):

- `tenant_id` (stable, opaque, never reused)
- name/display metadata
- status: `pending`, `provisioning`, `active`, `suspended`, `offboarding`, `deleted` (or tombstoned)
- tier/entitlements
- isolation/placement (pool, cell, db, region)
- routing (subdomain, custom domains)
- data residency/region
- security settings (SSO, MFA policy, BYOK references)
- quotas/limits
- created/updated/audit timestamps

## Lifecycle

```text
request -> pending -> provisioning -> active -> suspended -> offboarding -> deleted/tombstoned
                          ^              |
                          +-- retry -----+
```

Rules:
- Every transition is idempotent and audited.
- Provisioning uses a state machine with compensating actions.
- Suspension disables access but preserves data per policy.
- Offboarding handles export (if required), deletion/anonymization, key revocation, and routing tombstone.

## Entitlements and quotas

Define per tier:
- features (SSO, SCIM, audit logs, custom domain, API access)
- limits (users, projects, requests/min, storage, jobs, seats)
- SLO/support level
- residency/isolation options

Enforce server-side. Do not rely on UI-only gating.

## Identity and access

- Authenticate user; resolve memberships; select tenant explicitly.
- Tenant selection must be bound to session/token.
- Admin/support access is separate role with audit and time bounds.
- Prevent tenant enumeration (uniform errors, no tenant existence leaks where sensitive).

## Custom domains

- Domain ownership verification (DNS TXT challenge).
- Store verification state and tenant binding.
- Enforce unique domain mapping.
- Handle TLS cert issuance/renewal.
- Block takeover on offboarding (remove mapping, revoke cert, tombstone).
