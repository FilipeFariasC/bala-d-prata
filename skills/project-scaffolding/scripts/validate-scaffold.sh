#!/bin/sh
# Read-only structural validation for a generated scaffold.
# Usage: validate-scaffold.sh <directory> [--stack <stack>] [--require-lockfiles]

set -eu

usage() {
  cat <<'USAGE'
Usage: validate-scaffold.sh <directory> [--stack <stack>] [--require-lockfiles]

Options:
  --stack <stack>       java-spring|go|python|shell|rails|godot
  --require-lockfiles   treat missing dependency lockfiles as failures

Validation is read-only. It does not install tools, generate lockfiles, or run
project builds/tests.
USAGE
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 2
}

[ $# -ge 1 ] || { usage >&2; exit 2; }
dir=$1
shift
stack=''
require_lockfiles=0
while [ $# -gt 0 ]; do
  case "$1" in
    --stack)
      [ $# -ge 2 ] || die "--stack requires a value"
      stack=$2
      shift 2
      ;;
    --require-lockfiles) require_lockfiles=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -d "$dir" ] || die "not a directory: $dir"
cd "$dir"

failures=0
warnings=0

pass() { printf 'PASS: %s\n' "$*"; }
warn() { warnings=$((warnings + 1)); printf 'WARN: %s\n' "$*"; }
fail() { failures=$((failures + 1)); printf 'FAIL: %s\n' "$*"; }

check_file() {
  target_file=$1
  if [ -f "$target_file" ] && [ -s "$target_file" ]; then
    pass "file: $target_file"
  else
    fail "missing or empty file: $target_file"
  fi
}

check_dir() {
  target_dir=$1
  if [ -d "$target_dir" ]; then
    pass "directory: $target_dir"
  else
    fail "missing directory: $target_dir"
  fi
}

printf '== common files ==\n'
for f in README.md docs/architecture.md docs/testing.md .gitignore .gitattributes .editorconfig .env.example; do
  check_file "$f"
done

printf '== mise ==\n'
if [ -f mise.toml ]; then
  check_file mise.toml
  if grep -q '^\[settings\]' mise.toml; then
    pass "mise settings present"
  else
    warn "mise.toml has no [settings] section"
  fi
else
  warn "mise.toml absent (may be intentional with --no-mise)"
fi

printf '== stack ==\n'
if [ -z "$stack" ]; then
  if [ -f pom.xml ] || [ -f build.gradle.kts ]; then stack='java-spring'; fi
  if [ -f go.mod ]; then stack='go'; fi
  if [ -f pyproject.toml ]; then stack='python'; fi
  if [ -d bin ] && [ -d lib ]; then stack='shell'; fi
  if [ -f Gemfile ]; then stack='rails'; fi
  if [ -f project.godot ]; then stack='godot'; fi
  if [ -f package.json ]; then stack='typescript'; fi
fi

case "$stack" in
  java-spring)
    if [ -f build.gradle.kts ]; then
      for f in settings.gradle.kts build.gradle.kts gradle/libs.versions.toml; do check_file "$f"; done
    else
      check_file pom.xml
    fi
    check_dir src/main/java
    check_dir src/test/java
    ;;
  go)
    check_file go.mod
    check_dir internal
    if [ -d cmd ]; then pass "directory: cmd"; elif [ -d pkg ]; then pass "directory: pkg"; else fail "missing cmd/ or pkg/"; fi
    ;;
  python)
    check_file pyproject.toml
    check_file .python-version
    check_dir src
    check_dir tests
    if [ -d src ]; then
      found_package=0
      for entry in src/* src/.[!.]*; do
        if [ -d "$entry" ]; then found_package=1; fi
      done
      if [ "$found_package" -eq 0 ]; then
        warn "src/ has no package directory yet"
      fi
    fi
    ;;
  shell)
    for d in bin lib scripts tests; do check_dir "$d"; done
    ;;
  rails)
    check_file Gemfile
    check_file .ruby-version
    for d in app config lib test; do check_dir "$d"; done
    ;;
  godot)
    check_file project.godot
    for d in scenes scripts assets addons tests; do check_dir "$d"; done
    ;;
  typescript)
    check_file package.json
    check_file biome.json
    check_file .node-version
    if [ -f tsconfig.json ]; then
      check_file tsconfig.json
      grep -q '"strict": true' tsconfig.json || fail "tsconfig.json must enable strict"
    elif [ -f tsconfig.base.json ]; then
      check_file tsconfig.base.json
      grep -q '"strict": true' tsconfig.base.json || fail "tsconfig.base.json must enable strict"
    else
      fail "missing tsconfig.json or tsconfig.base.json"
    fi
    if grep -q '"packageManager": "pnpm@' package.json; then
      pass "pnpm pinned in packageManager"
    else
      fail "package.json must pin pnpm in packageManager"
    fi
    grep -q '"engines"' package.json || fail "package.json must declare engines"
    grep -q '"type": "module"' package.json || fail "package.json must use ESM"
    if [ -f mise.toml ]; then
      grep -q '^node = ' mise.toml || fail "mise.toml must pin node"
    fi
    ;;
  '')
    warn "stack not detected; stack-specific checks skipped"
    ;;
  *)
    fail "unsupported stack: $stack"
    ;;
esac

printf '== safety ==\n'
if [ -f .env ]; then
  fail "real .env file present"
else
  pass "no .env file"
fi

if [ -f .gitignore ]; then
  if grep -q '^\.env$' .gitignore; then pass ".env ignored"; else fail ".gitignore does not ignore .env"; fi
  if grep -q 'mise\.l' .gitignore; then pass "personal mise files ignored"; else warn "personal mise files not explicitly ignored"; fi
else
  fail "cannot check ignore rules: missing .gitignore"
fi

lock_count=0
for f in uv.lock go.sum Gemfile.lock package-lock.json pnpm-lock.yaml yarn.lock; do
  if [ -f "$f" ]; then lock_count=$((lock_count + 1)); pass "lockfile: $f"; fi
done
if [ "$lock_count" -gt 1 ]; then
  fail "multiple dependency lockfiles present"
fi

case "$stack" in
  python) expected_lock='uv.lock' ;;
  go) expected_lock='go.sum' ;;
  rails) expected_lock='Gemfile.lock' ;;
  *) expected_lock='' ;;
esac
if [ -n "$expected_lock" ] && [ ! -f "$expected_lock" ]; then
  if [ "$require_lockfiles" -eq 1 ]; then
    fail "missing expected lockfile: $expected_lock"
  else
    warn "missing expected lockfile: $expected_lock (generate with the official tool)"
  fi
fi

for d in .venv .godot target build dist node_modules; do
  if [ -d "$d" ]; then warn "generated/local directory present: $d"; fi
done

printf '== shell syntax ==\n'
shell_failed=0
find . -type f -name '*.sh' -exec sh -n {} \; 2>/dev/null || shell_failed=1
if [ "$shell_failed" -eq 0 ]; then
  pass "POSIX shell syntax"
else
  fail "POSIX shell syntax check failed"
fi

printf '== result ==\n'
printf 'failures=%s warnings=%s\n' "$failures" "$warnings"
if [ "$failures" -gt 0 ]; then
  exit 1
fi
exit 0
