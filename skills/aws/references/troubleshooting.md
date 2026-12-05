# AWS Troubleshooting

## First response
- Confirm symptom, scope, blast radius, and start time.
- Check recent changes: deploy, IaC apply, DNS/cert, IAM policy, scaling event, quota, cost control.
- Preserve evidence: logs, metrics, traces, request IDs, CloudTrail events, alarms.
- Prefer read-only diagnostics first; no production mutation during review.

## IAM and auth
Symptoms: `AccessDenied`, missing credentials, expired tokens.
- Check principal (role/user/service), policy evaluation, SCPs, permission boundaries, session policy.
- Verify STS identity (`aws sts get-caller-identity` in authorized env), role trust policy, OIDC claims.
- Check KMS key policy/grants for encryption denies.
- Look for explicit deny, missing resource condition, wrong region/account.

## Networking
Symptoms: timeout, connection refused, DNS failure, 502/504.
- Verify path: DNS -> LB -> target -> security group/NACL/route -> service.
- Check SG ingress/egress, NACL stateless rules, route tables, NAT/IGW, VPC endpoints.
- Use VPC Reachability Analyzer/Flow Logs when available.
- For hybrid: VPN/DX status, BGP routes, prefix filters, MTU.
- For TLS: cert validity, SNI, chain, security policy.

## Compute
### EC2
- Instance status checks, system logs, disk/full, CPU credit, SSM connectivity.
- Autoscaling activity, launch template drift, AMI/user-data failures.

### ECS/EKS
- Task/pod events, image pull, IAM task role/IRSA, CPU/memory throttling/OOM.
- Service discovery/DNS, target group health, rollout status.

### Lambda
- CloudWatch errors, duration/timeouts, memory, concurrency/throttles, VPC ENI cold start.
- Check IAM role, event source mapping, DLQ/on-failure destination, idempotency.

## Data
- RDS/Aurora: connections, CPU/storage/IOPS, replica lag, failover events, parameter changes.
- DynamoDB: throttling, hot partition, consumed capacity, GSI backpressure.
- S3: 403/Block Public Access/policy, region/endpoint, eventual consistency expectations for listing only where relevant.
- ElastiCache: eviction, memory, connection count, failover.

## Scaling and performance
- Check saturation: CPU, memory, queue depth, DB connections, latency percentiles.
- Look for N+1 calls, missing cache, cross-AZ chatter, NAT bottlenecks.
- Validate autoscaling signals/limits and cooldowns.
- Confirm quotas: Lambda concurrency, EC2/GPU, ALB targets, API Gateway throttles.

## Observability gaps
- If evidence is missing, record the gap as a finding.
- Add correlation IDs, structured logs, metrics, traces, and alarms.

## Escalation checklist
- [ ] Impact and scope stated.
- [ ] Timeline and suspected trigger identified.
- [ ] Evidence captured (IDs, logs, metrics).
- [ ] Read-only diagnosis separated from proposed fix.
- [ ] Rollback/mitigation path documented.
- [ ] Root cause and follow-up actions recorded.
