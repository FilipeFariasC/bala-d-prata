# GCP Architecture Patterns

Patterns describe intent, not a product shopping list. Record the problem,
forces, chosen pattern, rejected alternatives, tradeoffs, and exit plan. Verify
current service limits and regional availability before committing.

## Landing zone

- Organization -> environment/business folders -> projects; billing linked to
  the right account; labels for owner, environment, application, cost center.
- Centralize audit logging, security findings, network hub (Shared VPC), DNS,
  hybrid connectivity, key management, and CI/CD identity.
- Apply baseline org policies and IAM at the folder level; project-level
  exceptions require owner and expiry.
- Provide a project factory/template so new projects are born with logging,
  budgets, labels, APIs, and guardrails.

## Web/API application

| Layer | Pattern | Controls |
|---|---|---|
| Edge | global external Application LB + Cloud CDN + Cloud Armor | TLS, WAF, rate limit, DDoS, health checks |
| App | Cloud Run, GKE, or MIG behind the LB | stateless, autoscaled, least-privilege identity |
| Data | Cloud SQL/AlloyDB/Spanner/Firestore | private IP, backups/PITR, CMEK, connection pool |
| Cache | Memorystore | private access, eviction, invalidation |
| Async | Pub/Sub + workers | idempotency, DLQ, retry/backoff, ordering if needed |
| Observability | Monitoring/Logging/Trace + SLOs | structured logs, traces, burn-rate alerts |

- Keep sessions out of app memory; use a shared store or signed tokens.
- Put write-heavy or slow work behind a queue; return an operation ID.
- Design for rolling revisions: backward-compatible APIs and database changes.
- Cross-references: `web-backend`, `network`, `cloud-security`.

## Event-driven services

- **Pub/Sub** for durable fan-out and buffering; subscriptions isolate consumers;
  dead-letter topics capture poison messages.
- **Eventarc** for Google Cloud events (Audit Logs, Cloud Storage, Pub/Sub) to
  Cloud Run, GKE, or Workflows; filter narrowly to avoid noise.
- **Cloud Tasks** for per-item deferred work with rate/concurrency/retry limits.
- **Workflows** for multi-step orchestration, connectors, callbacks, and
  compensation; keep steps idempotent.
- Rules: at-least-once delivery is normal; consumers must be idempotent; define
  ordering, deduplication, replay, and poison-message handling.
- Failure modes: retry storms, no DLQ, duplicate side effects, message too large,
  hot partitions/keys, and missing backpressure.
- Cross-references: `serverless`, `data-pipelines`, `reliability-operations`.

## Data platform

```text
sources -> Pub/Sub / Datastream / Storage Transfer
        -> Dataflow (stream/batch) or Dataproc
        -> Cloud Storage raw/curated (lifecycle, CMEK)
        -> BigQuery (partition/cluster, governed datasets)
        -> Dataform/dbt transforms + tests
        -> BI / Vertex AI / reverse ETL
```

- Separate raw, curated, and serving zones; keep lineage and ownership.
- Use BigQuery datasets per domain/environment; grant at dataset/view level;
  use row-level policies and column-level policy tags for sensitive fields.
- Use Dataplex for catalog, lineage, quality, and zone/lake governance; verify
  current feature coverage.
- Batch: Composer/Workflows orchestrate Dataflow or Dataproc Serverless; make
  tasks idempotent and backfills explicit.
- Failure modes: schema drift, late data, duplicate records, small files, slot
  contention, and unbounded retention.
- Cross-references: `data-pipelines`, `storage-databases`, `dba`, `devsecops`.

## Multi-tenant SaaS

| Model | Fit | Watch |
|---|---|---|
| Pool | many tenants, standard isolation | tenant context, quotas, noisy neighbors |
| Silo | regulated/premium tenants | per-tenant cost and fleet operations |
| Hybrid | mixed tiers | routing and two operating models |
| Cell-based | large scale/fault isolation | placement, rebalancing, routing |

