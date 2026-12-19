#!/bin/sh
# Offline tests for the python skill scripts.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DETECT="$SCRIPT_DIR/detect-python-stack.sh"
CHECK="$SCRIPT_DIR/check-python-skill.sh"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$1"
}

tmp=$(mktemp -d /tmp/opencode/python-tests.XXXXXX)
trap 'rm -rf "$tmp"' EXIT INT TERM

# --- syntax ---
for script in "$DETECT" "$CHECK" "$SCRIPT_DIR/test-python-scripts.sh"; do
  sh -n "$script" || fail "sh -n: $script"
  bash --posix -n "$script" || fail "bash --posix -n: $script"
  if command -v zsh >/dev/null 2>&1; then
    zsh -n "$script" || fail "zsh -n: $script"
  fi
done
pass "script syntax"

# --- skill structure ---
sh "$CHECK" >/dev/null || fail "skill structure check failed"
pass "skill structure"

# --- modern uv project: ruff + mypy + pytest ---
mkdir -p "$tmp/uv/src/example" "$tmp/uv/tests"
cat > "$tmp/uv/pyproject.toml" <<'EOF'
[project]
name = "example"
requires-python = ">=3.14"

[tool.ruff]
line-length = 100

[tool.mypy]
strict = true

[tool.pytest.ini_options]
testpaths = ["tests"]
EOF
printf '3.14\n' > "$tmp/uv/.python-version"
: > "$tmp/uv/uv.lock"
: > "$tmp/uv/tests/test_example.py"
sh "$DETECT" "$tmp/uv" > "$tmp/uv.out"
grep -q 'project: pyproject.toml' "$tmp/uv.out" || fail "uv: project not detected"
grep -q 'python: requires-python' "$tmp/uv.out" || fail "uv: requires-python not detected"
grep -q 'version: .python-version present' "$tmp/uv.out" || fail "uv: version file not detected"
grep -q 'lock: uv.lock' "$tmp/uv.out" || fail "uv: lockfile not detected"
grep -q 'lint: ruff' "$tmp/uv.out" || fail "uv: ruff not detected"
grep -q 'types: mypy' "$tmp/uv.out" || fail "uv: mypy not detected"
grep -q 'test: pytest' "$tmp/uv.out" || fail "uv: pytest not detected"
grep -q 'test_files: 1' "$tmp/uv.out" || fail "uv: test file not counted"
pass "uv project detection"

# --- legacy project: setup.py + requirements + flake8 + mypy.ini ---
mkdir -p "$tmp/legacy"
: > "$tmp/legacy/setup.py"
printf 'requests\n' > "$tmp/legacy/requirements.txt"
: > "$tmp/legacy/.flake8"
: > "$tmp/legacy/mypy.ini"
sh "$DETECT" "$tmp/legacy" > "$tmp/legacy.out"
grep -q 'legacy: setup.py' "$tmp/legacy.out" || fail "legacy: setup.py not detected"
grep -q 'lock: requirements.txt' "$tmp/legacy.out" || fail "legacy: requirements not detected"
grep -q 'lint: flake8' "$tmp/legacy.out" || fail "legacy: flake8 not detected"
grep -q 'types: mypy' "$tmp/legacy.out" || fail "legacy: mypy not detected"
pass "legacy project detection"

# --- conflicting dependency sources and formatters ---
mkdir -p "$tmp/conflict"
cat > "$tmp/conflict/pyproject.toml" <<'EOF'
[tool.ruff]
line-length = 100

[tool.black]
line-length = 100
EOF
: > "$tmp/conflict/uv.lock"
: > "$tmp/conflict/poetry.lock"
sh "$DETECT" "$tmp/conflict" > "$tmp/conflict.out"
grep -q 'conflict: multiple dependency sources' "$tmp/conflict.out" ||
  fail "conflict: dependency sources not flagged"
grep -q 'conflict: multiple formatters' "$tmp/conflict.out" ||
  fail "conflict: formatters not flagged"
pass "conflict detection"

# --- secret values are never printed ---
mkdir -p "$tmp/secrets"
printf 'API_TOKEN=do-not-print\n' > "$tmp/secrets/.env"
sh "$DETECT" "$tmp/secrets" > "$tmp/secrets.out"
grep -q 'risk: real .env file present' "$tmp/secrets.out" || fail "secrets: .env not flagged"
if grep -q 'do-not-print' "$tmp/secrets.out"; then
  fail "secrets: detector printed a .env value"
fi
pass "secret-safe detection"

# --- empty directory ---
mkdir -p "$tmp/empty"
sh "$DETECT" "$tmp/empty" >/dev/null || fail "detector failed on an empty directory"
pass "empty directory"

printf '\nAll python skill tests passed.\n'
