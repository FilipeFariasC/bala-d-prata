#!/bin/sh
# Offline acceptance tests for project-scaffolding scripts.
# Usage: test-scaffold-scripts.sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DETECT="$ROOT_DIR/scripts/detect-scaffold-stack.sh"
SCAFFOLD="$ROOT_DIR/scripts/scaffold-project.sh"
VALIDATE="$ROOT_DIR/scripts/validate-scaffold.sh"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$*"
}

run_scaffold() {
  run_dir=$1
  shift
  (cd "$run_dir" && "$SCAFFOLD" "$@")
}

assert_file() { [ -f "$1" ] || fail "expected file: $1"; }
assert_dir() { [ -d "$1" ] || fail "expected directory: $1"; }
assert_not_exists() { [ ! -e "$1" ] && [ ! -L "$1" ] || fail "expected absent: $1"; }

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/project-scaffold-test.XXXXXX")
trap 'rm -rf -- "$tmp_root"' EXIT INT TERM

# --- shell syntax and POSIX audit ---
for script in "$DETECT" "$SCAFFOLD" "$VALIDATE" "$SCRIPT_DIR/test-scaffold-scripts.sh"; do
  sh -n "$script" || fail "sh -n: $script"
  bash --posix -n "$script" || fail "bash --posix -n: $script"
  if command -v zsh >/dev/null 2>&1; then
    zsh -n "$script" || fail "zsh -n: $script"
  fi
done
if [ -x "$ROOT_DIR/../../shell/scripts/posix-audit.sh" ]; then
  sh "$ROOT_DIR/../../shell/scripts/posix-audit.sh" "$ROOT_DIR/scripts" || fail "posix-audit"
fi
pass "script syntax"

run_stack() {
  label=$1
  stack=$2
  version=$3
  module=$4
  variant=$5
  required_file=$6
  t="$tmp_root/$label"
  mkdir -p "$t"

  run_scaffold "$t" --stack "$stack" --name "demo-$label" --target app \
    --version "$version" ${module:+--module "$module"} --variant "$variant" >"$t/dry.out"
  grep -q 'Dry run: no files written' "$t/dry.out" || fail "dry-run missing for $label"
  assert_not_exists "$t/app"

  run_scaffold "$t" --stack "$stack" --name "demo-$label" --target app \
    --version "$version" ${module:+--module "$module"} --variant "$variant" --write >/dev/null
  assert_file "$t/app/$required_file"
  assert_file "$t/app/mise.toml"
  assert_file "$t/app/README.md"
  assert_file "$t/app/.gitignore"
  assert_not_exists "$t/app/.env"

  if grep -RIl '__[A-Z_][A-Z_]*__' "$t/app" >/dev/null 2>&1; then
    fail "unreplaced placeholders in $label scaffold"
  fi

  "$VALIDATE" "$t/app" --stack "$stack" >"$t/validate.out" || fail "validator failed for $label"
  grep -q '^failures=0' "$t/validate.out" || fail "validator reported failures for $label"

  "$DETECT" "$t/app" >"$t/detect.out"
  grep -q 'file: mise.toml' "$t/detect.out" || fail "detector missed mise for $label"

  pass "$label scaffold"
}

run_stack java-gradle java-spring 21 example/demo gradle settings.gradle.kts
run_stack java-maven java-spring 21 example/demo maven pom.xml
run_stack go-service go 1.25 example.com/demo service go.mod
run_stack go-library go 1.25 example.com/demo library go.mod
run_stack python-app python 3.14 '' app pyproject.toml
run_stack python-library python 3.14 '' library pyproject.toml
run_stack shell-minimal shell '' '' minimal .editorconfig
run_stack rails-app rails 3.4 '' app Gemfile
run_stack godot-game godot 4.4 '' game project.godot

