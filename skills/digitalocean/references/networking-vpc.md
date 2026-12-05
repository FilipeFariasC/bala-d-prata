# Networking and VPC

DigitalOcean VPC guidance for private networking, egress, segmentation, peering,
and private service access. Pair with the `network` skill for provider-neutral
routing and firewall fundamentals.

## VPC model

- A VPC is a private, regional network for DigitalOcean resources. Traffic on it
  does not traverse the public internet and does not count against public
  bandwidth.
- VPCs are datacenter-scoped even though the user-facing selection is regional.
  Confirm the datacenter mapping before attaching resources.
- Resources in different VPCs cannot communicate unless you configure peering or
  another supported path. VPCs are isolated from the internet by default.
- Droplets, DOKS clusters, managed databases, and App Platform apps can attach to
  a VPC where supported. Load balancers and other services have their own
  placement rules; verify before assuming private reachability.
- VPC capabilities evolve quickly. Preview features such as VPC subnets and
  routes are not equivalent to generally available primitives; record the
  preview status and an exit plan.

## Address planning

- Choose a private RFC1918 range with room for growth and no overlap with peered
  VPCs, on-premises networks, VPN pools, or other connected environments.
- Document the CIDR, region, datacenter, owner, and purpose for every VPC.
- Reserve blocks for future subnets/tiers even if the platform currently presents
  a flat VPC.
- Avoid reusing the same CIDR in production and non-production if they may ever
  be peered or connected.
- Record the VPC-local resolver address and any custom DNS forwarders.
- Keep an IP address management (IPAM) record outside the cloud console; console
  state is not an address plan.

## VPC-local DNS resolver

- VPC networks provide an internal DNS resolver on the **second-to-last IP** of
  the VPC CIDR. For example, a `10.106.0.0/20` VPC resolves through
  `10.106.15.254`.
- The resolver improves privacy and reliability for private names and avoids
  sending internal queries to public resolvers.
- Configure Droplets and workloads to use it through your bootstrap or DHCP
  configuration; do not assume it is automatically the system resolver.
- If you run custom DNS (Active Directory, Consul, CoreDNS forwarding), define
  the forwarding path and test both private and public resolution.
- A resolver reachable only from some subnets is a partial outage waiting to
  happen. Test from every network tier.
- Do not hardcode public resolver IPs in private workloads; they may be blocked
  or leak internal names.

## Cloud Firewalls

Cloud Firewalls are stateful and apply to supported resources such as Droplets
and DOKS clusters. They filter both public and VPC traffic, so a "private"
network is not an implicit trust boundary.

- Default deny inbound. Allow only required source, destination, port, and
  protocol.
- Restrict SSH/RDP and administrative ports to a bastion, VPN, or explicit
  trusted CIDR. Never open them to `0.0.0.0/0` or `::/0`.
- Use tags to apply consistent firewall policy to groups of resources; review
  tag membership when adding hosts.
- Define outbound rules where egress control matters. Default allow outbound is
  convenient but weakens containment.
- Allow database ports only from application subnets or specific resources, not
  from the entire VPC by habit.
- Log and review denied traffic where the platform exposes it; a firewall rule
  with no owner or expiry is debt.
- Cloud Firewalls are not a substitute for host firewalls, application auth, or
  Kubernetes NetworkPolicies.

## NAT Gateway

A VPC NAT Gateway centralizes outbound internet access for private resources and
provides a stable egress IP.

- NAT Gateways are generally available and are created in a VPC/datacenter.
- They are available in multiple size increments; bandwidth and connection
  capacity scale with size. Verify current sizing and limits.
- The gateway has a static egress IP. Use it for third-party allowlists, but do
  not confuse it with ingress; it does not accept inbound connections.
- Configure the NAT Gateway as the VPC's default gateway when you want private
  resources to use it without per-host routes. Some resources, such as isolated
  DOKS workers, require this default-gateway configuration.
- Otherwise, add routes on the hosts or use the routing agent where supported.
  Route configuration is part of the design, not an afterthought.
- Size for peak egress, concurrent connections, image pulls, and provisioning
  bursts. Undersizing causes SNAT port exhaustion, timeouts, and throttling.
- If multiple NAT Gateways serve different destinations, use the supported
  routing mechanism to direct traffic; do not rely on ambiguous default routes.
- Monitor NAT throughput, connection counts, and errors. A saturated NAT Gateway
  looks like an application/network outage.

## VPC peering

- Peering connects two VPCs privately. It can connect VPCs in different regions
  where supported.
- CIDRs must not overlap. Overlapping address space cannot be fixed by peering;
  redesign the address plan.
