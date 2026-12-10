#!/bin/sh
# Offline structural check for the graphql skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

expected_description='description: "Designs, implements, and audits production-grade GraphQL APIs: schema-first SDL design, resolver architecture, DataLoader batching and N+1 prevention, query depth/complexity/cost limits, Relay cursor connections, persisted queries, partial error handling, and Apollo/Relay client patterns. Use when authoring or reviewing GraphQL schemas, resolvers, clients, gateways, or operational controls."'
grep -Fqx "$expected_description" "$SKILL" || fail "description does not match"
grep -Fqx 'name: graphql' "$SKILL" || fail "frontmatter name is wrong"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'Standards references' \
  'Schema design' \
  'Resolver architecture' \
  'Query depth, complexity, and cost limits' \
  'N+1 prevention with DataLoader' \
  'Cursor-based connections' \
  'Persisted queries' \
  'Partial error handling' \
  'Apollo and Relay clients' \
  'Security and operations' \
  'Patterns' \
  'Anti-patterns' \
  'Audit checklist' \
  'Audit output format' \
  'Scripts' \
  'References'
do
  grep -Fqx "## $section" "$SKILL" || fail "missing section: $section"
done

for token in \
  'DataLoader' \
  'maxDepth' \
  'maxComplexity' \
  'pageInfo' \
  'after: String' \
  'persisted' \
  'extensions.code' \
  'Apollo' \
  'Relay' \
  '### [Blocking] Title' \
  '### [Warning] Title' \
  '### [Suggestion] Title' \
  '- File: `path/to/file:line`'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: graphql skill structure verified (%s lines)\n' "$lines"
