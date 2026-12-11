#!/bin/sh
# Offline structural check for the rest skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

expected_description='description: "Designs and audits production-grade RESTful HTTP APIs: resource modeling, URI hierarchy, HATEOAS/hypermedia links, pagination, filtering/sorting, content negotiation, RFC 9457 problem details, backward-compatible versioning, and contract validation. Use when designing, reviewing, refactoring, or auditing REST APIs and API contracts."'
grep -Fqx "$expected_description" "$SKILL" || fail "description does not match"
grep -Fqx 'name: rest' "$SKILL" || fail "frontmatter name is wrong"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'Resource modeling' \
  'URI hierarchy' \
  'Methods and status semantics' \
  'Representations and content negotiation' \
  'Hypermedia and HATEOAS' \
  'Pagination' \
  'Filtering, sorting, and field selection' \
  'Errors: RFC 9457 problem details' \
  'Backward-compatible versioning' \
  'Schema and contract validation' \
  'Patterns' \
  'Anti-patterns' \
  'Audit checklist' \
  'Audit output format' \
  'References'
do
  grep -Fqx "## $section" "$SKILL" || fail "missing section: $section"
done

for token in \
  'application/problem+json' \
  '_links' \
  'nextCursor' \
  'Accept-Language' \
  'Vary:' \
  'Deprecation' \
  '### [Blocking] Title' \
  '### [Warning] Title' \
  '### [Suggestion] Title' \
  '- File: `path/to/file:line`'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: rest skill structure verified (%s lines)\n' "$lines"
