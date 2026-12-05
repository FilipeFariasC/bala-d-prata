# Volumes and Network File Storage

Guidance for DigitalOcean block storage (Volumes) and Network File Storage
(NFS), including Kubernetes CSI usage, snapshots, and failure behavior.

## Choosing storage

| Option | Model | Use when | Avoid when |
|---|---|---|---|
| Volumes | network block device | single-writer filesystem, database data dir | multiple writers, shared files |
| NFS | managed POSIX share | shared config, uploads, ML datasets, RWX | low-latency DB storage, no mount-failure plan |
| Spaces | object storage | assets, backups, logs, static content | POSIX filesystem, rename/locking |
| Local disk | ephemeral | cache, scratch | durable data |

State the access pattern first. Most "shared disk" requests are better served by
object storage or a database.

## Volumes

- Volumes are network-attached block storage for Droplets and supported DOKS CSI
  workloads.
- Attach a volume to one Droplet at a time for a normal filesystem. For shared
  access, use NFS or an application-level design.
- A volume is datacenter-scoped. It can only attach to a Droplet in the same
  datacenter; plan replacement and migration accordingly.
- Volumes are independent of the Droplet lifecycle, but they are not a backup.
- The first attach typically formats the volume. Do not reformat a volume that
  contains data; confirm the device path and filesystem before running mkfs.
- Growing a volume is supported; shrinking is not. Plan capacity and filesystem
  growth (the filesystem may need to be expanded separately).
- Keep the filesystem healthy: monitor inodes, disk space, and I/O latency.
- Use encryption at rest as a baseline and application-level encryption for
  sensitive data where the threat model requires it.

## Volume snapshots

- Snapshots capture a point-in-time volume state and can be used to create a new
  volume.
- Snapshot before upgrades, migrations, and risky data changes.
- Snapshot consistency depends on the filesystem and application. Quiesce writes
  or use application-consistent backups for databases.
- Snapshots are regional and stored separately from the live volume; verify
  retention, cost, and cross-region copy options.
- A snapshot is not a full backup strategy. Keep an independent copy and test
  restore into a separate volume/Droplet.
- Delete old snapshots deliberately; they accumulate cost.

## NFS

Network File Storage provides managed POSIX-compliant shared storage for
Droplets, DOKS, and App Platform where supported.

- Use NFS for shared files that genuinely need POSIX semantics: shared uploads,
  configuration, model artifacts, and multi-pod read/write datasets.
- Mount targets and exports are VPC-scoped. Restrict access with VPC, Cloud
  Firewalls, and export permissions; do not expose NFS to the public internet.
- Plan UID/GID mapping and root-squash behavior. A mismatch causes permission
  errors that look like application bugs.
- Test throughput and latency for the workload. NFS is not a local disk and is
  not appropriate for a latency-sensitive database data directory.
- Design for mount failure: a hard mount can block processes indefinitely. Use
  health checks, timeouts, and application behavior that fails safely. Avoid
  `soft` mounts for writes unless you accept silent data corruption risk.
- Do not assume NFS provides snapshots, replication, or backup. Verify current
  features and back up important data independently.
- Mount at boot with the correct options and a dependency order; a missing mount
  should not cause a service to write to the underlying empty directory.
- Monitor mount health, latency, and capacity.

## Kubernetes CSI

- DOKS uses CSI drivers for block volumes and NFS. Use the appropriate
  StorageClass and access mode.
- `ReadWriteOnce` block volumes attach to one node. `ReadWriteMany` requires NFS
  or another shared filesystem.
- Set reclaim policy deliberately. `Delete` removes the underlying volume with
  the PVC; `Retain` preserves it for manual recovery.
- Use StatefulSets for stable identity and volume binding where appropriate.
- Do not run a replicated database on a single RWO volume and assume failover;
  the volume follows the pod only if the storage driver and node allow it.
- Test pod rescheduling and node drain with the volume attached. A volume stuck
  attached to a failed node can block recovery.
- Back up application data with a tool that quiesces the application; volume
  snapshots alone may be crash-consistent at best.

## Performance and capacity

- Measure IOPS, throughput, and latency under realistic load. Volume and NFS
  performance vary by size and platform limits.
- Leave free space; full filesystems degrade and can corrupt application state.
- Watch for I/O wait, queue depth, and latency, not just capacity.
- Separate high-churn data (logs, temp) from durable data to reduce snapshot and
  backup cost.
- Use object storage for large immutable artifacts when POSIX semantics are not
  required.

## Security

- Restrict volume and NFS access to the intended VPC and hosts.
- Encrypt sensitive data at the application layer and manage keys outside the
  storage system.
- Do not store secrets in world-readable files on a shared NFS mount.
- Audit mount and export changes; an overly broad NFS export is a data exposure.
- Back up with the same access controls as production data; backups are sensitive.
- Delete volumes and snapshots securely according to the data retention policy.

## Cost

- Volumes bill for provisioned capacity, not used bytes. Right-size and monitor
  growth.
- Snapshots bill for stored data; prune old and orphaned snapshots.
- NFS bills for provisioned capacity/performance; idle shares are waste.
- Orphaned volumes after Droplet or cluster deletion are a common leak. Tag and
  reconcile them.
- Cross-region copies and data transfer add cost; include them in DR design.

## Terraform/OpenTofu

Typical resources: `digitalocean_volume`, `digitalocean_volume_attachment`,
`digitalocean_volume_snapshot`, and the NFS resources supported by the current
provider; Kubernetes storage is usually managed with Kubernetes manifests.

- Pin the provider and review plans for volume replacement; replacement can mean
  data loss.
- Use `prevent_destroy` for stateful volumes where appropriate.
- Do not put volume contents or secrets in state.
- Import existing volumes before managing them.
- Keep attachment and filesystem initialization out of destructive automation.

## Anti-patterns

- Multiple Droplets writing the same block volume as a shared filesystem.
- Reformatting a volume that contains data.
- Database data directory on NFS or object storage.
- Hard-mounted NFS with no health check or failure plan.
- Assuming a volume snapshot is an application-consistent backup.
- `Delete` reclaim policy on data that cannot be recreated.
- Orphaned volumes and snapshots after environment deletion.
- Public NFS exports or broad firewall rules.
- No capacity or inode alerts.

## Review checklist

- [ ] Access pattern matches the storage type (block, shared, object).
- [ ] Region/datacenter placement is valid for attachment.
- [ ] Filesystem, mount options, UID/GID, and boot ordering are correct.
- [ ] Snapshots/backups are application-consistent and restore-tested.
- [ ] CSI access mode and reclaim policy match the workload.
- [ ] NFS is VPC-restricted, monitored, and has a mount-failure plan.
- [ ] Capacity, IOPS, and latency are monitored with alerts.
- [ ] Encryption and key management meet the data classification.
- [ ] Orphaned volumes/snapshots are cleaned up and costs reviewed.
- [ ] Stateful resources have `prevent_destroy` or an equivalent safeguard.

## Related guidance

- `references/compute-droplets.md` for host storage and snapshots.
- `references/spaces-object-storage.md` for object storage.
- `references/kubernetes-doks.md` for CSI and pod scheduling.
- `dba` for database storage and backup consistency.
