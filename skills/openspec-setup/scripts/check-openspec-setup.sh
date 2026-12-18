#!/bin/sh
# Check OpenSpec/OpenCode coexistence. Read-only; no network; no installs.
set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

issues=0
warn() {
  printf 'warning: %s\n' "$1"
}
error() {
  printf 'error: %s\n' "$1"
  issues=$((issues + 1))
}
ok() {
  printf 'ok: %s\n' "$1"
}

if [ ! -f openspec/config.yaml ]; then
  echo "status: not-initialized"
  echo "recommendation: openspec init --scope project --tools opencode"
  echo "note: no OpenSpec-owned files were modified"
  exit 0
fi

echo "status: initialized"
echo "root: $PWD"

if [ -L .agents/skills ]; then
  error ".agents/skills is a symlink; project scope expects a real directory"
elif [ -d .agents/skills ]; then
  ok ".agents/skills exists"
  if [ -d .agents/skills/openspec ]; then
    ok "OpenSpec router skill present"
  else
    warn "OpenSpec router skill missing; refresh with openspec update"
  fi
  for entry in .agents/skills/*; do
    [ -e "$entry" ] || continue
    name=$(basename -- "$entry")
    case "$name" in
      openspec|openspec-*) ;;
      .openspec-target) ;;
      *) warn "unexpected non-OpenSpec directory in .agents/skills: $name" ;;
    esac
  done
else
  error ".agents/skills is missing for project-local OpenSpec skills"
fi

if [ -d openspec/specs ]; then
  ok "openspec/specs exists"
else
  warn "openspec/specs is absent; OpenSpec may still be valid if no specs are defined yet"
fi

if [ -d openspec/changes ]; then
  ok "openspec/changes exists"
else
  warn "openspec/changes is absent; OpenSpec may still be valid if no changes exist yet"
fi

for path in \
  .opencode/skills/openspec \
  .opencode/agents/openspec.md \
  .opencode/commands/openspec.md
do
  if [ -e "$path" ] || [ -L "$path" ]; then
    error "official OpenSpec artifact must not live under .opencode: $path"
  fi
done

if [ -d .opencode/skills ]; then
  for entry in .opencode/skills/openspec-*; do
    [ -e "$entry" ] || continue
    name=$(basename -- "$entry")
    [ "$name" = "openspec-setup" ] && continue
    error "official OpenSpec skill copied into .opencode: $name"
  done
fi

if [ "$issues" -eq 0 ]; then
  echo "ok: no OpenSpec/OpenCode ownership conflicts detected"
  exit 0
fi

echo "issues: $issues"
exit 1
