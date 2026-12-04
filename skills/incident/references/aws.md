# AWS Incident Triage

Read-only first. Prefer `describe/get/list` and CloudWatch/logs insights. Do not run mutating commands without explicit authorization.

## Initial checks

- **AWS Health / Service Health Dashboard:** regional/service events.
- **CloudWatch:** alarms, metrics, log groups, Insights queries, contributor insights.
- **Recent changes:** CloudTrail, deploy pipelines, IaC applies, scaling events, feature flags.

## Compute

- **EC2/ASG:** instance health, status checks, ASG scaling activities, launch failures, capacity/quotas.
- **ECS:** task stop reason, service events, deployment status, CPU/memory, target health.
- **EKS:** cluster/node/pod status (use kubernetes reference), control plane logs if enabled.
- **Lambda:** errors, throttles, duration, concurrency, DLQ, recent deployment.

## Networking / edge

- **ALB/NLB:** target health, 4xx/5xx, latency, connection errors, TLS cert.
- **Route53:** record changes, health checks, DNS resolution.
- **VPC:** SG/NACL changes, route tables, NAT gateway errors/limits, VPC endpoints, flow logs.

## Data

- **RDS/Aurora:** CPU, connections, free storage, replication lag, failover events, slow queries, deadlocks.
- **DynamoDB:** throttles, consumed capacity, hot partition signals.
- **S3:** 5xx, latency, bucket policy/KMS issues, replication.

## IAM / quotas

- AccessDenied spikes may indicate IAM/policy/SCP/KMS change.
- Check service quotas, throttling, API rate limits.

## Safety

- No `terminate-instances`, `update-service`, `failover-db-cluster`, IAM/policy edits, SG changes, or deletes without explicit authorization and rollback plan.