# GCP Service Selection

Choose by workload characteristics and operational model, not by product
familiarity. Record the decision, rejected alternatives, constraints, and
migration/exit path. Verify regional availability, quotas, and preview/GA status
in current Google Cloud documentation.

## Selection inputs

- Traffic shape: steady, bursty, spiky, batch, event-driven, or long-running.
- Latency/throughput targets, concurrency, request duration, and startup budget.
- State: stateless, session, transactional, analytical, or media/object.
- Consistency: strong, eventual, or read-your-writes; multi-region needs.
- Operational model: team skills, on-call, patching, compliance, and lock-in.
- Cost drivers: requests, vCPU/memory, storage, egress, scans, slots, replicas.

## Compute

| Option | Best fit | Constraints and notes |
|---|---|---|
| Compute Engine MIG | lift-and-shift, custom OS/agents, licensing, special hardware | You patch, harden, scale, and manage availability |
| GKE Autopilot | Kubernetes with reduced node operations | Google manages nodes; some privileged/system workloads need Standard |
| GKE Standard | custom node configs, DaemonSets, specialized networking/GPU | You own node pools, upgrades, and hardening |
| Cloud Run | stateless HTTP/gRPC/containers, APIs, event handlers | Request-scoped CPU, concurrency, cold starts, max instances |
| Cloud Run jobs | run-to-completion batch/container tasks | Not a request-serving service; verify execution limits |
| Cloud Run functions / Cloud Functions | small event/HTTP functions | Prefer 2nd gen where supported; timeouts, at-least-once events |
| App Engine | existing standard/flex apps, simple web tiers | Verify runtime lifecycle and migration path |
| Batch | queued batch jobs on managed compute | Good for throughput work; not interactive |
| Dataproc | Spark/Hadoop ecosystem | Ephemeral or Serverless preferred over pet clusters |

Decision rules:
- If it is a stateless HTTP service and you do not need Kubernetes APIs, start
  with Cloud Run.
- If you need Kubernetes portability, custom controllers, or node-level control,
  use GKE; prefer Autopilot unless it blocks a required capability.
- If you need full OS control or lift-and-shift, use Compute Engine with a MIG.
- Do not run a single cron job on GKE; use Scheduler + Cloud Run/Workflows.

## Databases and caches

| Option | Data model / fit | Watch |
|---|---|---|
| Cloud SQL | MySQL, PostgreSQL, SQL Server; standard OLTP | Connection limits, failover, maintenance, storage growth |
| AlloyDB | high-performance PostgreSQL, HTAP/columnar acceleration | Feature/extension compatibility, regional availability |
| Spanner | global strongly consistent relational, high scale | Key design/hotspots, cost, SQL/feature differences |
| Firestore | document/mobile/web, real-time, offline SDKs | Query/index design, transaction limits, cost per operation |
| Bigtable | wide-column, high-throughput key access, time series/IoT | Row-key hotspots, GC policies, no ad hoc warehouse queries |
| Memorystore | Redis/Valkey or Memcached cache/session | Eviction, persistence, private access, invalidation |
| BigQuery | analytics warehouse, SQL over large datasets | Not OLTP; partition/cluster, slots, scan cost |

Rules:
- Model access patterns before choosing; "SQL" alone does not imply Cloud SQL.
- Use Spanner only when global consistency/scale justifies its key-design and
  cost discipline; use Cloud SQL/AlloyDB for ordinary regional OLTP.
- Do not use Bigtable as a reporting warehouse or BigQuery as a transaction DB.
- Cache is not a system of record; define invalidation and cold-start behavior.

## Storage and file systems

| Option | Fit | Notes |
|---|---|---|
| Cloud Storage | objects, data lake, backups, static assets | Classes, lifecycle, UBLA, PAP, CMEK, versioning |
| Persistent Disk / Hyperdisk | VM block storage | Zonal/regional, snapshots, performance tiers |
| Local SSD | ephemeral low-latency scratch | Data lost on stop/migration; replicate yourself |
| Filestore | managed NFS for lift-and-shift/HPC | Protocol/performance tier and VPC placement |
| NetApp Volumes | enterprise NFS/SMB, advanced data management | Verify region/feature support and cost |
| GCS FUSE | file-like access to buckets | Not a low-latency POSIX file system for all workloads |

## Messaging and orchestration

| Option | Semantics / fit | Watch |
|---|---|---|
| Pub/Sub | durable publish/subscribe, fan-out, streaming ingress | At-least-once by default; ordering, DLQ, retention, duplicates |
| Eventarc | Google Cloud event routing to services/workflows | Filters, retries, delivery/auth, not a database |
| Cloud Tasks | deferred HTTP work, per-queue rate/concurrency/retry | Not broadcast; target auth; idempotency |
| Workflows | multi-step API/service orchestration | Step limits, payload size, retries, compensation |
| Scheduler | cron/timezone jobs invoking HTTP/workflows | Retry/failure alerts; not a scheduler for huge DAGs |
| Composer | Airflow DAGs, complex batch dependencies | Environment cost, upgrade path, scheduler health |
| Datastream | CDC replication from databases | Source/schema support, latency, ordering |

Rules: Pub/Sub for events/fan-out, Tasks for per-item deferral, Workflows for
steps, Composer for data DAGs, Scheduler for time. Avoid using one for all.

## Analytics and AI

| Option | Fit | Notes |
|---|---|---|
| BigQuery | serverless warehouse, BI, federated/analytical SQL | Partition/cluster, reservations/editions, governance |
| Dataflow | Beam stream/batch, portable pipelines | Autoscaling, hot keys, state, exactly-once semantics vary |
| Dataproc | Spark/Hadoop, ML feature prep, migrations | Cluster/Serverless, connectors, metastore |
| Composer | Airflow orchestration | Managed Airflow; DAG quality and cost |
| Dataform/dbt | SQL ELT transformation in BigQuery | Tests, environments, incremental models, CI |
| Dataplex | catalog, lineage, quality, data zones | Feature coverage varies; verify integration |
| Vertex AI | training, pipelines, registry, prediction | Quotas, GPU/TPU availability, data governance |
| BigLake | query external data with governance | Connector/format/latency constraints |

## Decision records

For each selected service, record:
- Requirement and expected load; why this service fits.
- Limits/quotas/regional constraints and preview dependencies.
- Identity/network/data controls and cost model.
- Operational owner, SLO, backup/DR, and upgrade path.
- Exit/migration path and lock-in accepted.

## Anti-patterns

- Spanner for a small regional CRUD app; Cloud SQL for global scale-out.
- Bigtable for ad hoc analytics; BigQuery for high-QPS OLTP.
- Pub/Sub as a database or task queue with unbounded retention.
- Cloud Run for long-running batch or background threads after response.
- GKE for one container with no Kubernetes requirement.
- Self-managed Kafka/Postgres "for control" without a staffing/cost case.
- Choosing a service because a demo worked, without quota/region validation.
- Ignoring egress, scan, slot, replica, and log-ingestion costs.

## Review questions

- What breaks at 10x traffic, 10x data, or a zone loss?
- Which limits/quotas are close, and who requests increases?
- Is the service available in the required region and compliance boundary?
- Can the team operate it on-call, patch it, and upgrade it?
- What is the unit cost and the largest cost driver?
- What is the migration/exit path if requirements change?
