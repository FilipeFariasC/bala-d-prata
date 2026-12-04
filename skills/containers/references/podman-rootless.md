# Podman Rootless

## Why default

Podman runs rootless by default and does not require a root daemon. Prefer it for
local development and CI where compatible.

## Key behaviors

- **User namespaces:** UID mapping; container root maps to unprivileged host UID.
- **`--userns=keep-id`:** useful for bind mounts so files appear as host user.
- **SELinux labels:** use `:Z` for private relabel, `:z` for shared; avoid
  disabling SELinux.
- **Networking:** rootless networking differs; test published ports and DNS.
- **Systemd/Quadlet:** run containers as user systemd units for managed lifecycle.

## Commands

```sh
podman build -t app:dev .
podman run --rm --read-only --cap-drop ALL --security-opt no-new-privileges:true \
  --user 10001:10001 -p 127.0.0.1:8080:8080 app:dev
podman generate systemd --name app --files  # legacy; prefer Quadlet
```

## CI considerations

- Use `podman` or `buildah` for rootless image builds.
- Avoid Docker socket emulation as a security shortcut.
- Pin images by digest; use `podman pull --arch` only when needed and recorded.
- Verify cgroup v2 and subuid/subgid configuration on runners.
