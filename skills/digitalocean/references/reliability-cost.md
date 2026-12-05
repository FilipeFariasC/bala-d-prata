# Reliability and Cost

Guidance for recovery objectives, disaster recovery, capacity, and FinOps on
DigitalOcean. Reliability and cost are design tradeoffs, not separate reviews.

## Recovery objectives

For each service define:

- **RTO:** maximum acceptable time to restore service.
- **RPO:** maximum acceptable data loss measured in time.
- **Scope:** component, datacenter, region, account, or provider.
- **Owner:** who declares disaster and who executes recovery.
- **Evidence:** last restore/failover test and its result.

A service with no RTO/RPO has no basis for its backup, replication, or
multi-region spend. Write the numbers down and test against them.

## Backup and recovery matrix

| Service | Mechanism | Caveat |
|---|---|---|
| Managed database | automated backups, PITR where supported | restore creates a new cluster; re-add users/trusted sources |
| Droplet | platform backups, snapshots | platform schedule/retention; snapshot before risky change |
| Volume | snapshots | filesystem consistency; test restore |
| Spaces | replication/rclone/versioning | no built-in backup; versioning is not a backup |
| NFS | independent copy/export | verify current snapshot/backup support |
| DNS/IaC | Git + remote state | state itself must be backed up and protected |
| Secrets | secret manager replication | regional; plan recovery and rotation |

- Keep at least one copy outside the primary account or region for critical
  data. Account compromise or regional outage defeats same-account backups.
- Encrypt backups and restrict access separately from production.
- Automate backup verification: age, size, success, and restore sample.
- Document the restore order: network -> identity/secrets -> data -> compute ->
  traffic -> verification.

## Disaster recovery patterns

- **Backup and restore:** lowest cost, highest RTO. Suitable for small/internal
  services.
- **Warm standby:** pre-provisioned capacity in a second region, data replicated,
  traffic switched by DNS/global load balancer. Faster, more expensive.
- **Active/active:** both regions serve traffic; requires conflict-free data,
  idempotent writes, and careful consistency. Highest complexity.
- **Pilot light:** minimal core running, scale out on disaster. A middle ground.

Do not claim multi-region resilience without replicated data, tested failover,
and a way to avoid split-brain writes. DNS failover alone is not a DR plan.

## Capacity and failure testing

- Model peak traffic, growth, and the loss of one node or one datacenter.
- Load test representative paths, including database and external dependencies.
- Test node drain, database failover, NAT saturation, and registry unavailability
  in a non-production environment.
- Verify autoscaling reacts before users notice; provisioning is not instant.
- Run game days with explicit hypotheses and rollback.
- Record what failed and fix the system, not just the runbook.

## Cost drivers

| Driver | Control |
|---|---|
| Droplets / node pools | right-size, autoscale bounds, schedule non-prod off |
| Managed databases | plan size, standby/read nodes, storage growth, retention |
| Load balancers | consolidate sensibly; each has a cost |
| NAT Gateway | size for peak; data transfer and idle capacity |
| Volumes/snapshots | delete orphans, prune snapshots, right-size |
| Spaces | storage class, lifecycle, versioning, CDN/transfer |
| CDN | cache hit ratio, origin egress, invalidation strategy |
| Registry | retention, garbage collection, plan tier |
| Backups | retention vs RPO; test before extending |
| Data transfer | region placement, CDN, NAT, cross-region replication |

Verify current prices in the catalog; do not budget from stale numbers.

## FinOps practices

- Tag resources with owner, environment, service, and cost center. Enforce tags
  in IaC and review untagged spend.
- Set billing alerts and budgets; review projected spend weekly or monthly.
- Establish unit economics: cost per request, per tenant, per active user, or per
  job. Total spend alone hides regressions.
- Review the largest cost drivers and the fastest-growing ones, not just the
  total.
- Right-size from utilization data; sustained low utilization is a resize
  candidate, not an autoscaling problem.
- Cap autoscaling maximums; a runaway maximum is a budget incident.
- Schedule non-production shutdowns and delete ephemeral environments.
- Use lifecycle rules and retention for logs, snapshots, images, and objects.
- Reconcile orphaned resources after deletions: volumes, reserved IPs, load
  balancers, snapshots, registries, NAT gateways.
- Include data transfer and request costs in architecture reviews; they often
  dominate at scale.

## Reliability versus cost

- High availability costs money: standby databases, multiple nodes, redundant
  NAT, cross-region copies. Match spend to the stated objective.
- A single-node service can be the right choice for internal tooling; label it
  honestly and accept the outage risk.
- Multi-region is rarely justified by "best practice" alone. Require a business
  continuity or latency reason.
- Over-provisioning is not resilience; it hides capacity problems and wastes
  money. Autoscaling with headroom is usually better.
- Cheap storage tiers are not cheap if retrieval latency or minimum durations
  break the workload.

## Review cadence

- **Per change:** cost delta in the IaC plan; backup/restore impact; new failure
  domains.
- **Monthly:** spend vs budget, untagged resources, idle capacity, backup
  success.
- **Quarterly:** restore/failover test, RTO/RPO validation, retention review,
  orphan cleanup.
- **Annually or on major change:** DR strategy, region choices, provider
  dependencies, reserved/commit alternatives where offered.

## Anti-patterns

- No RTO/RPO, but a multi-region architecture "for safety".
- Backups in the same account/region with the same credentials.
- Never testing restore or failover.
- Autoscaling with no maximum or a maximum beyond dependency capacity.
- Non-production running 24/7 at production size.
- Untagged resources and no owner for cost review.
- Ignoring data transfer, NAT, CDN, and snapshot costs.
- Deleting "unused" resources without checking DNS, IaC, or backups.
- Buying HA for a service whose database is still a single node.
- Optimizing a small cost while a larger driver grows unchecked.

## Review checklist

- [ ] RTO/RPO defined per service and matched by architecture.
- [ ] Backups exist, are encrypted, off-account/region where required, and tested.
- [ ] Restore order and ownership are documented.
- [ ] Failover and capacity have been tested, not assumed.
- [ ] Cost drivers are attributed with tags and reviewed.
- [ ] Autoscaling bounds and non-production schedules are set.
- [ ] Storage lifecycle and retention are enforced.
- [ ] Orphaned resources are reconciled.
- [ ] Unit economics are tracked, not just total spend.
- [ ] Reliability spend matches the stated business objective.

## Related guidance

- `references/observability.md` for signals and alerts.
- `references/managed-databases.md` for database backup/failover specifics.
- `references/spaces-object-storage.md` and `references/volumes-nfs.md` for
  storage durability.
- `references/iac-opentofu.md` for cost review in plans.
- `incident` for recovery execution and postmortems.
