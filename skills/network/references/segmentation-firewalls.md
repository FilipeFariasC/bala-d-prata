# Segmentation and Firewalls

## Trust zones

Typical zones: internet/edge, public ingress, app, data, management, CI/CD, shared services. Define allowed flows between zones; deny the rest.

## Controls

| Control | State | Scope | Use |
|---|---|---|---|
| Cloud security group / NSG | stateful | ENI/VM/workload | primary cloud workload control |
| NACL/subnet ACL | stateless | subnet | coarse guardrail |
| Firewall appliance/policy | stateful | VPC/VNet/edge | centralized egress/inspection |
| Host firewall | stateful | node | defense in depth |
| Kubernetes NetworkPolicy | stateful (impl) | pod | east-west in cluster |

## Rule design

- Default deny inbound; restrict outbound for sensitive tiers.
- Rule fields: source, destination, port, protocol, action, owner, purpose, ticket/expiry.
- Prefer identity/service tags over broad CIDRs where platform supports.
- Avoid `0.0.0.0/0`/`::/0` except intentional public ingress (443/80) and controlled egress.
- No direct admin ports from internet.
- Separate prod/non-prod.

## East-west

- Segment by service tier and sensitivity.
- Require explicit service-to-service allow.
- Use mTLS/service identity for strong workload identity.

## Review

- [ ] No accidental public exposure.
- [ ] No broad any/any rules.
- [ ] Egress restricted for data/management tiers.
- [ ] Logging enabled for deny/allow as needed.
- [ ] Stale rules removed.
- [ ] IaC is source of truth.
