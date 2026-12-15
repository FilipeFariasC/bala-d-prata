#!/bin/sh
# Offline structural check for the varlock skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
ROOT_DIR=$(CDPATH= cd -- "$SKILL_DIR/../.." && pwd)
DETECTOR="$SKILL_DIR/scripts/detect-varlock-stack.sh"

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

expected_description='description: "Set up, configure, and manage environment variables and secrets using Varlock (@env-spec schemas, varlock run, leak detection, and secret plugin integration). Use when adding environment variables, migrating from raw dotenv, validating .env files, or wiring secrets into apps and CI/CD pipelines."'
grep -Fqx "$expected_description" "$SKILL_DIR/SKILL.md" || fail "description does not match the required text"
grep -Fqx 'name: varlock' "$SKILL_DIR/SKILL.md" || fail "frontmatter name is wrong"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'Installation and detection' \
  'Schema and validation' \
  'Secrets, plugins, and leak detection' \
  'Runtime and CLI' \
  'CI/CD and deployment' \
  'Pre-delivery audit' \
  'Anti-patterns' \
  'Scripts' \
  'References' \
  'Related skills'
do
  grep -Fqx "## $section" "$SKILL_DIR/SKILL.md" || fail "missing skill section: $section"
done

for reference in $(grep -o 'references/[A-Za-z0-9._-]*\.md' "$SKILL_DIR/SKILL.md" | sort -u); do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing linked reference: $reference"
done

assert_heading "$SKILL_DIR/references/installation-and-detection.md" "## Installation modes"
assert_heading "$SKILL_DIR/references/installation-and-detection.md" "## Detection protocol"
assert_heading "$SKILL_DIR/references/installation-and-detection.md" "## Choosing an integration"

assert_heading "$SKILL_DIR/references/env-spec-schema.md" "## File structure"
assert_heading "$SKILL_DIR/references/env-spec-schema.md" "## Root decorators"
assert_heading "$SKILL_DIR/references/env-spec-schema.md" "## Item decorators"
assert_heading "$SKILL_DIR/references/env-spec-schema.md" "## Environment files and precedence"

assert_heading "$SKILL_DIR/references/data-types-and-validation.md" "## Built-in types"
assert_heading "$SKILL_DIR/references/data-types-and-validation.md" "## Coercion and whitespace"
assert_heading "$SKILL_DIR/references/data-types-and-validation.md" "## Generated types"

assert_heading "$SKILL_DIR/references/secrets-and-plugins.md" "## Sensitivity model"
assert_heading "$SKILL_DIR/references/secrets-and-plugins.md" "## Local encryption"
assert_heading "$SKILL_DIR/references/secrets-and-plugins.md" "## Plugins"
assert_heading "$SKILL_DIR/references/secrets-and-plugins.md" "## Redaction and leak prevention"
assert_heading "$SKILL_DIR/references/secrets-and-plugins.md" "## Credential proxy and AI tools"

assert_heading "$SKILL_DIR/references/cli-and-runtime.md" "## Load and validate"
assert_heading "$SKILL_DIR/references/cli-and-runtime.md" "## Run"
assert_heading "$SKILL_DIR/references/cli-and-runtime.md" "## Scan"
assert_heading "$SKILL_DIR/references/cli-and-runtime.md" "## Project utilities"

assert_heading "$SKILL_DIR/references/environments-and-codegen.md" "## Environment flag"
assert_heading "$SKILL_DIR/references/environments-and-codegen.md" "## File precedence"
assert_heading "$SKILL_DIR/references/environments-and-codegen.md" "## Code generation"
assert_heading "$SKILL_DIR/references/environments-and-codegen.md" "## Monorepos"

assert_heading "$SKILL_DIR/references/ci-cd-and-security.md" "## CI authentication"
assert_heading "$SKILL_DIR/references/ci-cd-and-security.md" "## Pipeline order"
assert_heading "$SKILL_DIR/references/ci-cd-and-security.md" "## Containers"
assert_heading "$SKILL_DIR/references/ci-cd-and-security.md" "## Frozen env"

assert_heading "$SKILL_DIR/references/migration-and-troubleshooting.md" "## From dotenv npm package"
assert_heading "$SKILL_DIR/references/migration-and-troubleshooting.md" "## Common failures"
assert_heading "$SKILL_DIR/references/migration-and-troubleshooting.md" "## Rollback"

assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Severity"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Schema and validation"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Secrets and plugins"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## CI/CD and deployment"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Report format"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Release gate"

documents=$(find "$SKILL_DIR" -type f ! -path '*/scripts/*' | sort)
for token in \
  '@env-spec' \
  '.env.schema' \
  'varlock run' \
  'varlock load --agent' \
  'varlock scan' \
  'varlock freeze' \
  'varlock printenv' \
  'varlock explain' \
  '@sensitive' \
  '@plugin(' \
  '@currentEnv' \
  '@proxy' \
  'dotenv' \
  '--inject vars' \
  'leak detection'
do
  found=0
  for document in $documents; do
    if grep -Fq -- "$token" "$document"; then
      found=1
      break
    fi
  done
  [ "$found" -eq 1 ] || fail "missing required content: $token"
done

for document in $documents; do
  if grep -n 'FIXME\|XXX' "$document" >/dev/null 2>&1; then
    fail "placeholder found in ${document#"$SKILL_DIR"/}"
  fi
  if grep -n '[[:blank:]]$' "$document" >/dev/null 2>&1; then
    fail "trailing whitespace in ${document#"$SKILL_DIR"/}"
  fi
done

grep -Fqx '.opencode/skills/varlock|skills/varlock' "$ROOT_DIR/setup/opencode.sh" || fail "skill is not registered in setup"
grep -Fq '`varlock`' "$ROOT_DIR/README.md" || fail "skill is not listed in README.md"
grep -Fq '`varlock`' "$ROOT_DIR/README.md.en" || fail "skill is not listed in README.md.en"
grep -Fq '`varlock`' "$ROOT_DIR/agents/dev/dev.md" || fail "skill is not routed in agents/dev/dev.md"
grep -Fq 'check-varlock-skill.sh' "$ROOT_DIR/scripts/test-install.sh" || fail "checker is not wired into test-install.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

mkdir -p "$tmp/empty" "$tmp/dotenv" "$tmp/varlock" "$tmp/mixed" "$tmp/dep-only"
printf 'API_KEY=dev-value\n' > "$tmp/dotenv/.env"
printf '{"name":"dotenv-fixture","dependencies":{"dotenv":"^16.0.0"}}\n' > "$tmp/dotenv/package.json"
printf '# @defaultRequired=infer\n# ---\nAPI_KEY=\n' > "$tmp/varlock/.env.schema"
printf '{"name":"varlock-fixture","devDependencies":{"varlock":"^1.0.0"}}\n' > "$tmp/varlock/package.json"
printf '# @defaultRequired=infer\n# ---\nAPI_KEY=\n' > "$tmp/mixed/.env.schema"
printf '{"name":"mixed-fixture","dependencies":{"dotenv":"^16.0.0"},"devDependencies":{"varlock":"^1.0.0"}}\n' > "$tmp/mixed/package.json"
printf '{"name":"dep-only-fixture","devDependencies":{"varlock":"^1.0.0"}}\n' > "$tmp/dep-only/package.json"

empty_output=$(sh "$DETECTOR" "$tmp/empty")
printf '%s\n' "$empty_output" | grep -Fq 'recommendation: none' || fail "detector did not report no configuration"

dotenv_output=$(sh "$DETECTOR" "$tmp/dotenv")
printf '%s\n' "$dotenv_output" | grep -Fq 'recommendation: migrate-to-varlock' || fail "detector did not recommend migration"

varlock_output=$(sh "$DETECTOR" "$tmp/varlock")
printf '%s\n' "$varlock_output" | grep -Fq 'recommendation: varlock' || fail "detector did not recognize a Varlock project"

mixed_output=$(sh "$DETECTOR" "$tmp/mixed")
printf '%s\n' "$mixed_output" | grep -Fq 'recommendation: review-mixed-loader' || fail "detector did not flag mixed loaders"

dep_output=$(sh "$DETECTOR" "$tmp/dep-only")
printf '%s\n' "$dep_output" | grep -Fq 'recommendation: configure-schema' || fail "detector did not flag a missing schema"

lines=$(wc -l < "$SKILL_DIR/SKILL.md" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: varlock skill structure and detection verified (%s lines)\n' "$lines"
