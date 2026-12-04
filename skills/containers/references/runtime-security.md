# Container Runtime Security

## Baseline flags

| Control | Docker/Podman | Purpose |
|---|---|---|
| Non-root | `--user 10001:10001` | Avoid root inside container |
| Read-only root | `--read-only` | Prevent filesystem tampering |
| Temp writable | `--tmpfs /tmp:rw,noexec,nosuid,size=64m` | Controlled writable area |
| Drop caps | `--cap-drop ALL` | Remove Linux capabilities |
| No privilege escalation | `--security-opt no-new-privileges:true` | Block setuid/cap escalation |
| Seccomp | default/profile | Restrict syscalls |
| SELinux/AppArmor | platform defaults/labels | MAC confinement |
| Resources | `--memory`, `--cpus`, `--pids-limit` | DoS/resource exhaustion control |
| Network | user-defined, loopback publish | Reduce exposure |

## Prohibited by default

- `--privileged`
- `-v /var/run/docker.sock:/var/run/docker.sock`
- `--pid=host`, `--ipc=host`, `--network=host` (unless justified)
- broad host mounts, especially `/`, `/etc`, `/proc`, `/sys`
- `CAP_SYS_ADMIN`, `CAP_NET_ADMIN` without documented need

## Secrets

- Mount secrets as files with narrow permissions; avoid env vars for highly
  sensitive secrets when possible.
- Never log secrets; scrub env dumps.

## Observability

- Send stdout/stderr to centralized logs; include container/image digest.
- Healthchecks and restart policy; alert on crash loops/OOMKills.
- Runtime detection for suspicious behavior in sensitive environments.
