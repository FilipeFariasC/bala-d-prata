# GCP Migration

Migration is a business change with technical delivery: assess, plan, move in
waves, validate, and decommission. Use the Google Cloud Adoption Framework for
organizational readiness and the 6 Rs for workload disposition; verify current
tool support and source/target versions in documentation.

## Adoption framework and readiness

- The Google Cloud Adoption Framework provides phased guidance (commonly assess,
  plan, deploy, operate) across capability themes such as leadership, operating
  model, governance, platform, security, and learning culture; confirm the current
  structure in Google's documentation.
- Assess skills, operating model, security/compliance, FinOps, and platform
  readiness before migrating workloads; a landing zone precedes mass migration.
- Define success metrics: cost, agility, reliability, security posture, and user
  outcomes, not only "servers moved."

## Workload disposition (6 Rs)

| Pattern | Meaning | GCP example |
|---|---|---|
| Rehost | move as-is | Migrate to Virtual Machines -> Compute Engine |
| Replatform | minor changes to use managed services | VM -> GKE/Cloud Run; DB -> Cloud SQL |
| Refactor/re-architect | redesign for cloud-native | event-driven Cloud Run + Pub/Sub + BigQuery |
| Repurchase | replace with SaaS | move to a SaaS product and retire custom code |
| Retain | keep for now | hybrid/on-prem due to latency, licensing, compliance |
| Retire | decommission | remove unused apps/data after retention review |

Record rationale, dependencies, risk, cost, and exit path per workload. Do not
rehost everything by default; do not refactor everything either.

## Discovery and assessment

- **Migration Center** for discovery, asset inventory, dependency mapping,
  assessments, fit/gap, and TCO planning; validate imported data and assumptions.
- Inventory applications, servers, databases, storage, network flows, identities,
  licenses, integrations, batch jobs, and data classification.
- Measure utilization and peak demand; identify affinity/anti-affinity, latency
  sensitivity, and hard dependencies.
- Assess licensing (Windows/SQL Server/Oracle), support, end-of-life, and
  vendor constraints before choosing a target.
- Model network (CIDRs, firewall, DNS, latency, Interconnect/VPN), identity
  federation, data residency, and compliance.
- Define wave plan by business capability and dependency, with a representative
  pilot first.

## Compute and container migration

- **Migrate to Virtual Machines** for supported VM sources; install/migrate the
  agent, validate drivers/boot, test in a staging project, then cut over.
- **Migrate to Containers** for VM workloads moving to GKE/Cloud Run; assess
  state, filesystem, networking, and startup assumptions; containerization is a
  replatform, not a free rehost.
- Rehost to Compute Engine with MIGs and managed instance templates; harden the
  image, patch, logging, IAM, and backup before production.
- Replatform to GKE/Cloud Run when stateless, scalable, and compatible; define
  image pipeline, config/secrets, health checks, and rollout.

## Data migration

| Source/target | Tool | Notes |
|---|---|---|
| MySQL/PostgreSQL/SQL Server -> Cloud SQL/AlloyDB | Database Migration Service | homogeneous/heterogeneous paths; continuous replication; validate |
| Supported DBs -> BigQuery/Cloud Storage | Datastream | CDC; schema/ordering/latency constraints |
| Object/file/cloud stores | Storage Transfer Service | checksums, permissions, incremental transfers |
| Large offline datasets | Transfer Appliance | shipping/security/chain-of-custody planning |
| SaaS/Google sources -> BigQuery | BigQuery Data Transfer Service | connector-specific schedules and limits |

- Validate row counts, checksums, sequences, schemas, indexes, users/permissions,
  and application smoke tests; test rollback and reverse replication where
  needed.
- Plan cutover: freeze writes, final delta sync, DNS/traffic switch, validation,
  and rollback window. Reconcile data after cutover.
- Keep source read-only/available until acceptance; decommission after retention
  and legal review.

## Landing zone and security

- Projects/folders, billing, IAM, org policies, Shared VPC, DNS, logging, key
  management, SCC, and CI/CD identity before workload migration.
- Federate identities; avoid recreating long-lived keys; map groups/roles.
- Apply VPC-SC/CMEK/residency controls to migrated sensitive data; complete
  privacy review for personal/special-category data.
- Rebuild firewall rules as explicit policies; do not copy permissive legacy
  rules wholesale.
- Establish backup/DR, SLOs, on-call, and cost ownership for the new platform.

## Cutover and rollback

- Rehearse cutover in staging with production-like data volume and dependencies.
- Define go/no-go criteria, rollback triggers, decision owner, and communication.
- Lower DNS TTLs before cutover; verify resolution from all relevant networks.
- Prefer dual-run/dual-write only with a reconciliation plan; avoid silent split
  brain.
- Validate functionality, performance, security, integrations, and cost before
  declaring success; monitor closely for a defined period.

## Decommission and optimize

- Remove source access, credentials, DNS records, and network paths only after
  acceptance and retention checks.
- Rightsize after real usage is visible; review commitments, storage lifecycle,
  and log retention.
- Update runbooks, CMDB, diagrams, DR plans, and ownership; train support teams.
- Capture lessons and reuse patterns for later waves.

## Failure modes

- Migrating before the landing zone/identity/network is ready.
- Underestimating dependencies, latency, licensing, or data volume.
- Lift-and-shift without hardening, backups, or cost controls.
- Schema/character-set/timezone/sequence issues in database migration.
- Cutover without rollback or data reconciliation; DNS TTL surprises.
- Security controls copied permissively or skipped for speed.
- Decommissioning before retention/legal review.

## Anti-patterns

- "Migrate everything" without disposition or business case.
- Refactoring and migrating at the same time without a rollback plan.
- Treating Migration Center estimates as guaranteed costs.
- One giant wave with no pilot; no owner for dependencies.
- Copying legacy firewall/IAM wholesale; public exposure "temporarily."
- No post-migration cost/performance review.

## Review checklist

- [ ] Business case, success metrics, and workload disposition documented.
- [ ] Landing zone, identity, network, logging, and security ready.
- [ ] Discovery/dependency/TCO assumptions validated.
- [ ] Target service fit, licensing, and region/residency confirmed.
- [ ] Data migration/validation/reconciliation and rollback tested.
- [ ] Cutover rehearsal, go/no-go, DNS/TTL, and communication defined.
- [ ] Security/compliance/privacy review completed for migrated data.
- [ ] Operations, SLOs, backups/DR, and cost ownership established.
- [ ] Decommission and post-migration optimization planned.
