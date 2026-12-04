# Linux Performance

Read-only first. Tools like `strace`, `perf`, `tcpdump`, eBPF may add overhead or expose sensitive data; use with authorization and scope.

## CPU / load

- `uptime`, `top`, `htop`, `mpstat -P ALL 1`, `pidstat 1`
- Check load vs CPU cores, run queue, steal time (VM), context switches.
- Look for runaway process, busy loop, garbage collection, throttling.

## Memory / OOM

- `free -h`, `vmstat 1`, `cat /proc/meminfo`
- OOM evidence: `dmesg -T | grep -i oom`, `journalctl -k`, app logs.
- Check RSS/VSZ, cache/buffers, swap, cgroup limits, container limits.

## Disk / IO

- `iostat -xz 1`, `iotop` (if available), `df -h`, `df -i`, `lsblk`
- Symptoms: high await/util, IO wait, disk full, inode exhaustion, fs errors.
- Check log volume, temp files, stuck writes, noisy neighbor on shared storage.

## Processes / services

- `ps aux --sort=-%cpu`, `ps aux --sort=-%mem`
- `systemctl status <svc>`, `journalctl -u <svc> --since ...`
- Check restarts, crash loops, exit codes, cgroup limits.

## Kernel / system

- `dmesg -T`, `journalctl -k`, `uname -a`, `cat /etc/os-release`
- Look for OOM killer, disk errors, network driver issues, conntrack overflow.

## Safety

- Avoid `kill -9`, service restart, disk cleanup, sysctl changes during read-only investigation unless authorized.