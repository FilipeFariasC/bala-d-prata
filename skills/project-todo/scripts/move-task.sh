#!/bin/sh
# Move a project TODO task to a new status/priority and update its metadata.
# Usage: move-task.sh <todo-root> <id> <status> [priority] [options]
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
die() { printf 'Error: %s\n' "$1" >&2; exit 1; }
usage() {
  printf 'Usage: %s <todo-root> <id> <status> [priority] [--blocked-by <text>] [--completed <date>] [--outcome <completed|cancelled>]\n' "$0" >&2
  exit 2
}

[ $# -ge 3 ] || usage
root=${1%/}; id=$2; status=$3
priority=''
if [ $# -ge 4 ]; then priority=$4; shift 4; else shift 3; fi

blocked_by=''; completed=''; outcome=''
while [ $# -gt 0 ]; do
  case "$1" in
    --blocked-by) [ $# -ge 2 ] || usage; blocked_by=$2; shift 2 ;;
    --completed) [ $# -ge 2 ] || usage; completed=$2; shift 2 ;;
    --outcome) [ $# -ge 2 ] || usage; outcome=$2; shift 2 ;;
    --) shift; break ;;
    *) die "unknown option: $1" ;;
  esac
done
[ $# -eq 0 ] || die "unexpected argument: $1"

case "$id" in T-[0-9]*) ;; *) die "invalid task ID: $id" ;; esac
case "$status" in backlog|next|in-progress|blocked|done) ;; *) die "invalid status: $status" ;; esac
if [ -n "$priority" ]; then
  case "$priority" in P0|P1|P2|P3) ;; *) die "invalid priority: $priority" ;; esac
fi

today=${TODO_DATE:-$(date +%Y-%m-%d)}
case "$today" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) die "invalid TODO_DATE: $today" ;; esac
if [ -n "$completed" ]; then
  case "$completed" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) die "invalid --completed date: $completed" ;; esac
fi
if [ -n "$outcome" ]; then
  case "$outcome" in completed|cancelled) ;; *) die "invalid --outcome: $outcome" ;; esac
fi
if [ "$status" = blocked ] && [ -z "$blocked_by" ]; then die "blocked tasks require --blocked-by"; fi
if [ "$status" != blocked ] && [ -n "$blocked_by" ]; then die "--blocked-by is only valid for status blocked"; fi
if [ "$status" != done ] && [ -n "$completed" ]; then die "--completed is only valid for status done"; fi
if [ "$status" != done ] && [ -n "$outcome" ]; then die "--outcome is only valid for status done"; fi
if [ "$status" = done ] && [ -z "$completed" ]; then completed=$today; fi
if [ "$status" = done ] && [ -z "$outcome" ]; then outcome=completed; fi

[ -d "$root" ] || die "TODO root not found: $root"
sh "$script_dir/validate-todo.sh" "$root" >/dev/null || die "TODO tree is invalid"

matches=$(find "$root" -type f -name '*.md' -exec sed -n "s/^# $id .*/x/p" {} + | wc -l | tr -d ' ')
[ "$matches" -eq 1 ] || die "expected one task with ID $id, found $matches"
file=$(find "$root" -type f -name '*.md' -exec grep -l "^# $id " {} +)
[ -n "$file" ] || die "could not locate task $id"

rel=${file#"$root"/}
old_status=${rel%%/*}
name=${rel#*/}
old_priority=${name%%_*}
topic=${name#*_}
topic=${topic%.md}
if [ -z "$priority" ]; then priority=$old_priority; fi

target="$root/$status/${priority}_${topic}.md"
suffix=2
while [ -e "$target" ] && [ "$target" != "$file" ]; do
  base=$(printf '%s' "$topic" | cut -c1-56 | sed -e 's/-$//')
  target="$root/$status/${priority}_${base}-${suffix}.md"
  suffix=$((suffix + 1))
done

tmp=$(mktemp "$file.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT INT TERM
awk -v today="$today" -v target_status="$status" \
    -v blocked_by="$blocked_by" -v completed="$completed" -v outcome="$outcome" '
  BEGIN { body = 0; saw_updated = 0; saw_blocked = 0; saw_completed = 0; saw_outcome = 0 }
  FNR <= 2 { print; next }
  body { print; next }
  /^$/ {
    if (!saw_updated) print "Updated: " today
    if (target_status == "blocked" && !saw_blocked) print "Blocked by: " blocked_by
    if (target_status == "done" && !saw_completed) print "Completed: " completed
    if (target_status == "done" && !saw_outcome) print "Outcome: " outcome
    body = 1
    print
    next
  }
  /^Updated: / { print "Updated: " today; saw_updated = 1; next }
  /^Blocked by: / {
    if (target_status == "blocked") { print "Blocked by: " blocked_by; saw_blocked = 1 }
    next
  }
  /^Completed: / {
    if (target_status == "done") { print "Completed: " completed; saw_completed = 1 }
    next
  }
  /^Outcome: / {
    if (target_status == "done") { print "Outcome: " outcome; saw_outcome = 1 }
    next
  }
  { print }
  END {
    if (!body) {
      if (!saw_updated) print "Updated: " today
      if (target_status == "blocked" && !saw_blocked) print "Blocked by: " blocked_by
      if (target_status == "done" && !saw_completed) print "Completed: " completed
      if (target_status == "done" && !saw_outcome) print "Outcome: " outcome
    }
  }
' "$file" > "$tmp"
mv -- "$tmp" "$file"
trap - EXIT INT TERM

if [ "$target" != "$file" ]; then
  mkdir -p "$(dirname -- "$target")"
  mv -- "$file" "$target"
fi

if ! sh "$script_dir/validate-todo.sh" "$root" >/dev/null; then
  die "move failed validation"
fi
printf 'Moved %s: %s -> %s\n' "$id" "$rel" "${target#"$root"/}"
