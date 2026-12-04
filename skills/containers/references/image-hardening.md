# Container Image Hardening

## Dockerfile/Containerfile checklist

- **Base image:** minimal, trusted, actively maintained. Prefer distroless/slim;
  Alpine only when musl compatibility is acceptable. Pin by digest.
- **Multi-stage:** build stage contains compilers/tools; runtime stage contains
  only app artifacts and required runtime deps.
- **Non-root user:** create explicit UID/GID (`10001` style), `chown` only needed
  paths, set `USER`. Do not rely on default root.
- **No secrets:** never `ARG`/`ENV` for secrets that persist, never `COPY` secrets.
  Use BuildKit secrets for build-time credentials; ensure they do not land in layers.
- **Filesystem:** set `WORKDIR`, predictable paths, restrictive permissions.
- **Dependencies:** pin OS/package versions where practical; remove caches in same
  layer; verify downloaded artifacts.
- **Metadata:** OCI labels (`source`, `revision`, `version`, `created`).
- **Entrypoint:** exec form; handle PID 1/signals; avoid shell wrappers unless needed.
- **Healthcheck:** for long-running services; lightweight and meaningful.
- **.dockerignore:** exclude `.git`, secrets, tests, docs, local env, node_modules
  where rebuilt, build outputs not needed.

## Scanning and signing

- Scan during build and on registry push: Trivy/Grype/Clair.
- Secret scan image layers: Trivy/Gitleaks as appropriate.
- Generate SBOM: Syft; store with artifact.
- Sign: cosign keyless (OIDC) preferred in CI; verify before deploy.
- Rebuild base images regularly; patch critical CVEs by SLA.

## Rootless build

- Podman `build` rootless by default.
- Docker rootless mode or BuildKit rootless; avoid privileged BuildKit unless
  isolated.
- In GitLab CI, prefer Kaniko/BuildKit rootless/Buildah; no Docker socket mount.
