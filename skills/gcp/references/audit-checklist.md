# GCP Audit Checklist

Read-only by default. Collect evidence, state assumptions, and mark checks not
run. Do not mutate cloud state, apply IaC, rotate credentials, or change IAM
during an audit without explicit authorization and rollback.

## Report template

```markdown
## Scope
- Organization/folders/projects, environments, regions:
- Workloads/data classification/compliance:
- Sources inspected (IaC, diagrams, exports, logs, billing):
- Date/time window, tool versions:

## Findings
- [severity] pillar/area - evidence - impact - recommendation - owner

## Strengths
- ...

## Gaps and not verified
- ...

## Risk and next steps
- Residual risk, accepted tradeoffs, due dates, validation, rollback:

## Statement
- No files or cloud state modified.
```

Severity: `critical` (active exposure/data loss), `high` (likely compromise/
outage), `medium` (control gap with compensating factors), `low` (hygiene),
`info` (observation).

## Resource hierarchy and governance

- [ ] Organization/folders/projects documented; ownership and cost centers clear.
- [ ] Billing accounts linked intentionally; budgets/alerts and billing export set.
- [ ] Labels/tags for owner, environment, application, cost center, classification.
- [ ] Org policy baseline applied (keys, public access, locations, CMEK, IPs).
- [ ] Exceptions have owner, justification, compensating control, and expiry.
- [ ] Project factory/landing zone creates logging, IAM, APIs, and budgets by default.

## IAM and security

- [ ] Human access via groups/SSO; MFA for privileged actions; no shared accounts.
- [ ] No basic roles in production; least privilege at the narrowest resource.
- [ ] Service accounts dedicated, keyless, and scoped; WIF configured.
- [ ] IAM conditions/deny policies used where appropriate; access reviewed.
- [ ] VPC-SC perimeters/dry-run/access levels reviewed; not over-permissive.
- [ ] IAP/context-aware access protects internal apps; no backend bypass.
- [ ] CMEK/Cloud HSM/EKM keys, locations, rotation, and duties separated.
- [ ] Secrets in Secret Manager; no secrets in repos/images/state/logs.
- [ ] SCC findings, audit logs, and alerts have owners and SLAs.
- [ ] Offboarding/revocation/break-glass tested.

## Networking

- [ ] CIDR plan non-overlapping; growth reserved for pods/services/PSC.
- [ ] Default network absent/blocked; custom subnets by trust tier.
- [ ] Shared VPC roles scoped; host/service ownership documented.
- [ ] Firewall default deny; rules targeted/logged/owned; no `0.0.0.0/0` admin.
- [ ] Private Google Access/PSC/private services access tested.
- [ ] Cloud NAT capacity/logging; sensitive egress restricted.
- [ ] HA VPN/Interconnect dual paths, BGP, MTU, DNS, failover tested.
- [ ] Load balancer health checks, TLS, CDN, Cloud Armor configured safely.
- [ ] Flow/firewall/NAT/LB/DNS logs enabled as required.

## GKE

- [ ] Autopilot/Standard and regional/private/VPC-native choices justified.
- [ ] Workload Identity Federation for GKE; no key files in pods.
- [ ] Control plane restricted; audit logs; authorized networks reviewed.
- [ ] RBAC least privilege; no app cluster-admin; KSA per workload.
- [ ] Pod Security restricted, NetworkPolicy default deny, Binary Authorization.
- [ ] Images from Artifact Registry, scanned, digest-pinned.
- [ ] Requests/limits, PDB, topology spread, autoscaling, Spot policy set.
- [ ] Maintenance windows, release channel, upgrade/backup/restore tested.
- [ ] Multi-tenancy isolation and cost allocation verified.

## Serverless and integration

- [ ] Cloud Run service/job choice; concurrency/min/max/timeout justified.
- [ ] Invoker IAM/ingress/edge auth; no unintended public access.
- [ ] VPC egress/NAT/PSC/DNS and private API access validated.
- [ ] Secrets from Secret Manager; runtime SA least privilege.
- [ ] Idempotency, retries, DLQ, event schema validation implemented.
- [ ] Eventarc filters/retries/DLQ; Pub/Sub ack/retention/ordering reviewed.
- [ ] Cloud Tasks/Workflows/Scheduler limits, auth, and failure alerts set.

## Data and analytics

- [ ] Data classified; residency/retention/deletion/legal hold defined.
- [ ] BigQuery datasets governed; partition/cluster; row/column policies.
- [ ] CMEK/VPC-SC/audit logs applied to sensitive datasets.
- [ ] Pub/Sub/Dataflow/Dataproc/Composer semantics, retries, DLQ, backfill.
- [ ] Schema contracts, quality checks, lineage/catalog ownership.
- [ ] PII discovery/de-identification; no production data in dev/test.
- [ ] Data pipeline SLOs (freshness/latency/backlog) and cost alerts.

## Storage and databases

- [ ] GCS UBLA/PAP; no public buckets; versioning/lifecycle/retention reviewed.
- [ ] Cloud SQL private IP/HA/backups/PITR/maintenance/SSL/IAM auth.
- [ ] AlloyDB/Spanner/Firestore/Bigtable keys/indexes/backups/DR reviewed.
- [ ] Memorystore private access/auth/eviction/invalidation.
- [ ] Restore tested; RTO/RPO documented.
- [ ] Connection pools, storage/IOPS, growth, and quotas sized.
- [ ] Cross-tenant isolation tested.

## IaC and delivery

- [ ] OpenTofu/Terraform/provider versions pinned; lockfile committed.
- [ ] CI uses WIF/impersonation; no long-lived keys; plan/apply separated.
- [ ] State remote, versioned, encrypted, locked, least privilege.
- [ ] IAM additive; org policies/projects/APIs modeled.
- [ ] Plan reviewed for destroys/replacements/exposure/cost.
- [ ] Policy/security scans pass; exceptions documented.
- [ ] Drift detection and rollback/recovery documented.
- [ ] Local tests credential-free; sandbox integration explicit.

## Reliability, cost, operations

- [ ] SLIs/SLOs/error budgets and burn-rate alerts.
- [ ] Multi-zone; multi-region justified and tested.
- [ ] Backups/PITR/restore/failover evidence; RTO/RPO owned.
- [ ] Quotas/capacity model covers growth and zone failover.
- [ ] Progressive delivery/rollback; change management.
- [ ] Metrics/logs/traces/profiles; redaction and retention.
- [ ] On-call/runbooks/incident process/postmortems current.
- [ ] Billing export/budgets/labels/unit economics/cleanup.
- [ ] Commitments/Spot/rightsizing/storage lifecycle reviewed.
- [ ] Migration/decommission plans have validation and rollback.

## Review questions

- What is the worst realistic security or data-loss outcome here?
- Which control is the only barrier, and what happens if it fails?
- What is public, and is that intentional and monitored?
- What breaks on zone/region loss or quota exhaustion?
- Who owns each resource, alert, SLO, and cost line?
- Which claims are unverified, and what evidence would verify them?

## Evidence rules

- Prefer read-only exports: IAM policies, org policy, IaC plans, logs, metrics,
  billing, and `describe` output.
- Redact secrets, tokens, personal data, and customer identifiers.
- Record command/tool, timestamp, project/resource, and result.
- Do not claim a control works because it is configured; state whether it was
  tested.
- End with an explicit statement of what was and was not modified.
