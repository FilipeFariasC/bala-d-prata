# Managed Kubernetes (DOKS)

Guidance for designing and reviewing DigitalOcean Kubernetes clusters, node
pools, networking, storage, and upgrades. Apply the `kubernetes` skill for
workload-level detail.

## Cluster model

- DigitalOcean manages the control plane, including availability and patching.
  You own worker nodes, workloads, add-ons, and cluster configuration.
- The control plane endpoint is public by default. Restrict it with a control
  plane firewall where the feature is available; isolated worker nodes do not
  make the API server private.
- Clusters are regional. Node pools run in the cluster's region and VPC.
- Kubernetes versions follow the upstream release cadence with DigitalOcean
  patch suffixes. Stay within supported versions and plan upgrades before
  end-of-life.

## Node pools

- Use separate pools for workload classes (general services, memory-heavy,
  batch, GPU) with labels and taints.
- Set resource requests and limits per workload; node sizing without requests
  leads to overcommit and eviction.
- Keep system and application workloads separated where taints and tolerations
  allow.
- Use multiple nodes for availability; a single-node pool is a single failure
  domain for scheduling and drains.
- Define PodDisruptionBudgets and graceful termination. Node drains must not take
  the last healthy replica.
- Pin critical DaemonSets and node-local agents to appropriate pools.
- Label pools by capacity type and lifecycle so scheduling is predictable.

## Autoscaling and capacity

- Enable node pool autoscaling with minimum and maximum bounds. The maximum is a
  cost and blast-radius control.
- Install and tune the cluster autoscaler or platform equivalent; verify it can
  scale up before pods are pending too long and scale down without disrupting
  workloads.
- Account for pod startup, image pull, and node provisioning time in capacity
  planning. Autoscaling is not instant.
- Keep headroom for one node failure and for surge during upgrades.
- Use Horizontal Pod Autoscalers for stateless services; use queue depth or
  custom metrics for workers. Do not scale on CPU when the bottleneck is I/O.
- Watch for unschedulable pods, pending pods, evictions, and nodes stuck in
  NotReady. These are capacity signals, not just scheduling noise.

## Isolated worker nodes

Isolated worker nodes remove public IPv4 addresses from workers and route
outbound traffic through a VPC NAT Gateway.

Requirements and consequences:

- Kubernetes 1.36 or later, verified in the current documentation.
- A VPC NAT Gateway in the cluster VPC, configured as the VPC default gateway.
  Self-managed NAT on Droplets is not supported for this feature.
- `isolated_workers = true` at cluster creation; it cannot be enabled later.
- Nodes have private IPv4 only. The control plane endpoint remains publicly
  reachable unless separately restricted.
- Public-facing load balancers are not supported for isolated workers; plan
  private ingress or another supported exposure path.
- Size the NAT Gateway for peak egress, image pulls, and node provisioning.
  Undersizing causes SNAT port exhaustion and throttling.
- Use the routing agent when multiple NAT Gateways serve different destinations.

## Networking

- Clusters are VPC-native: nodes and load balancers use the cluster VPC.
- Use private service types and NetworkPolicies for east-west traffic. The VPC
  alone does not segment pods.
- A `LoadBalancer` service provisions a DigitalOcean load balancer. Configure
  health checks, sticky sessions, proxy protocol, and TLS through service
  annotations or the ingress controller.
- For L7 routing, TLS termination, and path rules, deploy a supported ingress
  controller and point the load balancer at it. Do not expose every service
  directly.
- DNS: CoreDNS serves cluster names. Private resolution to VPC resources depends
  on the VPC resolver and forwarding configuration; test it from a pod.
- Egress: pods with public IPs or NAT gateways can reach the internet. Private
  clusters need explicit egress design for image pulls and external APIs.
- Restrict the control plane endpoint and audit who can reach it.

## Storage

- Block volumes are provided through the CSI driver. Use the default or a
  deliberately configured StorageClass and choose the right volume type.
- Volumes are datacenter-scoped and attach to one node at a time; ReadWriteOnce
  is the normal access mode.
- NFS provides shared POSIX storage for workloads that need ReadWriteMany and
  is available through the NFS CSI driver where supported.
- Object storage is not a filesystem; use the S3-compatible API, not a mount,
  for Spaces.
- Snapshot and restore support depends on the CSI driver and current feature set.
  Verify before promising a recovery point.
- Reclaim policies matter: a deleted PVC can delete the underlying volume. Set
  `Retain` for data you cannot recreate.
- Back up persistent data with a tool that understands the application, not just
  the volume.

## Registry and images

- DOCR integrates with DOKS for private images. Create an image pull secret or
  use the supported cluster integration.
