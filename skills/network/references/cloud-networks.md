# Cloud Network Mappings

## AWS

- VPC, subnets (AZ), route tables.
- IGW (public), NAT Gateway (private egress), Transit Gateway (hub), VPC peering.
- VPC endpoints/PrivateLink for AWS services/private services.
- Security Groups (stateful), NACLs (stateless).
- Route 53 Resolver/private hosted zones.
- ALB/NLB/GWLB, CloudFront.

Pitfalls: overlapping CIDRs block peering; NAT cost/port exhaustion; SG rule sprawl; missing flow logs.

## Azure

- VNet, subnets, UDR (user-defined routes).
- NAT Gateway, VNet peering, VPN Gateway, ExpressRoute.
- NSG, Azure Firewall, Private Endpoint/Private Link.
- Azure DNS/private DNS zones.
- Azure Load Balancer/Application Gateway/Front Door.

Pitfalls: UDR overrides; asymmetric peering routes; NSG precedence confusion; DNS zone linkage.

## GCP

- VPC is global; subnets regional.
- Routes, Cloud NAT, Cloud Router, Cloud VPN/Interconnect.
- VPC firewall rules/policies; hierarchical policies.
- Private Service Connect, Private Google Access.
- Cloud DNS, Cloud Load Balancing.

Pitfalls: global VPC assumptions; overly broad firewall tags; missing private access; route priority conflicts.

## DigitalOcean

- VPC, Cloud Firewalls, Load Balancers.
- Private networking between Droplets/DOKS/managed DBs.
- DNS managed records.

Pitfalls: public DB exposure; missing firewall coverage; limited advanced routing.

## Cloudflare

- Authoritative DNS, DNSSEC.
- WAF/CDN/rate limiting.
- Tunnel for private origin exposure.
- Zero Trust access policies.
- Magic Transit/WAN for network-level products as applicable.

Pitfalls: bypassing proxy exposes origin; DNS proxy mode misunderstood; tunnel credentials over-privileged.

## Common design rules

- One source of truth (IaC).
- Log flow/DNS/LB events.
- Private by default; explicit public edges.
- Document provider-specific limits/quotas.
