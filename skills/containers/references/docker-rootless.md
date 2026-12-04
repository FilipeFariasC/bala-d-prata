# Docker Rootless

## Use when

Docker is required but rootful daemon should be avoided: developer workstations,
some CI jobs, local integration.

## Requirements

- User namespaces enabled.
- cgroup v2 delegation for resource limits.
- Rootless networking: `slirp4netns` or `pasta`.
- AppArmor/SELinux configured appropriately for host.

## Limitations

- No Docker Swarm.
- Privileged ports (<1024) require host sysctl/proxy; prefer high ports.
- Some storage drivers/features differ from rootful Docker.
- Host networking and certain volume permission behaviors differ.
- Docker socket is still powerful; protect `$XDG_RUNTIME_DIR/docker.sock`.

## Hardening

- Keep Docker updated; patch host kernel.
- No `--privileged`; no socket mount into containers.
- Use `--cap-drop ALL`, `--read-only`, `no-new-privileges`.
- Pin images by digest; scan and sign.
- In CI, prefer ephemeral runner and isolated workspace.

## Verification

```sh
docker info | grep -i rootless
docker run --rm --user 10001:10001 --read-only --cap-drop ALL alpine id
```
