# Google Cloud Well-Architected Framework

Google publishes the **Google Cloud Architecture Framework**, also known as the
**Google Cloud Well-Architected Framework**. Both names refer to the same
guidance: six pillars, evaluated through lifecycle perspectives, with tradeoffs
made explicit. Use it to structure design and review; it is not a compliance
certificate or a substitute for current product documentation.

## Pillars and perspectives

| Pillar | Core outcome | Typical evidence |
|---|---|---|
| Operational excellence | repeatable delivery and operations | IaC, CI/CD, SLOs, runbooks, postmortems |
| Security, privacy, compliance | least-privilege, protected data, auditable access | IAM matrix, org policies, audit logs, DPIA |
| Reliability | meets SLOs and recovers from failure | SLO/error budget, DR tests, restore evidence |
| Cost optimization | delivers value at the right unit cost | budgets, labels, rightsizing, commitments |
| Performance optimization | meets latency/throughput efficiently | load tests, profiles, capacity model |
| Sustainability | reduces energy and waste per unit of work | utilization, region choice, lifecycle policy |

**Perspectives** are the stages used to apply each pillar: design/plan,
build/deploy, and operate/monitor. Also evaluate cross-cutting concerns:
identity, data classification, resilience, cost, and sustainability.

## Operational excellence

- **Design/plan:** define environments, ownership, service catalog, SLO drafts,
  dependency map, change management, and IaC boundaries.
- **Build/deploy:** CI/CD with reviewed plans, policy checks, artifact
  provenance, progressive rollout, configuration separation, and rollback.
- **Operate/monitor:** dashboards, alerts tied to SLOs, on-call, incident
  response, capacity/quota review, postmortems, and action tracking.
- **Evidence:** OpenTofu/Terraform repositories, pipeline logs, change records,
  SLO reports, incident timelines, and completed corrective actions.
- **Questions:** Can a new engineer deploy safely? Is every alert actionable?
  Are runbooks current and tested? Who owns each service?

## Security, privacy, and compliance

- **Identity:** groups for humans, workload identity for services, MFA/SSO,
  least privilege, deny policies, and periodic access review.
- **Network:** private by default, explicit ingress, controlled egress, VPC-SC
  for sensitive APIs, and no trust based on network location.
- **Data:** classify, minimize, encrypt in transit/at rest, manage keys (CMEK),
  define retention/deletion, and protect backups.
- **Privacy:** purpose limitation, lawful basis, data-subject rights, processor
  and transfer review; use `devsecops` privacy guidance and independent privacy
  review for personal/special-category data.
- **Compliance:** map controls to the applicable regime; use Assured Workloads,
  Access Transparency/Approval, and residency controls where required (verify
  eligibility and regional coverage).
- **Evidence:** IAM policy exports, org policy set, VPC-SC dry-run results,
  audit log sinks, key rotation records, DPIA, and exception register.
- **Questions:** Who can read the data? What is public? What is logged? What
  happens on offboarding or key revocation?

## Reliability

- **SLOs:** define SLIs from the user journey, set targets and error budgets,
  and alert on burn rate rather than raw symptoms.
- **Failure domains:** multi-zone by default; multi-region only with replicated
  data, global traffic management, and a tested failover runbook.
- **Data protection:** backups, PITR where supported, cross-region copies,
  restore tests, and documented RTO/RPO.
- **Dependencies:** timeouts, retries with jitter, circuit breakers, bulkheads,
  idempotency, and graceful degradation.
- **Capacity:** quotas, autoscaling limits, pre-warming, load tests, and
  dependency capacity; quotas are a common outage cause.
- **Questions:** What is the blast radius of a zone loss? Has restore been
  tested? What breaks first at 10x traffic? Who declares an incident?

## Cost optimization

- **Visibility:** billing export to BigQuery, labels, cost categories, budgets,
  anomaly alerts, showback/chargeback, and unit economics.
- **Optimization:** rightsizing, autoscaling, Spot/preemptible where safe,
  commitments after usage stabilizes, storage lifecycle, and log exclusion.
- **Operation:** monthly review, owner accountability, cleanup of idle/orphaned
  resources, and cost review in architecture decisions.
- **Questions:** What is the cost per request/tenant/GB? Which resource grew
  fastest? Are committed resources actually used? Who approves retention?

## Performance optimization

- **Design:** choose services by access pattern, latency, consistency, and
  scaling model; define throughput and p95/p99 targets.
- **Build:** load test representative traffic, profile hot paths, size
  connections/pools, and cache with invalidation.
- **Operate:** monitor saturation, queue depth, latency, errors, and throttling;
  re-test after topology or data-volume changes.
- **Questions:** Where is the bottleneck? Is it CPU, I/O, network, lock, quota,
  or a downstream dependency? Does the design degrade or fail under overload?

## Sustainability

- Use Google Cloud's published carbon footprint and region carbon information to
  inform region and service choices; verify current data and methodology.
- Improve utilization (rightsizing, autoscaling, consolidation), avoid idle
  capacity, choose lifecycle policies, and prefer managed services where they
  reduce waste.
- Measure per unit of work, not just absolute spend; document tradeoffs between
  latency, resilience, cost, and emissions.

## Review method

1. Confirm scope, environments, data classification, and evidence sources.
2. Score each pillar qualitatively: strong, adequate, at risk, unknown.
3. Identify cross-pillar conflicts (for example, cost vs multi-region reliability).
4. Separate facts from assumptions; mark unverified claims.
5. Prioritize findings by security/data-loss risk, blast radius, and user impact.
6. Record owner, action, validation, and rollback for every recommendation.

## Evidence to request

- Org/folder/project inventory and IAM policy exports.
- Network diagrams, firewall policy, routes, DNS, and connectivity tests.
- IaC repositories, plans, state backend configuration, and policy results.
- SLO definitions, dashboards, alert policies, and incident history.
- Billing export, budgets, labels, and rightsizing recommendations.
- Backup/restore, DR test, and failover records.

## Anti-patterns

- Treating the framework as a one-time checklist or audit badge.
- Optimizing one pillar while silently degrading security or reliability.
- Multi-region claims without replicated data or tested failover.
- Cost reviews based only on the invoice, without unit economics.
- SLOs copied from a template without user-journey mapping.
- Sustainability claims without measurement or region/data evidence.
- "Unknown" evidence reported as "compliant."

## Review checklist

- [ ] All six pillars assessed with evidence, not opinions.
- [ ] Perspectives (design, build, operate) covered for each pillar.
- [ ] Tradeoffs and accepted risks documented with owners.
- [ ] Security/privacy findings prioritized by data sensitivity.
- [ ] Reliability claims backed by tests and restore evidence.
- [ ] Cost model includes unit economics and growth drivers.
- [ ] Performance targets validated under representative load.
- [ ] Sustainability considered where region/utilization matters.
- [ ] Unknowns and checks not run are explicit.
