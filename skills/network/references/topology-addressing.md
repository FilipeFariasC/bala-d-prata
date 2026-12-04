# Topology and Addressing

## CIDR planning

- Allocate a non-overlapping parent block per org/environment/region.
- Subdivide by region, then VPC/VNet, then subnet tier.
- Reserve growth (future subnets, AZ expansion, peering, VPN, DR).
- Avoid overlap with on-prem, partner, and other cloud networks.

Example pattern:

| Scope | CIDR | Notes |
|---|---|---|
| Prod region | 10.10.0.0/16 | no overlap with non-prod |
| Prod VPC | 10.10.0.0/16 | one VPC per environment/region |
| Public subnet AZ-a | 10.10.0.0/24 | LB/NAT/bastion only if needed |
| App subnet AZ-a | 10.10.10.0/24 | private workloads |
| Data subnet AZ-a | 10.10.20.0/24 | DB/cache private |

## Subnet tiers

- **Public/edge:** ingress LB, NAT, controlled endpoints only.
- **Private app:** services, nodes, runtimes.
- **Private data:** databases, caches, queues.
- **Management:** bastion/admin tooling only when required.

## Connectivity

- Prefer private endpoints/service endpoints for managed services.
- Peering: simple, non-transitive (provider-specific); watch overlap and route tables.
- Transit hub/TGW: hub-and-spoke at scale; central route control.
- NAT: outbound-only for private workloads; monitor port exhaustion/cost.

## Checklist

- [ ] CIDR inventory documented and non-overlapping.
- [ ] Growth and DR reserved.
- [ ] Public subnets contain no data workloads.
- [ ] Private workloads use NAT/endpoints as needed.
- [ ] Route tables and ownership documented.
