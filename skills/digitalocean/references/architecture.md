# Architecture

DigitalOcean architecture guidance for new designs and reviews. It complements
`references/networking-vpc.md`, `references/security-identity.md`, and
`references/reliability-cost.md`. Apply repository rules first.

## Region and datacenter model

DigitalOcean products do not all share the same placement model. Confirm the
current model before drawing a topology.

- **Regions** are the user-facing location choice (for example, a city code).
  Latency, data residency, product availability, and price vary by region.
- **Datacenters** are the underlying facilities. VPCs, Droplets, and managed
  databases are datacenter-scoped. A region can map to more than one datacenter.
- **App Platform regions** abstract datacenters. An app connects to a VPC in one
  specific datacenter for its region; a mismatch is rejected at deploy time.
- **Global or multi-region services** such as DNS and CDN have a different
  failure and consistency model than regional compute and data.
- **Feature availability is uneven.** GPU sizes, database editions, isolated
  worker nodes, NFS, and preview features may be limited to specific regions or
  accounts. Verify the current catalog and do not infer parity.

Design rule: write down the region, the datacenter mapping, and the resources
that must be co-located. A topology that looks correct on a region map can still
fail because two resources are in different datacenters.

## Reference topologies

| Topology | Use when | Main tradeoff |
|---|---|---|
| App Platform + Managed Database + Spaces/CDN | small teams, HTTP services, fast delivery | less runtime control, platform limits |
| DOKS + load balancer + DOCR + Managed Database | container platforms, custom operators | operational complexity, node cost |
| Droplet autoscale pool + load balancer + Spaces | legacy or custom runtimes, full host control | patching and hardening are yours |
| Droplets + VPC + NAT Gateway + private DB | predictable private network, mixed workloads | route and NAT management |
| Multi-region active/passive | strict recovery objectives | duplicated data and failover complexity |

Start with one region and one production environment unless a documented
requirement demands more. Multi-region adds replication, consistency, DNS
failover, and cost problems that are easy to underestimate.

## Environments and accounts

- Separate production, staging, and development by team or project, VPC, and
  credentials. Prefer separate accounts for strong production isolation.
- Never share databases, Spaces buckets, registries, tokens, or Terraform state
  across environments.
- Use synthetic or anonymized data outside production. Production data must not
  flow into development or test.
- Give each environment an owner, budget, and cleanup policy. Non-production
  capacity left running is a recurring cost leak.
- Keep staging as production-like as the budget allows, especially for network
  paths, TLS, database editions, and instance families.

## Failure domains

State the failure model explicitly:

- **Process/container:** restarted by the platform or orchestrator; in-flight
  requests must drain.
- **Node/Droplet:** workloads must reschedule or be replaced; state must not live
  only on local disk.
- **Database primary:** managed failover promotes a standby where the engine and
  edition support it; connection strings and retry behavior must tolerate it.
- **Datacenter:** a regional service outage can take VPC, compute, and data
  together. Multi-region is the only mitigation, and it must be designed.
- **Dependency:** DNS, registry, object storage, identity, and external APIs are
  failure domains too; add timeouts, retries with backoff, and circuit breakers.
- **Control plane:** a managed Kubernetes control plane is highly available, but
  the cluster API endpoint can still be unreachable; workloads should keep
  running and reconcile later.

High availability is a property of the whole path. A standby database behind a
single app instance is not highly available.

## Trust zones and traffic

Use consistent zones across designs:

| Zone | Contains | Default |
|---|---|---|
| Edge | DNS, CDN, load balancer, WAF/proxy | public, TLS terminated |
| Application | App Platform, DOKS ingress, Droplets | private egress, limited ingress |
| Data | databases, volumes, NFS, object storage | no public ingress |
| Management | bastion, CI runners, operators | restricted source, audited |

Draw both ingress and egress. Serverless and managed platforms often originate
traffic from shared or platform-managed addresses unless dedicated egress is
configured. For App Platform, VPC attachment and dedicated egress IPs are
mutually exclusive.

## Data architecture

- **Managed database:** transactional data, relational integrity, queries,
  backups, and point-in-time recovery where supported.
- **Spaces:** unstructured objects, assets, backups, logs, and static content;
  S3-compatible but not a filesystem.
- **Volumes:** block storage for a single writer, filesystems, and DOKS CSI use.
- **NFS:** shared POSIX semantics across multiple consumers where supported.
- **Caches/queues:** use the appropriate managed engine; do not treat a database
  as a queue without understanding locking and retention.

For each data store record: classification, owner, region, retention, backup and
restore method, encryption, access path, and deletion procedure.

## Naming, tagging, and ownership

- Use a predictable name scheme: environment-service-role-region.
- Tag resources with owner, environment, service, cost center, and data class.
- Tags enable cleanup and cost review but are not a security boundary.
- Record the team and on-call owner for every production resource.
- Keep a resource inventory generated from IaC or the API; do not rely on memory.

## Decision records

For significant choices, record:

- Requirement and constraints (latency, compliance, budget, team skills).
- Options considered, including the do-nothing option.
- Selected option and why.
- Failure model, rollback, and migration path.
- Known limitations and the date they must be re-checked.

## Anti-patterns

- Assuming every region supports every product, plan, or VPC mapping.
- Calling a single Droplet or single-node database highly available.
- Sharing one VPC and one database across all environments.
- Designing multi-region without a data replication and failover plan.
- Ignoring platform-managed egress behavior when designing allowlists.
- Treating preview features as long-term production commitments.
- Drawing a diagram with no owner, region, or data flow.
- Selecting a service before stating the requirement and tradeoff.

## Review checklist

- [ ] Region and datacenter mapping documented and valid for every component.
- [ ] Product and plan availability verified for the selected region.
- [ ] Environment isolation covers network, data, identity, and state.
- [ ] Failure domains and recovery objectives are explicit.
- [ ] Ingress and egress paths, including platform egress, are drawn.
- [ ] Data stores have owner, classification, retention, and restore method.
- [ ] Naming and tags support ownership, cleanup, and cost reporting.
- [ ] Significant decisions have an ADR with alternatives and limitations.
- [ ] Preview or single-region dependencies have an exit plan.

## Related guidance

- `network` for CIDR, routing, and segmentation fundamentals.
- `cloud-security` for threat modeling and control baselines.
- `infrastructure-as-code` for module and state boundaries.
- `references/compute-droplets.md`, `references/app-platform.md`, and
  `references/kubernetes-doks.md` for service selection.
