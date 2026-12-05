# GCP Data Pipelines

Data pipelines are contracts: source schema, delivery semantics, latency,
ownership, quality, retention, and lineage. Decide these before choosing Pub/Sub,
Dataflow, Dataproc, Composer, or BigQuery. Verify connector semantics and quotas
in current documentation; do not assume exactly-once by default.

## Ingestion and messaging

- **Pub/Sub** is durable publish/subscribe for events and streaming ingress.
  Delivery is at-least-once by default; use idempotent consumers or dedup.
  Exactly-once delivery is available for supported subscription configurations;
  verify constraints and test.
- Design subscriptions per consumer, not one shared subscription. Configure ack
  deadline, retry policy, dead-letter topic, and max delivery attempts.
- Ordering keys provide ordered delivery per key, not global ordering; they can
  reduce throughput. Choose keys with tenant/entity cardinality in mind.
- Use retention and seek/snapshots for replay; retention is bounded, so keep a
  durable raw copy in Cloud Storage when replay/backfill matters.
- Push subscriptions authenticate with OIDC/OAuth to Cloud Run/HTTP targets;
  validate audience and service account at the receiver.
- Flow control and concurrency protect consumers and downstream systems; monitor
  backlog, oldest unacked message age, and DLQ volume.
- BigQuery/Cloud Storage subscriptions can simplify sink delivery; verify
  exactly-once/duplicate behavior and schema compatibility.

## Stream and batch processing

| Option | Fit | Notes |
|---|---|---|
| Dataflow (Beam) | unified stream/batch, autoscaling, portable pipelines | Streaming Engine, hot keys, state/timers, template/Flex templates |
| Dataproc Serverless | Spark without cluster ops | runtime versions, dependencies, quotas, shuffle/storage |
| Dataproc clusters | Spark/Hadoop ecosystem, custom components | ephemeral preferred; pin images, secure buckets, autoscaling |
| Dataproc on GKE | Spark on existing Kubernetes platform | cluster isolation, scheduling, image/dependency management |

- Dataflow: size workers by CPU/memory/throughput; use autoscaling and Streaming
  Engine where appropriate; handle hot keys, skew, watermarks, late data, and
  state growth.
- Exactly-once/duplicate behavior depends on source/sink/connector; use
  idempotent writes, dedup keys, or BigQuery MERGE/upserts where needed.
- Use Flex templates or versioned job artifacts; avoid unversioned ad hoc JARs.
- Dataproc: use ephemeral clusters or Serverless; configure Cloud Storage
  connectors, Metastore, initialization actions, and least-privilege service
  accounts. Do not SSH into pet clusters for production changes.
- Batch backfills must be throttled, resumable, and isolated from streaming
  capacity; record watermarks and run IDs.

## Orchestration

| Option | Use | Avoid |
|---|---|---|
| Composer (Airflow) | complex data DAGs, dependencies, scheduling | heavy compute in scheduler; unbounded DAG count |
| Workflows | API/service steps, retries, callbacks, compensation | large data processing; huge loops |
| Dataform/dbt | SQL transformation DAGs in BigQuery | general-purpose compute orchestration |
| Scheduler | simple cron/HTTP triggers | multi-step dependency graphs |
| Dataflow templates | parameterized batch/stream jobs | complex branching logic |

- Composer: idempotent tasks, retries/timeouts, pools, deferrable operators,
  secrets backend, VPC connectivity, and environment sizing. Upgrade Airflow/
  Composer on a supported path; test DAGs in CI.
- Do not run data movement or heavy SQL in the Airflow scheduler/webserver.
- Workflows steps should be idempotent and observable; handle partial failure and
  compensation explicitly.

## BigQuery

- Model datasets/tables by domain and environment; separate raw, curated, and
  serving layers. Grant at dataset/view/table level; avoid project-wide access.
- Partition by time or integer range; cluster by high-selectivity filter columns.
  Partitioning/clustering reduce scanned bytes but do not replace query hygiene.
- Control cost: `maximum_bytes_billed`, dry runs, query review, materialized
  views, BI Engine, and reservations/editions where workload shape justifies.
- Use the Storage Write API for high-throughput ingestion where appropriate;
  understand exactly-once/offset semantics and dedup requirements. Avoid
  unbounded streaming inserts and tiny frequent loads.
- Governance: row-level access policies, column-level policy tags, authorized
  views/datasets, CMEK, VPC-SC, audit logs, data masking/tokenization.
- External tables/BigLake extend governance to lake data but add latency and
  connector constraints; test before relying on them for SLAs.
- BigQuery is an analytics warehouse, not an OLTP database or a message queue.

## Transformation, catalog, and quality

- **Dataform/dbt:** version-controlled SQL, tests/assertions, environments,
  incremental models, CI, documentation, and lineage. Keep transformations
  idempotent and partition-aware.
- **Dataplex:** lakes/zones/assets, catalog, lineage, data quality, discovery,
  and governance. Verify which capabilities are enabled in your edition/region.
- **Sensitive Data Protection:** discover/classify PII, de-identify where
  required; pair with retention and access controls.
- Define data contracts/schema evolution: backward/forward compatibility,
  required fields, nullability, and versioning. Fail pipelines on breaking drift.
- Data quality checks belong in the pipeline (freshness, volume, schema, nulls,
  uniqueness, referential integrity) with alerting and quarantine paths.

## Reliability and operations

- Monitor freshness, latency, backlog, error rate, DLQ, retries, slot/worker
  utilization, and cost per pipeline/tenant.
- Make jobs restartable and backfills explicit; record checkpoints/watermarks.
- Isolate streaming and batch capacity; use quotas/reservations to prevent one
  workload from starving another.
- Test schema changes, late data, duplicate delivery, and sink outages.
- Retention: raw data for replay, curated data for serving, archives for
  compliance; document deletion and legal hold.

## Failure modes

- Hot keys/partitions causing skew and backlog; too few or too many workers.
- Duplicate records after retries; missing idempotency/upsert logic.
- Schema drift breaking sinks; incompatible Parquet/Avro/JSON changes.
- Late data beyond watermarks; windows dropping records silently.
- BigQuery slot contention or accidental full-table scans; streaming cost spikes.
- Composer scheduler/worker saturation; DAG timeouts and zombie tasks.
- Dataflow worker OOM/disk errors; shuffle or state growth.
- Orphaned raw files/small files increasing storage and scan cost.

## Anti-patterns

- Treating Pub/Sub as a database or assuming exactly-once end to end.
- No DLQ/retry policy; poison messages retried forever.
- One giant Airflow DAG for unrelated domains.
- Unpartitioned BigQuery tables and `SELECT *` dashboards.
- Streaming every row when micro-batch/bulk load is cheaper.
- Pipelines without schema contracts, quality checks, or lineage.
- Using production data in dev/test without de-identification.
- No owner for freshness/SLO or cost.

## Review checklist

- [ ] Source/sink delivery semantics and idempotency documented and tested.
- [ ] Pub/Sub subscriptions have ack/retry/DLQ/retention configured.
- [ ] Dataflow/Dataproc sizing, autoscaling, hot keys, and backfill plan defined.
- [ ] Composer DAGs idempotent, observable, and tested in CI.
- [ ] BigQuery partitioning/clustering, access policies, CMEK, VPC-SC reviewed.
- [ ] Data contracts/schema evolution and quality checks implemented.
- [ ] Freshness/latency/backlog/cost SLOs and alerts exist.
- [ ] PII classification, retention, residency, and lineage documented.
- [ ] Restore/replay/backfill and disaster recovery tested.