- Peering is not transitive by default. If A peers with B and B peers with C, A
  cannot reach C unless you add peering or a routing design.
- Update routes on Droplets and workloads for peered CIDRs; peering alone may not
  install every host route. Use the documented route-update procedure or routing
  agent.
- Apply Cloud Firewalls and NetworkPolicies on both sides. A peering connection
  does not grant application-level trust.
- Document which VPCs are peered, why, who owns each side, and how to revoke.
- Test latency, throughput, and failover for cross-region peering; it is private,
  not local.

## Private database and App Platform access

- Managed databases can be reached over a VPC when the cluster and client are in
  the same VPC/datacenter and the client is a trusted source.
- Add the specific Droplet, DOKS cluster, App Platform app, tag, or CIDR as a
  trusted source. Avoid broad CIDRs and public access.
- App Platform connects to a VPC in the datacenter mapped to its region. Find the
  app's VPC egress private IP and add it to the database trusted sources.
- App Platform VPC access and dedicated egress IPs are mutually exclusive.
- Use bindable database variables so the platform injects private connection
  details; do not hardcode a public hostname.
- The platform NAT path can expire idle connections. Configure timeouts and pool
  recycling.
- Private DNS names must resolve from the client network. Test resolution from a
  Droplet, pod, and App Platform component separately.

## Subnets and routes (public preview)

VPC subnets and routes add finer-grained segmentation and routing, but are
public preview.

- Do not treat preview behavior, limits, or APIs as stable production contracts.
- Model the intended subnet/route design now, but keep a fallback to the
  generally available VPC plus host-route model.
- Test route precedence, return paths, and failover before relying on preview
  routing for production traffic.
- Track preview announcements and breaking changes; pin provider versions and
  review plans carefully.
- If the design requires preview features for isolation, document the residual
  risk and get explicit acceptance.

## Troubleshooting private connectivity

Work from the source outward:

1. Confirm both resources are in the same VPC/datacenter or peered VPCs.
2. Confirm the source IP and route to the destination.
3. Check Cloud Firewall rules on both source and destination; remember they
   apply to VPC traffic.
4. Check the database trusted-source list and TLS requirements.
5. Resolve the destination name from the actual workload; compare with the
   expected private address.
6. Test TCP reachability, then TLS, then application authentication.
7. Check NAT Gateway health for egress failures, and DNS forwarding for name
   failures.
8. Capture evidence (source IP, route, rule, resolver answer) before changing
   anything.

## Terraform/OpenTofu

Typical resources: `digitalocean_vpc`, `digitalocean_firewall`,
`digitalocean_database_firewall`, `digitalocean_vpc_peering` (where available),
and NAT Gateway resources supported by the current provider.

- Pin the provider and verify preview resource availability.
- Reference VPC IDs from outputs; do not duplicate CIDRs across modules.
- Review plans for VPC replacement, CIDR changes, and firewall rule deletion.
- Keep environment network stacks separate; do not share one VPC module state
  across production and development.
- Import existing VPCs and firewalls before managing them.

## Anti-patterns

- One flat VPC with no firewall segmentation and "private means trusted".
- Overlapping CIDRs across environments that may be peered.
- Public database access because private DNS or trusted sources were misconfigured.
- `0.0.0.0/0` on SSH, databases, or management ports.
- NAT Gateway sized for average traffic, then exhausted during deploys.
- Peering without host routes or with transitive assumptions.
- Hardcoded public resolver IPs in private workloads.
- App Platform using a public database hostname despite VPC support.
- Treating VPC subnets/routes preview as a stable production guarantee.
- No owner, diagram, or CIDR registry for network changes.

## Review checklist

- [ ] VPC CIDR, region, datacenter, owner, and purpose documented.
- [ ] No overlap with peered, on-premises, VPN, or other environment ranges.
- [ ] VPC-local resolver configured and tested from each tier.
- [ ] Cloud Firewalls default deny; admin and database ports restricted.
- [ ] NAT Gateway sized, default route configured, and monitored.
- [ ] Peering routes, non-transitivity, and both-side firewalls verified.
- [ ] Database trusted sources are specific; private path is used.
- [ ] App Platform VPC egress IP and bindable variables are correct.
- [ ] Preview features have an exit plan and explicit risk acceptance.
- [ ] Network changes are in IaC with a rollback path.

## Related guidance

- `network` for routing, segmentation, DNS, and load-balancing fundamentals.
- `cloud-security/references/network.md` for provider control mapping.
- `references/load-balancers-dns.md` for ingress and DNS.
- `references/managed-databases.md` for trusted sources and pooling.
- `references/app-platform.md` and `references/kubernetes-doks.md` for client
  configuration.
