# AWS Audit Checklist

## Scope
- Account/org/OU, regions, environments, workloads, data classification, owners.
- Evidence: architecture diagram, IaC repos/plans, IAM policies, SCPs, network diagrams, logging config, backup/DR docs, cost reports.

## Identity and access
- [ ] Root MFA enabled; no routine root use; root access monitored.
- [ ] No long-lived IAM user keys for humans; SSO/federation used.
- [ ] Workloads use roles/IRSA/instance profiles; no static keys in code/CI.
- [ ] Least-privilege policies; no wildcard `*:*` in production without constraint and review.
- [ ] Permission boundaries/SCPs protect guardrails (disable CloudTrail, public S3, region restrictions as required).
- [ ] Access Analyzer, Credential Report, and unused access reviewed.

## Network
- [ ] VPC subnets segmented (public/private/data/management); no flat network.
- [ ] No public management ports (22/3389) from `0.0.0.0/0`; use SSM/Session Manager/bastion with controls.
- [ ] Security groups least privilege; NACLs only as coarse guardrails.
- [ ] NAT/egress controlled; VPC endpoints/PrivateLink for AWS services where appropriate.
- [ ] TGW/peering routes explicit; no unintended transitive routing.
- [ ] DNS private hosted zones/resolvers documented; hybrid links redundant.

## Data protection
- [ ] Encryption at rest (KMS) for S3/EBS/RDS/EFS/Secrets; key policies least privilege.
- [ ] TLS in transit; modern policies on ALB/CloudFront/API Gateway.
- [ ] S3 Block Public Access, bucket policies, versioning/object lock/lifecycle as needed.
- [ ] RDS/Aurora backups, PITR, deletion protection, snapshot sharing reviewed.
- [ ] Secrets in Secrets Manager/Parameter Store; rotation; no secrets in IaC state/plaintext.

## Compute and application
- [ ] IMDSv2 enforced; patching/SSM baseline.
- [ ] ECR scanning/signing; images minimal and non-root where possible.
- [ ] ECS/EKS task roles least privilege; no privileged containers by default.
- [ ] Lambda least privilege, reserved concurrency/timeouts, DLQ/on-failure handling.
- [ ] API Gateway/ALB auth, WAF, throttling, logging.

## Reliability
- [ ] Multi-AZ for production; multi-region/DR only with documented RTO/RPO.
- [ ] Health checks, autoscaling, graceful shutdown, backpressure.
- [ ] Backups tested; restore drills; runbooks.
- [ ] Quotas/service limits reviewed; alarms on errors/throttles/saturation.

## Observability
- [ ] CloudTrail org trail, Config, GuardDuty, Security Hub enabled as required.
- [ ] VPC Flow Logs, ALB/WAF/Route 53 logs where needed.
- [ ] CloudWatch metrics/alarms/dashboards; centralized log retention.
- [ ] X-Ray/OpenTelemetry traces for distributed systems.

## Cost and governance
- [ ] Budgets/anomaly detection; tags/ownership; Cost Explorer/ CUR.
- [ ] Idle resources cleaned (EBS, EIPs, snapshots, NAT, LBs, old logs).
- [ ] Right-sizing and commitment plan reviewed.
- [ ] Data transfer and cross-AZ costs understood.

## IaC and change control
- [ ] Terraform/CDK/CloudFormation reviewed; plan/diff required.
- [ ] Remote state encrypted/locked; no local state in VCS.
- [ ] CI uses OIDC short-lived roles; no static cloud keys.
- [ ] Drift detection; manual console changes forbidden.
- [ ] Changes small, reversible, documented; rollback path.

## Findings format
- Severity: Critical/High/Medium/Low/Info.
- Evidence: resource/ARN/file/line.
- Impact: security/reliability/cost/performance/operability.
- Recommendation: smallest safe fix.
- Verification: command/test/plan to confirm.
