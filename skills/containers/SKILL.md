---
name: containers
description: "Secure container build, runtime, registry, Compose, and Swarm guidance. Use when working with Docker, Podman, Docker Compose, Docker Swarm, Containerfiles/Dockerfiles, container images, registries, rootless containers, or container scanning and signing."
---

# Containers

Senior guidance for secure container lifecycle management. This skill
complements repository rules; apply `security` for control design, `devsecops`
for SDLC process, and `engineering-practices` for baseline controls.

## Operating contract

1. **Detect runtime and constraints.** Identify Docker/Podman version, rootless
   or rootful mode, Compose/Swarm usage, base image, registry, CI builder, and
   host OS/cgroup/SELinux/AppArmor capabilities.
2. **Prefer rootless.** Use Podman rootless or Docker rootless mode by default.
   Docker Swarm is rootful; treat it as an explicit exception with compensating
   controls or recommend Kubernetes/k3s/Podman alternatives.
3. **Harden build and runtime.** Minimal base, non-root user, no secrets in
   layers, pinned digests, least privilege runtime, read-only filesystem,
   dropped capabilities, no host socket.
4. **Scan and sign.** Run SCA/vuln scan, secret scan, SBOM generation, and image
   signing before promotion. Block critical/high unresolved findings per policy.
5. **Verify behavior.** Test image build, startup, healthcheck, non-root
   execution, and runtime restrictions. Report evidence.

## Build hardening

- **Minimal base:** distroless, slim, UBI-micro, Alpine only when compatible;
  avoid full OS images. Remove package managers and build tools from runtime.
- **Multi-stage build:** build dependencies in builder stage; copy only runtime
  artifacts. Keep build secrets out of final layers.
- **Non-root:** create fixed UID/GID; set `USER`; ensure files/directories have
  correct ownership; avoid `chmod 777`.
- **No secrets in layers:** never `COPY .env`, private keys, tokens; use build
  secrets only when supported and never persist them; `.dockerignore` must
  exclude secrets, VCS, tests, and local artifacts.
- **Pin and verify:** pin base image by digest; pin package versions where
  practical; verify checksums/signatures for downloaded binaries.
- **Metadata:** OCI labels for source, revision, version; explicit `ENTRYPOINT`
  /`CMD`; `HEALTHCHECK` where appropriate; predictable working directory.
- **Determinism:** avoid `latest`; prefer reproducible builds; record SBOM and
  provenance. Details: `references/image-hardening.md`, `references/dockerfile.md`.

## Runtime hardening

Run containers with least privilege:

```sh
# Podman rootless (preferred)
podman run --rm \
  --user 10001:10001 \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --pids-limit 256 \
  --memory 512m --cpus 1.0 \
  -p 127.0.0.1:8080:8080 \
  registry.example/app@sha256:...
```

Rules:
- No `--privileged`, no host `docker.sock`, no host PID/IPC/network unless
  explicitly justified.
- `--cap-drop ALL`; add back only specific capabilities with justification.
- `--read-only` root filesystem; `tmpfs` for writable paths; explicit volume
  mounts with least privilege.
- `no-new-privileges`; seccomp profile; AppArmor/SELinux enabled. Use
  `:Z`/`:z` labels carefully on SELinux systems.
- Resource limits: CPU, memory, PIDs, ulimits; healthchecks and restart policy.
- Use user-defined networks; do not publish ports on `0.0.0.0` unless required.
  Details: `references/runtime-security.md`.

## Docker and Podman

### Docker rootless

- Prefer Docker rootless mode for developer/CI builds where Docker is required.
- Requires user namespaces, cgroup v2 delegation, and rootless networking
  (`slirp4netns` or `pasta`).
- Limitations: privileged ports need sysctl/reverse proxy; no Swarm; some
  storage/network drivers differ. Document and test.
- Never mount `/var/run/docker.sock` as a workaround; that is root-equivalent.

### Podman rootless

- Podman is rootless by default; prefer it for local builds and CI where
  available.
- Use `podman build`, `podman run`, Quadlet/systemd user units, and
  `podman generate kube` only as needed.
- `--userns=keep-id` for bind mounts; be explicit about UID mapping.
- Podman Compose/provider compatibility varies; verify with the target stack.
  Details: `references/docker-rootless.md`, `references/podman-rootless.md`.

## Compose and Swarm

### Compose

- Use `user`, `read_only`, `cap_drop`, `security_opt`, `tmpfs`, `healthcheck`,
  `deploy.resources`/runtime limits, `secrets`, and `configs`.
- No `.env` files for secrets; use secret manager or file-based secrets mounted
  at runtime with correct permissions.
- Pin image tags by digest; avoid `latest`; avoid `privileged`, `network_mode:
  host`, and socket mounts.
- Separate dev/test/prod overrides; keep production defaults secure.
  Details: `references/compose-hardening.md`.

### Swarm

Docker Swarm is **rootful only**. It cannot satisfy the rootless default.

- If Swarm is mandatory: document the exception, isolate nodes, use mTLS,
  Docker secrets/configs, least-privilege service users, network segmentation,
  node patching, and audit logging.
- Prefer migration to Kubernetes/k3s, Nomad with rootless drivers, or Podman
  with systemd/Quadlet for simpler workloads.
- Do not present Swarm as rootless-compliant. Details: `references/swarm.md`.

## Registry and supply chain

- Use private/trusted registries; restrict push/pull by identity.
- Immutable tags for releases; promote by digest.
- Scan images on push and periodically; quarantine vulnerable images.
- Generate SBOM (Syft/CycloneDX/SPDX); sign images (cosign/Sigstore); verify
  signatures at deploy/admission.
- Retention and cleanup policies; remove unused base images and build caches.
- For real-infrastructure emulation or sidecars, treat Docker socket access as
  root-equivalent and avoid it in CI.

## Review checklist

- [ ] Base image minimal and pinned by digest.
- [ ] Multi-stage build; no secrets/build tools in runtime image.
- [ ] Runs as non-root UID/GID; root filesystem read-only where possible.
- [ ] `cap_drop: ALL`, `no-new-privileges`, seccomp/AppArmor/SELinux applied.
- [ ] No socket mount, no privileged mode, no host namespaces.
- [ ] Resource limits, healthcheck, logs, and graceful shutdown defined.
- [ ] Compose/Swarm configs have secure defaults; Swarm exception documented.
- [ ] Image scanned, SBOM generated, signed, and provenance recorded.
- [ ] Tests cover build, startup, health, and non-root behavior.
