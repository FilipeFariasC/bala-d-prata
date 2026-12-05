# AWS Networking

Design the VPC and routing model before placing workloads. Most AWS network
incidents are address-plan, route, DNS, or security-group mistakes—not service
failures.

## VPC and subnet model

- One VPC per environment/region/blast radius is a common baseline; shared VPCs
  are valid when the network team owns central controls.
- Allocate non-overlapping CIDRs from an org IPAM plan; reserve growth for new
  AZs, subnets, peering, VPN, and DR.
- Subnet tiers:
  - public/edge: ALB/NLB, NAT, controlled ingress;
  - private app: ECS/EKS/EC2/Lambda;
  - private data: RDS/Aurora, ElastiCache, OpenSearch;
  - inspection/management: firewalls, bastions/SSM endpoints, shared services.
- Spread each tier across at least two AZs. A subnet is AZ-scoped; an AZ failure
  removes those subnets.
- Keep data workloads out of public subnets even when security groups are tight.

## Route tables

- Each subnet associates with one route table; least-specific/local routes are
  implicit, then explicit routes by longest prefix.
- Document route intent per table: public default to IGW, private default to NAT
  or TGW, data routes to peers/endpoints.
- Avoid overlapping routes and asymmetric paths; test return traffic.
- TGW route tables use associations and propagations; they are not transitive by
  default. Design segmentation (prod/non-prod/shared) explicitly.
- VPC peering is non-transitive; each side needs routes and security-group rules.
  Use TGW when you need hub routing at scale.

## NAT and egress

- NAT gateway is effectively AZ-scoped: deploy one per AZ for AZ-fault
  tolerance, or accept a cross-AZ dependency and its cost/latency.
- Prefer S3/DynamoDB gateway endpoints and interface endpoints for AWS service
  traffic; NAT data processing is a common avoidable cost.
- Restrict egress to required destinations; use Network Firewall or a proxy for
  inspection and domain allowlists where required.
- Monitor NAT port allocation/errors and egress volume; scale or redesign before
  exhaustion.

## Endpoints and PrivateLink

- Gateway endpoints: S3 and DynamoDB; attach to route tables; use endpoint
  policies to restrict buckets/tables.
- Interface endpoints: ENIs in selected subnets/AZs; security groups; private
  DNS; endpoint policies. Cover all AZs used by clients to avoid cross-AZ hops.
- PrivateLink endpoint services expose your NLB privately to consumers; useful
  for SaaS and shared services without VPC peering.
- Endpoint policies and SCPs both apply; neither replaces least-privilege IAM.

## DNS

- Route 53 public zones for internet names; private hosted zones for internal
  names; associate with the VPCs that need them.
- Resolver inbound endpoints for on-prem -> AWS queries; outbound endpoints and
  rules for AWS -> on-prem; share rules via RAM where appropriate.
- Design split-horizon carefully; avoid duplicate names with different answers.
- Health-checked failover needs realistic TTLs, health endpoints, and tested
  failback.
- Avoid dangling records to deleted load balancers/S3/CloudFront origins.

## Hybrid connectivity

- **Site-to-Site VPN:** quick, encrypted, internet-dependent; each connection
  has two tunnels—monitor both and test failover.
- **Direct Connect:** predictable private bandwidth; use redundant connections
  or a backup VPN; plan virtual interfaces (private/public/transit), BGP, and
  MACsec where required.
- **Transit Gateway:** hub-and-spoke, centralized egress/inspection, multi-account
  attachments; watch route-table design, attachment limits, and data processing.
- Use BGP for dynamic failover, prefix filters, and max-prefix limits; document
  ASNs, communities, and local preference.
- Validate MTU/MSS: VPC supports jumbo frames internally, internet paths are
  lower, and VPN/overlays reduce it further. Clamp MSS where needed.

## Security groups and NACLs

- Security groups are stateful, allow-only, and evaluated together; reference
  other security groups instead of CIDRs for service-to-service flows.
- Default deny ingress; allow only required ports/protocols/sources. No public
  SSH/RDP/database/admin ports; use SSM, VPN, or zero-trust access.
- NACLs are stateless and subnet-level; if used, allow return/ephemeral ports.
  Prefer security groups for workload policy; NACLs for coarse guardrails.
- Review rules for stale CIDRs, overly broad egress, and unused groups.
- Use VPC Reachability Analyzer to prove paths before/after changes.

## Inspection, logging, and IPv6

- VPC Flow Logs at VPC/subnet/ENI level to CloudWatch Logs, S3, or Firehose;
  include accepted/rejected traffic based on need.
- AWS Network Firewall for stateful/stateless inspection, domain filtering, and
  intrusion prevention; centralize in an inspection VPC with TGW.
- Route 53 Resolver DNS Firewall for domain allow/deny where required.
- IPv6: assign a VPC IPv6 CIDR, use egress-only IGW for outbound-only private
  subnets, and update security groups/routes/NACLs; do not assume IPv4 rules
  cover IPv6.
- Monitor: NAT errors, endpoint ENI health, TGW attachment state, VPN tunnel
  status, BGP flaps, DNS failures, and flow-log deny spikes.

## Failure modes

| Symptom | Likely cause |
|---|---|
| timeout from private subnet to AWS API | missing NAT/endpoint/route/endpoint policy |
| one AZ works, another fails | missing subnet/NAT/endpoint in that AZ |
| cross-account/VPC connection fails | missing route, SG rule, or non-transitive peering |
| DNS resolves publicly but not privately | wrong zone association/Resolver rule |
| intermittent large-payload failures | MTU/MSS or path asymmetry |
| NAT works then fails under load | port allocation/exhaustion or AZ dependency |
| on-prem works one way only | asymmetric routing, firewall, or return route |

## Anti-patterns

- Flat VPC with one subnet and no AZ separation.
- Overlapping CIDRs across accounts/environments.
- Public database or admin ports protected only by "security by obscurity".
- A single NAT gateway for all AZs in production without accepted risk.
- Peering chains used as a transit network.
- Unrestricted egress or no egress inspection for sensitive workloads.
- No flow/DNS/network logs, or logs no one queries.

## Checklist

- [ ] CIDR plan non-overlapping, documented, growth reserved.
- [ ] Subnet tiers and AZ coverage documented.
- [ ] Route tables, TGW/peering, and NAT/endpoints intentional.
- [ ] Private service access uses endpoints/PrivateLink where possible.
- [ ] DNS zones, Resolver rules, and hybrid DNS tested.
- [ ] VPN/DX redundant paths and BGP policy tested.
- [ ] Security groups least privilege; no public admin/database ports.
- [ ] Flow/DNS/firewall logs enabled and monitored.
- [ ] MTU/MSS and IPv6 behavior validated.