# --- typescript stack ---
ts_case() {
  label=$1
  variant=$2
  shift 2
  t="$tmp_root/$label"
  mkdir -p "$t"

  run_scaffold "$t" --stack typescript --name "demo-$label" --target app \
    --version 26 --variant "$variant" "$@" >"$t/dry.out"
  grep -q 'Dry run: no files written' "$t/dry.out" || fail "typescript dry-run missing for $label"
  assert_not_exists "$t/app"

  run_scaffold "$t" --stack typescript --name "demo-$label" --target app \
    --version 26 --variant "$variant" --write "$@" >/dev/null
  assert_file "$t/app/package.json"
  assert_file "$t/app/mise.toml"
  assert_file "$t/app/.node-version"
  assert_file "$t/app/biome.json"
  assert_file "$t/app/.gitignore"
  assert_file "$t/app/README.md"
  assert_not_exists "$t/app/.env"
  grep -q '"packageManager": "pnpm@' "$t/app/package.json" || fail "$label: pnpm not pinned"
  grep -q '"engines"' "$t/app/package.json" || fail "$label: engines missing"
  grep -q '"type": "module"' "$t/app/package.json" || fail "$label: ESM missing"
  grep -q '^\.env$' "$t/app/.gitignore" || fail "$label: .env not ignored"
  grep -q '^!\.env\.example$' "$t/app/.gitignore" || fail "$label: .env.example not preserved"
  if grep -RIl '__[A-Z_][A-Z_]*__' "$t/app" >/dev/null 2>&1; then
    fail "unreplaced placeholders in $label scaffold"
  fi

  "$VALIDATE" "$t/app" --stack typescript >"$t/validate.out" || fail "validator failed for $label"
  grep -q '^failures=0' "$t/validate.out" || fail "validator reported failures for $label"

  "$DETECT" "$t/app" >"$t/detect.out"
  grep -q 'file: package.json' "$t/detect.out" || fail "detector missed package.json for $label"

  pass "$label scaffold"
}

ts_case ts-api api
ts_case ts-spa spa
ts_case ts-monorepo monorepo

assert_file "$tmp_root/ts-api/app/tsconfig.json"
assert_not_exists "$tmp_root/ts-api/app/src/server.ts"
assert_not_exists "$tmp_root/ts-spa/app/index.html"
assert_file "$tmp_root/ts-monorepo/app/pnpm-workspace.yaml"
assert_file "$tmp_root/ts-monorepo/app/turbo.json"
assert_file "$tmp_root/ts-monorepo/app/apps/api/package.json"
assert_file "$tmp_root/ts-monorepo/app/apps/web/vite.config.ts"
assert_file "$tmp_root/ts-monorepo/app/packages/shared/package.json"
assert_not_exists "$tmp_root/ts-monorepo/app/apps/api/src/server.ts"
grep -q 'No sources yet' "$tmp_root/ts-api/app/package.json" || fail "api build placeholder missing"

ts_case ts-api-baseline api --baseline
assert_file "$tmp_root/ts-api-baseline/app/src/server.ts"
assert_file "$tmp_root/ts-api-baseline/app/src/config/env.ts"
assert_file "$tmp_root/ts-api-baseline/app/test/health.test.ts"
grep -q 'tsc -p tsconfig.build.json' "$tmp_root/ts-api-baseline/app/package.json" ||
  fail "baseline api build missing"

ts_case ts-spa-baseline spa --baseline
assert_file "$tmp_root/ts-spa-baseline/app/index.html"
assert_file "$tmp_root/ts-spa-baseline/app/src/main.ts"
grep -q 'vite build' "$tmp_root/ts-spa-baseline/app/package.json" || fail "baseline spa build missing"

ts_case ts-monorepo-baseline monorepo --baseline
assert_file "$tmp_root/ts-monorepo-baseline/app/apps/api/src/server.ts"
assert_file "$tmp_root/ts-monorepo-baseline/app/apps/web/index.html"
grep -q 'turbo run build' "$tmp_root/ts-monorepo-baseline/app/package.json" ||
  fail "baseline monorepo build missing"

# --- typescript guards ---
t="$tmp_root/ts-baseline-other-stack"
mkdir -p "$t"
if run_scaffold "$t" --stack go --name demo --target app --version 1.25 \
  --module example.com/demo --baseline --write >/dev/null 2>&1; then
  fail "--baseline accepted for go"
fi
assert_not_exists "$t/app"

