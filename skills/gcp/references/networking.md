# GCP Networking

GCP networking is global by construction: a VPC spans regions, subnets are
regional, and routes/firewall policies apply across the VPC. Design address
space, trust zones, and private access before creating workloads. Verify current
feature/region support in Google Cloud documentation.

## VPC and IP planning

- One VPC per environment/trust boundary, not one per region by habit. Use
  Shared VPC when central networking teams own connectivity.
- Plan non-overlapping CIDRs across VPCs, on-premises, partners, and future
  mergers. Reserve space for GKE pods/services, PSC endpoints, proxy-only
  subnets, and NAT.
- GKE VPC-native clusters need primary and secondary ranges for nodes, pods, and
  services; size them before scale events. IP exhaustion is a common outage.
- Prefer custom-mode VPCs; delete or never use the default network.
- Separate public edge, private application, private data, and management
  subnets where the trust model requires it.

## Shared VPC

- **Host project** owns the VPC, subnets, routes, firewall policies, and shared
  services; **service projects** attach and consume subnets.
- Grant `roles/compute.networkUser` at the specific subnet (not whole host) to
  service-project groups/service accounts; centralize `roles/compute.securityAdmin`
  and network operations.
- GKE on Shared VPC needs host/service project IAM for the GKE service agent and
  network user roles; validate before cluster creation.
- Shared VPC does not share billing or project-level IAM; keep ownership and
  quotas explicit. Cross-reference: `network` skill.

## Firewalls and segmentation

- VPC firewall rules are stateful and apply to ingress/egress; use service
  accounts or secure tags as targets where possible, not broad CIDRs.
- Hierarchical firewall policies at organization/folder level provide guardrails;
  VPC rules handle workload-specific flows. Understand evaluation order and
  priorities before layering.
- Default deny ingress for sensitive tiers; allow only required ports/protocols
  and document each rule with owner/purpose/expiry.
- No public SSH/RDP/database/admin ports; use IAP TCP forwarding, bastion, or
  private connectivity. Restrict egress from data/sensitive subnets.
- Enable firewall rules logging and VPC Flow Logs selectively; review denies and
  stale rules. Flow logs can be high-volume and costly.

## Private access to Google APIs

- **Private Google Access** lets VMs without external IPs reach supported Google
  APIs; enable on the subnet. On-premises access requires VPN/Interconnect and
  appropriate DNS/routing.
- **Private Service Connect (PSC):** producer publishes a service attachment;
  consumer creates an endpoint/forwarding rule with a private IP. Use for
  private consumption of managed services and Google APIs; supports global
  access and private DNS. PSC replaces some peering patterns but has its own
  routing/DNS design.
- Private services access (VPC peering to Google) is used by Cloud SQL,
  Memorystore, and other managed services that require it; plan the allocated
  range and avoid overlaps.
- **Serverless:** Cloud Run supports Direct VPC egress where available; otherwise
  Serverless VPC Access connectors. Egress settings (`all-traffic` vs
  `private-ranges-only`) affect cost and exposure; choose deliberately.
- Use VPC-SC and private/restricted API endpoints where data-exfiltration risk
  requires them; PSC/private access alone does not enforce IAM.

## Egress and NAT

- Cloud NAT is regional and uses Cloud Router; it provides outbound internet for
  private workloads but not inbound access.
- Plan port allocation and scaling; monitor NAT logs, dropped connections, and
  port exhaustion. Use static NAT IPs where partners require allowlisting.
- `private NAT` supports hybrid/overlapping address scenarios; verify topology
  support.
- Prefer controlled egress proxies/allowlists for sensitive workloads; avoid
  unrestricted internet egress from data subnets.

## Hybrid connectivity

| Option | Fit | Watch |
|---|---|---|
| HA VPN | quick encrypted connectivity over internet | redundant tunnels/interfaces, BGP, MTU, internet variability |
| Classic VPN | legacy/simple site-to-site | fewer HA options; migrate where possible |
| Dedicated Interconnect | predictable high bandwidth, private path | colocation, dual metros/links, VLAN attachments, lead time |
| Partner Interconnect | lower commitment than dedicated | partner SLA/path, VLAN attachments, redundancy |
| Network Connectivity Center | hub/spoke connectivity at scale | routing design, spoke types, operational model |

