---
name: network
description: "Use when analyzing, designing, implementing, or reviewing cloud and on-premises network architectures, routing, segmentation, VPC/VNet topologies, BGP/OSPF, firewalls, DNS, load balancing, hybrid connectivity, or Infrastructure-as-Code network configs."
---

# Network

Senior guidance for analyzing, designing, implementing, and reviewing cloud and on-premises network architectures. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`. Threat models and control requirements belong to `security`; cross-cloud baselines to `cloud-security`; this skill owns topology, routing, and connectivity mechanics.

## Operating contract

1. **Model before changing.** Inventory topology, address space, routes, trust zones, DNS, load balancers, connectivity, and owners before proposing changes.
2. **Address plan is foundational.** Use structured, non-overlapping CIDRs with growth room; document allocations and ownership.
3. **Route determinism.** Every path has a source of truth, priority, and failover behavior; avoid ambiguous overlapping routes.
4. **Deny by default.** Segmentation and firewall rules allow only required flows; document each exception.
5. **Least exposure.** Private by default; public ingress only through controlled, monitored endpoints.
6. **DNS is production infrastructure.** Zones, delegation, TTLs, DNSSEC, split-horizon, and failover are designed and tested.
7. **Load balancing is health-aware.** Health checks, draining, timeouts, TLS, and capacity are explicit.
8. **Hybrid links are bounded.** Redundant paths, BGP policy, MTU/MSS, and failure behavior are known and tested.
9. **Network changes are reversible.** Prefer additive, staged changes; plan rollback; verify with evidence.
10. **Review is read-only by default.** Implementation requires explicit scope, local validation, and rollback.

## Workflow

1. **Inventory.** Topology, CIDRs, route tables, gateways, firewalls/SGs/NACLs, DNS zones, LBs, VPN/interconnects, IaC. `scripts/detect-network-stack.sh` can help.
2. **Classify.** New design, change, review, incident, or migration.
3. **Define flows.** Source, destination, port/protocol, identity, direction, environment, and business reason.
4. **Design/check.** Addressing, routing, segmentation, DNS, LB, hybrid, security, observability, cost.
5. **Validate.** IaC plan, connectivity matrix, DNS resolution, failover, MTU/path, health checks, rollback.
6. **Document.** Diagram, CIDR table, route policy, firewall matrix, runbook, rollback.

## Topology and addressing

- Plan CIDR hierarchy: org -> region -> VPC/VNet -> subnet/tier -> workload.
- Reserve growth space; avoid /24-by-habit when /20-/23 planning is needed.
- No overlapping CIDRs across connected networks (VPC peering, VPN, Direct Connect/ExpressRoute/Interconnect).
- Separate public, private-app, private-data, and management subnets/tiers as needed.
- Use NAT for controlled egress; prefer private endpoints/service endpoints for cloud services.
- Record ownership, purpose, and route intent for every subnet/route table.
- Details: `references/topology-addressing.md`.

## Routing

- Know the decision order: most specific route, then platform priority (local, peered, propagated, static per provider rules).
- Static routes: simple, explicit, fragile at scale.
- BGP: use for hybrid/dynamic routing; define ASN, peering, timers, prefix filters, local preference/MED/communities, and failover.
- OSPF: use for on-prem/internal dynamic routing; define areas, costs, summarization, and stub boundaries.
- Prevent route leaks with prefix-lists/filters and max-prefix limits.
- Test asymmetric routing, blackholes, and failover convergence.
- Details: `references/routing.md`.

## Segmentation and firewalls

| Control | Use | Notes |
|---|---|---|
| Security group / NSG | workload-level stateful allow | preferred for cloud workloads |
| NACL / subnet ACL | coarse subnet guardrail | stateless; use sparingly |
| Firewall appliance/policy | centralized inspection/egress | manage rule lifecycle |
| NetworkPolicy | Kubernetes pod east-west | default deny per namespace |

- Default deny ingress and sensitive egress.
- Allow by tuple: source identity/CIDR, destination, port, protocol, purpose.
- No public admin ports (SSH/RDP/DB) without explicit exception and compensating controls.
- Separate environments (prod/non-prod) and trust zones (edge/app/data/mgmt).
- Log denies and rule hits; review stale rules.
- Details: `references/segmentation-firewalls.md`, `cloud-security/references/network.md`.

## Cloud networks

- **AWS:** VPC, subnets, route tables, IGW/NAT, TGW, PrivateLink, SG/NACL, Route 53, ALB/NLB.
- **Azure:** VNet, subnets, UDR, NAT, VNet peering, VPN/ER Gateway, NSG/Azure Firewall, Private Endpoint, Azure DNS/LB.
- **GCP:** VPC (global), subnets (regional), routes, Cloud NAT, Cloud VPN/Interconnect, firewall rules/policies, Private Service Connect, Cloud DNS/LB.
- **DigitalOcean:** VPC, Cloud Firewalls, Load Balancers, private DNS, VPN/Droplet gateway patterns.
- **Cloudflare:** DNS, WAF/CDN, Tunnel, Magic Transit/WAN as applicable, Zero Trust access.

Rules: map provider primitives to the same design intent; avoid provider lock-in assumptions in architecture docs.
Details: `references/cloud-networks.md`.

## DNS

- Design zones: public, private/internal, split-horizon.
- Keep record ownership clear; avoid orphaned CNAMEs and dangling public targets.
- TTLs: low before planned cutover, higher for stable records; document tradeoff.
- Use DNSSEC where supported; protect zone transfer/update paths.
- Health-checked failover only with tested health endpoints and realistic TTLs.
- For private resolution, document resolver path (VPC resolver, forwarding, conditional forwarding).
- Details: `references/dns.md`.

## Load balancing

- **L4:** TCP/UDP performance, pass-through, simple routing.
- **L7:** HTTP/gRPC routing, TLS termination, auth/WAF integration, header/path rules.
- Health checks must represent real readiness; include dependency policy intentionally.
- Configure timeouts, retries, connection draining, keepalive, and max connections.
- Use TLS termination/passthrough/mTLS deliberately; document cert ownership and rotation.
- Preserve client identity (`X-Forwarded-*`/proxy protocol) only through trusted hops.
- Details: `references/load-balancing.md`.

## Nginx design

- **Role:** static/web server, reverse proxy, L4/L7 load balancer, TLS terminator, cache, rate limiter, gRPC/WebSocket/SSE proxy. Use managed LB/ingress when it already owns the concern.
- **Structure:** `main/events/http/server/location`; `include`-based layout; one concern per file; `nginx -t` before reload.
- **Upstreams:** `keepalive`; `least_conn`/`ip_hash`/`random` as needed; `max_fails`/`fail_timeout`; backup; resolve DNS deliberately (OSS resolver vs dynamic upstream options).
- **Proxy:** `proxy_pass` URI semantics; set `Host`, `X-Forwarded-For`, `X-Forwarded-Proto`; timeouts; buffering; body size limits; WebSocket `Upgrade`/`Connection`; `grpc_pass`; SSE with `proxy_buffering off`.
- **TLS:** modern protocols/ciphers; cert rotation; OCSP stapling where valid; HSTS on HTTPS; HTTP->HTTPS redirect; mTLS for trusted clients/services.
- **Caching:** `proxy_cache_path` (sized), cache keys, TTLs, bypass, stale-while-revalidate/error, controlled purge.
- **Traffic control:** `limit_req`/`limit_conn` zones sized to memory; burst/nodelay explicit; per-IP/tenant as appropriate.
- **Security:** request/response headers, hide version, strict timeouts, body limits, access control, avoid unsafe `if`, no secrets in config/logs.
- **Ops:** `nginx -s reload` for zero-downtime config; validate config and certs; drain upstreams; rollback config.
- Details: `references/nginx-design.md`.

## Hybrid connectivity

- **Site-to-site VPN:** quick, encrypted, internet-dependent; monitor tunnels and MTU.
- **Dedicated interconnect:** predictable latency/bandwidth; still design encryption as needed.
- Prefer dual links across failure domains; test failover.
- Use BGP for dynamic failover; filter prefixes and cap routes.
- Watch MTU/MSS (tunnels/overlays); set MSS clamping where needed.
- Document path selection, failback, and operational ownership.
- Details: `references/hybrid-connectivity.md`.

## Observability and troubleshooting

- Collect: flow logs, firewall/LB logs, DNS logs, route tables, metrics, packet captures.
- Troubleshoot from edge to dependency: DNS -> TCP/TLS -> route -> firewall -> LB -> upstream.
- Tools: `ip`/`ss`/`dig`/`traceroute`/`mtr`/`tcpdump`/`curl`; cloud flow logs and reachability analyzers.
- Define alerts: packet loss, latency, LB 5xx, unhealthy targets, DNS failures, tunnel down, BGP flap, NAT port exhaustion.
- Details: `references/observability-troubleshooting.md`.

## IaC network review

- Review CIDRs, route tables, gateways, SG/NACL rules, LB listeners, DNS records, peering, VPN/interconnect resources.
- Check for accidental public exposure, overly broad `0.0.0.0/0`/`::/0`, missing encryption/logging, and destroy/replacement risk.
- Validate with plan + policy-as-code + manual diff for risky resources.
- Keep network modules small, composable, and environment-aware.
- Details: `references/iac-network-review.md`.

## Anti-patterns

- Flat network with no segmentation.
- Overlapping CIDRs across connected environments.
- Public SSH/RDP/DB/admin endpoints.
- Unfiltered BGP route exchange.
- Single VPN/interconnect with no tested failover.
- DNS failover with stale TTL and no health checks.
- Nginx without timeouts/body limits/health checks.
- Firewall rules with no owner, ticket, or expiry.
- Manual console drift outside IaC.
- No flow/DNS/LB logs.

## References

- `references/topology-addressing.md` - CIDR planning, VPC/VNet/subnet topology.
- `references/routing.md` - static routes, BGP, OSPF, failover.
- `references/segmentation-firewalls.md` - zones, SG/NACL/firewall design.
- `references/cloud-networks.md` - AWS/Azure/GCP/DO/Cloudflare mapping.
- `references/dns.md` - zones, TTL, DNSSEC, split-horizon, failover.
- `references/load-balancing.md` - L4/L7, health checks, TLS, draining.
- `references/nginx-design.md` - reverse proxy, upstreams, TLS, cache, rate limits.
- `references/hybrid-connectivity.md` - VPN/interconnect/BGP, MTU, redundancy.
- `references/observability-troubleshooting.md` - logs, packet/path diagnostics.
- `references/iac-network-review.md` - Terraform/OpenTofu network review.
- `references/audit-checklist.md` - review checklist and report template.
- `scripts/detect-network-stack.sh` - read-only network stack detector.
