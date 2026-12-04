# Kubernetes Secrets

## Rules

- No secrets in Git manifests, Helm values, or ConfigMaps.
- Prefer External Secrets Operator, Sealed Secrets, or CSI Secrets Store.
- Enable encryption at rest for Kubernetes Secrets; KMS provider where possible.
- RBAC: limit `get/list/watch` on secrets; avoid broad cluster readers.
- Mount as files, not env vars, when possible; set `defaultMode` narrowly.
- Rotate secrets; restart/reload workloads safely.

## Workload identity

- Prefer cloud workload identity (IRSA/GKE WI/AKS WI) over static cloud keys.
- Disable service account token automount unless required.
- Use short-lived tokens and audience-bound projected tokens.

## Auditing

- Audit secret access; alert on unusual reads/listing.
- Treat etcd backups and cluster snapshots as sensitive.
