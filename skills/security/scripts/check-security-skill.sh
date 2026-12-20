#!/bin/sh
# Offline structural check for the security skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

grep -Fqx 'name: security' "$SKILL" || fail "frontmatter name is wrong"
grep -Fq 'description: "' "$SKILL" || fail "missing quoted description"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'Threat modeling' \
  'Application hardening' \
  'Cryptography' \
  'Secrets management' \
  'Supply chain and build' \
  'Runtime defense and audit' \
  'Vulnerability triage' \
  'Incident interface' \
  'Boundary contract' \
  'Anti-patterns' \
  'Review checklist' \
  'References'
do
  grep -Fqx "## $section" "$SKILL" || fail "missing section: $section"
done

for token in \
  'STRIDE' \
  'fail closed' \
  'injection' \
  'XSS' \
  'CSRF' \
  'SSRF' \
  'CORS' \
  'CSP' \
  'HSTS' \
  'TLS' \
  'Argon2id' \
  'rotation' \
  'SBOM' \
  'tamper-evident' \
  'identity-auth-architect' \
  'privacy' \
  'config/skill-boundaries.json'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

for reference in $(grep -o '`references/[A-Za-z0-9._-]*\.md`' "$SKILL" | tr -d '`' | sort -u); do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing linked reference: $reference"
done

if grep -n '[[:blank:]]$' "$SKILL" >/dev/null 2>&1; then
  fail "trailing whitespace"
fi

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: security skill structure verified (%s lines)\n' "$lines"
