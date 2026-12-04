#!/bin/sh
# Read-only OS snapshot for Unix/Linux/BSD analysis.
# No mutations, no sudo, no network.
# Usage: os-snapshot.sh [--section all|identity|cpu|memory|disk|fs|net|proc|kernel]

set -eu

usage() {
  cat <<'USAGE'
Usage: os-snapshot.sh [--section SECTION]

Read-only operating system snapshot. No mutations.

Sections:
  all       All sections (default)
  identity  Host, OS, kernel, uptime, virtualization hints
  cpu       CPU/load/scheduler pressure
  memory    Memory/swap/pressure/OOM signals
  disk      Block I/O and device state
  fs        Filesystems, mounts, file descriptors
  net       Network interfaces, sockets, counters
  proc      Process and limit summary
  kernel    Kernel messages and key sysctls

Notes:
  - Missing commands are reported as unavailable.
  - No sudo is used. Some data may be limited without privileges.
USAGE
}

section_want='all'
while [ $# -gt 0 ]; do
  case "$1" in
    --section)
      [ $# -ge 2 ] || { printf 'Error: --section requires a value\n' >&2; exit 2; }
      section_want=$2
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Error: unknown argument: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$section_want" in
  all|identity|cpu|memory|disk|fs|net|proc|kernel) ;;
  *) printf 'Error: invalid section: %s\n' "$section_want" >&2; exit 2 ;;
esac

has() { command -v "$1" >/dev/null 2>&1; }
want() { [ "$section_want" = 'all' ] || [ "$section_want" = "$1" ]; }

section() {
  printf '\n== %s ==\n' "$1"
}

run() {
  title=$1
  shift
  printf '\n-- %s --\n' "$title"
  if ! has "$1"; then
    printf 'unavailable: %s\n' "$1"
    return 0
  fi
  "$@" 2>&1 || printf '[command exited %s]\n' "$?"
}

run_sh() {
  title=$1
  cmd=$2
  printf '\n-- %s --\n' "$title"
  sh -c "$cmd" 2>&1 || printf '[command exited %s]\n' "$?"
}

cat_if() {
  title=$1
  path=$2
  printf '\n-- %s --\n' "$title"
  if [ -r "$path" ]; then
    cat "$path" 2>&1 || printf '[read failed %s]\n' "$?"
  else
    printf 'unavailable: %s\n' "$path"
  fi
}

if want identity; then
  section "identity"
  run "date_utc" date -u
  run "uname" uname -a
  run "uptime" uptime
  if [ -r /etc/os-release ]; then cat_if "os_release" /etc/os-release; fi
  if has sw_vers; then run "sw_vers" sw_vers; fi
  if has hostname; then run "hostname" hostname; fi
  if has id; then run "id" id; fi
fi

if want cpu; then
  section "cpu"
  if has nproc; then run "nproc" nproc; fi
  if has lscpu; then run "lscpu" lscpu; fi
  run_sh "loadavg" 'if [ -r /proc/loadavg ]; then cat /proc/loadavg; elif command -v sysctl >/dev/null 2>&1; then sysctl vm.loadavg 2>/dev/null; else echo unavailable; fi'
  if has ps; then
    run_sh "top_cpu_processes" 'ps -eo pid,ppid,user,stat,%cpu,%mem,comm --sort=-%cpu 2>/dev/null | head -n 15 || ps -axo pid,ppid,user,state,%cpu,%mem,comm 2>/dev/null | head -n 15 || echo unavailable'
  fi
  if has vmstat; then run "vmstat" vmstat 1 3; fi
  if has mpstat; then run "mpstat" mpstat -P ALL 1 1; fi
  cat_if "cpu_pressure" /proc/pressure/cpu
fi

if want memory; then
  section "memory"
  if has free; then run "free" free -h; fi
  cat_if "meminfo" /proc/meminfo
  cat_if "memory_pressure" /proc/pressure/memory
  if has vm_stat; then run "vm_stat" vm_stat; fi
  if has sysctl; then run_sh "swapusage" 'sysctl vm.swapusage 2>/dev/null || true'; fi
  if has swapon; then run "swapon" swapon --show; fi
  run_sh "oom_dmesg" 'if command -v dmesg >/dev/null 2>&1; then dmesg -T 2>/dev/null | grep -i -E "oom|killed process|out of memory" | tail -n 20 || dmesg 2>/dev/null | grep -i -E "oom|killed process|out of memory" | tail -n 20 || true; else echo unavailable; fi'
fi

if want disk; then
  section "disk"
  if has iostat; then run "iostat" iostat -xz 1 2; fi
  if has lsblk; then run "lsblk" lsblk -o NAME,TYPE,SIZE,MOUNTPOINT,FSTYPE,ROTA,RO; fi
  cat_if "diskstats" /proc/diskstats
  run_sh "io_errors_dmesg" 'if command -v dmesg >/dev/null 2>&1; then dmesg -T 2>/dev/null | grep -i -E "i/o error|blk_update_request|nvme|ata|reset|ext4|xfs|btrfs" | tail -n 20 || dmesg 2>/dev/null | grep -i -E "i/o error|blk_update_request|nvme|ata|reset|ext4|xfs|btrfs" | tail -n 20 || true; else echo unavailable; fi'
fi

if want fs; then
  section "filesystem"
  run "df_h" df -h
  run_sh "df_i" 'df -i 2>/dev/null || df -h 2>/dev/null || echo unavailable'
  run "mount" mount
  if has findmnt; then run "findmnt" findmnt; fi
  cat_if "file_nr" /proc/sys/fs/file-nr
fi

if want net; then
  section "network"
  if has ip; then run "ip_addr" ip -br addr; fi
  if has ip; then run "ip_link" ip -s link; fi
  if has ifconfig; then run "ifconfig" ifconfig -a; fi
  if has ss; then run "ss_summary" ss -s; fi
  if has ss; then run "ss_listening" ss -lntup; fi
  if has netstat; then run "netstat_s" netstat -s; fi
  if has netstat; then run "netstat_an" netstat -an; fi
fi

if want proc; then
  section "process"
  if has ps; then
    run_sh "top_mem_processes" 'ps -eo pid,ppid,user,stat,%cpu,%mem,rss,vsz,etime,comm --sort=-%mem 2>/dev/null | head -n 15 || ps -axo pid,ppid,user,state,%cpu,%mem,rss,vsz,etime,comm 2>/dev/null | head -n 15 || echo unavailable'
    run_sh "process_states" 'ps -eo stat 2>/dev/null | awk "{print substr(\$1,1,1)}" | sort | uniq -c | sort -rn | head || ps -axo state 2>/dev/null | awk "{print substr(\$1,1,1)}" | sort | uniq -c | sort -rn | head || echo unavailable'
  fi
  run_sh "ulimit" 'ulimit -a 2>/dev/null || echo unavailable'
  cat_if "pid_max" /proc/sys/kernel/pid_max
  if has sysctl; then run_sh "kernel_limits" 'sysctl kern.maxproc kern.maxfiles kernel.threads-max fs.file-max 2>/dev/null || true'; fi
fi

if want kernel; then
  section "kernel"
  run_sh "dmesg_tail" 'if command -v dmesg >/dev/null 2>&1; then dmesg -T 2>/dev/null | tail -n 60 || dmesg 2>/dev/null | tail -n 60; else echo unavailable; fi'
  if has sysctl; then run_sh "sysctl_sample" 'sysctl kernel.osrelease kernel.hostname vm.swappiness vm.dirty_ratio vm.dirty_background_ratio net.core.somaxconn 2>/dev/null || true'; fi
fi

printf '\n== done ==\n'
