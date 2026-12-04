# GitOps

## Principles

- Git is source of truth for desired state; cluster reconciles to it.
- Pull-based deployment preferred: Argo CD/Flux pulls from Git; CI does not need cluster-admin.
- Separate app code repo from environment/config repo when needed for access control.

## Security

- Protect Git branches; require review for environment changes.
- Sign commits/tags if policy requires; verify in pipeline.
- Pin chart/module/image versions by digest/tag policy.
- Secrets not in Git; use External Secrets/Sealed Secrets/SOPS with KMS.
- Least privilege for GitOps controller service account.

## Operations

- Drift detection: alert or auto-reconcile based on risk.
- Progressive delivery: canary/blue-green/rolling; automated rollback on health/SLO.
- Audit who changed Git, what reconciled, and what was deployed.
- Backup GitOps config and cluster state.
