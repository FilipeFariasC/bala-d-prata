# Cloud Network Security

## Baseline

- Private by default; public ingress only through controlled endpoints.
- Deny by default security groups/firewalls; explicit allow rules.
- Segment by environment and sensitivity (prod/non-prod, data/app).
- TLS in transit everywhere; cert management automated.

## Controls

- **Ingress:** WAF, rate limiting, DDoS protection, authenticated APIs.
- **Egress:** restrict to required destinations; proxy/DNS filtering where possible.
- **Admin access:** no public SSH/RDP/DB ports; use VPN/zero-trust/bastion/SSM.
- **Service-to-service:** mTLS/service identity where appropriate.
- **Logging:** flow logs, DNS logs, WAF logs, LB logs.

## Cloud mapping

| Control | AWS | Cloudflare | DigitalOcean |
|---|---|---|---|
| Edge/WAF | CloudFront/ALB + WAF | WAF/CDN | LB + upstream WAF/CDN |
| Private network | VPC/subnets/endpoints | Tunnel/Access | VPC/Cloud Firewall |
| DNS | Route 53 | DNS/DNSSEC | DO DNS |
| Access | SSM/VPN | Zero Trust Access | VPN/bastion/firewall |
