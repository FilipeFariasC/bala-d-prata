# Isolation Models

## Models

| Model | Description | Best for | Main risk |
|---|---|---|---|
| Pool | Shared app and shared data with tenant scoping | Most SaaS, many small/medium tenants | Cross-tenant leak, noisy neighbor |
| Silo | Dedicated stack/data per tenant | Regulated, enterprise, strict residency/BYOK | Cost, fleet drift, slow onboarding |
| Hybrid | Pool baseline + Silo for selected tenants/tiers | Mixed product tiers | Two operational paths |
| Cell-based | Multiple pooled cells; tenants placed in a cell | Large scale, blast-radius control | Placement, rebalancing, routing |

## Decision guide

Choose **Pool** when:
- tenants share same compliance/residency profile;
- strong logical isolation is acceptable;
- cost efficiency and fast onboarding matter.

Choose **Silo** when:
- tenant requires dedicated data/compute/network boundary;
- strict residency, private connectivity, or BYOK is contractual;
- tenant can absorb higher cost.

Choose **Hybrid** when:
- most tenants fit Pool;
- a small set needs Silo;
- control plane can route/provision both.

Choose **Cell-based** when:
- one pool is too large for blast radius or scaling limits;
- you need bounded failure domains and gradual rollouts.

## Comparison

| Dimension | Pool | Hybrid | Silo | Cell-based |
|---|---|---|---|---|
| Isolation | Logical | Mixed | Physical/strong | Logical + fault domain |
| Cost/tenant | Low | Medium | High | Low/medium |
| Onboarding | Fast | Medium | Slow | Fast after cell exists |
| Noisy neighbor | High risk | Mixed | Low | Bounded by cell |
| Compliance/residency | Harder | Good for premium | Best | Medium |
| Ops complexity | Low/medium | High | High | High |
| Customization | Limited | Tiered | High | Limited |

## Migration paths

- **Pool -> Hybrid:** add tenant tier/placement in control plane; provision dedicated resources for selected tenants; migrate with dual-read/verify/cutover.
- **Pool -> Cell:** define cell capacity and placement; add routing key; move tenants by cell with controlled maintenance.
- **Hybrid -> Silo:** contract-driven; provision dedicated stack, migrate data, verify, cut over, decommission pooled footprint.

Always: inventory dependencies, back up, measure, idempotent cutover, rollback plan.

## Anti-patterns

- Silo by default for all tenants without funding/ops capacity.
- Pool with no tenant-key constraints or cross-tenant tests.
- Hybrid without explicit source of truth for tenant placement.
- Cell rebalancing without quota/capacity model.
