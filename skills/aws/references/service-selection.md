# AWS Service Selection

Choose the simplest service that satisfies correctness, scale, latency,
compliance, team skill, and cost. Record why alternatives were rejected.

## Decision inputs

- **Access pattern:** request/response, streaming, batch, pub/sub, query shape.
- **Consistency:** strong, eventual, transactional, read-your-writes.
- **Scale shape:** steady, spiky, seasonal, bulk; peak vs average ratio.
- **Latency:** p50/p99 budgets, cold-start tolerance, geographic spread.
- **Durability and RTO/RPO:** loss tolerance, restore time, regional scope.
- **Operational model:** managed vs self-managed, team on-call maturity.
- **Compliance:** residency, encryption/keys, audit, retention, isolation.
- **Cost shape:** request, hour, GB-month, data transfer, support.

## Compute

| Service | Fit | Watch |
|---|---|---|
| Lambda | event handlers, spiky APIs, glue code | cold start, duration/payload limits, concurrency, per-request cost |
| ECS + Fargate | containerized services without node ops | task sizing, image pull, ephemeral storage, Fargate cost |
| ECS + EC2 | cost-sensitive containers, specialized instances | capacity management, patching, bin-packing |
| EKS | Kubernetes ecosystem, portability, platform team | control-plane cost, upgrades, add-ons, network/security complexity |
| EC2 Auto Scaling | full OS control, licensed/commercial software | patching, AMIs, scaling policy, fleet diversity |
| AWS Batch | queue-based batch, array jobs | job duration, Spot interruption, queue backlog |
| EMR / ParallelCluster | Spark/HPC, specialized frameworks | cluster lifecycle, storage, tuning |

Rules: default to managed/serverless for spiky or low-volume work; use
containers when you need process isolation, portability, or long-running
services; use EC2 when you need the OS or specialized hardware.

## Integration and messaging

| Need | Prefer | Notes |
|---|---|---|
| buffer/load level | SQS | standard for scale, FIFO for ordering/dedup |
| fan-out | SNS | filter policies, DLQ, FIFO topics |
| routing/integration | EventBridge | rules, schema registry, archive/replay, Pipes |
| long workflow | Step Functions | Standard for durable, Express for high-volume short |
| streaming | Kinesis Data Streams / MSK | Kinesis simpler; MSK for Kafka ecosystem |
| file/data transfer | DataSync / Transfer Family | scheduled sync vs managed SFTP/FTPS |
| scheduled jobs | EventBridge Scheduler | time zones, retries, DLQ |

## Data stores

| Requirement | Start with | Avoid when |
|---|---|---|
| relational OLTP | Aurora, RDS | extreme write scale or multi-master without design |
| key-value at scale | DynamoDB | ad-hoc queries/joins dominate |
| document | DocumentDB | simple key-value is enough |
| cache/session | ElastiCache | cache is the only system of record |
| object | S3 | low-latency random writes to small objects |
| warehouse | Redshift | OLTP or many small concurrent writes |
| search/logs | OpenSearch | transactional correctness is required |
| graph | Neptune | simple joins suffice |
| time series | Timestream | general-purpose relational queries dominate |

## Edge and networking

| Need | Service | Watch |
|---|---|---|
| global CDN/TLS | CloudFront | cache invalidation, origin failover, cost |
| WAF/DDoS | AWS WAF, Shield | rule tuning, false positives, logs |
| DNS/failover | Route 53 | TTL, health-check design, private zones |
| API front door | API Gateway | auth, throttling, payload, WebSocket |
| L4/L7 ingress | NLB/ALB | static IP, protocol, target health |
| private service access | PrivateLink | endpoint cost, AZ coverage, policies |
| hub routing | Transit Gateway | route-table design, attachment limits, cost |

## Security and operations

- IAM/Identity Center for access; KMS for keys; Secrets Manager/SSM for secrets.
- CloudTrail, GuardDuty, Security Hub, Config, CloudWatch, X-Ray/ADOT for
  evidence and detection.
- AWS Backup for centralized backup; ECR for images; CodePipeline/CodeBuild or
  external CI with OIDC for delivery.

## Managed vs self-managed

Prefer managed when it removes undifferentiated operations without blocking a
required control. Self-manage only when you need a capability the managed
service cannot provide, the cost is clearly better at your scale, or regulation
requires it. Account for patching, HA, backups, monitoring, upgrades, and the
people who own them.

## Lock-in and portability

Lock-in is a tradeoff, not automatically a defect. Keep portable boundaries
where switching is plausible: standard protocols, open formats, container
images, SQL compatibility, IaC modules, and anti-corruption layers. Avoid
building a portability layer for a service you are unlikely to leave.

## Review questions

- What breaks first at 10x traffic, and which service limit is nearest?
- Is the consistency model compatible with the user-visible behavior?
- Does the service exist in every required region/AZ?
- What is the failure behavior during a regional service event?
- Who operates backups, upgrades, and scaling?
- Is the cost model understood at peak and idle?

## Anti-patterns

- Choosing a service because it is new or because a competitor uses it.
- Using DynamoDB with an unknown query model, then scanning.
- Running Kubernetes for a single small service with no platform team.
- Using a data warehouse for OLTP or a cache as the system of record.
- Spreading one workload across many overlapping services.
- Ignoring regional service availability and quotas.

## Checklist

- [ ] Requirements and rejected alternatives recorded.
- [ ] Consistency, latency, scale, and availability fit confirmed.
- [ ] Operational owner and failure handling defined.
- [ ] Cost model estimated at peak and idle.
- [ ] Regional/AZ availability and quotas checked.
- [ ] Exit/portability boundary considered where plausible.
