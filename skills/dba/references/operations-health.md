# Operations and Health

## Backups and recovery

- Automated backups with retention policy; verify restore regularly.
- PITR/WAL/binlog archiving where required; test RPO/RTO.
- Encrypt backups; restrict access; audit restores.
- Document backup owner, schedule, and restore runbook.

## Replication and failover

- Monitor replication lag, failover health, and read-replica freshness.
- Understand read-after-write consistency; route writes to primary.
- Test failover runbooks; define RTO/RPO.

## Maintenance

- **Bloat/vacuum (Postgres):** monitor dead tuples, autovacuum, table/index bloat.
- **Statistics:** stale stats cause bad plans; ensure analyze/autostats.
- **Fragmentation/reindex:** engine-specific; schedule carefully.
- Audit should report symptoms; do not run maintenance commands.

## Connections and capacity

- Monitor connection count, saturation, pool wait, idle-in-tx.
- Set max connections appropriately; use pooler (PgBouncer/proxy) when needed.
- Track disk, IOPS, CPU, memory, buffer/cache hit ratio, temp files.

## Observability

- Slow query log with thresholds; redact parameters.
- Metrics: latency p95/p99, throughput, errors, lock waits, deadlocks, replication lag, bloat, connections.
- Alerts actionable with owner/runbook.

## Managed DBs

- Understand provider limits: storage growth, IOPS, max connections, maintenance windows, failover behavior, extensions.
- Enable automated backups, encryption, minor upgrade policy as appropriate.
- Cost/FinOps: right-size, storage/IOPS, replicas, backup retention, idle instances. Cross-reference `cloud-security` and `devsecops`.