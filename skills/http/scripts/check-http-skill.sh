#!/bin/sh
# Offline structural check for the http skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

expected_description='description: "Designs, implements, reviews, and audits production HTTP clients, servers, middleware, and gateways: semantics, headers, caching, cookies, RFC 9457 problem+json payloads, connection reuse, compression, waterfall prevention, timeouts, retries, idempotency keys, circuit breakers, HSTS/CSP/CORS/SSRF defenses, and schema/contract validation. Use when authoring or reviewing HTTP APIs, transport behavior, middleware, gateways, or client code."'
grep -Fqx "$expected_description" "$SKILL" || fail "description does not match"
grep -Fqx 'name: http' "$SKILL" || fail "frontmatter name is wrong"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'HTTP semantics' \
  'Headers' \
  'Caching' \
  'Cookies' \
  'Payloads and serialization' \
  'Connection reuse and waterfall prevention' \
  'Timeouts, retries, idempotency, circuit breakers' \
  'Security' \
  'Middleware and gateways' \
  'Schema and contract validation' \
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
  'application/problem+json' \
  'Strict-Transport-Security' \
  'Content-Security-Policy' \
  'Cache-Control' \
  'SameSite' \
  'Idempotency-Key' \
  'circuit breaker' \
  'SSRF' \
  'Vary' \
  'waterfall' \
  '### [Blocking] Title' \
  '### [Warning] Title' \
  '### [Suggestion] Title' \
  '- File: `path/to/file:line`'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: http skill structure verified (%s lines)\n' "$lines"
