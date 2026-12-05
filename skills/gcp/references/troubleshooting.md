# GCP Troubleshooting

Troubleshoot read-only first: establish scope, timeline, recent changes, and the
failing layer before changing anything. Preserve evidence and redact secrets,
tokens, and personal data. Verify current error semantics in Google Cloud docs;
the same code can have multiple causes.

## Triage sequence

1. **Scope:** which users/regions/projects/tenants, since when, and how severe?
2. **Change:** deployments, IaC applies, IAM/org policy, network, quota, certs,
   provider incidents, and data/schema changes.
3. **Layer:** identity -> API enablement/billing/quota -> network/DNS -> compute
   -> dependency -> data -> application.
4. **Evidence:** logs, metrics, traces, audit logs, `describe` output, and error
   details; record timestamps/timezone.
5. **Hypothesis:** state one cause, the evidence for/against it, and the safest
   read-only check; change one variable at a time.
6. **Escalate:** Google Cloud Support with project/resource IDs, timestamps,
   error text, and reproduction; do not paste secrets.

## Common GCP errors

| Symptom | Likely causes | Safe checks |
|---|---|---|
| `PERMISSION_DENIED` (403) | missing IAM, org policy, VPC-SC, API disabled, wrong project | IAM policy, org policy, VPC-SC dry-run, enabled services, audit logs |
| `SERVICE_DISABLED` | API not enabled or propagation | `gcloud services list --enabled`; recent enablement |
| `BILLING_DISABLED` | billing account closed/unlinked | project/billing describe, budget alerts |
| `RESOURCE_EXHAUSTED` (429) | quota/rate/concurrency | quotas page/API, metrics, recent scale change |
| `FAILED_PRECONDITION` | org policy, VPC-SC, dependency state | policy constraints, perimeter, resource state |
| `NOT_FOUND` (404) | wrong project/region/name, propagation | describe in each region/project, list APIs |
| `ALREADY_EXISTS` (409) | name collision, IaC drift/import | list resources, Terraform state/plan (read-only) |
| 500/503 | transient backend/platform issue | status dashboard, retry with backoff, logs/traces |
| 504 | timeout/LB/backend/queue | LB logs, backend latency, timeouts, cold starts |

Never fix a permission error by granting Owner/Editor; find the missing
permission and grant it at the narrowest resource.

## Identity and access

- Check the effective principal: user, group membership, service account,
  federated identity, or GKE KSA -> GSA mapping.
- Inspect allow and deny policies, inherited folder/org grants, conditions, and
  org policy constraints. Use Policy Simulator/IAM Recommender read-only.
- For service accounts: verify `iam.serviceAccountTokenCreator`/impersonation,
  `roles/iam.workloadIdentityUser` principal format, and no disabled/deleted SA.
- For VPC-SC: check perimeter, protected service, access level, ingress/egress
  rules, and dry-run violations in audit logs.
- For API keys/OAuth: verify restrictions, audience, referrer/IP, and expiry;
  never print the key.

## Networking

- DNS: resolve from the same VPC/region; check private zone/peering/forwarding,
  split-horizon, and TTL.
- Routes/firewall: `gcloud compute routes list`, firewall rules/policies,
  priorities, targets (service account/tag), and implied rules.
- NAT: router/NAT status, port allocation, logs, dropped connections; check
  egress setting and static IP allowlists.
- Private access: Private Google Access, PSC endpoint/DNS, private services
  access range, and VPC-SC restricted VIP.
- LB: forwarding rule/backend/health check, TLS/cert, timeout, Cloud Armor deny,
  and backend reachability. Test from a client in the same path.
- Hybrid: VPN tunnel/BGP status, Interconnect VLAN attachment, MTU/MSS, route
  advertisement, and asymmetric routing.
- Use Connectivity Tests, VPC Flow Logs, firewall logs, and packet capture only
  with scope and privacy controls.

## GKE

- `Pending`: requests vs allocatable, taints/tolerations, affinity, PVC binding,
  pod/service IP exhaustion, and project quotas.
- `ImagePullBackOff`: image path/tag, Artifact Registry IAM, private networking/
  NAT/PSC, and node service account.
