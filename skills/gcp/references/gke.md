# GKE (Google Kubernetes Engine)

GKE provides managed Kubernetes control planes and node lifecycle. Choose the
cluster mode and topology deliberately; most security failures come from public
control planes, missing workload identity, over-broad RBAC, and unmanaged node
access. Verify current GKE version support and feature status in documentation.

## Modes and topology

| Choice | Use when | Tradeoffs |
|---|---|---|
| Autopilot | most workloads; reduced node operations | Google manages nodes; restricts privileged/host-level customization |
| Standard | custom node configs, DaemonSets, specialized hardware/network | you own node pools, hardening, upgrades, and capacity |
| Regional | production availability across zones | higher control-plane/node cost than zonal |
| Zonal | dev/test or latency/placement constraints | single-zone control-plane/node failure domain |
| Private | production/regulated workloads | needs NAT/PGA/PSC and private access planning |
| Public endpoint | limited cases | must use authorized networks; higher exposure |

- **GKE Enterprise** is a subscription/edition with fleet and policy features, not
  a cluster mode. Confirm which capabilities require it.
- Prefer **VPC-native** clusters (alias IPs) over legacy routes-based networking.
- Use release channels (Rapid/Regular/Stable/Extended) and maintenance windows/
  exclusions; do not run unsupported versions.
- Regional private clusters with a private control-plane endpoint are the
  production default; if a public endpoint is required, restrict it with
  authorized networks and strong IAM.

## Workload Identity Federation for GKE

- Formerly called **Workload Identity**. It maps a Kubernetes service account
  (KSA) to an IAM service account (GSA) without exporting keys.
- Cluster: enable Workload Identity (Autopilot may enforce it; verify defaults)
  with workload pool `<PROJECT_ID>.svc.id.goog`.
- KSA: annotate `iam.gke.io/gcp-service-account: <GSA_EMAIL>`; use a dedicated
  KSA per workload, not `default`.
- IAM: grant `roles/iam.workloadIdentityUser` on the GSA to
  `serviceAccount:<PROJECT_ID>.svc.id.goog[<NAMESPACE>/<KSA>]`.
- Pods obtain short-lived tokens through the metadata server; do not mount GSA
  JSON keys. Disable automatic KSA token mounting when not needed.
- Verify with a read-only API call from the pod; check audit logs for the GSA.
- External identities can use Workload Identity Federation separately; do not
  confuse it with the GKE-specific federation.

## Security baseline

- **Control plane:** private endpoint or authorized networks, audit logs,
  least-privilege IAM, no public `cluster-admin` kubeconfig sharing.
- **RBAC:** namespace-scoped Roles/Bindings; no application `cluster-admin`;
  dedicated service accounts; review bindings and escalate paths.
- **Pod Security:** enforce Pod Security Admission `restricted` (or documented
  exception); no privileged, hostPath, hostNetwork, hostPID, or Docker socket.
- **Admission:** Binary Authorization with attested images; Policy Controller/
  Kyverno/Gatekeeper for organization rules; block `latest` tags.
- **Images:** Artifact Registry, vulnerability scanning, digests, signatures/
  SBOMs where required; no public/untrusted registries.
- **Secrets:** Secret Manager CSI driver or External Secrets; no secrets in
  manifests/ConfigMaps/Helm values; encrypt etcd with CMEK where required.
- **Nodes:** minimal COS/containerd, Shielded Nodes, auto-upgrade/repair, OS
  Login, no SSH by default, restricted metadata server, node service account
  least privilege.
- **Runtime:** GKE Sandbox (gVisor) for untrusted workloads where supported;
  audit logs to Cloud Logging/SIEM; runtime threat detection.

## Networking

- VPC-native clusters require primary/secondary ranges for nodes, pods, and
  services; size for peak pods and rolling upgrades.
- Dataplane V2 provides eBPF-based networking and NetworkPolicy enforcement;
  verify feature parity for your requirements.
- Default-deny NetworkPolicy per namespace; allow DNS, required services, and
  controlled egress. Use network policy logging where available.
- Ingress: Gateway API or GKE Ingress with managed certificates; internal
  load balancing for private services; Cloud Armor at the external LB.
