# Network Audit Checklist

## Report template

```markdown
## Scope
- Environment/account/project:
- Topology reviewed:
- Sources (IaC, diagrams, configs, logs):

## Findings
- [severity] area — evidence — impact — recommendation

## Strengths
- ...

## Gaps / not verified
- ...
```

Severity: `critical`, `high`, `medium`, `low`, `info`.

## Checklist

### Topology/addressing
- [ ] CIDR plan documented, non-overlapping, growth reserved.
- [ ] Subnet tiers separated (public/app/data/mgmt as needed).
- [ ] NAT/endpoints/private connectivity intentional.

### Routing
- [ ] Route ownership/source of truth clear.
- [ ] No ambiguous overlapping routes.
- [ ] BGP/OSPF filters, max-prefix, failover defined.

### Segmentation/firewalls
- [ ] Default deny; least-privilege rules.
- [ ] No unintended public admin/data exposure.
- [ ] East-west controls and egress restrictions.
- [ ] Rule ownership and stale-rule cleanup.

### DNS
- [ ] Zones/delegation documented.
- [ ] TTLs appropriate; failover tested.
- [ ] DNSSEC/private resolver path considered.
- [ ] No dangling records.

### Load balancing / nginx
- [ ] Health checks, timeouts, draining configured.
- [ ] TLS/cert lifecycle managed.
- [ ] Nginx `proxy_pass`/headers/buffering/timeouts/body limits correct.
- [ ] WebSocket/SSE/gRPC settings correct.
- [ ] Rate limits/caching safe.

### Hybrid
- [ ] Redundant links/tunnels.
- [ ] MTU/MSS validated.
- [ ] Failover/failback tested and monitored.

### Observability/IaC
- [ ] Flow/DNS/LB/firewall logs enabled.
- [ ] Alerts for tunnel/BGP/LB/DNS failures.
- [ ] IaC plan reviewed for destroy/exposure risk.
- [ ] Rollback path documented.
