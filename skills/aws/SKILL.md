---
name: aws
description: "Design, review, and audit AWS cloud architectures, infrastructure-as-code, and distributed systems using AWS Well-Architected Framework standards, security best practices, serverless, and cost optimization patterns. Trigger when creating cloud diagrams, reviewing Terraform/CDK modules, planning migrations, or troubleshooting AWS networking, IAM, and scalability bottlenecks."
---

# AWS

Senior guidance for AWS architecture and infrastructure-as-code. Complements
repository rules; does not replace them. Apply `core-design-values`,
`engineering-practices`, `project-discipline`, `quality-assurance`,
`local-first`, and `docs`.

## Operating contract

1. **Accounts and trust boundaries first.** Map management account, OUs, member
   accounts, environments, data classes, networks, admins.
2. **Well-Architected review.** Six pillars, evidence, risk, owned plan; not a certification.
3. **Identity first, least privilege.** Federation, short-lived roles, scoped policies, SCP/RCP guardrails.
4. **Private by default.** Private subnets for workloads/data; public ingress intentional, proxied, logged, limited.
5. **Design for failure and multi-AZ.** Assume AZ, instance, dependency, deploy
   failure; define detection, degradation, failover, recovery.
6. **Decouple with queues and events.** Async boundaries, idempotency, backoff, DLQs, backpressure.
7. **Serverless, containers, managed services when they fit.** Optimize operations, scaling, team skill, cost.
8. **Cost and sustainability are requirements.** Estimate drivers, tag ownership, budgets/alerts, right-size.
9. **IaC is source of truth.** Reviewed Terraform/OpenTofu/CDK/CloudFormation/SAM; console edits codified.
10. **Review read-only by default.** Explicit scope, non-production validation, rollback; never mutate production.

## Workflow

1. **Inventory.** Accounts, OUs, regions, IaC, runtimes, data, identities,
   logging, owners; `scripts/detect-aws-stack.sh` helps.
2. **Classify.** New design, change, audit, migration, cost exercise, or incident.
3. **Model.** Trust boundaries, workloads, data flows, availability, failure domains.
4. **Select.** Services from requirements; record rejected alternatives.
5. **Design controls.** Identity, network, encryption, logging, resilience,
   delivery, cost, operations; owner each.
6. **Validate.** Plan, policy checks, threat model, failure test, cost estimate,
   restore test, rollback.
7. **Document.** Diagrams, ADRs, runbooks, inventory, findings, improvement plan.

## Well-Architected pillars

| Pillar | Focus | Review question |
|---|---|---|
| Operational excellence | run and improve workloads | Are changes automated, reversible, owned? |
| Security | protect data and systems | Is access least privilege and traceable? |
| Reliability | recover from failure | What fails, how detected, what recovers? |
| Performance efficiency | use resources well | Does design match access/scaling patterns? |
| Cost optimization | avoid unearned spend | Are drivers measured and right-sized? |
| Sustainability | reduce impact | Are utilization, retention, regions deliberate? |

Method: scope the workload, gather evidence, answer pillar questions, rate risks,
agree an owned improvement plan, re-review after change. The Well-Architected
Tool and lenses are checklists, not proof. Details: `references/well-architected.md`.

## Accounts and organization

Keep the management account workload-free (MFA, no keys, break-glass). Use OUs
with SCPs/RCPs as deny guardrails; Control Tower supplies the landing zone,
account factory, controls, and centralized log/security accounts. Centralize
CloudTrail, GuardDuty, Security Hub, and Config; use IAM Identity Center for SSO.
Plan vending, CIDRs, tags/backups, and cost allocation before scale. Details:
`references/iam-security.md`, `zero-trust-access`.

## Architecture blueprint

Reference web workload: Route 53 + CloudFront/WAF; ALB/API Gateway; stateless
compute in private app subnets across at least two AZs (ECS, EKS, Lambda, EC2
Auto Scaling); private data subnets (Aurora/RDS, DynamoDB, ElastiCache, S3
endpoint), no public databases; async SQS/SNS/EventBridge/Step Functions with
idempotency and DLQs; KMS, Secrets Manager, ECR, CloudWatch, X-Ray, OIDC
deploys, backups, restore tests. Variants: serverless API, event pipeline,
lakehouse, batch/HPC, hybrid, multi-region; justify complexity. Details:
`references/architecture-patterns.md`.
## Service selection

| Need | Start with | Consider when |
|---|---|---|
| API | API Gateway + Lambda, ALB + ECS/EKS | latency, payload, auth, long work |
| Events | SQS, SNS, EventBridge, Step Functions | ordering, fan-out, orchestration, replay |
| Compute | ECS/Fargate, EKS, EC2, Batch | ecosystem, portability, scheduling, Spot |
| Relational | Aurora, RDS | engine compatibility, scale, cost, operations |
| Key-value/document | DynamoDB, DocumentDB | access patterns, latency, global distribution |
| Cache | ElastiCache (Valkey/Redis/Memcached) | sessions, hot data, rate limiting |
| Objects | S3 | durability, lifecycle, analytics, static content |
| Analytics | Glue, Athena, Redshift, EMR, Kinesis/MSK | batch vs streaming, SQL vs Spark |
| Edge | CloudFront, WAF, Shield, Route 53 | global latency, DDoS, TLS, DNS |

