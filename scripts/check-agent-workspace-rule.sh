#!/bin/sh
# Offline check: every agent declares its multi-agent workspace content stance,
# read-only agents stay read-only, and mutating agents carry the staging rules.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
AGENTS_DIR="$ROOT_DIR/agents"
SECTION='## Multi-agent workspace content changes'

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

# Verify an exact action/resource/effect triple in an agent's frontmatter.
permission_is() {
  file=$1
  wanted_action=$2
  wanted_resource=$3
  wanted_effect=$4
  awk -v action="$wanted_action" -v resource="$wanted_resource" -v effect="$wanted_effect" '
    /^---$/ {
      delimiters++
      if (delimiters == 2) exit
      next
    }
    delimiters != 1 { next }
    $1 == "-" && $2 == "action:" {
      current_action = $3
      current_resource = ""
      current_effect = ""
      next
    }
    $1 == "resource:" {
      current_resource = $0
      sub(/^[[:space:]]*resource:[[:space:]]*/, "", current_resource)
      gsub(/^"|"$/, "", current_resource)
      next
    }
    $1 == "effect:" {
      current_effect = $2
      gsub(/"/, "", current_effect)
      if (current_action == action && current_resource == resource && current_effect == effect) found = 1
      next
    }
    END { exit(found ? 0 : 1) }
  ' "$file"
}

# Print the body of the workspace section for one agent file.
workspace_section() {
  awk -v heading="$SECTION" '
    $0 == heading { inside = 1; next }
    inside && /^## / { exit }
    inside { print }
  ' "$1"
}

readonly_agents='ama arch spec sec privacy'
mutating_agents='dev sysadmin dba start-project'
full_protocol_agents='dev sysadmin'

for file in "$AGENTS_DIR"/*/*.md; do
  [ -f "$file" ] || continue
  name=$(basename -- "$file" .md)
  grep -Fqx "$SECTION" "$file" || fail "$name: missing '$SECTION' section"
  section=$(workspace_section "$file")
  printf '%s\n' "$section" | grep -Fq 'agent-vcs-isolation' ||
    fail "$name: workspace section does not reference agent-vcs-isolation"
done

for name in $readonly_agents; do
  file="$AGENTS_DIR/$name/$name.md"
  permission_is "$file" edit '*' deny || fail "$name: read-only agent lost edit deny"
  section=$(workspace_section "$file")
  printf '%s\n' "$section" | grep -Fq 'Not applicable' ||
    fail "$name: read-only agent section must state it is not applicable"
done

for name in $mutating_agents; do
  file="$AGENTS_DIR/$name/$name.md"
  section=$(workspace_section "$file")
  printf '%s\n' "$section" | grep -Fq '.tmp' ||
    fail "$name: workspace section missing .tmp staging rule"
  printf '%s\n' "$section" | grep -Fq '.opencode/tmp/' ||
    fail "$name: workspace section missing merge manifest path"
done

for name in $full_protocol_agents; do
  section=$(workspace_section "$AGENTS_DIR/$name/$name.md")
  printf '%s\n' "$section" | grep -Fq 'worktree' ||
    fail "$name: workspace section missing tracked-content worktree rule"
  printf '%s\n' "$section" | grep -Fq 'base' ||
    fail "$name: workspace section missing base revision rule"
done

# The protocol reference exists and is linked from the skill.
reference="$ROOT_DIR/skills/agent-vcs-isolation/references/multi-agent-workspace-content.md"
[ -f "$reference" ] || fail "missing protocol reference: $reference"
grep -Fq 'references/multi-agent-workspace-content.md' "$ROOT_DIR/skills/agent-vcs-isolation/SKILL.md" ||
  fail "agent-vcs-isolation does not link the protocol reference"

# The global orchestration instruction records the tracked/non-tracked exception.
orchestration="$ROOT_DIR/instructions/agent-orchestration/AGENTS.md"
grep -Fq 'never be committed' "$orchestration" ||
  fail "agent-orchestration does not record the non-committed exception"
grep -Fq 'agent-vcs-isolation' "$orchestration" ||
  fail "agent-orchestration exception does not reference agent-vcs-isolation"

printf 'OK: agent workspace content rule verified (%s agents)\n' \
  "$(ls -d "$AGENTS_DIR"/*/ | wc -l | tr -d '[:space:]')"