- Derive tenant identity from trusted auth context, never client input.
- Isolate at data, cache, queue, storage, logs, and metrics layers; test
  cross-tenant access.
- Use per-tenant quotas/rate limits and bulkheads; monitor per-tenant SLOs/cost.
- Consider projects/namespaces/datasets as isolation boundaries; map to blast
  radius, not just naming.
- Cross-reference: `multitenant`, `iam-security`.

## Hybrid and multi-cloud

- Connect with HA VPN (redundant tunnels) or Dedicated/Partner Interconnect;
  dual paths across metros for critical workloads; test BGP failover and MTU.
- Use Private Service Connect for private service consumption; Private Google
  Access for Google APIs; private DNS forwarding/peering for name resolution.
- Federate identity (Workforce Identity Federation, OIDC/SAML) instead of
  duplicating users; use short-lived credentials.
- Keep data residency and egress cost explicit; not every service is available
  in every region or through every connectivity path.
- Cross-references: `network`, `zero-trust-access`, `cloud-security`.

## GKE platform

- Regional private cluster, VPC-native, Dataplane V2, Workload Identity
  Federation for GKE, Binary Authorization, Artifact Registry, and Backup for GKE.
- Separate system, application, and batch node pools; use taints/tolerations,
  priority classes, PDBs, and topology spread.
- Namespace-per-team with RBAC, NetworkPolicy, quotas, and limit ranges; stronger
  isolation via separate clusters/projects for hostile tenants.
- GitOps (Config Sync/Argo CD/Flux) with policy checks; no cluster-admin in CI.
- Cross-references: `gke`, `kubernetes`, `containers`.

## CI/CD identity

- CI authenticates with OIDC to Workload Identity Federation; no JSON keys.
- Plan on pull request, apply on protected main/tag, with human approval for
  production; serialize applies to avoid state races.
- Build/push to Artifact Registry with least privilege; sign/attest and verify at
  admission where required.
- Cross-references: `ci-cd-security`, `infrastructure-as-code`.

## Static and edge content

- Cloud Storage bucket (private) behind Cloud CDN and external Application LB;
  Cloud Armor for public endpoints; managed certificates.
- Never make the bucket public to compensate for a broken load balancer.
- Use versioning/lifecycle and cache invalidation; test signed URLs/cookies.

## AI/ML workloads

- Vertex AI for datasets, training, pipelines, model registry, endpoints, and
  batch prediction; keep feature/data governance in BigQuery/Dataplex.
- Separate training and serving projects; restrict model artifacts and endpoint
  invoker IAM; log predictions with privacy controls.
- Verify GPU/TPU regional availability, quotas, and cost before design approval.

## Pattern selection questions

- What is the consistency, latency, throughput, and durability requirement?
- Is the workload request-scoped, long-running, batch, or event-driven?
- What is the failure domain and acceptable RTO/RPO?
- Which data is sensitive, where may it reside, and who can access it?
- What is the operational skill and on-call model?
- What is the unit cost and expected growth?
- How will the team exit this pattern if requirements change?

## Anti-patterns

- Microservices on day one for a small team and unclear domain boundaries.
- Shared database across services/tenants without an ownership contract.
- Public buckets or databases "temporarily" exposed.
- Event consumers without idempotency, DLQ, or replay plan.
- Multi-region active-active without conflict-free data or tested failover.
- One GKE cluster for every environment and trust level.
- CI with cluster-admin/owner and long-lived keys.
- Analytics pipelines without schema/quality/lineage ownership.

## Review checklist

- [ ] Problem, forces, alternatives, and tradeoffs documented.
- [ ] Trust boundaries and data flows match the diagram.
- [ ] Failure domains, RTO/RPO, and degradation behavior defined.
- [ ] Identity and network paths least privilege/private by default.
- [ ] Async paths idempotent with retry, DLQ, and backpressure.
- [ ] Data governance, residency, retention, and lineage addressed.
- [ ] Cost model and scaling limits understood.
- [ ] Operational ownership, SLOs, and runbooks exist.
