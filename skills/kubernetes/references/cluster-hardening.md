# Kubernetes Cluster Hardening

## Control plane

- Private API endpoint where possible; authorized networks/VPN.
- TLS for all components; rotate certificates.
- Encryption at rest for secrets/etcd; KMS provider where available.
- Audit logging enabled; forward to SIEM; alert on RBAC/secret/admin events.
- Disable anonymous auth; restrict insecure ports/legacy flags.
- Admission: Pod Security Admission, NodeRestriction, ValidatingAdmissionPolicy/gatekeeper/Kyverno.

## Nodes

- Minimal immutable OS; auto patching; reboot strategy.
- CIS benchmark (kube-bench) as baseline; track exceptions.
- Protect kubelet authz/authn; disable read-only port where applicable.
- Restrict SSH; use audited break-glass access.
- Separate system and workload node pools where useful.

## Multi-tenancy

- Namespace per team/app/env; ResourceQuota and LimitRange.
- Default deny NetworkPolicies; RBAC scoped to namespace.
- Pod Security `restricted` labels; dedicated service accounts.
- Separate node pools/runtime classes for strong isolation needs.

## Backup/upgrade

- Backup etcd/cluster state and PVs; test restore regularly.
- Run supported Kubernetes versions; staged upgrades; rollback plan.
- Document rootless node constraints (k3s rootless/Usernetes): CNI/CSI/ingress
  limitations, feature gaps, operational overhead.
