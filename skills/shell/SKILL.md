---
name: shell
description: "Author production-grade IEEE Std 1003.1 (POSIX.1-2017) shell scripts and perform comprehensive Unix/Linux/BSD operating system analysis across CPU, virtual memory, block I/O, filesystems, networking, and kernel/process internals without Bashisms or unguarded mutations. Use when writing/reviewing portable shell scripts or diagnosing system performance, resource, filesystem, network, or process issues."
---

# Shell

Senior guidance for POSIX shell engineering and read-only Unix/Linux/BSD system analysis. Complements `core-design-values`, `engineering-practices`, and `devsecops`; does not replace them.

## Operating contract

1. **Identify mode.** `author/review` (script) or `analyze` (system). If ambiguous, default to read-only analysis.
2. **Declare target.** State OS/kernel, shell, architecture, and required commands. If unknown, detect first.
3. **POSIX by default.** Scripts target IEEE Std 1003.1-2017 `sh` unless the user explicitly requires Bash/ksh/zsh; then state the reason and shebang.
4. **Read-only by default.** Analysis commands must not mutate system state. Mutations require explicit user request, scope, backup/rollback, least privilege, and confirmation of impact.
5. **No secrets.** Never print, log, or embed credentials, tokens, private keys, or PII. Redact command-line secrets and sensitive environment values.
6. **Evidence over guesses.** Report commands run, key output, timestamps/host context when relevant, interpretation, confidence, and what was not checked.
7. **Portable before clever.** Prefer small, inspectable scripts over dense one-liners.

## Mode A: author/review POSIX shell scripts

### Required standard

- Shebang: `#!/bin/sh` (or `#!/usr/bin/env sh` only when path portability requires it).
- Syntax/features: POSIX shell command language (IEEE Std 1003.1-2017). No Bashisms in POSIX scripts.
- Character set/encoding: UTF-8 text unless project requires otherwise; keep scripts ASCII-safe where practical.
- Exit codes: `0` success; non-zero failure; define meaningful codes for reusable tools.
- Help/usage: support `-h`/`--help` where practical (`--help` handled as a string case; not a getopts feature).

### Allowed / preferred

- Builtins/utilities with portable behavior: `printf`, `test`/`[`, `case`, `for`, `while`, `if`, `getopts`, `shift`, `read -r`, `trap`, `umask`, `mktemp` (with fallback), `id`, `command -v`.
- Quoting: quote expansions by default: `"$var"`, `"${var}"`, `"$@"`.
- Arguments: use `--` before operands when invoking commands with variable paths.
- Temp files: `mktemp` or `mktemp -d`; clean with `trap` on EXIT INT TERM; never predictable names in shared dirs.
- Errors: `set -eu` for simple scripts; handle expected failures explicitly. Do not use `set -e` as a substitute for error handling.
- Output: errors to stderr (`>&2`); machine-readable output stable; no color unless TTY and requested.

### Forbidden in POSIX `sh` scripts (Bashisms/common non-portable)

- `[[ ... ]]`, `(( ... ))`, arithmetic `for ((...))`
- arrays, `local`, `declare`, `typeset`, `readonly -a`, `export -n`
- `function name {}`, `source file`
- `echo -n/-e` (use `printf`), `read -p/-a/-n/-t` (non-portable)
- `<<<` here-strings, `<(` process substitution, `&>` / `>&file` ambiguities, `|&`
- brace expansion `{1..5}`, `**` glob assumptions, `shopt`, `set -o pipefail` (not POSIX)
- `$RANDOM`, `$PPID` reliance without fallback, `$BASH_*`, `${var//pat/repl}`, `${var,,}`
- `select`, `coproc`, `time` as keyword-dependent behavior
- GNU-only flags when targeting BSD/macOS/BusyBox (`sed -i ''` differences, `date -d`, `grep -P`, `readlink -f`, `xargs -r` portability caveats)

See `references/posix.md` for replacements and detection.

### Script template checklist

