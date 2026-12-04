# Evidence and Safety

## Evidence preservation

Capture before volatile state disappears:

- Alerts, dashboards, metrics, traces, logs.
- Pod/container/node events and status.
- Recent deploys, config changes, feature flags, migrations, scaling events.
- Network captures only when necessary and authorized.
- Command outputs with timestamp, host/cluster, and timezone.

## Read-only rule

Default to read-only commands. Do not mutate state without explicit authorization.

| Generally safe (read-only) | Requires authorization/mutation risk |
|---|---|
| `kubectl get/describe/logs/top/events` | `kubectl delete/apply/scale/drain/exec` (exec may mutate) |
| `docker ps/logs/inspect/stats/events` | `docker restart/rm/prune/kill` |
| `aws ... describe/get/list` | `aws ... delete/update/terminate/reboot/failover` |
| `journalctl`, `dmesg`, `top`, `ss`, `ip a` | `systemctl restart`, `iptables` changes, `kill -9` |
| `EXPLAIN`/read-only SQL | DDL/DML, VACUUM, failover |

## Sensitive data

- Redact secrets, tokens, session IDs, PII, customer data.
- Store captures in approved location with access control.
- Avoid copying production data to local machines unless authorized.

## Command hygiene

- Scope by namespace/service/time/host.
- Limit output (`--tail`, `--since`, `LIMIT`, filters).
- Record exact command and time.
- Prefer non-intrusive tooling; `strace`, `tcpdump`, `perf`, eBPF can add overhead or capture sensitive data. Use with care.