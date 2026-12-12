#!/bin/sh
# Convert text into a lowercase kebab-case topic slug (project-todo skill).
set -eu

[ $# -eq 1 ] || { printf 'Usage: %s <text>\n' "$0" >&2; exit 2; }

slug=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -e 's/[^a-z0-9][^a-z0-9]*/-/g' -e 's/^-//' -e 's/-$//' | cut -c1-60 | sed -e 's/-$//')
[ -n "$slug" ] || slug=task
printf '%s\n' "$slug"