- Private clusters need Cloud NAT or PSC/Private Google Access for image pulls,
  APIs, and telemetry; test before isolating nodes.
- Egress: restrict to required APIs/registries; use a proxy or firewall policy
  for sensitive namespaces; avoid unrestricted internet egress.
- Multi-cluster: fleet, Multi Cluster Ingress/Gateway, and Cloud Service Mesh
  where justified; each adds routing/identity/operational complexity.

## Scaling and capacity

- Set CPU/memory requests and limits; use LimitRange/ResourceQuota per namespace.
- HPA for horizontal scale, VPA for recommendations/rightsizing, cluster
  autoscaler or node auto-provisioning for node capacity.
- Use PDBs, topology spread constraints, anti-affinity, priority classes, and
  graceful termination for availability during drains/upgrades.
- Spot node pools for fault-tolerant batch/stateless work; keep critical
  workloads on regular capacity; use taints/tolerations and capacity buffers.
- Watch pod/service IP exhaustion, node disk pressure, PID limits, and API
  server/client throttling. Overprovisioning with pause pods can reduce scheduling
  latency at a cost.

## Upgrades and operations

- Use release channels; schedule maintenance windows and exclusions; test minor
  upgrades in staging.
- Control plane upgrades are managed; node pools follow with surge settings.
  Respect version skew and deprecated APIs; scan manifests with `pluto`/policy
  checks.
- Drain nodes gracefully; PDBs must not block upgrades indefinitely. Set
  `maxSurge`/`maxUnavailable` deliberately.
- Backup with Backup for GKE; test restore; document cluster rebuild and DR.
- Monitor control-plane/node health, pod restarts, OOMKills, evictions, denied
  admissions, certificate expiry, and API latency.
- Cost: enable cost allocation, rightsize requests, use Autopilot/Spot, and
  review idle node pools and persistent disks.

## Multi-tenancy

- Namespace-per-team with RBAC, NetworkPolicy, quotas, and limit ranges is the
  minimum; it is not a hard security boundary.
- For hostile tenants or regulated data, use separate clusters/projects/node
  pools with dedicated identities and network paths.
- Restrict CRDs, admission webhooks, and cluster-scoped resources; a malicious
  CRD/webhook can affect the cluster.
- Audit tenant access, secret access, and cross-namespace traffic; test isolation.

## Failure modes

- Pods `Pending` from insufficient CPU/memory, taints, affinity, or IP exhaustion.
- `ImagePullBackOff` from registry IAM, private networking, or missing image.
- Workload Identity failures from missing annotation, IAM binding, or metadata
  server access.
- Control-plane unreachable from authorized networks/VPC/DNS.
- Upgrade blocked by PDB, webhook, or API deprecation.
- Node disk/PID pressure, evictions, and unexpected Spot preemption.
- NetworkPolicy/DNS misconfiguration after namespace or cluster changes.

## Anti-patterns

- Public control plane with no authorized networks; shared `cluster-admin`.
- Default service account with broad IAM; JSON keys mounted into pods.
- No NetworkPolicy, no Binary Authorization, no maintenance windows.
- One cluster for prod/non-prod and multiple trust levels.
- Autopilot for workloads requiring privileged host access without validation.
- Pet node pools with manual SSH/patching and no auto-repair.
- Ignoring IP planning, then hitting pod/service CIDR exhaustion.

## Review checklist

- [ ] Autopilot vs Standard justified; regional/private/VPC-native where needed.
- [ ] Workload Identity Federation for GKE configured; no key files in pods.
- [ ] Control plane access restricted; audit logs enabled.
- [ ] RBAC least privilege; no app cluster-admin; KSA per workload.
- [ ] Pod Security restricted, NetworkPolicy default deny, Binary Authorization.
- [ ] Images from Artifact Registry, scanned, digest-pinned.
- [ ] Requests/limits, PDB, topology spread, autoscaling, and Spot policy set.
- [ ] Maintenance windows, release channel, upgrade and backup/restore tested.
- [ ] Private egress/NAT/PSC/DNS validated; IP ranges sized.
- [ ] Multi-tenancy isolation and cost allocation verified.