t="$tmp_root/ts-bad-version"
mkdir -p "$t"
if run_scaffold "$t" --stack typescript --name demo --target app --version latest \
  --variant api --write >/dev/null 2>&1; then
  fail "non-numeric Node version accepted"
fi
assert_not_exists "$t/app"
pass "typescript guards"

# --- no mise ---
t="$tmp_root/no-mise"
mkdir -p "$t"
run_scaffold "$t" --stack go --name demo --target app --version 1.25 --module example.com/demo --no-mise --write >/dev/null
assert_not_exists "$t/app/mise.toml"
assert_file "$t/app/go.mod"
pass "no-mise scaffold"

# --- current project-empty directory ---
t="$tmp_root/current-empty"
mkdir -p "$t/app/.git" "$t/app/.opencode"
(
  cd "$t/app"
  "$SCAFFOLD" --stack go --name demo --target . --version 1.25 --module example.com/demo --write >/dev/null
)
assert_file "$t/app/go.mod"
assert_dir "$t/app/.git"
assert_dir "$t/app/.opencode"
pass "project-empty current target"

# --- non-empty current directory is rejected ---
t="$tmp_root/current-nonempty"
mkdir -p "$t/app"
printf 'keep\n' > "$t/app/user.txt"
if (
  cd "$t/app"
  "$SCAFFOLD" --stack go --name demo --target . --version 1.25 --module example.com/demo --write >/dev/null 2>&1
); then
  fail "non-empty current target was accepted"
fi
assert_file "$t/app/user.txt"
assert_not_exists "$t/app/go.mod"
pass "non-empty target rejection"

# --- conflicting file is never overwritten ---
t="$tmp_root/conflict"
mkdir -p "$t/app"
printf 'user content\n' > "$t/app/README.md"
if run_scaffold "$t" --stack go --name demo --target app --version 1.25 --module example.com/demo --write >/dev/null 2>&1; then
  fail "conflicting target was accepted"
fi
grep -q 'user content' "$t/app/README.md" || fail "existing file was modified"
assert_not_exists "$t/app/go.mod"
pass "conflict preflight"

# --- unsafe paths and symlinks are rejected ---
t="$tmp_root/unsafe"
mkdir -p "$t"
if "$SCAFFOLD" --stack go --name demo --target "$t/../escape" --version 1.25 --module example.com/demo --write >/dev/null 2>&1; then
  fail "path traversal accepted"
fi
if "$SCAFFOLD" --stack go --name demo --target /tmp/absolute-scaffold --version 1.25 --module example.com/demo --write >/dev/null 2>&1; then
  fail "absolute target accepted"
fi
mkdir -p "$t/real"
ln -s "$t/real" "$t/link"
if "$SCAFFOLD" --stack go --name demo --target "$t/link/app" --version 1.25 --module example.com/demo --write >/dev/null 2>&1; then
  fail "symlink target accepted"
fi
assert_not_exists "$t/real/app"
pass "unsafe target rejection"

# --- missing lockfiles warn and can be required ---
t="$tmp_root/locks"
mkdir -p "$t"
run_scaffold "$t" --stack python --name demo --target app --version 3.14 --write >/dev/null
"$VALIDATE" "$t/app" --stack python >"$t/warn.out"
grep -q 'WARN: missing expected lockfile: uv.lock' "$t/warn.out" || fail "missing lockfile warning absent"
if "$VALIDATE" "$t/app" --stack python --require-lockfiles >"$t/fail.out" 2>&1; then
  fail "--require-lockfiles did not fail"
fi
grep -q 'FAIL: missing expected lockfile: uv.lock' "$t/fail.out" || fail "missing lockfile failure absent"
pass "lockfile validation"

# --- detector does not emit secret values ---
t="$tmp_root/secrets"
mkdir -p "$t"
printf 'SECRET_VALUE=do-not-print\n' > "$t/.env"
"$DETECT" "$t" > "$t/detect.out"
if grep -q 'do-not-print' "$t/detect.out"; then
  fail "detector emitted .env value"
fi
grep -q 'risk: real .env file present' "$t/detect.out" || fail "detector missed .env risk"
pass "secret-safe detection"

printf '\nAll project scaffolding tests passed.\n'
