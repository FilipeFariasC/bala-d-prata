# Admission and Policy as Code

## Layers

- **Pod Security Admission:** enforce `restricted` at namespace level.
- **ValidatingAdmissionPolicy / Kyverno / Gatekeeper:** org-specific rules.
- **Image verification:** cosign attestations/signatures before admission.

## Common policies

- Deny privileged, host namespaces, hostPath, Docker socket.
- Require runAsNonRoot, drop ALL caps, read-only root, seccomp RuntimeDefault.
- Require resource requests/limits.
- Require image digest, approved registries, required labels.
- Deny `:latest` tag.
- Require NetworkPolicy presence for namespaces/workloads as policy dictates.

## CI

- Render Helm/Kustomize manifests; run `kubeconform`, `conftest`, `kyverno apply --dry-run`, or policy tests.
- Scan manifests with Trivy/Kubesec/Checkov.
- Keep policy exceptions explicit, reviewed, and time-bound.