- Design dual paths across failure domains for critical workloads; test failover
  and failback, not just steady state.
- Use BGP with Cloud Router for dynamic routing; filter prefixes, set priorities,
  and cap routes. Avoid asymmetric routing and overlapping CIDRs.
- Validate MTU/MSS end to end; tunnels/overlays may require clamping.
- Private DNS must resolve across hybrid paths; plan forwarding zones and
  conditional resolution.

## DNS

- Cloud DNS public and private zones; private zones are visible to authorized
  VPCs; use DNS peering/forwarding for split-horizon and hybrid resolution.
- Use DNSSEC for public zones where required; protect zone/record administration.
- Keep TTLs deliberate during cutover; lower TTLs before changes, raise after
  stabilization.
- GKE clusters use kube-dns/Cloud DNS; private clusters need correct DNS and
  firewall paths to the control plane and Google APIs.
- Avoid dangling records/CNAMEs and wildcard records that bypass intended
  routing.

## Load balancing and edge

| Need | Service |
|---|---|
| Global HTTP(S) with anycast | Global external Application Load Balancer |
| Regional HTTP(S) | Regional external Application Load Balancer |
| Internal HTTP(S) | Internal Application Load Balancer |
| TCP/SSL proxy | External/Internal proxy Network Load Balancer |
| Passthrough TCP/UDP | Passthrough Network Load Balancer |
| Static assets/edge cache | Cloud CDN + backend bucket/service |
| WAF/DDoS/rate limit | Cloud Armor security policy |

- Health checks must represent real readiness; tune interval/timeout/threshold
  and drain behavior.
- TLS: managed certificates or controlled self-managed certs; redirect HTTP to
  HTTPS; modern policies. Preserve client IP only through trusted proxies.
- Cloud Armor: WAF rules, rate limits, bot/adaptive protection (verify edition);
  start in preview/logging, then enforce. Do not expose origins around the LB.
- Cloud CDN: cache keys/TTLs, invalidation, signed URLs/cookies, compression;
  ensure private content is not cached publicly.

## Observability and troubleshooting

- Enable VPC Flow Logs, firewall logging, Cloud NAT logging, Cloud DNS logging,
  and load balancer logs where needed; balance detail vs ingestion cost.
- Use Network Intelligence Center connectivity tests, topology, and performance
  dashboard; capture packet traces only with scope and sensitive-data controls.
- Triage path: DNS -> route -> firewall/policy -> NAT -> LB/health check -> backend
  -> identity/IAM. Test from the same region/VPC/service account as the failure.
- Common causes: missing Private Google Access, firewall priority, overlapping
  CIDR, wrong egress setting, NAT port exhaustion, PSC/DNS mismatch, MTU, and
  control-plane authorized networks.

## Anti-patterns

- Default VPC with auto-created subnets and permissive default firewall rules.
- `0.0.0.0/0` to SSH/RDP/databases or admin APIs.
- Public Cloud SQL/IPs used because private access was not designed.
- One VPC per team with a full peering mesh; assuming peering is transitive.
- Overlapping CIDRs with on-prem/partners; no IPAM owner.
- Single VPN tunnel or single Interconnect for critical traffic.
- NAT without capacity/logging; surprise port exhaustion.
- Load balancer health checks that only test `/` and mask dependency failure.
- Public backend bypassing Cloud Armor/IAP.

## Review checklist

- [ ] CIDR plan non-overlapping with reserved growth and clear ownership.
- [ ] Default network removed/blocked; custom subnets by trust tier.
- [ ] Shared VPC roles scoped to subnets; host/service ownership documented.
- [ ] Firewall default deny; rules targeted, logged, owned, and reviewed.
- [ ] Private Google Access/PSC/private services access designed and tested.
- [ ] NAT capacity/logging; egress restricted for sensitive workloads.
- [ ] Hybrid dual paths, BGP policy, MTU, DNS, and failover tested.
- [ ] LB health checks, TLS, CDN, and Cloud Armor configured safely.
- [ ] Flow/firewall/NAT/LB/DNS logs and alerts enabled as needed.
- [ ] No public admin/data paths; IAP/zero-trust access verified.
