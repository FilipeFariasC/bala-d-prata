# IaC Network Review

## Review focus

- CIDR/subnet allocation and overlap.
- Route tables, default routes, NAT/IGW/VPN gateways.
- Security groups/NACLs/firewall rules.
- Load balancers/listeners/target groups/health checks.
- DNS zones/records/private endpoints.
- Peering/transit/VPN/interconnect attachments.
- Flow logs and monitoring.

## High-risk diffs

- `0.0.0.0/0` or `::/0` on admin/sensitive ports.
- Public subnet/data-store exposure.
- Route replacement causing blackhole.
- NAT/gateway deletion.
- DNS record change on critical endpoints.
- Security rule broadening.
- Destroy/recreate of LB/VPC/subnet with dependency impact.

## Workflow

1. Read `plan` output (human and JSON when available).
2. Identify create/update/delete/replace.
3. Check blast radius and rollback.
4. Validate policy-as-code/lint.
5. Require approval for prod/high-risk.

## Good practice

- Small modules per concern (vpc, routing, sg, dns, lb).
- Explicit inputs/outputs; no hidden defaults.
- Tag resources (owner/env/app).
- Pin providers/modules.
- Drift detection scheduled.
