# AWS Security Baseline

## Identity

- Root: MFA, no access keys, no daily use; break-glass process.
- IAM: roles over users; least privilege policies; permission boundaries; SCPs in Organizations.
- CI: OIDC federation; no long-lived access keys; scoped role per env.
- Access Analyzer, IAM credential report, unused access cleanup.

## Network

- VPC private subnets for workloads; public only for controlled ingress.
- Security groups least privilege; no `0.0.0.0/0` for admin ports.
- VPC endpoints for AWS services where possible; egress control.
- WAF/Shield/ALB for public apps; TLS everywhere.

## Data

- KMS CMKs for sensitive data; key policies least privilege; rotation.
- S3 Block Public Access, bucket policies, encryption, versioning, access logs.
- RDS/EBS/DynamoDB encryption, backups, snapshots restricted.

## Detection

- Org CloudTrail, GuardDuty, Security Hub, Config, VPC Flow Logs, CloudWatch.
- Alert on root login, IAM policy changes, public S3, security group opens, KMS key deletion.

## Compute

- IMDSv2 required; patching via SSM; no SSH keys where possible.
- ECR scan/sign; ECS/EKS task roles; no static creds in instances.
- Secrets Manager/Parameter Store for secrets; rotation.

## FinOps

- Enable AWS Budgets, Cost Anomaly Detection, and billing alerts.
- Tag resources (owner, env, app, cost-center, expiry); enforce with Config/SCP/tag policies.
- Watch high-cost drivers: NAT gateways, inter-AZ/cross-region egress, load balancers, EKS nodes, managed NAT/DB, CloudWatch Logs ingestion/retention, GuardDuty/Security Hub at scale.
- Set quotas/SCPs for expensive services/regions; restrict unused regions.
- Right-size, schedule non-prod shutdown, delete idle EBS/EIPs/snapshots/LBs, review Savings Plans/Reserved Instances only with usage evidence.
