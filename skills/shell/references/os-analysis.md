# OS analysis (read-only)

Use the USE method per resource: **Utilization, Saturation, Errors**. Correlate across domains and report confidence.

## 0) Context (always first)

| What | Linux | BSD/macOS |
|---|---|---|
| Kernel/OS | `uname -a`, `cat /etc/os-release` | `uname -a`, `sw_vers` (macOS) |
| Uptime/load | `uptime`, `cat /proc/loadavg` | `uptime`, `sysctl vm.loadavg` |
| CPU/mem size | `nproc`, `lscpu`, `free -h` | `sysctl hw.ncpu hw.memsize`, `vm_stat` |
| Virtualization | `systemd-detect-virt` (if present), `dmesg` | `sysctl kern.vm_guest`, `dmesg` |
| Time window | `date -u`, `date` | same |

## 1) CPU

**Utilization:** user/system/idle/iowait/steal. **Saturation:** run queue, runnable tasks, scheduler latency. **Errors:** throttling, MCE/dmesg CPU errors.

Linux commands:
```sh
uptime
ps -eo pid,ppid,user,stat,%cpu,%mem,comm --sort=-%cpu | head
vmstat 1 5
mpstat -P ALL 1 3 2>/dev/null || true
top -b -n 1 | head -n 30 2>/dev/null || top -l 1 | head -n 30
cat /proc/pressure/cpu 2>/dev/null || true
```

BSD/macOS:
```sh
ps -axo pid,ppid,user,state,%cpu,%mem,comm | head
iostat 1 3
vm_stat 1 3 2>/dev/null || true
sysctl kern.cp_time 2>/dev/null || true
```

Interpretation:
- Load > runnable CPUs sustained: saturation risk; confirm with run queue.
- High iowait: often disk wait, not CPU compute.
- High steal: noisy neighbor/hypervisor contention.
- Cgroup throttling (`cpu.stat`) can cap processes below host idle.

## 2) Virtual memory

**Utilization:** used/available, anon/file/cache, slab. **Saturation:** swap in/out, page scan/reclaim, PSI memory. **Errors:** OOM kills.

Linux:
```sh
free -h
vmstat 1 5
cat /proc/meminfo | head -n 30
cat /proc/pressure/memory 2>/dev/null || true
swapon --show 2>/dev/null || cat /proc/swaps 2>/dev/null || true
dmesg -T | grep -i -E 'oom|killed process|out of memory' | tail -n 20 2>/dev/null || true
```

BSD/macOS:
```sh
vm_stat
sysctl vm.swapusage 2>/dev/null || true
top -l 1 -s 0 | grep PhysMem 2>/dev/null || true
```

Interpretation:
- "Used" high is not bad if `available` is healthy and swap inactive.
- Sustained `si/so` (swap in/out) indicates memory pressure.
- Major page faults/reclaim spikes correlate with latency.
- Check cgroup memory limits in containers.

## 3) Block I/O

**Utilization:** device busy %. **Saturation:** queue depth, wait/latency. **Errors:** I/O errors, fs errors, reset.

Linux:
```sh
iostat -xz 1 3 2>/dev/null || iostat 1 3
vmstat 1 5
lsblk -o NAME,TYPE,SIZE,MOUNTPOINT,FSTYPE,ROTA 2>/dev/null || true
cat /proc/diskstats | head
dmesg -T | grep -i -E 'i/o error|blk_update_request|reset|ata|nvme|ext4|xfs' | tail -n 20 2>/dev/null || true
```

BSD/macOS:
```sh
iostat -d 1 3
diskutil list 2>/dev/null || true
dmesg | tail -n 40 2>/dev/null || true
```

Interpretation:
- High `%util` with high await/queue: saturation.
- High await with low throughput: latency issue (device, network storage, contention).
- Correlate with filesystem and application wait (iowait).

## 4) Filesystems

**Utilization:** space/inodes. **Saturation:** writeback pressure, full disk. **Errors:** read-only remounts, journal errors.

Linux:
```sh
df -h
df -i 2>/dev/null || true
mount | head -n 40
findmnt 2>/dev/null | head -n 40 || true
cat /proc/sys/fs/file-nr 2>/dev/null || true
```

BSD/macOS:
```sh
df -h
mount
```

Interpretation:
- inode exhaustion can break writes with free space remaining.
- Read-only remount often signals fs corruption or device error.
- Check dirty/writeback when writes stall.

## 5) Networking

**Utilization:** bandwidth (if observable). **Saturation:** drops, retransmits, queue overflows, socket backlogs. **Errors:** interface errors, DNS failures.

Linux:
```sh
ip -br addr 2>/dev/null || ifconfig
ip -s link 2>/dev/null || true
ss -s 2>/dev/null || netstat -s 2>/dev/null | head -n 40
ss -lntup 2>/dev/null | head -n 40 || netstat -an 2>/dev/null | head -n 40
cat /proc/net/snmp 2>/dev/null | head -n 40 || true
```

BSD/macOS:
```sh
ifconfig
netstat -i
netstat -s | head -n 40
netstat -an | head -n 40
```

Interpretation:
- RX/TX drops/errors: NIC, driver, congestion, buffer issues.
- Retransmits: packet loss/congestion/path issues.
- Many TIME_WAIT/CLOSE_WAIT: connection lifecycle or app leak.
- DNS/connectivity checks: `getent hosts` or `nslookup`/`dig` when present (network read, no mutation).

## 6) Kernel/process internals

**Utilization:** process count, fd usage. **Saturation:** PID/fd limits, runnable queues. **Errors:** kernel oops, segfaults, blocked tasks.

Linux:
```sh
ps -eo pid,ppid,user,stat,ni,pri,%cpu,%mem,rss,vsz,etime,comm --sort=-%mem | head
ps -eo stat | sort | uniq -c | sort -rn | head
ulimit -a 2>/dev/null || true
cat /proc/sys/kernel/pid_max 2>/dev/null || true
sysctl kernel.threads-max fs.file-max 2>/dev/null || true
dmesg -T | tail -n 60 2>/dev/null || true
```

BSD/macOS:
```sh
ps -axo pid,ppid,user,state,%cpu,%mem,rss,vsz,etime,comm | head
sysctl kern.maxproc kern.maxfiles 2>/dev/null || true
ulimit -a 2>/dev/null || true
dmesg | tail -n 60 2>/dev/null || true
```

Interpretation:
- `D` state tasks (Linux): uninterruptible I/O or kernel wait.
- FD exhaustion causes "too many open files".
- Repeated OOM/kills indicate memory limit or leak.
- In containers, check cgroup limits and namespace context.

## Correlation checklist

- CPU high + low iowait + high run queue => CPU saturation.
- CPU idle-ish + high iowait + disk await => storage bottleneck.
- Memory available low + swap activity + reclaim/OOM => memory pressure.
- Network retransmits/drops + app timeouts => path/congestion.
- One process leaking RSS/FDs over time => process leak; get time series.

## Evidence template

Record for each key claim:

- command
- timestamp/host
- relevant output lines
- interpretation
- confidence (high/medium/low)
- missing data
