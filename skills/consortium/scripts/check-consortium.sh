#!/bin/sh
# Offline structural check for the consortium skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
ROOT_DIR=$(CDPATH= cd -- "$SKILL_DIR/../.." && pwd)

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_heading() {
  file=$1
  heading=$2
  grep -Fqx "$heading" "$file" || fail "missing '$heading' in ${file#"$SKILL_DIR"/}"
}

[ -f "$SKILL_DIR/SKILL.md" ] || fail "SKILL.md is missing"

expected_description='description: "Selects, interprets, and applies standards, patterns, and good practices when designing, implementing, migrating, or auditing software architectures, APIs, protocols, data formats, identifiers, and code. Resolves IEEE, W3C, WHATWG, IETF RFC/draft, OASIS, OMG, Ecma, Unicode, IANA, and ICANN guidance by status, version, compatibility, security, privacy, accessibility, internationalization, and interoperability. Use for standards selection, conformance review, contract design, migration/deprecation planning, and evidence-based architecture audits."'
grep -Fqx "$expected_description" "$SKILL_DIR/SKILL.md" || fail "description does not match the required text"
grep -Fqx 'name: consortium' "$SKILL_DIR/SKILL.md" || fail "frontmatter name is wrong"

for reference in $(grep -o 'references/[A-Za-z0-9._-]*\.md' "$SKILL_DIR/SKILL.md" | sort -u); do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing linked reference: $reference"
done

for body in ieee w3c whatwg ietf oasis omg ecma unicode iana icann; do
  file="$SKILL_DIR/references/$body.md"
  [ -f "$file" ] || fail "missing body reference: $body.md"
  assert_heading "$file" "## Scope"
  assert_heading "$file" "## Authoritative sources"
  assert_heading "$file" "## Publication and status model"
  assert_heading "$file" "## Version and citation rules"
  assert_heading "$file" "## Common mistakes"
  assert_heading "$file" "## Cross-body relationships"
  assert_heading "$file" "## Related skills"
done

assert_heading "$SKILL_DIR/references/selection-and-conformance.md" "## Source hierarchy"
assert_heading "$SKILL_DIR/references/selection-and-conformance.md" "## Status classification"
assert_heading "$SKILL_DIR/references/selection-and-conformance.md" "## Conformance evidence"
assert_heading "$SKILL_DIR/references/selection-and-conformance.md" "## Review checklist"

assert_heading "$SKILL_DIR/references/architecture-and-contracts.md" "## Architecture placement"
assert_heading "$SKILL_DIR/references/architecture-and-contracts.md" "## Contract definition"
assert_heading "$SKILL_DIR/references/architecture-and-contracts.md" "## Compatibility rules"
assert_heading "$SKILL_DIR/references/architecture-and-contracts.md" "## Interoperability tests"
assert_heading "$SKILL_DIR/references/architecture-and-contracts.md" "## Review checklist"

documents=$(find "$SKILL_DIR" -type f ! -path '*/scripts/*' | sort)
for document in $documents; do
  if grep -n 'TODO\|FIXME\|XXX' "$document" >/dev/null 2>&1; then
    fail "placeholder found in ${document#"$SKILL_DIR"/}"
  fi
  if grep -n '[[:blank:]]$' "$document" >/dev/null 2>&1; then
    fail "trailing whitespace in ${document#"$SKILL_DIR"/}"
  fi
done

grep -Fqx '.opencode/skills/consortium|skills/consortium' "$ROOT_DIR/setup/opencode.sh" || fail "skill is not registered in setup"
grep -Fq '`.opencode/skills/consortium`' "$ROOT_DIR/README.md" || fail "skill is not listed in README.md"
grep -Fq '`.opencode/skills/consortium`' "$ROOT_DIR/README.md.en" || fail "skill is not listed in README.md.en"
grep -Fq '## Standards and interoperability' "$ROOT_DIR/instructions/engineering-practices/AGENTS.md" || fail "engineering-practices does not reference standards practice"

printf 'OK: consortium skill structure verified\n'