- Pin images by digest for production; mutable tags make rollbacks ambiguous.
- Scan images in CI and enforce provenance/admission policy. Do not assume the
  registry scans for you.
- Keep pull credentials scoped and rotated; avoid cluster-wide credentials with
  push access.
- Cache or mirror large images if pull time dominates scaling.

## Security

- Enable RBAC and least-privilege service accounts. Avoid cluster-admin for
  application teams and CI.
- Apply Pod Security Standards or an admission policy; disallow privileged,
  hostPath, hostNetwork, and latest-tag images unless explicitly justified.
- Use NetworkPolicies with default deny for sensitive namespaces, then allow
  required flows.
- Store secrets in Secrets Manager or an external secret store; Kubernetes
  Secrets alone are base64, not encryption.
- Restrict access to the Kubernetes API, audit authentication, and rotate
  kubeconfigs. Use short-lived credentials where possible.
- Keep the control plane and node pools patched; subscribe to security notices.
- Separate production and non-production clusters and registries.

## Upgrades and maintenance

- Read release notes before upgrading; check API deprecations and add-on
  compatibility.
- Upgrade the control plane first, then node pools. Use surge capacity and
  drain settings that respect PodDisruptionBudgets.
- Test upgrades in a staging cluster with representative workloads and CRDs.
- Back up cluster state and persistent data before major upgrades.
- Schedule maintenance windows with the application owner; do not surprise
  on-call.
- Have a rollback or rebuild path. Kubernetes upgrades are not always
  reversible; a tested rebuild is often the real fallback.

## Observability and operations

- Collect control-plane-visible events, node metrics, pod metrics, and
  application logs. Use a platform or self-managed stack consistently.
- Alert on node NotReady, disk pressure, memory pressure, evictions, pending
  pods, crash loops, failed jobs, certificate expiry, and API latency.
- Monitor the ingress/load balancer path separately from cluster-internal
  health.
- Track cost by namespace, node pool, and volume using labels and tags.
- Keep runbooks for node drain, cluster upgrade, certificate rotation, and
  registry credential failure.

## Cost

- Node pools bill for provisioned nodes, not requested CPU. Bin-pack with
  requests and autoscaling, and avoid oversized baseline pools.
- Autoscaling maximums and idle minimums both matter; a high minimum is a fixed
  cost.
- Each load balancer and volume has a cost; consolidate where sensible without
  creating a single point of failure.
- NAT Gateway capacity and data transfer are cost drivers for isolated and
  private clusters.
- Delete unused clusters, node pools, volumes, snapshots, and load balancers.

## Terraform/OpenTofu

Typical resources: `digitalocean_kubernetes_cluster`,
`digitalocean_kubernetes_node_pool`, `digitalocean_container_registry`, and
`digitalocean_container_registry_docker_credentials`.

- Pin the provider and Kubernetes version; avoid `latest` for production.
- Use separate node pool resources where the provider supports independent
  lifecycle management.
- Set `isolated_workers` and VPC/NAT prerequisites explicitly.
- Review plans for cluster replacement, node pool recreation, and version
  changes.
- Do not store kubeconfig or registry secrets in state or outputs.

## Anti-patterns

- One node pool for everything, with no requests, limits, or taints.
- Cluster-admin kubeconfig shared by developers and CI.
- Public API server with no firewall or audit review.
- Isolated workers without a default NAT Gateway or with an undersized one.
- Public load balancers expected to work with isolated workers.
- `ReadWriteMany` block volumes or databases on NFS without validation.
- Persistent data on `emptyDir` or local node disk.
- No PodDisruptionBudgets during upgrades and drains.
- Mutable image tags in production.
- Autoscaling to a maximum that exhausts the database or NAT gateway.
- No upgrade plan before the supported version reaches end-of-life.

## Review checklist

- [ ] Version supported; upgrade and maintenance plan documented.
- [ ] Node pools match workload classes; requests, limits, taints set.
- [ ] Autoscaling bounds, headroom, and drain behavior are safe.
- [ ] Isolated-worker requirements and NAT sizing are satisfied.
- [ ] Ingress/load balancer health checks and TLS are correct.
- [ ] NetworkPolicies, RBAC, admission controls, and secret management exist.
- [ ] Storage classes, access modes, reclaim policies, and backups are defined.
- [ ] Registry credentials are scoped and image provenance is enforced.
- [ ] Monitoring covers nodes, pods, ingress, and control-plane-facing signals.
- [ ] Cost is tracked by pool, namespace, and volume.

## Related guidance

- `kubernetes` for workload manifests, RBAC, and policy detail.
- `references/networking-vpc.md` for VPC, NAT, and peering.
- `references/container-registry.md` for DOCR.
- `references/volumes-nfs.md` for CSI and NFS storage.
- `incident` for cluster outage diagnosis.
