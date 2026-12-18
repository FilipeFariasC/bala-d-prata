#!/bin/sh
# Detect OpenSpec state and recommend the next official command.
# Read-only; no network; no installs.
set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

cli_status='absent'
cli_version='unknown'
if command -v openspec >/dev/null 2>&1; then
  cli_status='available'
  cli_version=$(openspec version 2>/dev/null | sed -n '1p' || echo unknown)
fi

config='absent'
specs='absent'
changes='absent'
agents_skills='absent'
router_skill='absent'
opencode='absent'
duplicate='absent'
todo='absent'

[ -f openspec/config.yaml ] && config='present'
[ -d openspec/specs ] && specs='present'
[ -d openspec/changes ] && changes='present'
[ -d .agents/skills ] && agents_skills='present'
[ -d .agents/skills/openspec ] && router_skill='present'
[ -d .opencode ] && opencode='present'
[ -d .opencode/todo ] && todo='present'
[ -e .opencode/skills/openspec ] && duplicate='present'
[ -e .opencode/agents/openspec.md ] && duplicate='present'
[ -e .opencode/commands/openspec.md ] && duplicate='present'

echo "== OpenSpec detection =="
echo "root: $PWD"
echo "cli: $cli_status ($cli_version)"
echo "openspec/config.yaml: $config"
echo "openspec/specs: $specs"
echo "openspec/changes: $changes"
echo ".agents/skills: $agents_skills"
echo ".agents/skills/openspec: $router_skill"
echo ".opencode: $opencode"
echo ".opencode/todo: $todo"
echo "duplicate official skills in .opencode: $duplicate"

echo "== recommendation =="
if [ "$config" = 'absent' ]; then
  if [ "$cli_status" = 'absent' ]; then
    echo "recommendation: install OpenSpec CLI, then run openspec init --scope project --tools opencode"
  else
    echo "recommendation: openspec init --scope project --tools opencode"
  fi
elif [ "$router_skill" = 'absent' ]; then
  echo "recommendation: refresh official skills with openspec update"
  echo "recommendation: use --dry-run --json first"
elif [ "$duplicate" = 'present' ]; then
  echo "recommendation: review duplicate OpenCode artifacts; do not copy official OpenSpec skills into .opencode"
else
  echo "recommendation: openspec validate --all and openspec status --all"
fi

echo "== done =="