- [ ] Shebang + POSIX comment.
- [ ] `usage()` and argument validation.
- [ ] `set -eu` (or explicit error handling) and safe `IFS` only when needed.
- [ ] `trap` cleanup for temp resources.
- [ ] No unquoted expansions; no useless `cat`.
- [ ] Commands checked with `command -v` when optional.
- [ ] Handles empty input, spaces/newlines in filenames (where applicable), and missing files.
- [ ] No mutation outside requested scope.
- [ ] `sh -n` passes; `shellcheck --shell=sh` if available; tested on target shell/OS.

See `references/recipes.md` for templates.

## Mode B: OS analysis (read-only)

### Safety gate (non-negotiable)

Read-only by default. Do **not** run without explicit user request:

- writes: `rm`, `mv`, `cp` to system paths, `dd`, `mkfs`, `mount`, `umount`, `fsck`, `truncate`, `tee` to system files, package installs
- config/state mutation: `sysctl -w`, `systemctl start/stop/restart`, `service`, `iptables`/`nft`/`pfctl` changes, `ip link set`, route changes
- process mutation: `kill`, `pkill`, `killall`, `renice`, `ionice`, `taskset` changing affinity live
- credential/data exposure: dumping secrets, full env dumps to logs, packet capture without redaction/scope

Invasive-but-read-only (ask first): `strace`/`truss`, `perf record`, `tcpdump`, eBPF/bpftrace, `/proc/*/mem`, core dumps.

### Method

Use USE per resource: **Utilization, Saturation, Errors**.

1. **Identity/context:** host, OS, kernel, uptime, time window, virtualization/container, workload.
2. **CPU:** load, run queue, user/sys/iowait/steal, context switches, top processes, throttling.
3. **Virtual memory:** used/available, swap, page faults, reclaim, OOM, PSI/cgroups where available.
4. **Block I/O:** throughput, IOPS, latency/await, queue depth, saturation, filesystem pressure.
5. **Filesystems:** capacity/inodes, mount options, errors, dirty/writeback, journaling/log symptoms.
6. **Networking:** interfaces, errors/drops, retransmits, sockets, queues, DNS/connectivity, firewall counters (read-only).
7. **Kernel/process internals:** dmesg/syslog signals, limits, fd pressure, namespaces/cgroups, scheduler state, stuck tasks.

See `references/os-analysis.md` for commands and interpretation.

### Command selection

- Detect before use: `command -v <tool> >/dev/null 2>&1`.
- Prefer standard/procfs/sysfs/sysctl tools first; use advanced tools only when present and justified.
- Linux: `uname`, `uptime`, `top`/`ps`, `vmstat`, `iostat`, `free`, `ss`, `ip`, `df`, `dmesg`, `journalctl` (read), `/proc`.
- BSD/macOS: `sysctl`, `vm_stat`, `iostat`, `netstat`, `ps`, `df`, `dmesg`, `fs_usage`/`truss` equivalents (with consent).
- If a tool is missing, say so and use fallback.

### Reporting format

```markdown
## Context
Host/OS/kernel/shell/date/scope:

## Findings
- [severity] domain — evidence (command/result) — impact

## Interpretation
What the evidence means; correlation across domains.

## Recommendations
Safe next checks or fixes (mark mutations as "requires explicit confirmation").

## Gaps
Commands unavailable / not run / permissions / missing window.
```

## Scripts

- `scripts/posix-audit.sh [path ...]` — heuristic Bashism/unsafe-pattern audit (read-only).
- `scripts/os-snapshot.sh [--section cpu|memory|disk|fs|net|proc|kernel|all]` — read-only system snapshot.

Run scripts with `sh` and inspect output before acting.

## Anti-patterns

- Bashisms in `#!/bin/sh` scripts.
- Unquoted `$@`/`$var` or missing `--`.
- `curl | sh`, predictable temp files, `eval` on untrusted input.
- Mutating system state during "analysis".
- Running `strace`/tcpdump on sensitive workloads without consent/scope.
- Claiming root cause without evidence or time correlation.
- Ignoring errors/saturation counters and focusing only on averages.

## References

- `references/posix.md`
- `references/safety.md`
- `references/os-analysis.md`
- `references/recipes.md`
