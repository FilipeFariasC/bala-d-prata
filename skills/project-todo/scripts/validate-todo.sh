#!/bin/sh
# Validate a project TODO file format (project-todo skill).
# Read-only. No network. No installs.
# Usage: validate-todo.sh <todo-file>

set -eu

usage() {
  echo "Usage: $0 <todo-file>" >&2
  exit 2
}

[ $# -eq 1 ] || usage
file=$1
[ -f "$file" ] || { echo "Error: file not found: $file" >&2; exit 2; }

awk '
BEGIN {
  errors = 0
  saw_title = 0
  saw_updated = 0
  section = ""
  in_task = 0
}
function err(msg) {
  printf "%s:%d: %s\n", FILENAME, NR, msg > "/dev/stderr"
  errors++
}
function is_section(name) {
  return (name == "In progress" || name == "Next" || name == "Blocked" || name == "Backlog" || name == "Done")
}
function section_checkbox_ok(sec, box) {
  if (sec == "Done") return (box == "x")
  return (box == " ")
}
/^# Project TODO[[:space:]]*$/ { saw_title = 1; next }
/^Last updated: [0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]]*$/ { saw_updated = 1; next }
/^## / {
  name = $0
  sub(/^## /, "", name)
  if (!is_section(name)) {
    err("unknown section: " name)
  }
  section = name
  next
}
/^- \[[ x]\] / {
  if (section == "") {
    err("task appears outside a section")
  }
  line = $0
  if (line !~ /^- \[[ x]\] \*\*T-[0-9]+\*\* \*\*P[0-3]\*\* /) {
    err("task must match: - [ ] **T-001** **P1** Title — context")
    next
  }
  box = substr(line, 4, 1)
  if (!section_checkbox_ok(section, box)) {
    if (section == "Done") err("tasks in Done must use [x]")
    else err("tasks outside Done must use [ ]")
  }
  id = line
  sub(/^- \[[ x]\] \*\*/, "", id)
  sub(/\*\*.*/, "", id)
  if (seen[id]++) {
    err("duplicate task ID: " id)
  }
  if (section == "Done" && line !~ /\([0-9]{4}-[0-9]{2}-[0-9]{2}\)[[:space:]]*$/) {
    err("done task must end with completion date (YYYY-MM-DD)")
  }
  next
}
/^- / {
  if (section != "") err("task line missing required ID/priority format")
  next
}
END {
  if (!saw_title) { printf "%s:1: missing title: # Project TODO\n", FILENAME > "/dev/stderr"; errors++ }
  if (!saw_updated) { printf "%s:1: missing or invalid Last updated: YYYY-MM-DD\n", FILENAME > "/dev/stderr"; errors++ }
  if (errors > 0) {
    printf "TODO validation failed: %d error(s)\n", errors > "/dev/stderr"
    exit 1
  }
  print "TODO validation OK"
}
' "$file"
