# DigitalOcean Security Baseline

## Identity

- Team accounts, RBAC, MFA for all users.
- Scoped API tokens; rotate; no personal tokens for shared automation.
- Audit activity logs; alert on token creation and destructive actions.

## Network

- VPC for private communication; Cloud Firewalls default deny inbound.
- No public database exposure; restrict management ports by source IP/VPN.
- Load balancers/WAF/CDN as needed; TLS certificates managed.

## Data and compute

- Managed DB backups, encryption in transit, restricted users.
- Spaces keys scoped; bucket/object access limited; lifecycle/retention.
- Droplets: minimal images, patching, SSH keys/certificates, no root SSH password.
- DOKS: RBAC, network policies, secrets management, registry scanning.

## Operations

- Monitoring/alerts; backups/snapshots; delete unused resources.
- Tag/own resources; cost and exposure review.

## FinOps

- Enable billing alerts and review projected spend; track per-team/project usage.
- Watch cost drivers: Droplets/Kubernetes nodes, managed databases, load balancers, volumes/snapshots, Spaces storage/transfer, backups, container registry.
- Right-size droplets/node pools; autoscale with max limits; schedule or destroy non-prod environments.
- Delete orphaned volumes, snapshots, load balancers, floating IPs, unused registries/images, and stale backups.
- Use tags/projects for ownership and cleanup automation; review before enabling high-availability/replica upgrades.
