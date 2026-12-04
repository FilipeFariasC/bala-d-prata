# Docker Incident Triage

Read-only first. No `rm`, `prune`, `restart`, `kill`, `stop`, `systemctl restart docker` without explicit authorization.

## Quick checks

- `docker ps -a` - state, restarts, exit codes.
- `docker events --since ... --until ...` - lifecycle events.
- `docker logs --since ... <container>` - app/entrypoint errors.
- `docker inspect <container>` - env, mounts, network, restart policy, health, OOMKilled.
- `docker stats --no-stream` - CPU/memory/network/block IO.

## Common issues

| Symptom | Check | Notes |
|---|---|---|
| OOMKilled | inspect State.OOMKilled, memory limit, app memory | cgroup limit vs host pressure |
| Crash loop | exit code, logs, entrypoint/cmd, healthcheck | correlate with deploy/config |
| Image pull failure | events, registry auth, DNS, tag/digest | do not mutate credentials blindly |
| Disk full | `df -h`, docker system df (read-only) | logs, layers, volumes; no prune without auth |
| Network issue | inspect network, port bindings, DNS, iptables/proxy | check published ports and LB |
| Permission | logs, file ownership, user, mounts, SELinux/AppArmor | rootless nuances |

## Daemon/host

- `systemctl status docker` (if systemd), `journalctl -u docker --since ...`
- Check storage driver, cgroup version, disk pressure, kernel OOM.

## Compose

- `docker compose ps`, `docker compose logs --since ...`
- Check dependency ordering, healthchecks, env/config drift, volume mounts.