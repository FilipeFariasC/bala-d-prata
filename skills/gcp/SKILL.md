---
name: gcp
description: "Design, review, and audit Google Cloud Platform (GCP) architectures, Infrastructure as Code (OpenTofu), GKE clusters, serverless workloads, and data pipelines using the Google Cloud Architecture Framework, Zero Trust security standards, and FinOps best practices. Trigger when designing GCP topologies, reviewing Terraform modules, planning migrations, or troubleshooting IAM, VPC networking, and scalability bottlenecks."
---

# Google Cloud Platform (GCP)

Senior guidance for designing, reviewing, and auditing GCP architectures, GKE
clusters, serverless workloads, data pipelines, and OpenTofu. This skill
complements repository rules; it does not replace them. Apply
`core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

Google publishes the **Google Cloud Architecture Framework**, also known as the
**Google Cloud Well-Architected Framework**; both names refer to the same
guidance. Verify pillar/perspective wording, limits, quotas, pricing, and
preview/GA status in current Google Cloud documentation; this skill avoids
hardcoded prices and quotas.

## Operating contract

1. **Model the resource hierarchy first.** Organization, folders, projects, billing, IAM, labels, and org policies define blast radius before resources are designed.
2. **Design to the Architecture Framework pillars.** Operational excellence, security/privacy/compliance, reliability, cost, performance, and sustainability are explicit review criteria.
3. **Zero Trust by default.** Strong identity, least privilege, deny by default, private connectivity, authenticated service-to-service calls, and no trust from network location.
4. **Use managed services where they fit.** Prefer Cloud Run, GKE Autopilot, Cloud SQL, Pub/Sub, and BigQuery when constraints match; do not self-manage for familiarity.
5. **Design for failure.** Assume zonal, regional, dependency, quota, and deployment failures; define multi-zone/region topology, backups, RTO/RPO, degradation, and tested recovery.
6. **Decouple with backpressure.** Pub/Sub, Cloud Tasks, Eventarc, and Workflows need idempotency, retries, dead-letter handling, concurrency limits, and bounded queues.
7. **Cost is a requirement.** Estimate unit economics, set budgets/alerts, label resources, choose commitments/Spot deliberately, and plan lifecycle cleanup.
8. **OpenTofu/Terraform is the source of truth.** No console drift; pin providers/modules, secure state, review plans, and use short-lived CI identity.
9. **Observability by default.** Metrics, structured logs, traces, audit logs, SLOs, dashboards, and actionable alerts ship with the workload.
10. **Review is read-only by default.** Implementation requires explicit scope, least privilege, local/staging validation, and rollback; never mutate production during an audit.

## Workflow

1. **Inventory.** Hierarchy, billing, IAM, org policies, network, workloads, data, IaC, CI/CD, observability, and cost via `scripts/detect-gcp-stack.sh`.
2. **Classify.** New design, change, security/reliability/cost review, migration, or incident; identify data classification and compliance.
3. **Model.** Trust boundaries, identities, network/data flows, environments, ownership, and failure domains.
4. **Select.** Match workload characteristics to compute, storage, database, messaging, and analytics; record tradeoffs and lock-in.
5. **Design controls.** IAM, org policies, VPC-SC, segmentation, encryption, keys, secrets, audit, quotas, resilience, and FinOps guardrails.
6. **Validate.** OpenTofu plan, policy checks, load/failure tests, restore tests, cost estimate, and staging verification; local emulation is limited.
7. **Document.** Diagram, ADRs, resource/IAM matrix, runbooks, SLOs, cost model, cutover/rollback, and review evidence.

## Well-Architected pillars and perspectives

| Pillar | Focus | Key questions |
|---|---|---|
| Operational excellence | delivery, operations, observability, incident response | Automated, observable, reversible, owned? |
| Security, privacy, compliance | identity, network, data, keys, audit, residency | Who can access what, from where, evidenced how? |
| Reliability | SLOs, redundancy, quotas, backup, DR | What fails, how detected, how recovered? |
| Cost optimization | visibility, rightsizing, commitments, lifecycle | What is the unit cost and what drives it? |
| Performance optimization | service fit, data layout, caching, scaling | Where is the bottleneck under realistic load? |
| Sustainability | utilization, region choice, lifecycle, managed services | Can demand be met with less energy and waste? |

Evaluate each pillar through lifecycle **perspectives** (design/plan,
build/deploy, operate/monitor) plus cross-cutting identity, data, resilience,
cost, and sustainability. Document intentional pillar tradeoffs.

## Resource hierarchy and landing zone

- **Hierarchy:** organization -> folders -> projects -> resources; folders for environment/business/policy boundaries, projects for blast radius and quotas.
- **Billing/ownership:** link billing deliberately, export billing to BigQuery, set budgets, and label owner, environment, application, cost center, and classification.
- **IAM inheritance:** allow and deny policies inherit downward; groups for humans, dedicated service accounts for workloads, never basic roles.
- **Org policies:** guard service account keys, public storage, external IPs, resource locations, CMEK, Shielded VMs, and default-network creation.
- **Landing zone:** centralized logging, Shared VPC, DNS, hybrid connectivity, key management, SCC, CI/CD identity, and a project factory.
- **Environments/quotas:** separate prod/non-prod projects, never share production data or secrets, enable APIs declaratively, and monitor quota usage.
- Details: `references/well-architected.md`, `references/iam-security.md`.

## Architecture blueprint

- **Edge:** global external Application Load Balancer, Cloud Armor, Cloud CDN, managed certificates, Cloud DNS; TLS terminates at controlled edges.
- **Application:** Cloud Run, GKE, or managed instance groups; stateless, health-checked, autoscaled, graceful shutdown, idempotent handlers.
- **Data:** Cloud SQL/AlloyDB/Spanner/Firestore/Bigtable by access pattern; Memorystore for caching; Cloud Storage for objects and data lakes.
- **Async:** Pub/Sub for events, Cloud Tasks for deferred work, Eventarc for Google Cloud events, Workflows for orchestration, Scheduler for cron.
- **Analytics:** Pub/Sub/Dataflow ingestion, Cloud Storage lake, BigQuery warehouse, Dataform/dbt transforms, Dataplex governance, BI serving.
- **Security/ops:** IAM, VPC-SC, CMEK/Cloud KMS, Secret Manager, IAP, SCC; Monitoring/Logging/Trace, SLOs, budgets, backup/restore, runbooks.
- Patterns: `references/architecture-patterns.md`.

## Service selection

| Need | Prefer | Notes |
|---|---|---|
| VMs / lift-and-shift | Compute Engine MIG | OS/licensing control; patch and scale yourself |
| Kubernetes | GKE Autopilot or Standard | Autopilot reduces ops; Standard gives node control |
| Container HTTP/API | Cloud Run | Scale to zero, concurrency, revisions, IAM |
| Event functions | Cloud Run functions / Cloud Functions | Prefer 2nd gen; idempotent, short-lived |
| Relational OLTP | Cloud SQL, AlloyDB | Cloud SQL standard engines; AlloyDB high-performance PostgreSQL |
| Global relational | Spanner | Strong consistency at scale; design keys to avoid hotspots |
| Document/mobile | Firestore | Real-time/offline SDKs; model queries and indexes early |
| Wide-column | Bigtable | Row-key design is critical; not an ad hoc warehouse |
| Cache/session | Memorystore | Redis/Valkey or Memcached; private access, eviction policy |
| Objects/data lake | Cloud Storage | Classes, lifecycle, UBLA, PAP, CMEK, versioning |
| Analytics warehouse | BigQuery | Partition/cluster, slots/editions, governance; not OLTP |
| Stream/batch | Dataflow, Dataproc | Beam portability vs Spark ecosystem and skills |
| Orchestration | Composer, Workflows, Dataform/dbt | Airflow DAGs vs API steps vs SQL transforms |
| Messaging | Pub/Sub | At-least-once default; ordering, DLQ, exactly-once options |
| Deferred/retry work | Cloud Tasks | Per-queue rate/concurrency/retry; HTTP targets |
| Event routing | Eventarc | Audit Log/Storage/Pub/Sub sources; retries and DLQ |

Details and anti-patterns: `references/service-selection.md`.

## GKE

- Choose **Autopilot** unless node-level control, privileged agents, or custom node configuration is required; Standard clusters need explicit node hardening.
- Prefer **regional, private, VPC-native** clusters with Dataplane V2, release channels, maintenance windows/exclusions, and restricted control-plane access.
- Use **Workload Identity Federation for GKE** (formerly Workload Identity): annotate the KSA with the IAM service account and grant `roles/iam.workloadIdentityUser` to `PROJECT.svc.id.goog[NS/KSA]`.
- Enforce Pod Security Admission, NetworkPolicy, Binary Authorization, image digests, Artifact Registry, requests/limits, PDBs, and least-privilege RBAC.
- Scale with HPA/VPA, cluster autoscaler or node auto-provisioning, Spot pools, priority classes, and capacity buffers; watch pod/service IP exhaustion.
- Plan upgrades, Backup for GKE, multi-tenant isolation, cost allocation, and fleet/Config Sync/Policy Controller where justified; details: `references/gke.md`, hardening: `kubernetes` skill.

## Serverless

- **Cloud Run:** stateless containers, concurrency-aware code, timeouts, graceful SIGTERM, min/max instances, IAM invoker, ingress controls, Direct VPC egress, Secret Manager; no post-response work.
- **Cloud Run functions / Cloud Functions:** prefer 2nd gen where supported; design for at-least-once events, idempotency, retries, and timeout limits.
- **Eventarc:** narrow filters, retries, dead-letter handling, authenticated push targets; not a database or durable work queue.
- **Cloud Tasks / Workflows / Scheduler:** queue limits and retries for deferred HTTP work; explicit steps/errors for orchestration; timezone-aware cron.
- Details: `references/serverless.md`.

## Data pipelines

- Define delivery semantics first: at-least-once, exactly-once where supported, ordering, deduplication, replay/backfill, and late data.
- Pub/Sub: subscriptions, ack deadlines, retry policy, dead-letter topics, ordering keys, retention, flow control, and push authentication.
- Dataflow: Beam streaming/batch, autoscaling, Streaming Engine, hot-key mitigation, watermarks/windows, and idempotent sinks.
- Dataproc: ephemeral or Serverless Spark; pin images, secure buckets, use connectors, avoid pet clusters. Composer: idempotent DAGs, retries, pools, deferrable operators, secrets; no heavy compute in the scheduler.
- BigQuery: partition/cluster, control scanned bytes, choose reservations or on-demand deliberately, govern with IAM, row/column policies, CMEK, VPC-SC.
- Dataform/dbt: versioned SQL, tests/assertions, environments, CI, incremental models, lineage; Dataplex for catalog, lineage, quality, and zones.
- Details: `references/data-pipelines.md`; database semantics: `dba` skill.

## Storage and databases

- **Cloud Storage:** UBLA, public access prevention, versioning/lifecycle, retention/object lock, CMEK, signed URLs, and no long-lived HMAC keys.
- **Cloud SQL:** private IP, HA, backups/PITR, maintenance windows, SSL, IAM database auth, connection pooling, and deliberately sized read replicas.
- **AlloyDB:** PostgreSQL compatibility, read pools, columnar acceleration, backups/PITR, private IP, CMEK; validate extension/feature support.
- **Spanner/Firestore/Bigtable:** design keys/indexes/row keys to avoid hotspots; use change streams, PITR, TTL, replication, and multi-region only when needed.
- **Memorystore:** private access, auth, persistence/replication, eviction, and invalidation; cache is never the system of record.
- Details: `references/storage-databases.md`; schema review: `dba` skill.

## Networking

- **Global VPC:** VPC global, subnets regional, routes/firewall policies global; plan CIDRs with room for pods, services, PSC, and growth.
- **Shared VPC:** host owns network/subnets; service projects attach; subnet-scoped `roles/compute.networkUser`; centralize firewall and DNS.
- **Firewalls:** VPC rules and hierarchical policies; default deny, service account/tag targeting, logging, and stale-rule review.
- **Private access:** Private Google Access, Private Service Connect, private Cloud SQL, Direct VPC egress for serverless; avoid public data paths.
- **Egress/hybrid:** Cloud NAT with logging and port planning; HA VPN with redundant tunnels or Dedicated/Partner Interconnect; BGP failover, MTU/MSS, dual paths tested. VPC peering is non-transitive.
- **Ingress:** global external Application LB + Cloud CDN + Cloud Armor + Cloud DNS; health checks, TLS, WAF, rate limits, and DDoS controls.
- Details: `references/networking.md`; see `network`, `cloud-security`, `zero-trust-access`.

## IAM and security

- Groups for humans, dedicated service accounts per workload, short-lived credentials; disable service account key creation via org policy.
- Prefer predefined roles and IAM conditions; use deny policies for hard guardrails; review inherited access and basic roles.
- Workload Identity Federation for external CI/workloads and Workload Identity Federation for GKE for pods; no exported JSON keys.
- Org policies for public access, external IPs, locations, CMEK, and keys; document every exception with owner and expiry.
- VPC Service Controls perimeters (dry-run first) for sensitive data APIs; they complement, not replace, IAM.
- IAP + context-aware access for internal apps; Cloud KMS/Cloud HSM/EKM for keys; Secret Manager for secrets; SCC for findings and threat detection.
- Enable Admin Activity, selective Data Access, System Event, and Policy Denied audit logs; aggregate to a protected bucket and alert on high-signal events.
- Details: `references/iam-security.md`; see `cloud-security`, `devsecops`, `identity-auth-architect`, and the repository `privacy` agent.

## OpenTofu/Terraform

- Pin `google` and `google-beta`; use `google-beta` only when a feature requires it; commit the lock file and use `required_version`.
- ADC locally; Workload Identity Federation/impersonation in CI; no service account JSON keys in repos, variables, or state.
- GCS backend with a dedicated bucket per environment/blast radius, versioning, UBLA, retention, least-privilege IAM, and state locking.
- Prefer additive `*_iam_member` over authoritative `*_iam_binding`/`*_policy`; model org policies, projects, APIs, service accounts, and networks as code.
- Small composable modules; validate inputs; `for_each`, `moved`, `import`; protect stateful resources with lifecycle controls.
- Review plan destroys/replacements, IAM/network exposure, encryption, logging, quotas, and cost; run format, validate, lint, security, and policy checks; detect drift.
- Details: `references/terraform-opentofu.md`; see `infrastructure-as-code` and `ci-cd-security`.

## Reliability and operations

- Define SLIs/SLOs and error budgets per user journey; alert on burn rate, not every symptom; monitor dependencies and quotas.
- Multi-zone by default; multi-region only with a tested data strategy, traffic management, and failover runbook.
- Back up data and configuration; test restore and regional failover; record RTO/RPO and ownership.
- Progressive delivery (canary/blue-green), automated rollback, feature flags, and migrations that keep old and new code compatible.
- Instrument metrics, structured logs, traces, and profiles; redact secrets/PII; control log volume and retention.
- Details: `references/reliability-operations.md`; see `incident` and `documentation` for RCA and runbooks.

## Cost and FinOps

- Export billing to BigQuery; label owner, environment, application, cost center, and classification; set budgets and alerts.
- Choose commitments, sustained-use discounts, and Spot deliberately; do not commit before usage is understood.
- Rightsize compute/databases/caches; autoscale and scale to zero where latency permits; clean up idle IPs, disks, snapshots, clusters, and logs.
- Control storage classes/retention and BigQuery bytes scanned, slots, streaming, and materialization; review egress, NAT, LB, and Interconnect.
- Details: `references/cost-optimization.md`; apply `project-discipline` FinOps.

## Migration

- Use the Google Cloud Adoption Framework to align people, process, governance, platform, security, and operations; assess before choosing a pattern.
- Apply the 6 Rs: rehost, replatform, refactor/re-architect, repurchase, retain, retire; record rationale and exit plan per workload.
- Discover with Migration Center; migrate VMs with Migrate to Virtual Machines, containers with Migrate to Containers, databases with Database Migration Service/Datastream, files/objects with Storage Transfer Service.
- Landing zone first; pilot a representative workload; plan waves, dependencies, licensing, network, identity, residency, and skills.
- Rehearse cutover, define rollback criteria, reconcile data, validate performance/security/cost, then decommission with evidence.
- Details: `references/migration.md`.

## Troubleshooting

- Triage read-only: scope, start time, recent changes, blast radius, and whether the failure is identity, quota, network, dependency, data, or deployment.
- Check org policy/VPC-SC denials, disabled APIs, billing, quotas, IAM propagation, and Workload Identity before changing anything.
- Use Logging/Monitoring/Trace, audit logs, `gcloud` describe/list, and `kubectl get/describe/logs`; preserve evidence and redact sensitive values.
- Fix root causes; never disable security controls, widen IAM, or open firewall rules to "make it work."
- Details: `references/troubleshooting.md`; process: `incident` skill.

## Diagrams

- Version diagrams beside architecture decisions; label projects, regions/zones, trust boundaries, data classification, protocols, and flows.
- Use Mermaid for resource hierarchy, network topology, GKE platform, data pipeline, and CI/CD identity flow. See `references/diagrams.md`.

## Anti-patterns

- Default VPC, `0.0.0.0/0` admin ingress, public buckets/databases, and broad `roles/owner`/`roles/editor` grants.
- Service account JSON keys in repos/CI, shared service accounts, and no key rotation or Workload Identity.
- Projects without org policies, budgets, labels, centralized logs, or owners.
- One giant/local Terraform state, unpinned providers, console drift, and `-auto-approve` in production.
- GKE with public control plane, no private nodes, no network policy, no Binary Authorization, and no maintenance windows.
- Pub/Sub without dead-letter/retry policy; BigQuery tables without partitioning; Dataflow without hot-key/backlog planning.
- Cloud Run with unbounded concurrency, no max instances, or post-response work.
- Multi-region without data replication/failover testing; backups never restored.
- No SLOs, alert fatigue, unbounded log retention, and cost reviewed only after the invoice.
- Treating VPC-SC, IAP, or a private network as a substitute for authentication and authorization.

## Audit checklist summary

- [ ] Hierarchy, billing, ownership, labels, and org policies defined.
- [ ] IAM least privilege; no basic roles, shared accounts, or service account keys.
- [ ] Network private by default; firewall/policies, NAT, PSC, DNS, LB reviewed.
- [ ] Data encrypted, backed up, retention defined, public access blocked.
- [ ] GKE/serverless hardened; identity, ingress, scaling, upgrades defined.
- [ ] Pipelines have delivery semantics, retries, DLQ, idempotency, lineage.
- [ ] IaC pinned, state secured, plan reviewed, policy checks passing.
- [ ] SLOs, observability, DR/restore, quotas, incident runbooks exist.
- [ ] Cost model, budgets, labels, commitments, and cleanup are owned.
- Full checklist: `references/audit-checklist.md`.

## Review output format

```markdown
## Scope and evidence
- Org/folders/projects, environments, data classification:
- Sources inspected (IaC, diagrams, logs, billing, policies):
- Checks not run / limitations:

