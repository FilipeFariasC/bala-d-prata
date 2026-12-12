#!/bin/sh
# Add one task file to a project TODO tree.
# Usage: add-task.sh <todo-root> <status> <priority> <title> [options]
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
die() { printf 'Error: %s\n' "$1" >&2; exit 1; }
usage() {
  printf 'Usage: %s <todo-root> <status> <priority> <title> [--topic <slug>] [--context <text>] [--blocked-by <text>] [--completed <date>] [--outcome <completed|cancelled>]\n' "$0" >&2
  exit 2
}

[ $# -ge 4 ] || usage
root=${1%/}; status=$2; priority=$3; title=$4
shift 4

topic=''; context=''; blocked_by=''; completed=''; outcome=''
while [ $# -gt 0 ]; do
  case "$1" in
    --topic) [ $# -ge 2 ] || usage; topic=$2; shift 2 ;;
    --context) [ $# -ge 2 ] || usage; context=$2; shift 2 ;;
    --blocked-by) [ $# -ge 2 ] || usage; blocked_by=$2; shift 2 ;;
    --completed) [ $# -ge 2 ] || usage; completed=$2; shift 2 ;;
    --outcome) [ $# -ge 2 ] || usage; outcome=$2; shift 2 ;;
    --) shift; break ;;
    *) die "unknown option: $1" ;;
  esac
done
[ $# -eq 0 ] || die "unexpected argument: $1"

case "$status" in backlog|next|in-progress|blocked|done) ;; *) die "invalid status: $status" ;; esac
case "$priority" in P0|P1|P2|P3) ;; *) die "invalid priority: $priority" ;; esac
[ -n "$title" ] || die "title must not be empty"
if printf '%s' "$title" | grep -q '[[:cntrl:]]'; then die "title must not contain control characters"; fi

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

if [ -z "$topic" ]; then
  topic=$(sh "$script_dir/slugify.sh" "$title")
else
  topic=$(sh "$script_dir/slugify.sh" "$topic")
fi
case "$topic" in ''|*[!a-z0-9-]*|-*|*-) die "invalid topic slug: $topic" ;; esac
if [ "${#topic}" -gt 60 ]; then die "topic slug exceeds 60 characters"; fi

if [ -d "$root" ]; then
  sh "$script_dir/validate-todo.sh" "$root" >/dev/null || die "existing TODO tree is invalid"
fi
mkdir -p "$root/$status"

id=$(sh "$script_dir/next-id.sh" "$root")
target="$root/$status/${priority}_${topic}.md"
suffix=2
while [ -e "$target" ]; do
  base=$(printf '%s' "$topic" | cut -c1-56 | sed -e 's/-$//')
  target="$root/$status/${priority}_${base}-${suffix}.md"
  suffix=$((suffix + 1))
done

tmp=$(mktemp "$target.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT INT TERM
{
  printf '# %s %s\n\n' "$id" "$title"
  printf 'Created: %s\n' "$today"
  printf 'Updated: %s\n' "$today"
  if [ -n "$context" ]; then printf 'Context: %s\n' "$context"; fi
  if [ -n "$blocked_by" ]; then printf 'Blocked by: %s\n' "$blocked_by"; fi
  if [ -n "$completed" ]; then printf 'Completed: %s\n' "$completed"; fi
  if [ -n "$outcome" ]; then printf 'Outcome: %s\n' "$outcome"; fi
} > "$tmp"
mv -- "$tmp" "$target"
trap - EXIT INT TERM

if ! sh "$script_dir/validate-todo.sh" "$root" >/dev/null; then
  rm -f -- "$target"
  die "new task failed validation; removed $target"
fi
printf 'Added %s: %s\n' "$id" "$target"
