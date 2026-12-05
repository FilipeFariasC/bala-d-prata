# AWS Cost Optimization

## Principles
- Cost is a design constraint (Well-Architected Cost Optimization pillar).
- Optimize unit economics, not just total spend. Measure cost per request/job/customer/tenant.
- Prefer eliminating waste before buying commitments.
- Verify performance and reliability before downsizing.

## Cost drivers
| Area | Common drivers | Controls |
|---|---|---|
| Compute | over-provisioned EC2/EKS nodes, idle LBs, always-on non-prod | rightsizing, autoscaling, schedules, Spot where tolerant, Savings Plans/RIs |
| Storage | unattached EBS, old snapshots, S3 class mismatch, excessive retention | lifecycle, Intelligent-Tiering where appropriate, cleanup, compression |
| Database | oversized RDS/Aurora, idle replicas, over-provisioned IOPS | rightsizing, serverless/read replicas only when needed, pause/schedule non-prod |
| Network | NAT data processing, cross-AZ/cross-region transfer, public egress | VPC endpoints, topology review, caching, colocate chatty services |
| Observability | high-volume logs/metrics/traces, long retention | sampling, filters, retention tiers, avoid debug logs in prod |
| Data/analytics | always-on clusters, scanned bytes | ephemeral clusters, partitioning, columnar formats, query controls |

## FinOps workflow
1. **Visibility:** enable CUR, tags/cost categories, budgets, anomaly detection.
2. **Allocate:** require owner/service/environment/tenant tags; report untagged spend.
3. **Measure:** unit cost, trend, forecast, variance.
4. **Optimize:** prioritize by savings x effort x risk.
5. **Operate:** review monthly; automate cleanup and guardrails.

## Architecture choices
- Use managed/serverless for spiky or low-ops workloads when cost model fits.
- Avoid multi-AZ/multi-region duplication by habit; match to RTO/RPO.
- Use caching/CDN to reduce origin and data transfer costs.
- Batch and compress data transfer; avoid chatty cross-AZ calls.
- Choose DynamoDB on-demand/provisioned based on predictability; watch hot partitions.

## Guardrails
- Budgets and anomaly alerts per account/workload.
- Quotas and autoscaling max limits.
- Policy to block expensive instance families/regions when not approved.
- Lifecycle policies for logs, snapshots, S3 objects.
- Schedule or destroy non-prod environments.

## Review checklist
- [ ] Top cost drivers identified with evidence.
- [ ] Untagged resources minimized.
- [ ] Idle/orphaned resources inventoried.
- [ ] Rightsizing recommendations include performance risk.
- [ ] Commitment purchases justified by stable baseline.
- [ ] Data transfer paths understood.
- [ ] Cost alerts and owners exist.

## Anti-patterns
- Savings Plans without usage baseline.
- Spot for stateful/non-interruptible workloads without fallback.
- Over-centralized NAT causing avoidable processing/transfer cost.
- Infinite log retention by default.
- "Temporary" non-prod environments with no TTL.
