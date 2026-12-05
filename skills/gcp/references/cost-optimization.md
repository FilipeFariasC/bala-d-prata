# GCP Cost Optimization (FinOps)

FinOps is a continuous practice: inform, optimize, and operate. Cost is an
architecture requirement, not a monthly surprise. Use current Google Cloud
pricing and discount terms from the official calculator/documentation; this
reference avoids hardcoded prices and percentages.

## Visibility and accountability

- Export billing data to BigQuery; build cost dashboards by project, service,
  SKU, label, and tenant; reconcile to invoices.
- Set budgets with alerts and Pub/Sub notifications; route to owners and
  automate responses where safe. Budgets alert, they do not cap spend.
- Label resources with owner, environment, application, cost center, and data
  classification where supported; enforce required labels in IaC/policy.
- Use cost categories/showback/chargeback to map shared costs (network, logging,
  security) to consumers.
- Track unit economics (cost per request, tenant, pipeline, GB, or model
  inference), not just total spend.

## Compute

- Rightsize VMs/instances using utilization and recommendations; remove idle
  resources and orphaned disks/IPs/snapshots.
- Use managed instance groups and autoscaling with sane min/max; schedule
  non-prod shutdown where practical.
- Spot VMs for fault-tolerant batch/stateless workloads; design for preemption.
- GKE: Autopilot, cluster autoscaler/node auto-provisioning, Spot node pools,
  bin packing/requests tuning, and cost allocation. Avoid idle node pools and
  overprovisioned requests.
- Cloud Run: set max instances and concurrency; min instances only when latency
  requires them; right-size CPU/memory; avoid idle always-on CPU.
- Cloud Run functions/Cloud Functions: memory and execution time drive cost;
  avoid chatty invocations and unnecessary retries.

## Storage and data

- Cloud Storage: choose class/location, enable Autoclass where appropriate, use
  lifecycle rules, clean old versions/noncurrent objects, and avoid retaining
  logs/backups forever.
- Persistent Disk/snapshots: delete orphaned volumes/snapshots; use snapshot
  schedules and retention; right-size IOPS/throughput tiers.
- BigQuery: partition/cluster, avoid `SELECT *`, use dry runs and
  `maximum_bytes_billed`, materialized views/BI Engine where they reduce scans.
- Choose on-demand vs capacity-based pricing (editions/reservations) from measured
  workload; monitor slot utilization and idle commitments.
- Control streaming inserts, frequent tiny loads, and long retention; use
  table/dataset expiration and archival.
- Dataflow/Dataproc: right-size workers, use autoscaling/Serverless, avoid idle
  clusters, and control shuffle/storage; batch where latency permits.
- Composer: environment size and worker autoscaling; remove unused environments
  and DAGs.

## Network and edge

- Egress is a major cost: keep traffic in-region, use Cloud CDN for cacheable
  content, and choose Interconnect/VPN based on volume and SLA.
- Cloud NAT: size ports and monitor; avoid idle NAT gateways/IPs and unnecessary
  cross-zone traffic.
- Load balancers: forwarding rules and data processing have cost; consolidate
  where sensible and remove unused LBs/IPs.
- Cross-region replication and multi-region storage improve resilience but add
  cost; tie to RTO/RPO, not habit.

## Logging, monitoring, and security

- Logging: set retention per bucket, use exclusion filters for noisy/duplicate
  logs, avoid debug logs in production, and route only what is needed to
  BigQuery/Pub/Sub.
- Monitoring: high-cardinality custom metrics and long retention cost money;
  keep SLO/security signals and drop low-value metrics.
- Security tooling (SCC, DLP, VPC-SC, CMEK/HSM) has cost/complexity; scope to
  data sensitivity and compliance requirements.

## Commitments and discounts

- Use committed use discounts (resource- or spend-based) only after baseline
  usage is stable and measured; avoid commitments for volatile or short-lived
  workloads.
- Sustained-use discounts apply automatically to eligible Compute Engine usage;
  understand interaction with commitments.
- Spot/preemptible capacity is cheap but interruptible; never use it for
  stateful or latency-critical workloads without a tested fallback.
- Review discount coverage/expiry and orphaned commitments quarterly.

## Governance and operations

- Set quotas/limits to prevent runaway autoscaling, log ingestion, or batch
  fan-out; alert on anomalies and new expensive SKUs.
- Include cost in design reviews and change approval; compare options with a
  unit-cost model and growth assumptions.
- Clean up ephemeral environments, expired projects, unused service accounts,
  old images/artifacts, and orphaned DNS/LB/IP resources.
- Review monthly with owners; track actions and realized savings; document
  tradeoffs and avoid cutting reliability/security silently.

## Failure modes

- Bill spike from a forgotten cluster, NAT/LB, log sink, or multi-region copy.
- Autoscaling with no max; retry storm; unbounded BigQuery scans.
- Committed use on soon-to-be-decommissioned workloads.
- Storage versioning/lifecycle retaining years of noncurrent objects.
- Cross-zone/region chatty services; egress through NAT instead of private paths.
- Cost allocation missing, so no team owns the spend.

## Anti-patterns

- Optimizing price while ignoring reliability/security/operational cost.
- Hardcoded price assumptions in design docs instead of current pricing.
- One shared project with no labels/showback.
- "Lift-and-shift" without rightsizing or commitment analysis.
- Keeping idle dev/test/prod replicas 24/7.
- Streaming/logging everything "for observability."
- Buying commitments before measuring baseline.

## Review checklist

- [ ] Billing export, budgets, alerts, labels, and owners in place.
- [ ] Unit economics and top cost drivers known.
- [ ] Compute/database/cache rightsized; autoscaling bounded.
- [ ] Spot/commitments used deliberately with fallback.
- [ ] Storage lifecycle/versioning/retention reviewed.
- [ ] BigQuery scans/slots/streaming controlled.
- [ ] Egress/NAT/LB/CDN/Interconnect costs reviewed.
- [ ] Log/metric retention and exclusions configured.
- [ ] Idle/orphaned resources cleaned; commitments reviewed.
- [ ] Cost tradeoffs documented in architecture decisions.
