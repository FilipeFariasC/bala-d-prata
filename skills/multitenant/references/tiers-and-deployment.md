# Tiers and Deployment

## Tier contract

For each tier define:

- isolation model (Pool/Hybrid/Silo/cell)
- features/entitlements
- quotas and rate limits
- availability/SLO/support
- data residency/region options
- security options (SSO, SCIM, audit log, BYOK/KMS, private connectivity)
- backup/restore/RPO/RTO
- pricing/cost attribution basis

## Example mapping

| Tier | Model | Typical deployment | Notes |
|---|---|---|---|
| Free | Pool | shared app, shared schema/cell | strict quotas, low-cost |
| Pro | Pool/cell | shared app, stronger quotas | custom domain/SSO optional |
| Enterprise | Hybrid/Silo | dedicated DB/namespace/cluster as needed | residency, BYOK, audit, SLA |

## Deployment patterns

- **Pool:** shared deployment, tenant config in control plane.
- **Cell-based pool:** multiple shared stacks; tenant placed by cell.
- **Silo:** dedicated runtime/data per tenant; template-driven IaC.
- **Hybrid:** router/control plane selects tenant placement.

## Tier migration

1. Confirm target entitlements and placement.
2. Provision target resources.
3. Sync data/config (snapshot + incremental or dual-write when justified).
4. Verify integrity and isolation.
5. Cut over routing.
6. Observe; keep rollback window.
7. Decommission old placement after confirmation.

Rules:
- no data loss; explicit RPO/RTO.
- idempotent cutover.
- customer-visible maintenance window when needed.

## Cost and FinOps

- Track cost by tenant/cell/tier where possible.
- Silo tenants need cost attribution and minimum commitment.
- Set autoscaling max caps.
- Clean up orphaned dedicated resources on offboarding.
- Avoid "premium" dedicated resources left idle after downgrade.

## Governance

- Document grandfathered tiers.
- Deprecate features/tiers with migration path and notice.
- Audit entitlement changes.
