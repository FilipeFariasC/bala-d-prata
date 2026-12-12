#!/bin/sh
# Validate a project TODO task-file tree. Read-only and offline.
# Usage: validate-todo.sh [<todo-root>]   (default: .opencode/todo)
set -eu

root=${1:-.opencode/todo}
root=${root%/}
[ -n "$root" ] || root=/

if [ -f "$root" ]; then
  printf 'Error: %s is a legacy single-file TODO; run migrate-todo.sh first.\n' "$root" >&2
  exit 2
fi
[ -d "$root" ] || { printf 'Error: TODO root not found: %s\n' "$root" >&2; exit 2; }

tmp=$(mktemp -d "${TMPDIR:-/tmp}/project-todo-validate.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT INT TERM

errors=0
err() {
  printf '%s\n' "$1" >&2
  errors=$((errors + 1))
}

find "$root" -type d -print > "$tmp/dirs"
while IFS= read -r dir; do
  rel=${dir#"$root"}
  rel=${rel#/}
  [ -z "$rel" ] && continue
  case "$rel" in
    */*) err "$dir:1: nested directories are not allowed" ;;
    backlog|next|in-progress|blocked|done) ;;
    *) err "$dir:1: unknown status directory: $rel" ;;
  esac
done < "$tmp/dirs"

find "$root" -type l -print > "$tmp/links"
while IFS= read -r link; do
  err "$link:1: symlinks are not allowed in the TODO tree"
done < "$tmp/links"

find "$root" -type f ! -name '*.md' -print > "$tmp/other"
while IFS= read -r other; do
  err "$other:1: only Markdown task files are allowed"
done < "$tmp/other"

: > "$tmp/ids"

validate_file() {
  file=$1
  status=$2
  awk -v file="$file" -v status="$status" '
    function err(msg) {
      printf "%s:%d: %s\n", file, (FNR > 0 ? FNR : 1), msg > "/dev/stderr"
      errors++
    }
    function is_date(s, m, d) {
      if (s !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) return 0
      m = substr(s, 6, 2) + 0
      d = substr(s, 9, 2) + 0
      return (m >= 1 && m <= 12 && d >= 1 && d <= 31)
    }
    BEGIN { errors = 0; body = 0 }
    FNR == 1 {
      if ($0 !~ /^# T-[0-9]+ .+$/) {
        err("first line must be: # T-007 Task title")
      } else {
        id = $2
        sub(/^T-/, "", id)
        title = substr($0, length($2) + 4)
        if (title !~ /[^ ]/) err("title is empty")
      }
      next
    }
    FNR == 2 {
      if ($0 != "") err("line 2 must be blank")
      next
    }
    FNR >= 3 {
      if (body) next
      if ($0 == "") { body = 1; next }
      key = $0
      sub(/:.*/, "", key)
      val = $0
      sub(/^[^:]*: /, "", val)
      if (key == "Created") {
        if (created != "") err("duplicate Created line")
        created = val
      } else if (key == "Updated") {
        if (updated != "") err("duplicate Updated line")
        updated = val
      } else if (key == "Context") {
        if (context != "") err("duplicate Context line")
        context = val
      } else if (key == "Blocked by") {
        if (blocked_by != "") err("duplicate Blocked by line")
        blocked_by = val
      } else if (key == "Completed") {
        if (completed != "") err("duplicate Completed line")
        completed = val
      } else if (key == "Outcome") {
        if (outcome != "") err("duplicate Outcome line")
        outcome = val
      } else {
        err("unknown metadata line: " $0)
      }
      next
    }
    END {
      if (id == "") err("missing task ID in title line")
      if (created == "") err("missing Created: YYYY-MM-DD")
      else if (!is_date(created)) err("invalid Created date: " created)
      if (updated == "") err("missing Updated: YYYY-MM-DD")
      else if (!is_date(updated)) err("invalid Updated date: " updated)
      if (created != "" && updated != "" && created ~ /^[0-9]/ && updated ~ /^[0-9]/ && updated < created) err("Updated must be >= Created")
      if (blocked_by != "" && status != "blocked") err("Blocked by is only allowed in blocked/")
      if (status == "blocked" && blocked_by == "") err("blocked tasks require Blocked by: ...")
      if (status == "done") {
        if (completed == "") err("done tasks require Completed: YYYY-MM-DD")
        else if (!is_date(completed)) err("invalid Completed date: " completed)
        if (outcome != "" && outcome != "completed" && outcome != "cancelled") err("Outcome must be completed or cancelled")
        if (created != "" && completed != "" && created ~ /^[0-9]/ && completed ~ /^[0-9]/ && completed < created) err("Completed must be >= Created")
      } else {
        if (completed != "") err("Completed is only allowed in done/")
        if (outcome != "") err("Outcome is only allowed in done/")
      }
      if (errors > 0) exit 1
      print id
    }
  ' "$file"
}

find "$root" -type f -name '*.md' -print | sort > "$tmp/files"
while IFS= read -r file; do
  rel=${file#"$root"/}
  case "$rel" in
    */*/*) err "$file:1: nested task paths are not allowed"; continue ;;
    */*) ;;
    *) err "$file:1: root-level files are not allowed"; continue ;;
  esac
  status=${rel%%/*}
  name=${rel#*/}
  case "$status" in
    backlog|next|in-progress|blocked|done) ;;
    *) err "$file:1: unknown status directory: $status"; continue ;;
  esac
  case "$name" in
    P[0-3]_*.md) ;;
    *) err "$file:1: filename must be P0..P3_<topic>.md"; continue ;;
  esac
  topic=${name#*_}
  topic=${topic%.md}
  if ! printf '%s\n' "$topic" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
    err "$file:1: invalid topic slug: $topic"
    continue
  fi
  if [ "${#topic}" -gt 60 ]; then
    err "$file:1: topic slug exceeds 60 characters"
    continue
  fi
  if id=$(validate_file "$file" "$status"); then
    printf 'T-%s\n' "$id" >> "$tmp/ids"
  else
    errors=$((errors + 1))
  fi
done < "$tmp/files"

duplicates=$(sort "$tmp/ids" | uniq -d)
if [ -n "$duplicates" ]; then
  printf 'Duplicate task IDs: %s\n' "$duplicates" >&2
  errors=$((errors + 1))
fi

if [ "$errors" -gt 0 ]; then
  printf 'TODO tree validation failed\n' >&2
  exit 1
fi
printf 'TODO tree validation OK\n'
