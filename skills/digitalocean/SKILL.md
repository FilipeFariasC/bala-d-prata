---
name: digitalocean
description: "Design, review, and audit DigitalOcean cloud architectures, Infrastructure as Code (OpenTofu), App Platform apps, Managed Kubernetes (DOKS), Managed Databases, Spaces, and VPC networking using cloud-native reliability, security, and cost-efficiency best practices. Trigger when designing DigitalOcean topologies, reviewing Terraform modules, sizing Droplets/DOKS nodes, or troubleshooting VPC routing, load balancers, and database connection pooling."
---

# DigitalOcean

Senior guidance for designing, reviewing, and operating DigitalOcean architectures. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`. Pair with `cloud-security`, `network`, `kubernetes`, `dba`, `infrastructure-as-code`, and `containers` where those concerns dominate.

## Operating contract

1. **Inventory before design.** Establish accounts, teams, regions, VPCs, compute, data stores, traffic paths, IaC, and owners before proposing changes.
2. **Region and datacenter are architecture decisions.** Features, VPC attachment, database placement, and App Platform region mappings differ by location; verify availability instead of assuming parity.
3. **Private by default.** Prefer VPC paths, private database access, trusted sources, and Cloud Firewalls; expose public ingress only through controlled endpoints.
4. **Managed before self-managed.** Use App Platform, DOKS, Managed Databases, Spaces, and NFS where they satisfy the requirement; justify every self-operated control plane or database.
5. **Failure domains are explicit.** State what fails, what survives, how traffic reroutes, and what the recovery objective is. Do not imply high availability from a single node or single datacenter.
6. **Security is layered.** Teams/RBAC, MFA, scoped tokens, secret management, host hardening, network policy, TLS, and audit logging are separate controls that must all hold.
7. **IaC is the source of truth.** Console changes are drift. Review plans, protect state, tag ownership, and keep destructive changes separate and reversible.
8. **Cost is an architectural property.** Right-size, cap autoscaling, use lifecycle policies, and remove orphaned resources; measure unit economics rather than guessing.
9. **Changes are reversible.** Prefer additive, staged rollouts; define rollback, data safety, and verification before applying.
10. **Review is read-only by default.** Implementation requires explicit scope, local validation, and a rollback path.

## Workflow

1. **Inventory.** Accounts, teams, regions, VPCs, Droplets, App Platform apps, DOKS clusters, databases, Spaces, volumes, registries, DNS, firewalls, load balancers, and IaC. Run `scripts/detect-digitalocean-stack.sh` for local signals.
2. **Classify.** New design, review, change, incident, migration, or cost/security audit. The classification sets the evidence bar.
3. **Model.** Workloads, data classification, traffic and trust flows, latency, availability targets, recovery objectives, team ownership, and budget.
4. **Select.** Choose the lowest-complexity service that meets the requirement; record why alternatives were rejected.
5. **Design controls.** Network segmentation, identity, secrets, encryption, health checks, backups, observability, quotas, and cost guardrails.
6. **Validate.** Format and validate IaC, review plans, run unit/contract tests, check policies, and verify with a non-production account where required. Local-first limits apply; see below.
7. **Document.** Decision record, topology diagram, data-flow and trust boundaries, runbook, rollback, and known limitations.

## Architecture foundations

- **Region versus datacenter.** DigitalOcean regions can map to multiple datacenters; some resources are regional while VPCs, Droplets, and databases are datacenter-scoped. App Platform and VPC attachment depend on that mapping. Confirm the mapping before designing cross-service private connectivity.
- **Availability.** Managed control planes and multi-node database clusters remove some single points of failure, but application design must still tolerate node loss, dependency failure, and datacenter loss where the objective requires it.
- **Environments.** Separate production and non-production by team/project and VPC; do not share databases, Spaces buckets, registry credentials, or tokens across environments.
- **Naming and ownership.** Use consistent names and tags for owner, environment, service, and cost center. Tags drive cleanup and chargeback; untagged resources become orphans.
- **Reference topologies.** Single-region App Platform plus Managed Database; DOKS plus load balancer, registry, and managed data; Droplet autoscale pool plus Spaces/CDN; multi-region only with an explicit data and failover design.
- **Data residency and retention.** Record where data is stored, replicated, backed up, and served from CDN. Confirm legal and contractual constraints before selecting a region.
- **Evolution.** DigitalOcean capabilities change frequently. Re-check current documentation for feature availability, limits, and preview status; do not treat a preview feature as a production dependency without an exit plan.

## Compute (Droplets)

| Family | Use when | Watch |
|---|---|---|
| Shared CPU | bursty, small services, dev/test | CPU steal under sustained load |
| Dedicated CPU | latency-sensitive or steady CPU | cost per core |
| General purpose | balanced web/API workloads | memory headroom |
| Memory/CPU optimized | databases, caches, batch, analytics | match engine guidance |
| GPU | inference, training, rendering | quota, drivers, utilization |
| Autoscale pools | stateless workers behind a load balancer | min/max, scaling metrics, draining |

- Prefer images you can rebuild; patch via a documented pipeline, not manual SSH drift.
- Use cloud-init for bootstrap only; never embed long-lived secrets in user data.
- Enable backups and test restores; snapshots are not a backup strategy by themselves.
- Attach Droplets to the correct VPC, use private IPs for service-to-service traffic, and restrict SSH by Cloud Firewall and trusted sources.
- Place stateful workloads on Volumes or managed services, not ephemeral disk.
- Details: `references/compute-droplets.md`.

## App Platform

- Components: services, static sites, workers, jobs, and functions where available. Each component has its own build, run, instance size, and scaling policy.
- Environment variables support plain and secret types with run-time, build-time, or combined scopes. Prefer secret stores and bindable database variables over copied credentials.
- Ingress rules and CORS are application contracts; make host/path routing, headers, and allowed origins explicit.
- Health checks must reflect real readiness, not just process liveness. Set termination drain time to exceed in-flight request duration.
- Autoscaling uses CPU, request, or duration metrics with minimum and maximum instance counts; cap maximums to control cost and dependency load.
- Apps can attach to a VPC in the matching datacenter, enabling private access to databases, Droplets, and DOKS. VPC attachment and dedicated egress IPs are mutually exclusive. Functions are not supported on the VPC path.
- App Platform local filesystems are ephemeral and size-limited; use Spaces, NFS, or a database for persistence.
- Details: `references/app-platform.md`.

## Managed Kubernetes (DOKS)

- The control plane is managed and highly available; worker capacity, node pool design, and workload resilience remain your responsibility.
- Use multiple node pools by workload class, taints/tolerations, requests/limits, PodDisruptionBudgets, and topology-aware scheduling where the cluster supports it.
- Enable cluster autoscaling with sane minimums and maximums; plan surge capacity for upgrades and scaling events.
- Isolated worker nodes remove public IPv4 addresses and require a VPC NAT Gateway as the VPC default gateway plus Kubernetes 1.36 or later; the control plane endpoint remains public unless separately restricted.
- Integrate DOCR for private images, CSI volumes for block storage, NFS for shared POSIX storage, and Secrets Manager or an external secret store for credentials.
- Apply NetworkPolicies, RBAC, admission controls, and image provenance checks; do not rely on the VPC alone for pod-to-pod segmentation.
- Details: `references/kubernetes-doks.md`.

## Managed databases

- Engines include PostgreSQL, MySQL, MongoDB, Valkey, Kafka, and OpenSearch; feature availability, versions, and plan families differ by engine and edition.
- Use trusted sources and private VPC access; never expose a database to the public internet when a private path exists.
- Enforce TLS and verify the server certificate; do not disable verification to make a client connect.
- PostgreSQL clusters use PgBouncer pools with a connection budget derived from RAM. Transaction mode is the default; session mode is required for session-scoped features; statement mode rejects multi-statement queries. Use `pg_dump` directly against the cluster, not through a transaction pool.
- Standby/read-only topology and maximum plan size depend on engine and edition. Standard Edition PostgreSQL has restricted larger plans and standby/read-only additions as of late 2026; verify the current matrix before designing read scaling.
- Define backup retention, PITR expectations, maintenance windows, and restore tests. A backup that has never been restored is an assumption.
- Details: `references/managed-databases.md`.

## Networking and VPC

| Primitive | Purpose | Key constraint |
|---|---|---|
| VPC | private, regional network | datacenter-scoped; non-overlapping CIDRs |
| VPC-local resolver | internal DNS at the second-to-last address | configure clients explicitly |
| VPC peering | private cross-VPC connectivity | route and CIDR planning required |
| NAT Gateway | centralized egress with static IP | default gateway plus route configuration |
| Cloud Firewall | stateful host/network filtering | applies to public and VPC traffic |
| VPC subnets/routes | finer segmentation | public preview; verify support and limits |
| Private database access | DB over VPC | trusted sources and app VPC egress IPs |

- Default deny inbound; allow only required sources, ports, and protocols. Document each exception and its owner.
- Prevent overlapping CIDRs across peered VPCs and connected on-premises networks.
- Use the VPC resolver or a controlled forwarding design; avoid hardcoding public resolver IPs in private workloads.
- For App Platform, add the app's VPC egress private IP to database trusted sources; do not use public hostnames for private paths.
- Details: `references/networking-vpc.md`, `references/load-balancers-dns.md`.

## Load balancing and DNS

- Choose regional load balancers for in-region traffic and global load balancers only when multi-region failover is a real requirement.
- Health checks must test a dependency-aware readiness endpoint; tune interval, timeout, thresholds, and draining to the application.
- Terminate TLS with managed certificates where possible; define HTTP-to-HTTPS redirect, minimum TLS, and cipher policy.
- Preserve client identity only through trusted proxy hops; configure forwarded headers deliberately.
- DNS changes are production changes: lower TTLs before cutovers, avoid apex CNAME mistakes, and keep record ownership explicit.
- Details: `references/load-balancers-dns.md`, `references/dns.md`.

## Storage and content delivery

- **Spaces:** S3-compatible object storage with optional CDN, bucket policies, CORS, lifecycle rules, versioning, and cold storage tiers. It has no built-in backup; replicate critical buckets.
- **Volumes:** network block storage for Droplets and supported DOKS CSI use; snapshot and resize deliberately.
- **NFS:** managed POSIX shared storage for Droplets, DOKS, and App Platform where supported; design for latency and mount failure.
- Choose object storage for unstructured assets, block storage for single-writer filesystems, and NFS only for genuine shared-file semantics.
- Details: `references/spaces-object-storage.md`, `references/volumes-nfs.md`.

## Security and identity

- Use Teams with least-privilege roles, MFA for every human, and separate automation identities. Avoid personal tokens in shared pipelines.
- Scope API tokens to the minimum actions and resources; rotate on a schedule and immediately on suspicion.
- Store secrets in Secrets Manager or an external manager; never commit them to IaC, app specs, user data, container images, or CI logs.
- Harden hosts: minimal images, SSH keys only, no password root login, patching, host firewall, and endpoint monitoring.
- Encrypt in transit and at rest; verify TLS rather than disabling it. Restrict egress where the workload allows.
- Enable audit/activity logging and alert on token creation, firewall changes, database exposure, and destructive actions.
- Details: `references/security-identity.md`, `cloud-security/references/digitalocean.md`.

## IaC and delivery

- Use the DigitalOcean Terraform/OpenTofu provider with pinned versions and a locked provider cache.
- Store state remotely with encryption and locking appropriate to the backend; never commit state or plan files containing secrets.
- Keep modules small: network, cluster, database, app, storage. Pass environment-specific values from outside.
- Review plans for replacement, public exposure, deletion protection, and secret leakage. Apply from CI with an approved identity, not from laptops.
- Import existing resources before managing them; do not recreate production by accident.
- Details: `references/iac-opentofu.md`.

## Observability, reliability, and cost

- Instrument the user path: DNS, load balancer, app, database, queue, object storage. Define SLIs and alerts for latency, errors, saturation, and failed dependencies.
- Monitor database connections, storage, replication lag, backup success, and pool saturation; monitor node pressure, evictions, and certificate expiry.
- Test restores, failover, and rollback. Record RTO/RPO and the last verification date.
- Cost drivers: compute uptime, node pool baseline, managed database size and standby nodes, load balancers, volumes/snapshots, Spaces storage and transfer, CDN, NAT gateways, and registry storage.
- Tag resources, review idle capacity, cap autoscaling, expire old snapshots and images, and schedule non-production shutdowns.
- Details: `references/observability.md`, `references/reliability-cost.md`.

## Local-first validation

DigitalOcean has no comprehensive local emulator. Do not claim a full offline integration test for provider behavior.

- Run the detector, shell checks, formatting, `terraform validate`/`tofu validate`, policy checks, and unit tests with fakes locally and offline.
- Keep provider-dependent plans and applies in a dedicated non-production account with synthetic data, isolated credentials, and a documented teardown.
- Do not put production data, production tokens, or production state into local tests or CI.
- Record this exception explicitly in test documentation; real plan/staging validation belongs to a sandbox team and is outside the default local test run.
- See `instructions/local-first/AGENTS.md` and `references/audit-checklist.md`.

## Anti-patterns

- Public databases or management ports "temporarily" opened to `0.0.0.0/0`.
- A single Droplet or single-node database described as highly available.
- App Platform local disk used for uploads or session state.
- Session pooling by default, or `pg_dump` through a transaction pool.
- Assuming all regions support every product, size, or VPC mapping.
- Manually editing firewall, DNS, or app settings outside IaC.
- Long-lived personal API tokens in CI or application code.
- Unbounded autoscaling and untagged resources with no owner.
- Spaces treated as a backup target without replication or restore tests.
- Isolated DOKS workers without a correctly sized default NAT Gateway.
- Load balancer health checks that only test process liveness.
- Cost reviews that ignore data transfer, snapshots, and idle non-production capacity.

## References

- `references/architecture.md` - reference topologies, regions, environments, failure domains.
- `references/compute-droplets.md` - Droplet families, images, autoscaling, hardening.
- `references/app-platform.md` - app specs, components, env scopes, VPC, scaling.
- `references/kubernetes-doks.md` - node pools, autoscaling, isolated workers, storage, upgrades.
- `references/managed-databases.md` - engines, HA, pooling, backups, TLS, editions.
- `references/networking-vpc.md` - VPC, peering, NAT, resolver, firewalls, subnets.
- `references/load-balancers-dns.md` - regional/global LBs, health checks, TLS, traffic.
- `references/dns.md` - zones, records, TTLs, cutover, troubleshooting.
- `references/spaces-object-storage.md` - buckets, policies, CDN, CORS, lifecycle, cold storage.
- `references/volumes-nfs.md` - block storage, snapshots, NFS, CSI, mount failure.
- `references/container-registry.md` - DOCR, retention, CI integration, DOKS pulls.
- `references/security-identity.md` - Teams, RBAC, tokens, secrets, firewalls, audit.
- `references/iac-opentofu.md` - provider, state, modules, plan review, drift.
- `references/observability.md` - metrics, logs, alerts, SLOs, dashboards.
- `references/reliability-cost.md` - backup/DR, capacity, FinOps, cleanup.
- `references/troubleshooting.md` - systematic diagnosis of common DO failures.
- `references/audit-checklist.md` - review checklist, report format, evidence.
- `scripts/detect-digitalocean-stack.sh` - read-only local signal inventory.

## Audit checklist summary

- **Architecture:** region/datacenter mapping valid; HA claim matches topology; environments isolated; data residency and retention documented.
- **Network:** VPC attached; no overlapping CIDRs; default-deny firewalls; private DB access; NAT sized; resolver configured; peering routes verified.
- **Identity and secrets:** MFA; least-privilege roles; scoped rotating tokens; no secrets in code/state/user data; audit logging enabled.
- **Data:** TLS verified; trusted sources restricted; backups and PITR configured; restore tested; pool mode and size appropriate.
- **Compute:** patching, backups, SSH restrictions, resource limits, autoscale caps, no public admin ports.
- **Kubernetes:** RBAC, NetworkPolicy, PDBs, requests/limits, image provenance, upgrade plan, isolated-worker NAT readiness.
- **Storage:** lifecycle rules, versioning where needed, CORS/policy least privilege, replication for critical buckets, snapshot retention.
- **Delivery:** pinned providers, remote state, reviewed plans, drift detection, rollback path, CI identity separation.
- **Operations:** SLOs and alerts, dashboards, on-call ownership, runbooks, cost tags, idle-resource cleanup.

## Review output format

Use this structure for a review or audit:

```markdown
## Summary
Overall risk and scope; what was and was not reviewed.

## Findings
### [Severity] Title
- Evidence: file/resource/observation.
- Impact: failure, exposure, or cost consequence.
- Recommendation: concrete change and tradeoff.
- Verification: how to prove the fix.

## Assumptions and open questions
Unknowns that could change the conclusion.

## Validation performed
Commands, plans, tests, and environments used.

## Residual risk
Accepted risks with owner and review date.
```

Severity: **Critical** (active exposure/data loss), **High** (likely outage or breach),
**Medium** (degraded resilience or cost), **Low** (hygiene). Never report a
pass/fail verdict without evidence.
