# AWS Architecture Patterns

Patterns are starting points, not defaults. Select by access pattern, failure
requirements, team skill, compliance, and cost—not by service familiarity.

## Tiered web application

```text
Route 53 -> CloudFront + WAF -> ALB/API Gateway
                                 |
                     private app subnets (2+ AZs)
                       ECS/EKS/EC2 Auto Scaling
                                 |
                     private data subnets (2+ AZs)
                 Aurora/RDS | DynamoDB | ElastiCache | S3
```

- Stateless tiers scale horizontally; session state lives in a cache/database.
- ALB for HTTP/gRPC and host/path routing; NLB for TCP/UDP or static IP needs.
- WAF at CloudFront/ALB; Shield Standard is automatic, Shield Advanced is a
  risk/cost decision.
- Use S3 gateway endpoints for object traffic; interface endpoints for ECR,
  Secrets Manager, KMS, CloudWatch, and other control-plane calls.
- Health checks reflect real readiness, not just process liveness.

## Serverless API

```text
Client -> API Gateway/CloudFront -> Lambda -> DynamoDB/S3/SQS
                                      |
                              Step Functions for workflows
```

- Good for spiky, low-ops, event-driven APIs; watch cold starts, concurrency,
  payload limits, and per-request cost at sustained scale.
- Use HTTP API when you need lower cost and simpler features; REST API when you
  need richer authorization, usage plans, or API keys.
- Put idempotency keys on writes; use conditional DynamoDB writes or a
  transactional store.

## Event-driven pipeline

```text
Producer -> EventBridge/SNS/SQS/Kinesis -> consumers -> data store
                                      \-> DLQ + replay/redrive
```

- SQS for buffering and load leveling; SNS for fan-out; EventBridge for routing,
  filtering, schema, archive/replay, and SaaS integration; Step Functions for
  long-running orchestration.
- Consumers must be idempotent; duplicates are normal.
- Define ordering only where the business requires it; FIFO queues and Kinesis
  partition keys have throughput/ordering tradeoffs.
- DLQs need alarm, owner, retention, and a redrive procedure.

## Data lake / lakehouse

```text
Sources -> Kinesis/MSK/DMS/Firehose -> S3 raw -> Glue/EMR -> S3 curated
                                                    |
                                      Glue Catalog + Lake Formation
                                                    |
                                         Athena / Redshift / BI
```

- Bronze/silver/gold layers with documented ownership and retention.
- Prefer columnar formats (Parquet/ORC) and table formats (Iceberg/Delta/Hudi)
  where updates, time travel, or compaction matter.
- Partition by common filters; compact small files; govern with LF-Tags and
  row/column policies.
- Separate ingestion, transformation, and serving accounts where data
  sensitivity or team boundaries require it.

## Multi-account landing zone

```text
Organizations
├── Security OU: log archive, security tooling, identity
├── Infrastructure OU: network hub, shared services, CI/CD
├── Workloads OU: prod / non-prod accounts by domain
└── Sandbox OU: experiments with guardrails
```

- Management account only for organization/billing/break-glass.
- SCPs deny risky regions, services, root use, and public exposure; they do not
  grant permissions.
- Centralize egress/inspection in a network account via TGW and shared VPCs
  only when the operational model supports it.
- Use account-level quotas and budgets to bound blast radius.

## Batch and HPC

- AWS Batch for queue-based batch; managed compute environments with Spot and
  mixed instance types; array jobs for embarrassingly parallel work.
- EMR/EMR on EKS for Spark/Hive/Presto; ParallelCluster for tightly coupled HPC.
- Use S3 for input/output, FSx for Lustre for high-throughput scratch, and
  checkpointing for interruptible Spot work.
- Separate orchestration from execution; make jobs retryable and idempotent.

## Multi-region and DR

| Strategy | RTO/RPO | Cost/complexity | Notes |
|---|---|---|---|
| backup and restore | hours+ | lowest | restore tested, not assumed |
| pilot light | tens of minutes+ | low-medium | core data replicated, compute off |
| warm standby | minutes | medium-high | scaled-down full stack running |
| active/active | seconds-minutes | highest | conflict resolution and data topology dominate |

- Route 53 health checks/failover, Aurora Global Database, DynamoDB global
  tables, S3 CRR, and ECR replication are building blocks, not a DR plan.
- Define split-brain behavior, write conflict policy, and failback.
- Test region evacuation with realistic DNS TTLs and dependency order.

## Hybrid connectivity

- Direct Connect for predictable private bandwidth; Site-to-Site VPN for quick
  or backup paths; TGW for multi-VPC/multi-account hub routing.
- Use BGP for failover, prefix filters, and max-prefix limits; test asymmetric
  routing and MTU/MSS.
- Keep a documented traffic path and ownership for each direction.

## Pattern selection questions

- What is the unit of scale (request, message, job, tenant)?
- Which state must be strongly consistent, and where does it live?
- What is the failure mode when each dependency is slow, unavailable, or
  returns errors?
- Which operations does the team want to own vs delegate to AWS?
- What is the cost shape at 10x and 100x current volume?

## Anti-patterns

- Microservices split by team org chart without domain boundaries.
- Synchronous calls across every service, creating a latency/availability chain.
- Shared database across services with hidden coupling.
- Multi-region active/active without a conflict-resolution design.
- Landing zone built after the first production workload.
- Copying a reference architecture without revalidating quotas, limits, and
  regional service availability.

## Checklist

- [ ] Pattern matches access, consistency, and failure requirements.
- [ ] Sync/async boundaries and idempotency documented.
- [ ] AZ/region failure behavior and data loss bounds defined.
- [ ] Network, identity, and data boundaries align with accounts/OUs.
- [ ] Cost shape and operational ownership understood.
- [ ] Diagram shows control and data flows, not just service icons.
