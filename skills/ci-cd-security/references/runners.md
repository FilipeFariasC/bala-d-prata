# Runners

## Baseline

- Ephemeral runners preferred; destroy after each job.
- Use protected runners for production deploy jobs.
- Non-root execution inside jobs; minimal container image.
- Network egress allowlist where possible.

## Avoid

- Privileged Docker-in-Docker as default.
- Mounting `/var/run/docker.sock`.
- Shared runners for untrusted forks with protected secrets.
- Long-lived runner tokens with broad scope.

## Rootless builds

| Need | Preferred |
|---|---|
| Container build | BuildKit rootless, Kaniko, Buildah/Podman |
| Image scan | Trivy/Grype container as non-root |
| IaC | OpenTofu/Terraform image, non-root, no daemon |
| Docker daemon required | Isolated ephemeral VM, not socket mount |

## Hardening

- Patch runner host/image; monitor runner logs.
- Restrict runner tags and project assignment.
- Use autoscaling ephemeral runners; clean workspace.
- Separate build and deploy runners.
