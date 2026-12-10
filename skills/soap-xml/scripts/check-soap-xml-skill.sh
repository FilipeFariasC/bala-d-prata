#!/bin/sh
# Offline structural check for the soap-xml skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

expected_description='description: "Designs, implements, and audits SOAP/XML and WSDL services for legacy enterprise integrations and current B2B standards: WSDL/XSD contracts, SOAP 1.1/1.2 envelopes and faults, XML namespaces, WS-Security basics, XXE-safe XML parsing, MTOM, SOAP-to-REST gateways, and schema-first compatibility patterns. Use when authoring or reviewing WSDL contracts, SOAP endpoints, XML payloads, or enterprise integration gateways."'
grep -Fqx "$expected_description" "$SKILL" || fail "description does not match"
grep -Fqx 'name: soap-xml' "$SKILL" || fail "frontmatter name is wrong"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'Standards map' \
  'WSDL and XSD contracts' \
  'SOAP envelopes' \
  'XML namespaces' \
  'SOAP faults' \
  'WS-Security basics' \
  'XML parsing hardening' \
  'MTOM and attachments' \
  'Modern patterns' \
  'Anti-patterns' \
  'Audit checklist' \
  'Audit output format' \
  'Scripts' \
  'References'
do
  grep -Fqx "## $section" "$SKILL" || fail "missing section: $section"
done

for reference in \
  references/wsdl-and-schema.md \
  references/soap-envelopes-and-faults.md \
  references/ws-security.md \
  references/xml-hardening.md \
  references/modern-integration-patterns.md
do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing reference: $reference"
done

for token in \
  'WSDL' \
  'SOAP 1.1' \
  'SOAP 1.2' \
  'application/soap+xml' \
  'mustUnderstand' \
  'faultcode' \
  'UsernameToken' \
  'XXE' \
  'MTOM' \
  'document/literal' \
  'ISO 20022' \
  '### [Blocking] Title' \
  '### [Warning] Title' \
  '### [Suggestion] Title' \
  '- File: `path/to/file:line`'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: soap-xml skill structure verified (%s lines)\n' "$lines"
