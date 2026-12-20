---
name: multitenant
description: "Senior multi-tenant SaaS architecture guidance. Use when designing, reviewing, or implementing multi-tenant SaaS architectures, tenant isolation, data partitioning, control/application plane separation, tenant onboarding, routing, noisy-neighbor mitigation, or tier-based deployment models (Silo, Pool, Hybrid)."
---

# Multitenant SaaS

Senior guidance for designing, reviewing, and implementing multi-tenant SaaS systems. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`. Tenant authorization design belongs to `identity-auth-architect`; personal-data governance belongs to `privacy`; this skill owns tenant architecture.

## Operating contract

1. **Model the tenant first.** Define tenant/account/org/workspace, trust boundaries, lifecycle, entitlements, and data ownership before choosing isolation.
2. **Default to the simplest viable model.** Use Pool unless isolation, compliance, residency, or performance requirements justify Hybrid or Silo.
3. **Tenant context is trusted identity.** Derive tenant from authenticated claims/session/server-side routing state; never trust client-supplied tenant IDs for authorization.
4. **Scope every path.** Data access, caches, queues, jobs, storage, logs, metrics, and admin actions must be tenant-scoped and tested.
5. **Separate planes.** Control plane manages tenants, identity, billing, routing, provisioning, and config. Application plane serves tenant workloads. Separate credentials, blast radius, and failure domains.
6. **Defense in depth.** Isolation at application, data, identity, network, compute, and observability layers. No single filter is enough.
7. **Noisy neighbors are capacity problems.** Use quotas, rate limits, concurrency limits, bulkheads, backpressure, and fair scheduling; monitoring alone is insufficient.
8. **Provisioning is a workflow.** Onboarding/offboarding must be idempotent, observable, auditable, and reversible.
9. **Tiers are contracts.** Document entitlements, limits, SLA, residency, support, and migration path for Silo/Pool/Hybrid tiers.
10. **Review is read-only by default.** Do not mutate production state. For implementation, require explicit scope, local verification, and rollback.

## Workflow

1. **Inventory.** Identify tenant model, current isolation, data stores, auth, routing, jobs, storage, observability, and deployment. `scripts/detect-tenant-stack.sh` can help.
2. **Classify requirements.** Isolation, compliance, residency, noisy-neighbor risk, scale, cost, operability, and tenant tier.
3. **Choose model.** Silo, Pool, Hybrid, or cell-based. Record tradeoffs.
4. **Design boundaries.** Tenant context propagation, control/application plane contracts, data partitioning, routing, provisioning.
5. **Define controls.** AuthZ, quotas, rate limits, encryption, audit, backup/restore, deletion/export.
6. **Plan migration.** Expand/contract, dual-write/read only when justified, rollback, verification.
7. **Verify.** Cross-tenant tests, routing tests, provisioning idempotency, load/noisy-neighbor tests, restore/deletion tests.

## Isolation models

| Model | Use when | Tradeoffs |
|---|---|---|
| Pool | Many tenants, low/medium isolation needs, cost efficiency | Strong app/data controls required; noisy-neighbor risk |
| Silo | Strict isolation, regulated/dedicated tenants, residency/BYOK | Higher cost/ops; fleet management complexity |
| Hybrid | Mixed tiers (most pooled, premium dedicated) | Two paths to operate; routing/provisioning complexity |
| Cell-based | Scale/fault-domain limit, large pooled fleet | Cell placement/routing/rebalancing complexity |

Details: `references/isolation-models.md`.

## Control plane vs application plane

| Plane | Owns | Must not own |
|---|---|---|
| Control plane | tenant registry, onboarding, billing/entitlements, routing, config, provisioning, admin operations | tenant business data path hot loops |
| Application plane | tenant workload, domain logic, tenant-scoped data access | tenant provisioning authority, global billing decisions |

Rules:
- Separate APIs, identities, credentials, and deployment cadence.
- Control-plane actions are audited and idempotent.
- Application plane fails safe when control plane is unavailable (use cached routing/config with expiry, not silent cross-tenant fallback).
- Admin/support access is explicit, time-bound, audited, and least privilege.

Details: `references/control-data-plane.md`.

## Data partitioning

| Strategy | Isolation | Cost/ops | Notes |
|---|---|---|---|
| Shared schema + `tenant_id` | Low/medium | Lowest | Default for pool; requires strict scoping and indexes |
| Schema-per-tenant | Medium | Medium | Better separation; migration/tooling complexity |
| Database-per-tenant | High | Higher | Good for premium/residency; connection and fleet overhead |
| Instance-per-tenant | Highest | Highest | Silo tier; simplest isolation, hardest fleet ops |

Rules:
- Every tenant-scoped table has a tenant key; composite indexes start with tenant key when query patterns require it.
- Use DB constraints (FKs include tenant key where appropriate) and RLS/defense-in-depth where supported.
- Avoid cross-tenant joins in pooled runtime paths.
- Plan backup/restore, PITR, deletion/export, residency, and per-tenant migration.
- Use expand/contract for schema changes; never destructive cutover without rollback.

Details: `references/data-partitioning.md`, `dba/references/security-tenancy.md`.

## Tenant routing and onboarding

Routing sources (precedence explicit): verified custom domain, subdomain, path (only if unavoidable), token claim/session, then server-side lookup. Never trust raw `X-Tenant-Id` from untrusted clients.

Onboarding workflow:
1. Validate request (idempotency key, identity, plan/entitlements).
2. Create tenant record in control plane (pending).
3. Provision identity/policy/storage/resources.
4. Seed config and routing.
5. Verify health/isolation checks.
6. Mark active; emit audit event.

Rules:
- Idempotent steps; safe retries; compensation/rollback.
- DNS/TLS/custom-domain verification before routing production traffic.
- No silent fallback to default tenant.
- Store routing table with version/TTL; cache invalidation is explicit.

Details: `references/routing-onboarding.md`.

## Noisy-neighbor mitigation

| Resource | Controls |
|---|---|
| API/requests | per-tenant rate limits, burst limits, fair queues, request size/time limits |
| Compute | concurrency limits, bulkheads, worker pools, autoscaling with max caps |
| DB | connection limits, query timeouts, tenant-aware indexes, pooler, read replicas, RLS cost awareness |
| Cache | key namespacing, TTL, size quotas, eviction isolation |
| Queue/jobs | per-tenant partitions/quotas, max in-flight, dead-letter, backoff |
| Storage | per-tenant prefixes/buckets/policies, bandwidth/IO limits where available |

Rules:
- Define SLOs and per-tenant quotas per tier.
- Detect with per-tenant metrics (RPS, latency, errors, saturation, queue depth, DB time).
- Shed load safely (429/503 with retry-after), protect control plane.
- Use cells/shards to bound blast radius.

Details: `references/noisy-neighbor.md`.

## Tier-based deployment (Silo/Pool/Hybrid)

Map tiers to measurable contracts:

| Tier example | Typical model | Controls |
|---|---|---|
| Free/standard | Pool | strict quotas, shared SLA, self-serve onboarding |
| Pro/business | Pool or cell | higher quotas, stronger SLO, optional custom domain/SSO |
| Enterprise/regulated | Hybrid or Silo | dedicated data/compute options, residency, BYOK/KMS, audit, support SLA |

Rules:
- Entitlements are enforced server-side.
- Tier migration is a planned workflow (provision, sync, verify, cutover, rollback).
- Track cost per tenant/cell/tier; avoid idle dedicated capacity.
- Document deprecation/grandfathering.

Details: `references/tiers-and-deployment.md`.

## Security and privacy

- Prevent cross-tenant IDOR/BOLA: authorize tenant + object + action.
- Test positive and negative tenant access paths.
- Protect admin/support impersonation with audit, time limits, and approval where required.
- Isolate caches/queues/storage keys by tenant.
- Encrypt in transit/at rest; consider per-tenant keys for Silo/regulated tiers.
- Do not log secrets/PII; tenant IDs in logs are identifiers - handle per privacy policy.
- For personal data, define lawful basis, retention, deletion/export, residency, and DSR flows.

Details: `references/security-isolation.md`, `devsecops`, `privacy`.

## Operations

- Tenant-aware logs/metrics/traces with controlled cardinality.
- Per-tenant health, quotas, error budgets, and runbooks.
- Backup/restore drills include tenant-scoped restore when offered.
- Upgrades: fleet rollout with canaries; tenant-aware maintenance windows for dedicated tiers.
- Offboarding: disable access, export if required, delete/anonymize, revoke keys, tombstone routing.

Details: `references/operations.md`.

## Anti-patterns

- Trusting client-provided tenant ID.
- Missing tenant filter on one query/path.
- Global admin credentials used by app runtime.
- Shared queue/cache without tenant namespace.
- Unbounded per-tenant work causing noisy-neighbor incidents.
- Silo model chosen by default without cost/ops plan.
- Pool model used for strict residency without controls.
- Manual onboarding with no idempotency/audit.
- Cross-tenant analytics path exposed to tenant runtime role.
- No tenant deletion/restore story.

## References

- `references/isolation-models.md` - Silo/Pool/Hybrid/cell decision guide.
- `references/tenant-model.md` - tenant identity, lifecycle, entitlements.
- `references/control-data-plane.md` - control/application plane boundaries.
- `references/data-partitioning.md` - data isolation and migrations.
- `references/routing-onboarding.md` - routing and provisioning workflows.
- `references/noisy-neighbor.md` - quotas, fairness, backpressure.
- `references/tiers-and-deployment.md` - tier contracts and deployment mapping.
- `references/security-isolation.md` - threat model and controls.
- `references/operations.md` - observability, SLOs, DR, offboarding.
- `references/audit-checklist.md` - review checklist and report template.
- `scripts/detect-tenant-stack.sh` - read-only tenancy stack detector.
