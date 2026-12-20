---
name: cloud-security
description: "Cloud security guidance for AWS, Cloudflare, and DigitalOcean. Use when designing, reviewing, or operating cloud identity, network controls, encryption, logging, WAF/CDN, secrets, storage, compute, Kubernetes, or local AWS emulation with MiniStack."
---

# Cloud Security

Senior guidance for securing AWS, Cloudflare, and DigitalOcean workloads. This
skill owns the cross-provider security baseline: cloud identity, network
controls, encryption intent, logging, WAF/CDN, and secrets posture. Apply
`security` for threat modeling and application-layer control design,
`infrastructure-as-code` for provisioning, and `ci-cd-security` for pipeline
identity and scanning; provider-specific design belongs to `aws`,
`cloudflare`, `gcp`, and `digitalocean`.

## Operating contract

1. **Identify cloud footprint.** Accounts/projects/zones, regions, network
   topology, data classification, identity provider, logging, and internet
   exposure.
2. **Assess identity first.** Most cloud breaches start with identity. Prefer
   short-lived roles, MFA, least privilege, and no long-lived keys.
3. **Secure the perimeter and interior.** WAF/CDN/DDoS controls, private
   networks, security groups/firewalls, encryption, and service-to-service auth.
4. **Enable evidence.** Audit logs, flow logs, DNS logs, WAF logs, alerts, and
   immutable retention where required.
5. **Verify locally when possible.** Use MiniStack for local AWS integration and
   IaC wiring tests; never treat emulator success as proof of real cloud
   security controls. See `references/ministack.md`.

## AWS

- **Identity:** root account MFA, no root use; IAM roles, SCPs, permission
  boundaries; OIDC for CI; no long-lived access keys; Access Analyzer.
- **Network:** VPC private subnets, endpoints, security groups/NACLs, no public
  management ports; ALB/NLB/WAF/Shield as needed.
- **Data:** KMS encryption at rest; TLS in transit; S3 Block Public Access,
  bucket policies, versioning, object lock where needed; RDS encryption/backups.
- **Detection:** CloudTrail org trail, GuardDuty, Security Hub, Config,
  CloudWatch logs/alarms, VPC Flow Logs.
- **Compute:** ECR scanning/signing, EKS hardening, ECS/EKS task roles, IMDSv2,
  patching, SSM instead of SSH where possible.
- **Secrets:** Secrets Manager/Parameter Store SecureString; rotation; no secrets
  in user data/env files committed to Git.
  Details: `references/aws.md`, `references/identity.md`, `references/network.md`,
  `references/logging.md`.

## Cloudflare

- **Zero Trust:** Access policies for internal apps; identity-aware proxy;
  device posture where available; least privilege groups.
- **Tunnel:** `cloudflared` for private origin exposure; no inbound firewall
  holes when tunnel is sufficient. Run `cloudflared` non-root with hardened
  systemd (`NoNewPrivileges`, `ProtectSystem`, `ProtectHome`, `PrivateTmp`,
  restricted capabilities).
- **Edge security:** WAF managed/custom rules, DDoS protection, rate limiting,
  bot management as needed, TLS strict mode, HSTS where appropriate.
- **API/security:** scoped API tokens, no global API key; MFA; audit logs;
  Logpush to SIEM/storage; DNSSEC where applicable.
- **Secrets/config:** Workers secrets, environment separation, least privilege
  bindings. Details: `references/cloudflare.md`.

## DigitalOcean

- **Identity:** teams, RBAC, scoped API tokens, MFA; rotate tokens; no shared
  personal tokens for automation.
- **Network:** VPC, Cloud Firewalls, private Droplet/DOKS communication, no
  public databases unless explicitly required and restricted.
- **Platform:** DOKS hardening, managed databases with TLS/backups, Spaces access
  keys scoped, Container Registry scanning/retention.
