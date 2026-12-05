# AWS Storage and Databases

Choose by access pattern, consistency, latency, durability, and operational
model. Do not use a database as a queue or S3 as a low-latency transactional
store.

## S3

- Block Public Access at account and bucket level; use bucket owner enforced to
  disable ACLs; grant through policies/access points.
- Encrypt by default: SSE-S3, SSE-KMS (bucket keys reduce KMS request volume),
  DSSE-KMS for dual-layer, or SSE-C only when required.
- Require TLS with a bucket policy denying `aws:SecureTransport=false`.
- Versioning for recovery; Object Lock (requires versioning) for compliance;
  lifecycle rules for transitions, expiration, noncurrent versions, and
  incomplete multipart uploads.
- Replication (SRR/CRR) requires versioning; define delete-marker and ownership
  behavior; use Multi-Region Access Points only with a tested failover plan.
- Presigned URLs: short expiry, least privilege, TLS, no secrets in query logs.
- Event notifications to SQS/SNS/Lambda/EventBridge for pipelines; avoid
  recursive triggers on the same prefix.
- Use S3 Inventory/Storage Lens for inventory and cost; access points for
  shared datasets; Requester Pays only for public datasets where appropriate.
- S3 Express One Zone for latency-sensitive, single-AZ workloads—accept the
  durability/AZ tradeoff.
- Static sites: CloudFront + Origin Access Control, not a public bucket.

## Block storage and file systems

| Service | Fit | Notes |
|---|---|---|
| EBS gp3 | general block volumes | decouple IOPS/throughput from capacity; AZ-scoped |
| EBS io2 | high IOPS, low latency | expensive; measure before choosing |
| EBS st1/sc1 | throughput-oriented, cold | not for random low-latency |
| EFS | shared POSIX NFS | mount target per AZ; security groups; lifecycle |
| FSx for Windows | SMB/AD workloads | AD integration, backups |
| FSx for Lustre | HPC/ML scratch | S3 linkage; ephemeral by design |
| FSx for ONTAP/OpenZFS | multi-protocol/NFS | feature and cost tradeoffs |

- Encrypt volumes and snapshots; copy snapshots cross-region/account where DR
  requires; test restore.
- EBS snapshots are incremental and regional; Multi-Attach requires
  cluster-aware file systems and is not a general HA solution.
- EFS throughput mode (bursting/provisioned/elastic) and performance mode must
  match the workload; monitor burst credits and latency.

## RDS and Aurora

- **Multi-AZ** is a synchronous standby for availability, not a read replica.
  Read replicas are asynchronous and can lag.
- Aurora stores data across AZs and exposes writer/reader endpoints; use the
  reader endpoint for read scale and handle replica lag.
- Aurora Serverless v2 scales capacity units; set min/max from measured load and
  watch scaling latency/cost.
- Backups: automated backups + PITR; copy snapshots cross-region/account;
  deletion protection on production; test restore and measure restore time.
- Encrypt at creation with KMS; you cannot enable encryption on an existing
  unencrypted instance in place—plan migration via snapshot copy.
- Use IAM database authentication where supported; rotate master credentials in
  Secrets Manager; avoid shared admin accounts.
- RDS Proxy for bursty/connection-heavy workloads (Lambda, containers); size
  pools and monitor pinning.
- Blue/green deployments for controlled engine/parameter changes; test
  replicas, DNS switch, and rollback.
- Monitor CPU, connections, free storage, replication lag, IOPS, locks, slow
  queries, and failover events. Details: `dba`.

## DynamoDB

- Design from access patterns: partition key cardinality, item size, and query
  shape. Avoid scans and hot partitions.
- On-demand for unknown/spiky load; provisioned + auto scaling for predictable
  cost; review throttles and consumed capacity.
- GSIs for alternate query patterns (eventual); LSIs share the partition key and
  must be created with the table. Each index has its own capacity/cost.
- Streams for change capture/triggers; TTL for expiration; global tables for
  multi-region active-active with last-writer-wins conflict behavior.
- Use conditional writes/transactions for invariants; keep transaction scope
  small; handle conflict retries.
- PITR and on-demand backups; define retention and restore testing.
- Encrypt at rest (AWS owned or CMK); use VPC endpoints and resource policies;
  DAX only when read latency/capacity justifies the cache.
- Monitor throttles, hot keys, latency, and item size; use adaptive capacity but
  do not rely on it to fix a bad key design.

## ElastiCache

- Valkey/Redis for rich data structures, persistence, pub/sub, and replication;
  Memcached for simple multi-threaded caching.
- Cluster mode for horizontal scale; replication group with Multi-AZ and
  automatic failover for availability.
- Encrypt in transit and at rest; use AUTH/RBAC; restrict security groups.
- Choose eviction policy (LRU/LFU/TTL) and maxmemory deliberately; monitor
  evictions, cache hit ratio, CPU, and connections.
- Persistence (RDB/AOF) is not a backup strategy by itself; snapshot and test.
- Cache-aside with TTL/jitter and stampede protection; define what happens on a
  cold cache and stale data.

## Selection guide

| Need | Prefer | Avoid |
|---|---|---|
| transactions/joins | Aurora/RDS | DynamoDB for ad-hoc SQL |
| massive key-value | DynamoDB | RDS with manual sharding |
| shared files | EFS/FSx | EBS multi-attach as general NFS |
| object/data lake | S3 | S3 for low-latency random writes |
| cache/session | ElastiCache | cache as system of record |
| analytics warehouse | Redshift | OLTP on Redshift |

## Anti-patterns

- Public RDS/ElastiCache or broad security groups.
- Unencrypted production data because "it was created before".
- Single-AZ production database without accepted risk.
- No PITR/backup or never-tested restore.
- DynamoDB scan-based access patterns or low-cardinality hot keys.
- S3 bucket policies with `Principal: "*"` and no condition.
- Lifecycle rules that delete data before retention/compliance allows.
- Treating a cache as durable storage.

## Checklist

- [ ] Access pattern and consistency fit the store.
- [ ] Encryption at rest/in transit; keys and rotation defined.
- [ ] Public access blocked; network paths private.
- [ ] Backups/PITR/replication and restore tests.
- [ ] Multi-AZ/DR meets RTO/RPO.
- [ ] Capacity/scaling and hot-partition/connection limits reviewed.
- [ ] Retention, lifecycle, and deletion protection aligned.
- [ ] Monitoring covers latency, errors, saturation, replication, storage.
