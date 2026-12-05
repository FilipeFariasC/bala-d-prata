# Managed Databases

Guidance for DigitalOcean Managed Databases: PostgreSQL, MySQL, MongoDB,
Valkey, Kafka, and OpenSearch. Engine features, versions, plans, and limits
differ; verify the current product matrix before committing.

## When to use managed databases

Use a managed database when you want the provider to run replication, backups,
minor patching, and failover, and when the engine/edition supports your required
extensions and features. Use a self-managed database only with a clear reason:
unsupported extension, engine version, superuser control, specialized tuning, or
a migration constraint. Self-management transfers backup, failover, and patching
risk to your team.

## Engine and feature matrix

| Engine | Typical use | Notes |
|---|---|---|
| PostgreSQL | relational/OLTP, extensions | editions differ in plans, extensions, topology |
| MySQL | relational/OLTP | managed HA and PITR where supported |
| MongoDB | document workloads | replica-set topology, managed backups |
| Valkey | cache/session/ephemeral data | not a durable system of record |
| Kafka | event streaming | plan for partitions, retention, client compatibility |
| OpenSearch | search/log analytics | index lifecycle and storage planning |

- Do not assume an engine feature exists on every plan or edition.
- Confirm supported versions, extensions, parameter access, and maintenance
  behavior in the current documentation.
- Check regional availability and whether standby/read-only nodes are offered.

## PostgreSQL editions and plan changes

DigitalOcean PostgreSQL has Standard and Advanced editions with different
capabilities.

- As of late 2026, new Standard Edition clusters cannot use plans with more than
  4 GiB of RAM or add standby or read-only nodes. The cutoff began 15 October
  2026 for new accounts and 30 November 2026 for all accounts. Existing clusters
  and other editions have different rules; verify the current matrix.
- Advanced Edition supports larger shared-CPU plans, standby nodes, and separate
  read-only standby connection pools, but exposes a limited extension set and
  omits some Standard Edition features.
- Standard Edition supports newer PostgreSQL majors for new clusters and
  defaults to a current major; older majors have end-of-life dates.
- Do not design read scaling or large production workloads on the assumption
  that a small Standard plan can grow indefinitely.

Record the edition, version, plan family, topology, and upgrade path in the
design. Re-check before a resize or major version upgrade.

## Network access and TLS

- Use **trusted sources** to restrict inbound connections to known Droplets,
  DOKS clusters, App Platform apps, tags, or CIDRs. Default to no public access.
- Prefer private VPC connectivity. Add the application's VPC egress IP or
  resource as a trusted source; do not route private traffic over public
  hostnames.
- Trusted-source rules are limited per cluster and support bulk replacement.
  Treat a bulk `replace` as destructive: it removes every rule you omit.
- Enforce TLS. For PostgreSQL use `sslmode=verify-full` with a trusted CA chain;
  avoid `disable`, and treat `require` as encryption without identity
  verification unless you have deliberately validated the certificate another
  way.
- Never disable certificate verification in application code or connection
  strings to "fix" a TLS error.
- Rotate database users and passwords on a schedule and after any suspected
  exposure. Store credentials in Secrets Manager or an external secret store.
- The default administrative user is powerful; create application users with
  only the privileges they need.

## Connection pooling (PostgreSQL)

DigitalOcean PostgreSQL clusters use PgBouncer. Pooling lets many clients share
a smaller number of backend connections, but it changes session semantics.

### Capacity

- Clusters provide **25 connections per GiB of RAM**, with **3 reserved** for
  maintenance, leaving the rest for pools and direct connections.
- The total is capped at **1,000 connections** (997 usable after the reserved
  three) once the plan is large enough. Check the current limits table; do not
  hardcode a capacity that may change.
- Each cluster supports a limited number of pools. Exceeding it requires
  support or a different topology.
- Size pools from measured concurrency and query duration, not from the maximum.
  Start around half of available connections and adjust using CPU, wait time,
  and pool queue metrics.

### Modes

| Mode | Behavior | Use when | Caution |
|---|---|---|---|
| `transaction` | backend assigned per transaction; default | most OLTP workloads | session state does not persist |
| `session` | backend held for the client session | prepared statements, advisory locks, `LISTEN`/`NOTIFY` | consumes a backend per client |
| `statement` | one statement per backend assignment | autocommit, single-statement clients | multi-statement queries fail |

- **Transaction mode is the default** and the right starting point for typical
  applications. It cannot be changed after pool creation, so choose deliberately.
- **Session mode** is required for features that depend on session state:
  server-side prepared statements, advisory locks, `LISTEN`/`NOTIFY`, temporary
  tables that outlive a transaction, and some drivers' session-level behavior.
  Session pools can exhaust connections under many idle clients.
- **Statement mode** rejects queries containing multiple statements. Do not use
  it with drivers or migration tools that batch statements.
- Application-side pools still matter. A large client pool in front of a small
  PgBouncer pool creates queueing and timeouts; align both.
- Set connection, statement, idle, and transaction timeouts. Long transactions
  hold backend connections and block pool progress.
- Monitor pool queue depth, wait time, backend utilization, and database CPU.

### Standby pools and read scaling

- On Advanced Edition clusters with standby nodes, create a separate read-only
  standby pool. The pool sends reads to standbys and rejects writes.
- On Standard Edition clusters that have standby nodes, each pool exposes
  standby connection details. This depends on the cluster having standbys;
  new Standard clusters cannot add them after the late-2026 cutoff.
- A standby pool targets either the primary or the standbys, not both. Do not
  send writes through a standby pool.