- **Logging/monitoring:** enable monitoring, alerts, backups, snapshots; export
  logs where possible; audit account activity.
- **Compute:** minimal images, patching, non-root workloads, SSH keys/certificates
  managed carefully; prefer short-lived access patterns.
  Details: `references/digitalocean.md`.

## Local AWS emulation (MiniStack)

MiniStack is the default local/offline AWS emulator for this repository's
guidance when AWS integration tests need to run without real cloud dependencies.

Use it for:
- local SDK integration tests (boto3, AWS CLI, SDKs);
- OpenTofu/Terraform/CDK/Pulumi provider wiring;
- CI jobs that need ephemeral AWS-like APIs without cloud credentials.

Do not use it to prove:
- real IAM/SCP/permission boundary enforcement;
- KMS cryptographic guarantees;
- VPC/network policy behavior;
- WAF managed-rule efficacy;
- CloudTrail durability/delivery;
- production parity.

Hardened baseline:
- pin `ministackorg/ministack` by digest;
- run as non-root (`--user`); image runs as root unless overridden;
- `read_only`, `tmpfs /tmp`, `cap_drop: [ALL]`, `no-new-privileges`;
- publish `127.0.0.1:4566:4566`; keep `BIND_HOST=0.0.0.0` inside container;
- `SERVICES` allowlist; `LAMBDA_EXECUTOR=local`; no Docker socket by default;
- fake credentials only; `PERSIST_STATE=0` in CI; reset between tests.

Details and scripts: `references/ministack.md`,
`scripts/run-ministack.sh`, `scripts/verify-ministack.sh`.

## Network, data, and logging

- **Network:** default deny, private by default, explicit ingress, controlled
  egress, TLS everywhere, WAF/rate limits for public endpoints.
- **Data:** classify data, encrypt at rest/in transit, key management, backups,
  retention, deletion, access logging.
- **Logging:** centralize audit/auth/network/app logs; immutable/tamper-aware
  storage for critical logs; alert on high-signal events (root use, IAM changes,
  key creation, public bucket/policy changes, WAF anomalies).
- **Cost/security:** clean up unused public IPs, buckets, snapshots, logs, and
  load balancers; unmanaged resources are security risk.

## FinOps guardrails (costly services)

Apply `project-discipline` FinOps. AWS, Cloudflare, and DigitalOcean resources
can create significant post-deploy cost; treat cost as an operational risk.

- **Estimate before deploy:** size resources, data transfer, log ingestion,
  WAF/request pricing, NAT gateways, load balancers, managed DBs, Kubernetes
  nodes, cross-region traffic, and storage retention.
- **Budgets and alerts:** set billing budgets/anomaly alerts; alert on spend
  spikes and new expensive services.
- **Tag and own:** require owner, environment, application, cost center, and
  expiry/TTL tags; enforce in IaC/policy.
- **Right-size and clean up:** remove idle load balancers, EIPs, snapshots,
  volumes, NAT gateways, unused clusters/nodes, old logs, and orphaned DNS/WAF
  configs.
- **Limit blast radius:** quotas/service control policies where possible; avoid
  unbounded autoscaling, log retention, or egress.
- **Review periodically:** monthly cost review; tie anomalies to change records;
  document cost tradeoffs in design reviews.

## Review checklist

- [ ] No long-lived cloud keys; OIDC/roles used for automation.
- [ ] MFA and least privilege enforced for humans and workloads.
- [ ] Public exposure intentional; WAF/firewall/rate limits applied.
- [ ] Encryption, backups, and key management configured.
- [ ] Audit/network/WAF logs enabled and monitored.
- [ ] Secrets in manager/vault; rotation defined.
- [ ] MiniStack used only for local/emulated AWS tests; limitations documented.
- [ ] Resource ownership, tagging, and cleanup prevent orphaned exposure.
- [ ] Budgets/alerts, tagging, quotas, and cleanup controls cover costly resources.
