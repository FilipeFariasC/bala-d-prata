# GCP Storage and Databases

Choose storage by access pattern, consistency, scale, and operational model.
Encrypt, back up, restrict, and monitor every data store; a managed service does
not remove the need for schema, query, and capacity discipline. Verify engine
versions, limits, and feature support in current documentation.

## Cloud Storage

- Buckets are globally named, located in a region/dual-region/multi-region; pick
  location for latency, residency, availability, and cost.
- Use **uniform bucket-level access** and **public access prevention**; avoid
  ACLs unless explicitly required. Public buckets require a documented exception.
- Classes: Standard, Nearline, Coldline, Archive; use lifecycle rules and
  Autoclass where access patterns are uncertain. Versioning protects against
  overwrite/delete but increases storage cost.
- Object retention/Object Lock for compliance; soft delete for recovery; verify
  retention implications before enabling/deleting.
- Encryption: Google-managed by default; CMEK where required; plan key location,
  rotation, and access separation.
- Access: IAM at bucket/object level; signed URLs for time-bound access; avoid
  long-lived HMAC keys; audit data access selectively.
- Performance: parallel uploads/compose for large objects; avoid many tiny
  objects for analytics (small-file problem); use FUSE only for suitable
  workloads, not latency-sensitive databases.
- Transfer: Storage Transfer Service for cloud/on-prem/object moves; verify
  checksums, permissions, and cutover.

## Block and file storage

- Persistent Disk/Hyperdisk for VM block storage; regional PD for HA; snapshots
  for backup; schedule and test restores. Local SSD is ephemeral scratch.
- Filestore for managed NFS; NetApp Volumes for enterprise NFS/SMB and advanced
  data management where supported. Both need VPC placement and performance-tier
  sizing.
- Encrypt with CMEK where required; restrict who can create snapshots and restore
  volumes; clean up orphaned disks/snapshots.

## Relational databases

| Service | Fit | Key controls |
|---|---|---|
| Cloud SQL | MySQL/PostgreSQL/SQL Server OLTP | private IP, HA, backups/PITR, SSL, IAM auth, maintenance window |
| AlloyDB | high-performance PostgreSQL, HTAP/columnar | private IP, read pools, backups/PITR, CMEK, extension validation |
| Spanner | global strongly consistent relational at scale | key design, multi-region, change streams, PITR, CMEK |

- **Cloud SQL:** enable automated backups + PITR; use regional HA for production;
  prefer private IP; use the Cloud SQL Auth Proxy/connectors or language
  connectors; set max connections and pool sizes; monitor disk, replication lag,
  and failover. Test failover and restore.
- **AlloyDB:** size primary/read pools; use the columnar engine for analytical
  scans where appropriate; validate extensions and PostgreSQL compatibility;
  test cross-region/DR topology where supported.
- **Spanner:** design primary keys to avoid hotspots (avoid monotonically
  increasing keys without mitigation); use indexes and change streams; choose
  regional vs multi-region by latency/availability/cost; monitor CPU, storage,
  and splits. Use PITR/backups and test restore.
- Schema changes: expand/contract, online DDL where supported, batched backfills,
  and app compatibility. See `dba` skill for lock/migration safety.

## NoSQL and caches

- **Firestore:** Native mode for document/mobile/web; Datastore mode for legacy
  Datastore compatibility. Model queries/indexes before writing; use transactions
  where needed; security rules for client access; TTL; backups/PITR; multi-region
  only when needed. Verify CMEK/feature support.
- **Bigtable:** wide-column, high-throughput key access. Row-key design determines
  hotspots and scan efficiency; use salting/field promotion deliberately. Define
  GC policies, replication/clusters, autoscaling, and backup/restore. Use Data
  Boost where supported for read isolation; it is not an ad hoc SQL warehouse.
- **Memorystore:** Redis/Valkey or Memcached; Standard/Cluster tiers; persistence,
  replication, IAM/auth, private access. Define eviction, TTLs, invalidation,
  and failure behavior (cache miss storm). Cache is not the system of record.

## Security and tenancy

- Private IP/private services access by default; no public database endpoints
  unless explicitly justified and restricted.
- Least-privilege database IAM and DB users; separate app, migration, read-only,
  and admin identities; no shared credentials.
- CMEK with separated key administration; audit key usage; plan rotation.
- Enable audit logs (Admin Activity, selective Data Access), slow query logs, and
  backup/restore logs; redact PII.
- Multi-tenant: tenant-scoped schemas/databases/prefixes/row keys, enforced in
  code and tests; consider per-tenant projects/datasets for strong isolation.
  Cross-reference `multitenant` and `devsecops` privacy guidance.
- Data retention/deletion: define TTL, archival, legal hold, and verified
  deletion including backups where required.

## Performance and capacity

- Measure before tuning: query plans, slow logs, CPU/memory, IOPS/throughput,
  connections, locks, replication lag, cache hit ratio, and storage growth.
- Add indexes for real access patterns; remove unused/redundant indexes; avoid
  N+1 queries and full scans; paginate and stream large results.
- Connection pooling at the app/proxy layer; cap pools per instance; watch
  database connection limits during scale-out.
- Pre-size storage/IOPS; monitor growth and autoscaling limits; test at
  production-like data volume.

## Backup, DR, and migration

- Define RTO/RPO per data store; choose regional HA, cross-region replication,
  PITR, and backups accordingly.
- Test restore into an isolated project; verify application compatibility, not
  just database startup.
- Migration: Database Migration Service for supported homogeneous/heterogeneous
  paths; Datastream for CDC; dump/restore or native tools otherwise; Storage
  Transfer for objects. Validate row counts/checksums, sequences, users, and
  permissions; rehearse cutover and rollback.
- Decommission only after retention/legal review and verified backups.

## Failure modes

- Cloud SQL disk full, connection exhaustion, failover delay, or backup failure.
- Spanner hotspotting/CPU saturation; cross-region latency surprises.
- Firestore missing index or hot document; security rules too broad.
- Bigtable row-key hotspot or GC policy deleting needed versions.
- Redis eviction/miss storm or network partition; cache inconsistency.
- GCS public exposure, accidental deletion, lifecycle deleting live data, or
  retention lock blocking cleanup.

## Anti-patterns

- Public buckets/databases; broad IAM; shared admin credentials.
- Unencrypted/unaudited sensitive data; no retention/deletion policy.
- Cloud SQL without backups/PITR or HA; Spanner without key design.
- Firestore client rules trusting user-supplied tenant IDs.
- Bigtable for reporting; BigQuery for OLTP; Redis as primary storage.
- Backups never restored or tested only by checking job status.
- Ignoring storage growth and orphaned snapshots/disks.

## Review checklist

- [ ] Data classification, residency, retention, and deletion defined.
- [ ] Private access, least privilege, CMEK, audit logs enabled.
- [ ] Backups/PITR/HA/DR match RTO/RPO; restore tested.
- [ ] Schema/index/key design reviewed for access patterns and hotspots.
- [ ] Connection pools, storage/IOPS, and growth limits sized.
- [ ] Public access paths blocked; exceptions documented.
- [ ] Multi-tenant isolation and cross-tenant tests pass.
- [ ] Migration/backfill/cutover/rollback rehearsed.
- [ ] Cost drivers (storage, replicas, IOPS, backups, egress) owned.