- `CrashLoopBackOff`: logs/previous logs, probes, config/secrets, resources, and
  runtime permissions.
- Workload Identity: KSA annotation, GSA binding, cluster workload pool, metadata
  server access, and audit logs for the GSA.
- Control plane: private endpoint/authorized networks, DNS, firewall, and
  maintenance/upgrade state.
- Upgrades: PDB blocking drain, admission webhooks, deprecated APIs, surge
  capacity, and node pool quotas.
- Network: NetworkPolicy default deny, DNS, egress/NAT/PSC, and service mesh.

## Serverless

- 403: invoker IAM, ID token audience, IAP, or ingress restriction.
- 429/503: max instances/concurrency, quota, cold-start capacity, or no healthy
  revision; check metrics and revision logs.
- 504: request timeout, slow dependency, or VPC connector/NAT path.
- Container start failure: listen on `$PORT`/`0.0.0.0`, startup probe, missing
  secret/config, architecture mismatch.
- Eventarc/Pub/Sub: retries and duplicates, filter loops, DLQ, push auth,
  ack deadline, and backlog.
- Cloud Tasks: queue rate/concurrency, retry policy, target auth, and idempotency.

## Data and analytics

- BigQuery: dataset/table IAM, region mismatch, quota/slots, invalid schema,
  partition filter/pruning, and accidental full scans (`bq query --dry_run`).
- Dataflow: job state, worker errors/OOM, quota, temp bucket permissions,
  watermark/backlog, hot keys, and sink errors.
- Dataproc: cluster/job state, image/dependencies, Cloud Storage connector,
  Metastore, and autoscaling.
- Composer: DAG import/parse errors, scheduler/worker health, task logs, secrets,
  VPC connectivity, and Airflow version support.
- Cloud SQL: connection limits, private IP/SSL, disk, failover, replication lag,
  and maintenance; check operations list.
- Spanner: CPU/session/ hotspot metrics, key design, and region configuration.
- Firestore: missing index, rules denial, hot document, and quota.
- Pub/Sub: oldest unacked age, ack deadline, DLQ, ordering, and retention.

## IaC and delivery

- Provider auth: ADC/WIF/impersonation, quota project, org policy, and API
  enablement. Never diagnose by applying.
- State lock: identify the holder, confirm no active apply, then follow the
  documented unlock procedure; do not delete state.
- Drift/409: compare state and live resource; import or reconcile through code.
- Plan errors: provider version/beta field, schema change, dependent resource,
  and validation. Re-run `plan` read-only with the same commit.
- Pipeline: OIDC attribute conditions, branch/environment protection, token
  audience, and service account permissions.

## Evidence and safety

- Prefer `describe`, `list`, `get-iam-policy`, `logs read`, `bq show`,
  `bq query --dry_run`, and `kubectl get/describe/logs`.
- Do not run `delete`, `update`, `apply`, `scale`, `drain`, `restart`, `failover`,
  IAM/firewall changes, or DB writes during diagnosis without authorization.
- Do not print access tokens, keys, cookies, full request bodies, or PII. Redact
  before sharing logs.
- Record what was checked, what was not, assumptions, and confidence; correlate
  with provider status and change history.

## Anti-patterns

- Shotgun changes without a hypothesis; multiple simultaneous fixes.
- Granting Owner/Editor or opening `0.0.0.0/0` to bypass diagnosis.
- Disabling VPC-SC/audit logs/IAP "temporarily" in production.
- Retrying non-idempotent writes or tight-loop retries during quota exhaustion.
- Deleting state/locks or force-replacing resources to clear an error.
- Trusting a single log line without timeline/metric correlation.
- Leaving secrets/PII in incident tickets or chat.

## Review checklist

- [ ] Scope, timeline, recent changes, and blast radius established.
- [ ] Identity/org policy/VPC-SC/API/billing/quota checked before network.
- [ ] Network path tested from the same VPC/region/principal.
- [ ] Workload logs/metrics/traces and audit logs correlated.
- [ ] Data/service-specific limits and quotas reviewed.
- [ ] Hypothesis and evidence recorded; one change at a time.
- [ ] No production mutation without authorization/rollback.
- [ ] Evidence redacted; support escalation packaged.
