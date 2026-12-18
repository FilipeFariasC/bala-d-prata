#!/bin/sh
# Offline structural check for the brand-identity skill.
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

expected_description='description: "Enforces end-to-end brand identification, design tokens, and UI/UX consistency across websites, web apps, HTML emails, logos/SVGs, social assets, and microcopy. Provides a scaffoldable brand/ specification package with provisional style tiles for exploring visual directions before brand commitment. Load whenever creating or modifying UI components, stylesheets, landing pages, email templates, brand assets, design systems, or user-facing copy."'
grep -Fqx "$expected_description" "$SKILL_DIR/SKILL.md" || fail "description does not match the required text"
grep -Fqx 'name: brand-identity' "$SKILL_DIR/SKILL.md" || fail "frontmatter name is wrong"

for reference in $(grep -o 'references/[A-Za-z0-9._-]*\.md' "$SKILL_DIR/SKILL.md" | sort -u); do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing linked reference: $reference"
done

for brand_file in \
  README.md \
  AGENTS.md \
  manifest.json \
  style-tiles/README.md \
  style-tiles/index.json \
  style-tiles/evaluation-matrix.json \
  style-tiles/decision-record.md \
  style-tiles/assets/README.md \
  style-tiles/tiles/01-clarity-first.md \
  style-tiles/tiles/02-editorial-warmth.md \
  style-tiles/tiles/03-technical-precision.md \
  design/visual-intent.md \
  design/dos-and-donts.md \
  identity/brand.json \
  identity/organization.json \
  identity/schema-org.jsonld \
  tokens/primitives.json \
  tokens/typography.json \
  tokens/themes.json \
  semantics/roles.json \
  semantics/states.json \
  semantics/components.json \
  assets/manifest.json \
  voice-and-tone/voice.md \
  voice-and-tone/tone-matrix.md \
  voice-and-tone/terminology.md \
  voice-and-tone/microcopy.md \
  examples/index.json \
  seo/metadata-template.json \
  seo/examples.json \
  schemas/manifest.schema.json \
  schemas/identity.schema.json \
  schemas/tokens.schema.json \
  schemas/semantics.schema.json \
  schemas/assets.schema.json \
  schemas/seo.schema.json \
  schemas/examples.schema.json \
  schemas/style-tiles.schema.json
do
  [ -f "$SKILL_DIR/brand/$brand_file" ] || fail "missing brand specification file: brand/$brand_file"
done

sh "$SKILL_DIR/scripts/validate-brand.sh" "$SKILL_DIR/brand" >/dev/null ||
  fail "brand specification template failed validation"

for section in \
  'Scope and boundaries' \
  'Operating contract' \
  'Discovery protocol' \
  'Brand specification directory' \
  'Human and AI usage' \
  'Brand style tiles' \
  'Scaffolding and validation' \
  'Design token system' \
  'UI and UX governance' \
  'Logos and vector assets' \
  'Email standards' \
  'Extended touchpoints and voice' \
  'Pre-delivery audit' \
  'Review output format' \
  'Anti-patterns' \
  'Scripts' \
  'References' \
  'Related skills'
do
  grep -Fqx "## $section" "$SKILL_DIR/SKILL.md" || fail "missing skill section: $section"
done

assert_heading "$SKILL_DIR/references/source-of-truth.md" "## Discovery order"
assert_heading "$SKILL_DIR/references/source-of-truth.md" "## Authority and conflicts"
assert_heading "$SKILL_DIR/references/source-of-truth.md" "## Evidence capture"
assert_heading "$SKILL_DIR/references/source-of-truth.md" "## Missing or stale guidance"
assert_heading "$SKILL_DIR/references/source-of-truth.md" "## Repository checklist"

assert_heading "$SKILL_DIR/references/design-tokens.md" "## Token layers"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Naming and formats"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Color"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Typography"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Spacing, sizing, radii, elevation"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## States and themes"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Motion"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Versioning and migration"
assert_heading "$SKILL_DIR/references/design-tokens.md" "## Validation"

assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Page and component governance"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Layout and responsive behavior"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Accessibility"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Interaction states"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Forms and validation"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Navigation and destructive actions"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Internationalization and RTL"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Performance"
assert_heading "$SKILL_DIR/references/ui-ux-governance.md" "## Content hierarchy"

assert_heading "$SKILL_DIR/references/logos-svg.md" "## Brand marks and variants"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## Clear space and minimum size"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## SVG construction"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## SVG security"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## Accessibility"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## Optimization and delivery"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## Raster and platform variants"
assert_heading "$SKILL_DIR/references/logos-svg.md" "## Provenance and licensing"

assert_heading "$SKILL_DIR/references/email-standards.md" "## Channel rules"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Structure and layout"
assert_heading "$SKILL_DIR/references/email-standards.md" "## CSS and client compatibility"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Accessibility"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Content and personalization"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Deliverability and authentication"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Privacy and tracking"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Dark mode and images"
assert_heading "$SKILL_DIR/references/email-standards.md" "## Testing matrix"

assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Social and sharing assets"
assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Favicons and app icons"
assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Documents and presentations"
assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Voice and tone"
assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Microcopy"
assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Terminology and naming"
assert_heading "$SKILL_DIR/references/touchpoints-and-voice.md" "## Inclusive and global language"

assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Severity"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Source of truth"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Tokens and visual consistency"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## UI and accessibility"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Logo and vector assets"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Email"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Voice and microcopy"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Performance, privacy, and operations"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Evidence"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Report format"
assert_heading "$SKILL_DIR/references/audit-checklist.md" "## Release gate"

for token in \
  'WCAG 2.2' \
  'prefers-reduced-motion' \
  'aria-hidden="true"' \
  'viewBox' \
  'List-Unsubscribe' \
  'SPF' \
  'DKIM' \
  'DMARC' \
  'Open Graph' \
  'DTCG' \
  '[Blocking]' \
  '[Warning]' \
  '[Suggestion]'
do
  grep -R -F -q -- "$token" "$SKILL_DIR" || fail "missing required content: $token"
done

documents=$(find "$SKILL_DIR" -type f ! -path '*/scripts/*' | sort)
for document in $documents; do
  if grep -n 'TODO\|FIXME\|XXX' "$document" >/dev/null 2>&1; then
    fail "placeholder found in ${document#"$SKILL_DIR"/}"
  fi
  if grep -n '[[:blank:]]$' "$document" >/dev/null 2>&1; then
    fail "trailing whitespace in ${document#"$SKILL_DIR"/}"
  fi
done

grep -Fqx '.opencode/skills/brand-identity|skills/brand-identity' "$ROOT_DIR/setup/opencode.sh" || fail "skill is not registered in setup"
grep -Fq '`brand-identity`' "$ROOT_DIR/README.md" || fail "skill is not listed in README.md"
grep -Fq '`brand-identity`' "$ROOT_DIR/README.md.en" || fail "skill is not listed in README.md.en"
grep -Fq '`brand-identity`' "$ROOT_DIR/agents/dev/dev.md" || fail "skill is not routed in agents/dev/dev.md"
grep -Fq 'check-brand-identity.sh' "$ROOT_DIR/scripts/test-install.sh" || fail "checker is not wired into test-install.sh"

lines=$(wc -l < "$SKILL_DIR/SKILL.md" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: brand-identity skill structure verified (%s lines)\n' "$lines"
