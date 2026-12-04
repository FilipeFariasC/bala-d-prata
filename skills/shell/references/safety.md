# Shell and OS analysis safety

## Default posture

- Read-only first. Mutations only with explicit user request.
- Least privilege. No `sudo` unless necessary and requested.
- Scope narrow. Touch only requested files/systems.
- Reversible when possible. Backup before destructive change.

## Mutation gate

Before any mutating action, require:

1. Explicit user intent (what and why).
2. Target scope (exact paths/hosts/services).
3. Dry-run or preview when possible.
4. Backup/rollback path.
5. Impact statement (data loss, downtime, security).

Never do implicitly:

- `rm -rf`, `mkfs`, `dd`, partitioning, formatting, `mount`/`umount` changes
- `sysctl -w`, kernel module loads, bootloader changes
- firewall/route/interface changes
- service restarts/stops, package install/remove/upgrade
- `kill`/`pkill`/`renice`/`ionice`/`taskset` on live processes
- writing to `/etc`, `/boot`, `/proc/sys`, `/sys` (except explicit user-requested)

## Temp files and cleanup

```sh
tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/mytool.XXXXXX") || exit 1
cleanup() { [ -n "${tmpdir:-}" ] && rm -rf -- "$tmpdir"; }
trap cleanup EXIT INT TERM
```

- Prefer `mktemp`/`mktemp -d`; avoid predictable names.
- Set restrictive `umask` for sensitive temp data: `umask 077`.
- Clean on EXIT/INT/TERM.

## Safe file handling

- Quote paths: `"$path"`.
- Use `--` before operands: `rm -f -- "$file"`.
- Validate input (empty, `.`/`..`, unexpected chars, absolute/relative as intended).
- Avoid TOCTOU: do not `test -e` then operate insecurely in shared dirs; prefer atomic create (`mkdir`, `umask`, `mktemp`).
- Atomic write pattern: write temp file in same dir, `fsync` if critical, then `mv`.

## Secrets and sensitive data

- Never hardcode secrets/tokens/keys.
- Do not `set -x` with secrets present.
- Avoid printing env vars; redact logs.
- Do not include credentials in command args where visible in process list when avoidable.
- Packet captures / process env / core dumps may contain secrets/PII; require consent and scope.

## Privilege

- Run as normal user when possible.
- If root is required, explain why and limit command.
- Do not escalate privileges to bypass policy.
- Prefer read-only diagnostics (`id`, `ls`, `cat` specific files) over broad dumps.

## Network/script safety

- No `curl URL | sh` without user review; prefer download, inspect checksum/signature, then execute.
- Pin versions/checksums for downloaded artifacts.
- Use TLS; do not disable certificate validation.
- Do not exfiltrate data.

## Analysis tooling cautions

| Tool | Risk | Rule |
|---|---|---|
| `strace`/`truss` | slows process, may expose args/data | explicit consent, scoped PID, short duration |
| `tcpdump` | captures sensitive traffic | explicit consent, narrow filter, no payload storage unless requested |
| `perf`/eBPF | overhead/security sensitivity | explicit consent, minimal probe |
| `lsof`/`/proc` reads | may expose paths/env metadata | redact sensitive fields |
| `find /` | load/noise | scope path and depth |

## Logging

- Log command, exit code, and key stderr on failure.
- Keep logs local unless requested.
- Redact tokens, passwords, cookies, Authorization headers, private keys.
