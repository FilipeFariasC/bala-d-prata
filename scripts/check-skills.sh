#!/bin/sh
# Offline structural check for every skill plus the web skill split.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

for skill in "$ROOT_DIR"/skills/*/SKILL.md; do
  [ -f "$skill" ] || continue
  dir=$(basename -- "$(dirname -- "$skill")")
  grep -Fqx "name: $dir" "$skill" || fail "$dir: frontmatter name does not match directory"
  grep -Fq 'description: "' "$skill" || fail "$dir: missing quoted description"
  fences=$(grep -c '^```' "$skill" || true)
  [ $((fences % 2)) -eq 0 ] || fail "$dir: unbalanced code fences"
  if grep -n '[[:blank:]]$' "$skill" >/dev/null 2>&1; then
    fail "$dir: trailing whitespace"
  fi
  for reference in $(grep -o '`references/[A-Za-z0-9._-]*\.md`' "$skill" | tr -d '`' | sort -u); do
    [ -f "$(dirname -- "$skill")/$reference" ] || fail "$dir: missing linked reference $reference"
  done
done

split_skills='
html
css
javascript
i18n
angular
vue
svelte
tailwind
nestjs
ruby
rails
openspec-setup
security
privacy
'
for name in $split_skills; do
  [ -f "$ROOT_DIR/skills/$name/SKILL.md" ] || fail "missing split skill: $name"
  grep -Fqx ".opencode/skills/$name|skills/$name" "$ROOT_DIR/setup/opencode.sh" ||
    fail "$name: not registered in setup/opencode.sh"
  grep -Fq "\`$name\`" "$ROOT_DIR/README.md" || fail "$name: not listed in README.md"
  grep -Fq "\`$name\`" "$ROOT_DIR/README.en.md" || fail "$name: not listed in README.en.md"
done

for name in html css javascript i18n angular vue svelte tailwind nestjs ruby rails; do
  grep -Fq "\`$name\`" "$ROOT_DIR/agents/dev/dev.md" || fail "dev agent does not route $name"
done

for stale in \
  'web-frontend/references/i18n.md' \
  'web-backend/references/i18n.md' \
  'web-frontend/references/angular.md' \
  'web-frontend/references/vue.md' \
  'web-frontend/references/svelte.md' \
  'web-frontend/references/tailwind.md' \
  'web-backend/references/nestjs.md' \
  'web-backend/references/rails.md'
do
  if grep -RIn -F -q "$stale" "$ROOT_DIR/skills" "$ROOT_DIR/agents" "$ROOT_DIR/README.md" "$ROOT_DIR/README.en.md"; then
    fail "stale reference remains: $stale"
  fi
done

for moved in \
  'skills/web-frontend/references/i18n.md' \
  'skills/web-backend/references/i18n.md' \
  'skills/web-frontend/references/angular.md' \
  'skills/web-frontend/references/vue.md' \
  'skills/web-frontend/references/svelte.md' \
  'skills/web-frontend/references/tailwind.md' \
  'skills/web-backend/references/nestjs.md' \
  'skills/web-backend/references/rails.md'
do
  [ ! -e "$ROOT_DIR/$moved" ] || fail "duplicated reference still exists: $moved"
done

grep -Fq '## Skill routing' "$ROOT_DIR/skills/web-frontend/SKILL.md" || fail "web-frontend has no skill routing"
grep -Fq '## Skill routing' "$ROOT_DIR/skills/web-backend/SKILL.md" || fail "web-backend has no skill routing"
grep -Fq 'i18n' "$ROOT_DIR/skills/web-frontend/SKILL.md" || fail "web-frontend does not delegate i18n"
grep -Fq 'i18n' "$ROOT_DIR/skills/web-backend/SKILL.md" || fail "web-backend does not delegate i18n"

printf 'OK: all skills and the web skill split verified\n'