- Replication is eventually consistent. Reads from standbys can be stale, and
  consecutive reads can observe different replication positions. Use the primary
  for read-after-write guarantees.
- Standby pools share the cluster connection budget with other pools.

### DNS, failover, and reconnects

- Connect using the provided hostname, not a cached IP. Managed database DNS can
  change during failover, maintenance, or migration.
- Respect DNS TTLs. Long-lived processes and some drivers cache resolved
  addresses indefinitely; configure a bounded DNS cache or periodic refresh.
- On failover, existing connections break. Applications must reconnect with
  backoff and retry idempotent operations. Do not retry non-idempotent writes
  blindly.
- Poolers should recycle connections after failover and validate them before
  reuse. Test the failover path; a successful promotion is not a successful
  application recovery.
- Use short connect and socket timeouts so a stale endpoint fails fast.

### `pg_dump` and migrations

- Run `pg_dump` directly against the database cluster, **not through a
  transaction-mode pool**; PgBouncer transaction pooling causes dump errors.
- Use a dedicated maintenance connection or direct cluster endpoint for schema
  migrations that need session state, advisory locks, or multi-statement
  transactions.
- Make migrations idempotent, backwards-compatible, and reversible. Deploy
  expand/migrate/contract changes rather than destructive one-shot scripts.
- Test restore and migration procedures on a non-production cluster created from
  a backup or synthetic data.

## High availability and topology

- A multi-node cluster with standby nodes provides managed failover; a
  single-node cluster does not. Do not describe a single node as highly
  available.
- Failover time and connection behavior depend on engine and edition; measure
  them for your workload.
- Read-only nodes serve read traffic but do not remove the need for a primary
  write path or application retry logic.
- Cross-region disaster recovery is not automatic. Backups and replicas are
  regional unless you design and pay for more.
- Keep application connection strings, DNS, and firewall rules consistent with
  the topology. A read replica that is unreachable through trusted sources is
  not a read path.

## Backups, PITR, and restores

- Daily backups and point-in-time recovery are available for several engines;
  retention depends on plan and engine. Verify the current policy.
- Backups are not a substitute for application-level exports or logical dumps
  when you need portability or long-term retention.
- Restoring typically creates a new cluster rather than overwriting the
  existing one. Re-add read-only/standby nodes and trusted sources afterward.
- Restore into a separate VPC or account for verification, then cut over
  deliberately.
- Record RPO/RTO, backup retention, encryption, and the last successful restore
  test. Test at least quarterly or before major changes.
- Protect backups from deletion and account compromise with separate credentials
  and, where possible, a separate account or region.

## Maintenance, upgrades, and monitoring

- Configure maintenance windows with the application owner; expect brief
  failovers or connection resets during some operations.
- Read release notes before major version upgrades. Check extension and driver
  compatibility, deprecations, and rollback options.
- Monitor CPU, memory, disk, IOPS, connections, pool saturation, replication lag,
  slow queries, backup status, and failover events.
- Alert before disk exhaustion; an out-of-disk database can become read-only or
  unavailable.
- Track connection counts per user, database, and pool. A leak looks like a
  gradual climb followed by timeouts.
- Keep an audit trail of user and privilege changes.

## Terraform/OpenTofu and automation

Typical resources: `digitalocean_database_cluster`,
`digitalocean_database_db`, `digitalocean_database_user`,
`digitalocean_database_connection_pool`, and firewall/trusted-source resources.

- Pin the engine version and plan deliberately; resizing and major upgrades can
  be disruptive.
- Do not put passwords in state or outputs. Use secret references and mark
  sensitive values.
- Review plans for replacement, storage changes, and standby topology changes.
- Import existing clusters before managing them.
- Treat a trusted-source replacement as a security-sensitive change.

## Anti-patterns

- Public database access with `0.0.0.0/0` or an unnecessarily broad trusted CIDR.
- `sslmode=disable` or disabled certificate verification in production.
- Transaction pooling used with session-scoped features or `pg_dump`.
- Pool size set to the maximum with no regard for database CPU or queueing.
- Assuming a single-node cluster is highly available.
- Designing read scaling on Standard Edition standby nodes without checking the
  current edition rules.
- Long-lived clients that cache the primary IP forever.
- Restoring a backup without re-adding trusted sources, users, or standbys.
- Storing database passwords in Terraform state, app specs, or CI logs.
- No connection-leak or disk-capacity alerts.

## Review checklist

- [ ] Engine, version, edition, region, and plan match the requirement.
- [ ] Private access and trusted sources are least privilege.
- [ ] TLS is verified end to end; no verification bypass exists.
- [ ] Users and privileges are minimal; credentials are rotated and stored safely.
- [ ] Pool mode matches application semantics; session features are identified.
- [ ] Pool size, client pool, timeouts, and database capacity align.
- [ ] Standby/read topology is supported by the edition; staleness is handled.
- [ ] DNS TTL, reconnect, retry, and failover behavior are tested.
- [ ] Backups, PITR, retention, off-account copies, and restore tests exist.
- [ ] Maintenance windows, upgrades, monitoring, and alerts are owned.
- [ ] `pg_dump` and migrations bypass transaction pools where required.
- [ ] Cost includes standby nodes, storage growth, and backup retention.

## Related guidance

- `dba` for schema, query, indexing, and migration review.
- `references/networking-vpc.md` for private access and trusted sources.
- `references/app-platform.md` for bindable variables and VPC egress.
- `references/kubernetes-doks.md` for in-cluster connectivity and secrets.
- `incident` for failover and saturation diagnosis.