## Findings
- [severity] pillar/area - evidence - impact - recommendation

## Residual risk and next steps
- Owner, due date, validation, rollback:
```

Severity: `critical`, `high`, `medium`, `low`, `info`. State explicitly whether
files or cloud state were modified; default is **no changes**.

## Local-first exception

GCP emulators cover only parts of the platform (for example, some Pub/Sub,
Datastore, Storage, and Spanner surfaces). They do not validate IAM, org policy,
VPC Service Controls, networking, quotas, GKE behavior, or managed database
semantics. Real `plan`/staging validation requires a sandbox project and
credentials, so it is outside the default local/offline test suite; document the
limitation instead of claiming local parity. Keep unit tests hermetic and mock
only at GCP client boundaries.

## References

- `references/well-architected.md` - pillars, perspectives, and review questions.
- `references/architecture-patterns.md` - landing zone, web, event, data, multi-tenant, hybrid.
- `references/service-selection.md` - compute, database, messaging, analytics fit.
- `references/iam-security.md` - IAM, org policies, WIF, VPC-SC, IAP, KMS, audit.
- `references/networking.md` - global VPC, Shared VPC, firewalls, NAT, hybrid, PSC, LB.
- `references/gke.md` - Autopilot/Standard, Workload Identity, hardening, scaling.
- `references/serverless.md` - Cloud Run, functions, Eventarc, Tasks, Workflows.
- `references/data-pipelines.md` - Pub/Sub, Dataflow, Dataproc, Composer, BigQuery.
- `references/storage-databases.md` - GCS, Cloud SQL, AlloyDB, Spanner, Firestore, Bigtable.
- `references/terraform-opentofu.md` - Google providers, state, IAM, modules, CI.
- `references/reliability-operations.md` - SLOs, DR, progressive delivery, observability.
- `references/cost-optimization.md` - FinOps visibility, commitments, rightsizing, storage.
- `references/migration.md` - CAF, 6 Rs, Migration Center, DMS, cutover/rollback.
- `references/troubleshooting.md` - read-only diagnosis for IAM, network, GKE, data, IaC.
- `references/diagrams.md` - Mermaid hierarchy, topology, GKE, data, CI/CD.
- `references/audit-checklist.md` - full audit checklist and report template.
- `scripts/detect-gcp-stack.sh` - read-only GCP stack and risk-signal detector.
