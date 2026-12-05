# AWS Reliability and Operations

Reliability is a property of the whole system: architecture, dependencies,
deployment, detection, and people. Define the target before choosing the tooling.

## Targets and failure modes

- **SLI:** measurable user-facing indicator (availability, latency, error rate,
  freshness, durability).
- **SLO:** target over a window with an error budget; alert on burn rate, not
  every blip.
- **RTO:** maximum acceptable restore time. **RPO:** maximum acceptable data
  loss. Derive both from business impact, not infrastructure convenience.
- Identify single points of failure: one AZ, one NAT, one database writer, one
  region, one DNS provider, one deployment pipeline, one team.
- Define degraded behavior: read-only mode, cached responses, queue-and-retry,
  feature disablement, and user-facing messaging.

## DR strategies

| Strategy | Typical RTO/RPO | Tradeoff |
|---|---|---|
| backup and restore | hours+ | cheapest; restore time and validation dominate |
| pilot light | tens of minutes+ | data replicated; compute/dns activated on failover |
| warm standby | minutes | full stack at reduced capacity; cost and drift |
| active/active | seconds-minutes | highest cost; data conflicts and routing complexity |

- Backups must be restorable, not just successful. Test restore time and data
  integrity on a schedule.
- For multi-region, define write topology, conflict resolution, failback, and
  which region is authoritative.
- Route 53 failover needs health checks, realistic TTLs, and tested client
  behavior. DNS is not instantaneous.

## Multi-AZ and multi-region

- Stateless tiers across at least two AZs; no sticky sessions without a shared
  store.
- RDS/Aurora Multi-AZ for availability; read replicas for read scale, not HA.
- DynamoDB global tables and Aurora Global Database for multi-region data; know
  replication lag and conflict behavior.
- S3 is regional/durable across AZs; cross-region replication is for DR/latency/
  compliance, not baseline durability.
- ECR replication, AMI/snapshot copies, and IaC in each region are part of DR.
- Avoid active/active unless the business requires it and the data model
  supports it.

## Resilience patterns

- **Timeouts** on every network call; no unbounded waits.
- **Retries** with exponential backoff and jitter, bounded attempts, only for
  transient/idempotent operations.
- **Circuit breakers** to stop hammering a failing dependency.
- **Bulkheads** to isolate pools/tenants/workloads.
- **Queue-based load leveling** to absorb spikes and decouple producers.
- **Idempotency** for writes and message handlers.
- **Graceful degradation** with static/cached fallbacks and clear UX.
- **Backpressure** and bounded concurrency to protect downstream systems.

## Backup and restore

- AWS Backup plans by resource type/tag; vault lock for immutability where
  required; cross-region and cross-account copies.
- Database native PITR plus snapshot copies; S3 versioning/replication/Object
  Lock; EBS/AMI snapshots; EFS/FSx backups.
- Define retention by data class and compliance; test deletion/expiry.
- Monitor backup job failures, missed windows, and restore-test results.
- Document restore order: identity/network -> data -> compute -> DNS/traffic.

## Observability

- Metrics: RED (rate, errors, duration) for services; USE (utilization,
  saturation, errors) for resources; business KPIs.
- Logs: structured, correlated, retention set, no secrets/PII; centralize and
  control access.
- Traces: X-Ray/ADOT across API, queues, functions, and databases.
- Dashboards per workload and per dependency; synthetic canaries for key paths.
- Alarms must be actionable: owner, runbook, severity, and suppression during
  maintenance. Avoid alarm fatigue.
- CloudWatch composite alarms, anomaly detection, and Logs Insights for triage.

## Change and deployment

- Canary/blue-green/rolling with health checks, automatic rollback, and
  connection draining.
- Feature flags to decouple deploy from release; remove stale flags.
- Immutable artifacts, pinned versions, and reproducible builds.
- Change calendar/freeze windows for high-risk periods; emergency change path
  with review and follow-up.
- Database migrations: expand -> migrate -> contract; backward-compatible
  readers; rollback plan for data, not just code.

## Incidents and learning

- Runbooks for top failure modes: dependency outage, AZ impairment, database
  failover, certificate expiry, quota exhaustion, deploy regression.
- Game days and controlled failure injection (AWS FIS) validate assumptions.
- Blameless postmortems with timeline, impact, root cause, contributing factors,
  and owned corrective actions. Details: `incident`.
- Track action items to closure; add regression tests/alerts.

## Quotas and capacity

- Monitor Service Quotas and Trusted Advisor; request increases before launch.
- Alarm on approaching quotas (vCPU, NAT ports, Lambda concurrency, DB
  connections, TGW attachments, EIPs).
- Load test at expected peak plus headroom; validate autoscaling and dependency
  limits, not just average traffic.

## Anti-patterns

- "Multi-AZ" claimed without testing AZ evacuation.
- Retries without backoff/idempotency, causing retry storms.
- Alarms with no owner or runbook.
- Backups never restored; DR plan never exercised.
- One shared queue/database/pipeline for all tenants with no isolation.
- Deploying without rollback or feature flags.
- Ignoring quotas until launch day.

## Checklist

- [ ] SLIs/SLOs, RTO/RPO, and degraded behavior defined.
- [ ] Single points of failure identified and addressed/accepted.
- [ ] Multi-AZ and DR strategy tested.
- [ ] Timeouts, retries, circuit breakers, idempotency implemented.
- [ ] Backups, retention, cross-region/account copies, restore tests.
- [ ] Metrics/logs/traces/dashboards/alerts with owners.
- [ ] Deployment rollback and database migration plan.
- [ ] Runbooks, game days, postmortem actions tracked.
- [ ] Quotas/capacity monitored with headroom.
