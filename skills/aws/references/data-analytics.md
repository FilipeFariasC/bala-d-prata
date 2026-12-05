# AWS Data and Analytics

A data platform is an ingestion, storage, catalog, processing, and governance
system. Optimize the whole pipeline, not one query engine.

## Ingestion

| Source/shape | Service | Notes |
|---|---|---|
| real-time stream | Kinesis Data Streams | shards/on-demand, retention, enhanced fan-out |
| Kafka ecosystem | MSK / MSK Serverless | broker ops vs serverless limits; MSK Connect |
| managed delivery | Data Firehose | buffering, format conversion, dynamic partitioning |
| databases | DMS | CDC, schema conversion via SCT |
| files/SFTP | DataSync / Transfer Family | scheduled sync vs managed endpoint |
| batch uploads | S3 CLI/SDK/Transfer Acceleration | multipart, checksums, lifecycle |

- Define the event contract, schema, partitioning key, and late/duplicate data
  policy at ingestion.
- Land raw data immutably in S3; transformations write new layers rather than
  overwriting source.
- Bound retention and replay windows; know the cost of reprocessing.

## Storage and catalog

- S3 data lake with raw/curated/serving layers and owner/retention metadata.
- Prefer Parquet/ORC + compression; use Iceberg/Delta/Hudi when you need
  updates, time travel, or reliable compaction.
- Partition by common filters (date, tenant, region) but avoid over-partitioning
  into small files.
- Glue Data Catalog for schemas/tables; crawlers for discovery, explicit schemas
  for production contracts.
- Compact small files, tune file sizes, and run lifecycle policies for old
  partitions.
- Lake Formation for fine-grained permissions; LF-Tags for scalable grants.

## Processing

- **Glue:** Spark ETL, DataBrew, Data Quality, Sensitive Data Detection; use job
  bookmarks, worker sizing, and auto-scaling; keep jobs idempotent.
- **EMR:** EC2/EKS/Serverless for Spark/Hive/Presto/Trino/HBase; transient
  clusters for batch, persistent only with a clear ops model; Spot for task
  nodes with graceful decommission.
- **Managed Service for Apache Flink:** stateful stream processing; manage
  checkpoints, watermarks, and exactly-once expectations.
- **Lambda:** small transformations/glue, not large shuffles or long jobs.
- Orchestrate with Step Functions, MWAA, Glue workflows, or EventBridge
  Scheduler; make retries idempotent and alert on SLA misses.

## Warehousing and query

- **Athena:** serverless SQL on S3; use workgroups, partition pruning, CTAS,
  compression, and query result reuse; avoid `SELECT *` over full buckets.
- **Redshift:** provisioned RA3 or Serverless; choose distribution/sort keys
  from query patterns; use WLM/queue priorities; analyze/vacuum as needed;
  Spectrum for cold S3 data; data sharing for cross-warehouse access.
- Separate BI/ETL workloads with queues or separate warehouses; monitor queue
  wait, spill, and concurrency.
- Federated queries can simplify access but add latency and credential paths;
  govern them like any data access.

## Streaming

- Kinesis: partition key design drives shard utilization; monitor iterator age
  and throttles; enhanced fan-out for multiple consumers.
- MSK: topic/partition design, replication factor, min in-sync replicas,
  retention, and consumer lag; size brokers from throughput and storage.
- Exactly-once is end-to-end hard; prefer idempotent sinks and deduplication
  keys, and state the actual guarantee.
- Handle poison records with quarantine topics/DLQs rather than blocking a
  shard/partition.

## Governance and security

- Classify data; tag sensitivity; document purpose, lawful basis, retention, and
  sharing in line with `devsecops`/privacy guidance.
- Lake Formation row/column security and LF-Tags; test with real role matrices.
- CloudTrail data events for S3/Glue/Lake Formation; Macie for PII discovery;
  S3 Access Grants where appropriate.
- Encrypt at rest/in transit; separate KMS keys by data class; restrict catalog
  and query-engine roles.
- Lineage and ownership: know which job produces each table and who consumes it.
- Avoid production PII in dev/test; use synthetic or properly anonymized data.

## Cost and performance

- Main drivers: data scanned (Athena), warehouse capacity, EMR/Glue worker
  hours, streaming shards/brokers, storage requests, and cross-region transfer.
- Measure bytes scanned/read, slot/queue time, job duration, and storage growth.
- Partition/compact, compress, prune columns, cache repeated queries, and expire
  unused datasets.
- Right-size streaming throughput; over-provisioned shards/brokers are common.
- Put budgets/alerts on analytics accounts; separate cost by workload/team.

## Anti-patterns

- Small-file lake with millions of objects and full scans.
- CSV as the production lake format.
- No catalog/ownership, so tables become orphaned.
- PII in the lake without classification, access control, or retention.
- Athena/Redshift used as OLTP.
- Reprocessing everything nightly because incremental design was skipped.
- Unbounded stream retention or consumer lag with no alarm.

## Checklist

- [ ] Ingestion contracts, schema, partitioning, and replay defined.
- [ ] Raw data immutable; layers and ownership documented.
- [ ] Catalog/schema and fine-grained permissions in place.
- [ ] File format, size, compaction, and partition pruning optimized.
- [ ] Processing jobs idempotent, monitored, and retry-safe.
- [ ] Warehouse distribution/sort/WLM matched to queries.
- [ ] Streaming lag, throttles, and poison records handled.
- [ ] PII classified; retention, lineage, and audit evidence defined.
- [ ] Cost per pipeline/query measured and bounded.