Start from access pattern and operational model; avoid service sprawl. Details:
`references/service-selection.md`.
## Identity and security

Humans use Identity Center/SSO, MFA, permission sets, and time-bound elevation;
no shared users; root only for rare tasks. Workloads use IAM roles, instance
profiles, ECS task roles, EKS Pod Identity or IRSA, and Lambda execution
roles—no static keys in code, images, or user data. CI/CD uses OIDC with narrow
`sub`/`aud` conditions, per-account roles, and no long-lived keys. Guardrails:
SCPs for region/service/action denies, permissions boundaries, resource
policies. Data/detection: KMS CMKs, TLS, S3 Block Public Access, Secrets Manager
rotation, Macie, org CloudTrail, GuardDuty, Security Hub, Config. Details:
`references/iam-security.md`, `cloud-security/references/aws.md`.
## Networking

Plan non-overlapping CIDRs per account/region/VPC and reserve growth/hybrid
space. Workloads/data in private subnets across AZs; public subnets only for
ingress/NAT. One NAT per AZ for fault tolerance (or accept cross-AZ dependency);
prefer gateway/interface endpoints over NAT for AWS traffic. PrivateLink for
service consumption, TGW for hub-and-spoke and centralized egress/inspection,
peering only for simple non-transitive cases. Design/test Route 53 private
zones, Resolver endpoints/rules, and hybrid DNS; Direct Connect/VPN need
redundant paths and BGP policy. Security groups primary; NACLs coarse; no public
admin/database ports. Details: `references/networking.md`, `network`.
## Compute and containers

EC2: golden AMIs/Image Builder, IMDSv2 required, SSM over SSH, encrypted EBS,
Auto Scaling with mixed types and Spot. ECS: task vs execution role, Fargate or
capacity providers, ALB/Service Connect, circuit breaker, blue/green. EKS:
managed node groups or Karpenter, EKS Pod Identity, control-plane logging,
add-on lifecycle, network policy, upgrade plan. Lambda: small handlers,
idempotency, bounded concurrency, DLQ/on-failure, VPC only when required. Batch:
managed compute environments, job queues, array jobs, Spot. Details:
`references/compute-containers.md`, `references/serverless.md`, `kubernetes`,
`containers`.
## Storage and databases

S3: Block Public Access, bucket owner enforced, encryption, versioning,
lifecycle, replication, Object Lock, access points at scale. EBS/EFS/FSx: match
IOPS/throughput/latency; encrypt; snapshot and test restore; EFS mount targets
per AZ. RDS/Aurora: Multi-AZ, read replicas, PITR, deletion protection,
encryption at creation, RDS Proxy for bursty connections. DynamoDB: design from
access patterns, avoid hot partitions and scans, on-demand or auto-scaled
capacity, PITR, streams, global tables. ElastiCache: Multi-AZ replication group,
encryption in transit/at rest, eviction policy, cache-aside consistency. Details:
`references/storage-databases.md`, `dba`.
## Data and analytics

Ingest with Kinesis, MSK, DMS, or Data Firehose; land partitioned raw data in S3
with a catalog. Process with Glue, EMR, or managed Flink; query with Athena or
Redshift; orchestrate with Step Functions, MWAA, or Glue workflows. Govern with
Lake Formation, LF-Tags, row/column security, CloudTrail data events, Macie,
retention; optimize file size and partition pruning. Details:
`references/data-analytics.md`.
## Infrastructure as code

Terraform/OpenTofu: pin providers, commit the lock file, remote encrypted state
with locking, one state per account/environment/blast radius. CDK: typed
constructs, `cdk diff`, `cdk-nag`, explicit removal policies, per-account/region
bootstrap, reviewed synthesis. CloudFormation/SAM: change sets, StackSets, drift
detection, termination protection, `sam validate`/`sam build`. Review plans for
IAM, public exposure, encryption, deletion/replacement, logging, cost; policy
checks in CI; production approval. Details: `references/terraform-cdk.md`,
`infrastructure-as-code`, `ci-cd-security`.

## Reliability and operations

Define SLIs/SLOs, RTO/RPO, and failure modes before choosing DR: backup/restore,
pilot light, warm standby, or active/active. Multi-AZ by default; multi-region
only when RTO/RPO and cost justify it. Use timeouts, jittered retries, circuit
breakers, bulkheads, queue-based load leveling, and idempotency. Back up with
AWS Backup, cross-region/account copies, and restore tests. Observe metrics,
logs, traces, dashboards, SLO alarms, canaries; change with canary/blue-green,
flags, rollback, game days. Details: `references/reliability-operations.md`,
`incident`.
## Cost and sustainability

