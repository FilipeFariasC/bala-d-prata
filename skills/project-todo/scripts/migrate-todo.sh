#!/bin/sh
# Migrate a legacy single-file TODO into a task-file tree, preserving IDs.
# Usage: migrate-todo.sh <legacy-file> [<todo-root>]   (default root: .opencode/todo)
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
die() { printf 'Error: %s\n' "$1" >&2; exit 1; }
usage() {
  printf 'Usage: %s <legacy-file> [<todo-root>]\n' "$0" >&2
  exit 2
}

[ $# -ge 1 ] && [ $# -le 2 ] || usage
legacy=$1
root=${2:-.opencode/todo}
root=${root%/}
[ -n "$root" ] || root=/
[ -f "$legacy" ] || die "legacy TODO file not found: $legacy"

if [ -e "$root" ]; then
  if [ ! -d "$root" ]; then die "target exists and is not a directory: $root"; fi
  entries=$(find "$root" -print | sed -n '1d')
  [ -z "$entries" ] || die "target TODO tree is not empty: $root"
fi

today=${TODO_DATE:-$(date +%Y-%m-%d)}
case "$today" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) die "invalid TODO_DATE: $today" ;; esac

last_updated=$(sed -n 's/^Last updated: \([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\).*$/\1/p' "$legacy" | head -1)
[ -n "$last_updated" ] || last_updated=$today

tmp=$(mktemp -d "${TMPDIR:-/tmp}/project-todo-migrate.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT INT TERM

awk -v date="$last_updated" '
  function err(msg) { printf "%s:%d: %s\n", FILENAME, FNR, msg > "/dev/stderr"; errors++ }
  BEGIN { errors = 0; section = "" }
  /^## / {
    name = $0
    sub(/^## /, "", name)
    if (name == "In progress") section = "in-progress"
    else if (name == "Next") section = "next"
    else if (name == "Blocked") section = "blocked"
    else if (name == "Backlog") section = "backlog"
    else if (name == "Done") section = "done"
    else err("unknown section: " name)
    next
  }
  /^- \[[ x]\] / {
    line = $0
    box = substr(line, 4, 1)
    if (section == "") err("task appears outside a section")
    if (line !~ /^- \[[ x]\] \*\*T-[0-9]+\*\* \*\*P[0-3]\*\* /) {
      err("malformed task line")
      next
    }
    id = line
    sub(/^- \[[ x]\] \*\*/, "", id)
    sub(/\*\*.*/, "", id)
    if (seen[id]++) err("duplicate task ID: " id)
    priority = "?"
    if (match(line, /\*\*P[0-3]\*\*/)) priority = substr(line, RSTART + 2, 2)
    rest = line
    sub(/^- \[[ x]\] \*\*T-[0-9]+\*\* \*\*P[0-3]\*\* /, "", rest)

    sep = index(rest, " — ")
    if (sep > 0) {
      title = substr(rest, 1, sep - 1)
      context = substr(rest, sep + 3)
    } else {
      sep = index(rest, " - ")
      if (sep > 0) {
        title = substr(rest, 1, sep - 1)
        context = substr(rest, sep + 3)
      } else {
        title = rest
        context = ""
      }
    }
    sub(/[[:space:]]+$/, "", title)

    completed = ""
    outcome = ""
    created = date
    if (context ~ /\([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)$/) {
      completed = substr(context, length(context) - 10, 10)
      context = substr(context, 1, length(context) - 13)
      sub(/[[:space:]]+$/, "", context)
    }
    if (section == "done") {
      if (completed == "") completed = date
      created = completed
      outcome = "completed"
      if (context ~ /^cancelled:/) outcome = "cancelled"
    } else {
      completed = ""
    }
    blocked_by = ""
    if (section == "blocked") {
      blocked_by = context
      if (blocked_by == "") blocked_by = "unspecified (migrated)"
    }
    if (section == "done" && box != "x" || section != "done" && box != " ") {
      err("checkbox does not match section: " section)
    }
    printf "%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n", section, priority, id, title, context, completed, outcome, blocked_by, created
    next
  }
  /^- / { err("malformed task line"); next }
  END { if (errors > 0) exit 1 }
' "$legacy" > "$tmp/manifest" || die "legacy TODO could not be parsed"

for s in backlog next in-progress blocked done; do
  mkdir -p "$tmp/tree/$s"
done

count=0
while IFS= read -r status && IFS= read -r priority && IFS= read -r id && IFS= read -r title && IFS= read -r context && IFS= read -r completed && IFS= read -r outcome && IFS= read -r blocked_by && IFS= read -r created; do
  count=$((count + 1))
  topic=$(sh "$script_dir/slugify.sh" "$title")
  target="$tmp/tree/$status/${priority}_${topic}.md"
  suffix=2
  while [ -e "$target" ]; do
    base=$(printf '%s' "$topic" | cut -c1-56 | sed -e 's/-$//')
    target="$tmp/tree/$status/${priority}_${base}-${suffix}.md"
    suffix=$((suffix + 1))
  done
  {
    printf '# %s %s\n\n' "$id" "$title"
    printf 'Created: %s\n' "$created"
    printf 'Updated: %s\n' "$last_updated"
    if [ -n "$context" ]; then printf 'Context: %s\n' "$context"; fi
    if [ -n "$blocked_by" ]; then printf 'Blocked by: %s\n' "$blocked_by"; fi
    if [ -n "$completed" ]; then printf 'Completed: %s\n' "$completed"; fi
    if [ -n "$outcome" ]; then printf 'Outcome: %s\n' "$outcome"; fi
  } > "$target"
done < "$tmp/manifest"

sh "$script_dir/validate-todo.sh" "$tmp/tree" >/dev/null || die "migrated tree failed validation"

parent=$(dirname -- "$root")
mkdir -p "$parent"
if [ -d "$root" ]; then rmdir -- "$root"; fi
mv -- "$tmp/tree" "$root"

archive="$parent/todo-archive"
mkdir -p "$archive"
archived="$archive/legacy-$(basename -- "$legacy")-$(date +%Y%m%d%H%M%S).md"
mv -- "$legacy" "$archived"

printf 'Migrated %s task(s) into %s; legacy file archived at %s\n' "$count" "$root" "$archived"
