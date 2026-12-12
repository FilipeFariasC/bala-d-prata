#!/bin/sh
# Print the next unused T-### ID for a project TODO tree.
set -eu

[ $# -eq 1 ] || { printf 'Usage: %s <todo-root>\n' "$0" >&2; exit 2; }

root=${1%/}
[ -n "$root" ] || root=/

if [ -d "$root" ]; then
  max=$(find "$root" -type f -name '*.md' -exec sed -n 's/^# T-\([0-9][0-9]*\) .*/\1/p' {} + | sort -n | tail -1)
else
  max=''
fi
[ -n "$max" ] || max=0
case "$max" in
  *[!0-9]*) printf 'Error: invalid task ID: T-%s\n' "$max" >&2; exit 1 ;;
esac
printf 'T-%03d\n' "$((max + 1))"
