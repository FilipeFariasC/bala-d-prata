# GCP Reliability and Operations

Reliability is an architecture property: SLOs, failure domains, capacity,
recovery, and operational ownership must be designed before production. Verify
current limits, SLA terms, and regional support; do not assume a managed service
makes an application highly available.

## SLOs and error budgets

- Define SLIs from user journeys (availability, latency, correctness, freshness)
  with measurable events and a clear measurement point.
- Set SLO targets below 100% and derive error budgets; use multi-window burn-rate
  alerts to catch both fast and slow degradation.
- Alert on symptoms users feel and on error-budget burn; keep cause-based alerts
  for capacity/security signals. Avoid alerting on every CPU spike.
- Review SLOs after incidents and architecture changes; publish ownership and
  escalation.

## Failure domains and DR

| Pattern | RTO/RPO | Notes |
|---|---|---|
| Backup/restore | hours+ | lowest cost; tested restores are mandatory |
| Pilot light | minutes-hours | core data/services pre-provisioned; scale on failover |
| Warm standby | minutes | scaled-down replica; DNS/traffic switch |
| Active-active | seconds-minutes | data conflict/consistency and traffic management complexity |

- Multi-zone by default for production; regional services, zonal placement
  spread, and health-checked load balancing.
- Multi-region only with replicated data, global traffic management, conflict
  handling, and a tested failover/failback runbook.
- Define RTO/RPO per data store and dependency; test restore into an isolated
  project and validate application behavior, not just DB startup.
- Use Cloud Storage dual/multi-region, Cloud SQL HA/replicas, Spanner multi-region,
  BigQuery dataset location, and managed backup/DR where the requirement fits.
- Document data-loss boundaries during failover and reconciliation.

## Capacity and quotas

- Inventory project/region quotas for compute, IPs, GPUs, BigQuery slots, Pub/Sub,
  GKE, Cloud SQL connections, and APIs; request increases before scale events.
- Load test representative traffic and dependency limits; measure p95/p99 and
  saturation, not averages alone.
- Autoscale with min/max bounds and downstream protection; pre-warm where cold
  starts or scale-out latency violate SLOs.
- Plan for zonal failover capacity: surviving zones must absorb the load.

## Observability

- **Cloud Monitoring:** metrics, dashboards, uptime checks, alert policies, SLO
  monitoring, notification channels.
- **Cloud Logging:** structured logs, log-based metrics/alerts, sinks, retention,
  exclusions, and access control.
- **Cloud Trace / Profiler / Error Reporting:** distributed traces, CPU/heap
  profiles, and exception aggregation.
- **Managed Service for Prometheus / Ops Agent / OpenTelemetry:** use consistent
  instrumentation across GKE/VMs and existing Prometheus estates.
- Log correlation IDs, deployment version, tenant, and dependency latency; redact
  secrets/PII and control high-cardinality labels and log volume.
- Dashboards should answer: is the user impacted, where, since when, and what
  changed?

## Delivery and change management

- CI/CD with reviewed plans/manifests, immutable artifacts, provenance, and
  environment approvals.
- Progressive delivery: canary/blue-green with automatic rollback on SLO/health
  failure; Cloud Deploy supports supported targets and approvals.
- Feature flags decouple deploy from release; clean up stale flags.
- Database changes: expand/contract, backward-compatible reads/writes, batched
  backfills, and rollback criteria. See `dba`.
- Freeze/change windows for high-risk work; record what changed and how to revert.

## Operations

- On-call with clear severity, escalation, communication, and handoff; runbooks
  for known failure modes and dependencies.
- Incident response: stabilize, preserve evidence, communicate, fix root cause,
  and track corrective actions. Use `incident`.
- Patch OS/runtimes/dependencies; rotate certificates, keys, and secrets; track
  expiry. Automate where possible.
- Review quotas, costs, backups, access, and alerts regularly; remove stale
  resources and dashboards.
- Game days/chaos experiments with scope, safety controls, and rollback; test
  zone loss, dependency failure, quota exhaustion, and restore.

## Failure modes

- Zone/region outage; surviving capacity insufficient or data not replicated.
- Quota exhaustion during scale-out; API throttling; IP/connection exhaustion.
- Bad deployment with no canary/rollback; config drift; expired certificate/key.
- Backup job "success" but restore fails; untested failover.
- Alert fatigue hides the real signal; dashboards lack user-facing SLIs.
- Dependency retry storm/cascading failure; queue backlog and DLQ growth.
- Logging/monitoring agent outage or cost-driven retention loss.

## Anti-patterns

- 100% SLO or no SLO; alerting on causes instead of symptoms.
- Multi-region claimed without data replication/failover testing.
- Autoscaling with no max or no downstream protection.
- Backups configured but never restored; DR plan never exercised.
- `latest` deployments, no canary, manual console changes.
- Logging secrets/PII or unbounded debug logs in production.
- Treating quotas as an afterthought; no capacity model.
- Incident follow-up without owners/due dates.

## Review checklist

- [ ] SLIs/SLOs/error budgets defined per user journey and alerted.
- [ ] Multi-zone topology; multi-region justified and tested.
- [ ] RTO/RPO, backups, PITR, restore, and failover evidence exist.
- [ ] Quotas/capacity model covers growth and zone failover.
- [ ] Metrics/logs/traces/profiles cover apps, dependencies, and infrastructure.
- [ ] Progressive delivery and rollback are automated/tested.
- [ ] On-call, runbooks, incident process, and postmortems are current.
- [ ] Patching, certificate/key/secret rotation tracked.
- [ ] Cost, retention, and alert quality reviewed regularly.
