#!/bin/sh
# Offline structural check for the python skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

grep -Fqx 'name: python' "$SKILL" || fail "frontmatter name is wrong"
grep -Fq 'description: "Write, review, and refactor senior-level Python 3 code' "$SKILL" ||
  fail "description does not match"

for section in \
  'Scope' \
  'Operating contract' \
  'Version model' \
  'Tooling baseline' \
  'Modes' \
  'Routing' \
  'Core rules' \
  'Other skills' \
  'References'
do
  grep -Fqx "## $section" "$SKILL" || fail "missing section: $section"
done

for reference in \
  language-and-typing.md \
  architecture.md \
  concurrency.md \
  errors-and-observability.md \
  security.md \
  testing.md \
  tooling-and-packaging.md \
  performance.md \
  review-checklist.md
do
  [ -f "$SKILL_DIR/references/$reference" ] || fail "missing reference: references/$reference"
  grep -Fq "references/$reference" "$SKILL" || fail "reference not linked from SKILL.md: $reference"
done

for token in \
  'asyncio.TaskGroup' \
  'CancelledError' \
  'shell=True' \
  'pickle' \
  'Protocol' \
  'mypy' \
  'pyright' \
  'ruff' \
  'uv.lock' \
  'pytest' \
  'bandit' \
  'pip-audit'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: python skill structure verified (%s lines)\n' "$lines"
