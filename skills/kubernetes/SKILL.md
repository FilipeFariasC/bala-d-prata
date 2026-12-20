---
name: kubernetes
description: "Secure Kubernetes guidance for cluster hardening, workload security, RBAC, network policy, admission control, secrets, supply chain, runtime detection, and GitOps. Use when working with Kubernetes, k3s, Helm, Kustomize, Argo CD, Flux, manifests, or cluster operations."
---

# Kubernetes

Senior guidance for secure Kubernetes design, deployment, and operations. Apply
`security` for threat modeling and control design, `devsecops` for cross-cutting
policy, `containers` for image/runtime basics, and `infrastructure-as-code` for
cluster provisioning.

## Operating contract

1. **Discover the cluster model.** Identify distribution (EKS/GKE/AKS/k3s/kubeadm),
   version, CNI/CSI/ingress, multi-tenancy, GitOps tool, secret manager, and
   compliance requirements.
2. **Assess boundaries.** Namespaces, service accounts, RBAC, network policies,
   admission controls, node trust, and external dependencies.
3. **Default to restricted workloads.** Pod Security Standards `restricted` is
   the baseline. Exceptions require documented compensating controls.
4. **Policy as code.** Encode RBAC, NetworkPolicy, Pod Security, admission, and
   resource quotas in manifests; review via GitOps/CI.
5. **Verify.** Validate manifests, run policy checks, scan images, test rollout,
   and confirm audit/logging/runtime detection.

## Cluster hardening

- **API server/etcd:** private endpoints where possible, TLS, encryption at
  rest, audit logging, RBAC, disable anonymous auth, restrict admission plugins.
- **Nodes:** minimal OS, automatic patching, CIS benchmark, no SSH by default,
  protected kubelet, read-only where possible.
- **Namespaces:** isolate by team/app/environment; apply quotas, limit ranges,
  network policies, and service account boundaries.
- **Upgrades:** supported Kubernetes versions; test upgrades; backup etcd/state;
  rollback plan.
- **Rootless note:** Pod Security `restricted` enforces non-root workloads.
  Rootless node/k3s/Usernetes is possible in limited scenarios; document CNI,
  CSI, ingress, and observability constraints. Details:
  `references/cluster-hardening.md`.

## Workload hardening

Use Pod Security Standards `restricted` as default. For each workload:

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
  runAsGroup: 10001
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    drop: ["ALL"]
```

Rules:
- No `hostPath`, `hostNetwork`, `hostPID`, `hostIPC`, privileged containers, or
  Docker socket mounts.
- Set CPU/memory requests and limits; liveness/readiness/startup probes.
- `automountServiceAccountToken: false` unless needed; dedicated service account.
- Immutable images pinned by digest; no `latest`.
- Use `emptyDir`/`tmpfs` for writable paths; mount secrets as files with least
  privilege.
- PodDisruptionBudgets, topology spread, anti-affinity, and graceful shutdown
  for availability. Details: `references/workload-hardening.md`.

## RBAC and identity

- Least privilege Roles/ClusterRoles; no `cluster-admin` for applications.
- Dedicated service account per workload; no default service account.
- Bind users/groups via SSO/OIDC; avoid long-lived kubeconfig certificates.
- Separate duties: deployer, operator, auditor, break-glass admin.
- Audit RBAC regularly; remove unused bindings; use `kubectl auth can-i` and
  policy checks in CI.
- For cloud access, prefer workload identity/IRSA/Workload Identity Federation
  over static cloud keys. Details: `references/rbac.md`.

## Network policy and exposure

- Default deny ingress and egress per namespace; allow only required flows.
- Restrict egress to DNS, required APIs, and internal services; control external
  endpoints.
- Use mTLS/service mesh when service identity and encryption in transit are
  required; account for operational cost.
- Ingress: TLS, WAF/rate limiting where appropriate, explicit host/path rules,
  no wildcard exposure by default.
- Protect control plane and metadata endpoints from pods where possible.
  Details: `references/network-policy.md`.

## Admission, policy, and supply chain

- Enforce Pod Security Admission; add Kyverno/Gatekeeper/OPA for organization
  policies.
- Require image digest, approved registries, non-root, dropped caps, read-only
  root, resource limits, labels, and prohibited host mounts.
- Verify signatures/attestations at admission where feasible (cosign/Sigstore).
- Generate SBOMs; scan images and manifests in CI; block critical unresolved
  findings.
- Use Helm/Kustomize with pinned versions; review rendered manifests.
  Details: `references/admission.md`.

## Secrets and configuration

- No secrets in manifests, ConfigMaps, Helm values in Git, or container env
  checked into repo.
- Prefer External Secrets, Sealed Secrets, or CSI Secrets Store; encrypt at rest;
  rotate regularly.
- Use KMS-backed envelope encryption for Kubernetes secrets.
- Mount secrets as files when possible; limit scope and lifetime.
  Details: `references/secrets.md`.

## Runtime security and operations

- Enable audit logs; ship to centralized logging/SIEM.
- Runtime detection: Falco/Tetragon/eBPF tools for suspicious syscalls,
  privilege escalation, crypto mining, and unexpected network access.
- Monitor: API server audit, node health, pod restarts, OOMKills, denied
  admissions, RBAC changes, secret access patterns.
- Backup: etcd/cluster state and persistent volumes; test restore.
- Incident response: isolate namespace/node, cordon/drain, capture evidence,
  rotate credentials, patch, and postmortem. Details:
  `references/runtime-security.md`.

## GitOps

- Git as source of truth; Argo CD/Flux reconciles desired state.
- Pull-based deployment preferred; no cluster-admin CI credentials.
- Separate app repo and environment/config repo when it improves control.
- Use progressive delivery (canary/blue-green) for risky changes; automated
  rollback on SLO/health failure.
- Detect drift; reconcile or alert; never silently accept manual drift.
  Details: `references/gitops.md`.

## Review checklist

- [ ] Workloads satisfy Pod Security `restricted` or have approved exception.
- [ ] No privileged/host namespace/hostPath/socket mount.
- [ ] RBAC least privilege; dedicated service accounts; no static cloud keys.
- [ ] NetworkPolicies default deny; ingress/egress restricted.
- [ ] Images pinned by digest, scanned, signed/SBOM where required.
- [ ] Secrets externalized/encrypted; no secrets in Git/manifests.
- [ ] Admission/policy checks pass in CI.
- [ ] Audit logs, metrics, alerts, runtime detection, backup/restore defined.
