#!/bin/sh
# Offline structural check for the cf-first cloudflare skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
ROOT_DIR=$(CDPATH= cd -- "$SKILL_DIR/../.." && pwd)
DETECTOR="$SKILL_DIR/scripts/detect-cloudflare-stack.sh"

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

expected_description='description: "Design, review, and audit Cloudflare edge architectures with Cloudflare CLI (cf) as the default for new projects and API resources, and Wrangler retained only for existing wrangler.toml/wrangler.jsonc projects. Covers Workers, Pages, D1, R2, KV, Durable Objects, Queues, Zero Trust, Terraform/OpenTofu, cloudflare.config.ts, caching/WAF, isolate limits, and distributed state. Trigger when designing serverless edge apps, choosing cf or Wrangler, reviewing Cloudflare configs, optimizing caching/WAF rules, or troubleshooting isolate limits and distributed state."'
grep -Fqx "$expected_description" "$SKILL_DIR/SKILL.md" || fail "description does not match the required text"
grep -Fqx 'name: cloudflare' "$SKILL_DIR/SKILL.md" || fail "frontmatter name is wrong"

for section in \
  'Operating contract' \
  'Tool selection' \
  'Wrangler' \
  'Cloudflare CLI (`cf`)' \
  'Terraform and OpenTofu' \
  'Anti-patterns' \
  'Audit checklist' \
  'Scripts' \
  'References'
do
  grep -Fqx "## $section" "$SKILL_DIR/SKILL.md" || fail "missing skill section: $section"
done

for reference in $(grep -o 'references/[A-Za-z0-9._-]*\.md' "$SKILL_DIR/SKILL.md" | sort -u); do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing linked reference: $reference"
done

assert_heading "$SKILL_DIR/references/cloudflare-cli.md" "## Tool boundaries"
assert_heading "$SKILL_DIR/references/cloudflare-cli.md" "## Project decision table"
assert_heading "$SKILL_DIR/references/cloudflare-cli.md" "## Project configuration and migration"

assert_heading "$SKILL_DIR/references/wrangler.md" "## When Wrangler remains appropriate"
assert_heading "$SKILL_DIR/references/wrangler.md" "## New projects"
assert_heading "$SKILL_DIR/references/wrangler.md" "## Migration to cf"
assert_heading "$SKILL_DIR/references/wrangler.md" "## Configuration"

documents=$(find "$SKILL_DIR" -type f ! -path '*/scripts/*' | sort)
for token in \
  'cf-first' \
  'cf init' \
  'cloudflare.config.ts' \
  'cf dev' \
  'cf build' \
  'cf deploy' \
  'cf migrate --dry-run' \
  'wrangler.jsonc' \
  'new projects' \
  'wrangler init' \
  'Manual review'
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

grep -Fqx '.opencode/skills/cloudflare|skills/cloudflare' "$ROOT_DIR/setup/opencode.sh" || fail "skill is not registered in setup"
grep -Fq '`cloudflare`' "$ROOT_DIR/README.md" || fail "skill is not listed in README.md"
grep -Fq '`cloudflare`' "$ROOT_DIR/README.en.md" || fail "skill is not listed in README.en.md"
grep -Fq '`cloudflare`' "$ROOT_DIR/agents/dev/dev.md" || fail "skill is not routed in agents/dev/dev.md"
grep -Fq 'check-cloudflare-skill.sh' "$ROOT_DIR/scripts/test-install.sh" || fail "checker is not wired into test-install.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

mkdir -p "$tmp/new" "$tmp/wrangler" "$tmp/cf" "$tmp/both" "$tmp/migrating"
printf '{"name":"wrangler-fixture","devDependencies":{"wrangler":"^4.0.0"}}\n' > "$tmp/wrangler/package.json"
printf 'name = "wrangler-fixture"\n' > "$tmp/wrangler/wrangler.toml"
printf '{"name":"cf-fixture","devDependencies":{"cf":"^1.0.0"}}\n' > "$tmp/cf/package.json"
printf 'export default {}\n' > "$tmp/cf/cloudflare.config.ts"
printf '{"name":"both-fixture","devDependencies":{"cf":"^1.0.0","wrangler":"^4.0.0"}}\n' > "$tmp/both/package.json"
printf 'name = "both-fixture"\n' > "$tmp/both/wrangler.toml"
printf 'export default {}\n' > "$tmp/both/cloudflare.config.ts"
printf '{"name":"migrating-fixture","devDependencies":{"cf":"^1.0.0"}}\n' > "$tmp/migrating/package.json"
printf 'name = "migrating-fixture"\n' > "$tmp/migrating/wrangler.toml"

new_output=$(sh "$DETECTOR" "$tmp/new")
printf '%s\n' "$new_output" | grep -Fq 'recommendation: cf (new project default: cf init)' || fail "detector did not recommend cf for a new project"

wrangler_output=$(sh "$DETECTOR" "$tmp/wrangler")
printf '%s\n' "$wrangler_output" | grep -Fq 'recommendation: wrangler for project commands; cf for resources' || fail "detector did not preserve an existing Wrangler project"

cf_output=$(sh "$DETECTOR" "$tmp/cf")
printf '%s\n' "$cf_output" | grep -Fqx 'recommendation: cf' || fail "detector did not recommend cf for a cf project"

both_output=$(sh "$DETECTOR" "$tmp/both")
printf '%s\n' "$both_output" | grep -Fq 'recommendation: manual review (both cf and Wrangler config present)' || fail "detector did not flag both configs"

migrating_output=$(sh "$DETECTOR" "$tmp/migrating")
printf '%s\n' "$migrating_output" | grep -Fq 'recommendation: manual review (Wrangler config with cf dependency; confirm migration)' || fail "detector did not flag an ambiguous migration"

printf 'OK: cloudflare cf-first skill structure and detection verified\n'
