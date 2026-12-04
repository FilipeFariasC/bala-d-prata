# POSIX shell recipes

## Script skeleton

```sh
#!/bin/sh
# Description: one-line purpose.
# Usage: script.sh [-n] [-o file] -- <arg>

set -eu

usage() {
  cat <<'USAGE'
Usage: script.sh [-h] [-o file] <arg>

Options:
  -h        Show help
  -o FILE   Output file
USAGE
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

out=''
while getopts ':ho:' opt; do
  case "$opt" in
    h) usage; exit 0 ;;
    o) out=$OPTARG ;;
    :) die "option requires an argument: -$OPTARG" ;;
    \?) die "unknown option: -$OPTARG" ;;
  esac
done
shift $((OPTIND - 1))

[ $# -ge 1 ] || { usage >&2; exit 2; }
arg=$1
```

## Safe temp dir

```sh
tmpdir=''
cleanup() {
  if [ -n "${tmpdir:-}" ] && [ -d "$tmpdir" ]; then
    rm -rf -- "$tmpdir"
  fi
}
trap cleanup EXIT INT TERM
tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/mytool.XXXXXX") || die "mktemp failed"
```

## Atomic write

```sh
tmpfile=$(mktemp "${TMPDIR:-/tmp}/myfile.XXXXXX") || exit 1
printf '%s\n' "$content" > "$tmpfile" || exit 1
mv -f -- "$tmpfile" "$dest"
```

## Lock (portable mkdir lock)

```sh
lockdir=${TMPDIR:-/tmp}/mytool.lock
if ! mkdir "$lockdir" 2>/dev/null; then
  die "lock exists: $lockdir"
fi
trap 'rmdir "$lockdir" 2>/dev/null || true' EXIT INT TERM
```

## Read file line by line

```sh
while IFS= read -r line || [ -n "$line" ]; do
  printf '%s\n' "$line"
done < "$file"
```

## Command existence

```sh
has() { command -v "$1" >/dev/null 2>&1; }
has curl || die "curl is required"
```

## Safe command execution

```sh
# No eval. Build positional args.
set -- --flag "$value" -- "$path"
mycmd "$@"
```

## Retry (bounded)

```sh
attempt=1
max=3
until mycmd; do
  [ "$attempt" -lt "$max" ] || die "failed after $attempt attempts"
  attempt=$((attempt + 1))
  sleep 1
done
```

## Read-only OS snapshot pattern

```sh
section() { printf '\n== %s ==\n' "$1"; }
has() { command -v "$1" >/dev/null 2>&1; }

section "identity"
uname -a
date -u 2>/dev/null || date

section "cpu"
uptime
if has vmstat; then vmstat 1 3; fi
```

## Check script

```sh
sh -n scripts/myscript.sh
bash --posix -n scripts/myscript.sh
shellcheck --shell=sh scripts/myscript.sh  # if available
```
