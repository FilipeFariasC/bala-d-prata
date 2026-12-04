# Access Patterns

## Human access

- SSO + MFA login; device trust where available.
- `tsh login` issues short-lived cert; no long-lived SSH keys.
- Request elevated access just-in-time; auto-expire.

## SSH

- Teleport SSH service replaces static authorized_keys where possible.
- Record sessions; restrict commands for sensitive roles if needed.
- Host sudo/break-glass tightly controlled and audited.

## Kubernetes

- `tsh kube login`; Teleport maps identity to K8s RBAC groups.
- No shared kubeconfigs with static certs.
- Audit kubectl exec/port-forward/privileged actions.

## Databases and apps

- Teleport Database Service issues short-lived certs; no shared DB passwords.
- App access through proxy with identity-aware policy and audit.
- Restrict by labels, roles, and request workflows.
