# Kubernetes RBAC

## Principles

- Least privilege; no wildcard verbs/resources unless unavoidable and audited.
- Namespace Roles for app teams; ClusterRoles only when cluster-scoped resources needed.
- Dedicated ServiceAccount per workload; `automountServiceAccountToken: false` by default.
- Separate human SSO groups from workload identities.
- No `cluster-admin` for CI/CD deployers; scope to namespace and required kinds.

## Checks

```sh
kubectl auth can-i --as=system:serviceaccount:ns:sa get pods -n ns
kubectl get clusterrolebindings -o wide
```

- Audit bindings regularly; remove stale access.
- Use access reviews and GitOps-managed RBAC manifests.
- Break-glass admin role: time-bound, MFA/SSO gated, audited.

## CI/CD

- Prefer GitOps pull model (Argo CD/Flux) so CI does not hold cluster-admin.
- If CI pushes, use short-lived credentials, namespace-scoped role, environment protection.