Measure first with Cost Explorer, CUR/Athena, budgets, anomaly detection, tags,
and unit economics. Drivers: compute hours/families, data transfer (cross-AZ,
internet, NAT), storage/requests, provisioned IOPS, managed nodes, logs, idle
resources. Levers: right-size, Graviton, Spot, autoscaling, scheduling,
lifecycle, VPC endpoints instead of NAT, commitments only with usage evidence.
Sustainability: raise utilization, avoid over-provisioning, shorten retention,
choose regions/services deliberately. Details: `references/cost-optimization.md`.

## Migration

Use the 6 Rs (rehost, replatform, refactor, repurchase, retain, retire) per
application, not per program. Assess dependencies and utilization; build the
landing zone before moving workloads. MGN for servers, DMS + SCT for databases,
DataSync/Transfer Family for files, Snowball Edge for offline bulk, Storage
Gateway for hybrid. Cut over in waves: freeze, delta sync, validation,
DNS/traffic switch, rollback, decommission. Details: `references/migration.md`.
## Troubleshooting

Triage edge to dependency: DNS/Route 53 → CloudFront/WAF → load balancer →
SG/NACL/routes/NAT/endpoints → compute → application → data → IAM/KMS →
quotas. Prefer read-only APIs and logs; preserve evidence; do not mutate
production without authorization. Details: `references/troubleshooting.md`,
`incident/references/aws.md`.
## Diagrams

Show accounts, regions/AZs, VPCs/subnets, trust boundaries, managed services,
sync vs async flows, protocols/ports, failure/DR paths. Details:
`references/diagrams.md`, `documentation`.

## Anti-patterns

- Long-lived IAM users/access keys and wildcard policies.
- Public S3 buckets, public databases, open admin ports.
- Single NAT or single-AZ production database without accepted risk.
- Synchronous Lambda chains and unbounded retries without DLQs.
- Shared accounts/environments with no blast-radius separation.
- Local Terraform state, unpinned providers, console-only changes.
- Logging without monitoring or bounded retention; cost cuts that weaken security.
## Local-first exception

MiniStack validates some AWS wiring locally: SDK endpoints, provider/module
wiring, basic CRUD. It does **not** prove real IAM/SCP/permission-boundary
enforcement, KMS guarantees, VPC routing or security-group behavior, WAF
efficacy, or CloudTrail durability. Real plan/staging validation needs a sandbox
AWS account and is out of scope for local tests. See
`cloud-security/references/ministack.md`.

## Audit checklist

- [ ] Accounts/OUs/guardrails, root/break-glass defined.
- [ ] Human/workload identity federated; no long-lived keys.
- [ ] Network private by default with intentional public ingress.
- [ ] Encryption, keys, secrets, data classification covered.
- [ ] Logging, detection, retention, alert ownership in place.
- [ ] Multi-AZ/backup/restore/DR claims tested, not assumed.
- [ ] IaC pinned, remote-state, reviewed, policy-checked, drift-managed.
- [ ] Cost drivers, tags, budgets, cleanup owned.
- [ ] Findings have severity, evidence, owner, due date.

Full checklist: `references/audit-checklist.md`.
## Review output

```markdown
## Scope and evidence
## Architecture summary
## Well-Architected findings
- [severity] area — evidence — impact — recommendation — owner
## Risks (security, reliability, cost, sustainability)
## Migration/rollback, strengths, gaps, not verified
## Improvement plan (priority, owner, due date)
```

Severity: `critical`, `high`, `medium`, `low`, `info`; state what was not verified.

## References

- `references/well-architected.md` - pillars, lenses, review method, risk rating.
- `references/architecture-patterns.md` - reference designs and tradeoffs.
- `references/service-selection.md` - compute, integration, data, edge choices.
- `references/iam-security.md` - IAM, SCP/RCP, federation, KMS, secrets, detection.
- `references/networking.md` - VPC, subnets, NAT, TGW, endpoints, DNS, hybrid.
- `references/compute-containers.md` - EC2, ECS, EKS, Batch, images, operations.
- `references/serverless.md` - Lambda, API Gateway, events, Step Functions.
- `references/storage-databases.md` - S3, EBS/EFS/FSx, RDS/Aurora, DynamoDB, cache.
- `references/data-analytics.md` - Kinesis/MSK, Glue, Athena, EMR, Redshift.
- `references/terraform-cdk.md` - Terraform/OpenTofu, CDK, CloudFormation/SAM.
- `references/reliability-operations.md` - SLO, DR, resilience, backup, alerts.
- `references/cost-optimization.md` - cost drivers, measurement, levers, FinOps.
- `references/migration.md` - 6 Rs, discovery, MGN/DMS/SCT/DataSync, cutover.
- `references/troubleshooting.md` - layered triage, signatures, read-only evidence.
- `references/diagrams.md` - AWS diagram conventions and review.
- `references/audit-checklist.md` - full checklist and report template.
- `scripts/detect-aws-stack.sh` - read-only AWS stack and risk-signal inventory.
