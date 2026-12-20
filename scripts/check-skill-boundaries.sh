#!/bin/sh
# Offline validation of the skill boundary contract (config/skill-boundaries.json).
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
REGISTRY="$ROOT_DIR/config/skill-boundaries.json"
SETUP_SH="$ROOT_DIR/setup/opencode.sh"
SKILLS_DIR="$ROOT_DIR/skills"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

command -v jq >/dev/null 2>&1 || fail "jq is required"

[ -f "$REGISTRY" ] || fail "boundary registry missing: config/skill-boundaries.json"
jq -e '.version and .updated and (.skills | type == "object")' "$REGISTRY" >/dev/null ||
  fail "registry needs version, updated, and a skills object"

# Owns/delegates/does_not_own must be arrays; owns must be non-empty.
mkdir -p /tmp/opencode
jq -e '[ .skills | to_entries[] | select(
      (.value.owns | type != "array")
      or ((.value.owns | length) == 0)
      or ((.value.delegates // []) | type != "array")
      or ((.value.does_not_own // []) | type != "array")
    ) | .key ]' "$REGISTRY" >/tmp/opencode/boundary-shape.json ||
  fail "malformed entries (owns/delegates/does_not_own must be arrays, owns non-empty)"
bad=$(jq -r '.[]' /tmp/opencode/boundary-shape.json | head -n 1)
[ -z "$bad" ] || fail "malformed entry: $bad"

# Every delegate must reference a registered skill.
delegates=$(jq -r '[.skills | to_entries[] | .value.delegates // [] | .[]] | unique | .[]' "$REGISTRY")
for delegate in $delegates; do
  jq -e --arg id "$delegate" '.skills | has($id)' "$REGISTRY" >/dev/null ||
    fail "delegate '$delegate' is not a registered skill"
done

# Every skill directory is in the registry; every registry entry has a skill directory.
for skill in "$SKILLS_DIR"/*/SKILL.md; do
  [ -f "$skill" ] || continue
  dir=$(basename -- "$(dirname -- "$skill")")
  jq -e --arg id "$dir" '.skills | has($id)' "$REGISTRY" >/dev/null ||
    fail "skill '$dir' has no boundary entry"
done
registered=$(jq -r '.skills | keys[]' "$REGISTRY")
for id in $registered; do
  [ -f "$SKILLS_DIR/$id/SKILL.md" ] || fail "boundary entry '$id' has no skills/$id/SKILL.md"
done

# Every setup/opencode.sh skill registration is covered by the registry.
setup_ids=$(grep -o '^\.opencode/skills/[a-z0-9-]*|' "$SETUP_SH" | sed 's|^\.opencode/skills/||; s|$||' | tr -d '|' | sort -u)
[ -n "$setup_ids" ] || fail "no skill registrations found in setup/opencode.sh"
for id in $setup_ids; do
  jq -e --arg id "$id" '.skills | has($id)' "$REGISTRY" >/dev/null ||
    fail "registered skill '$id' has no boundary entry"
done

# The focused skills the boundary refactor introduced must be registered and routed.
for id in security privacy; do
  grep -Fq ".opencode/skills/$id|skills/$id" "$SETUP_SH" ||
    fail "skill '$id' is not registered in setup/opencode.sh"
  grep -Fq "\`$id\`" "$ROOT_DIR/agents/dev/dev.md" ||
    fail "dev agent does not route '$id'"
done

printf 'OK: skill boundary contract verified (%s skills)\n' "$(printf '%s\n' "$registered" | wc -l | tr -d '[:space:]')"
