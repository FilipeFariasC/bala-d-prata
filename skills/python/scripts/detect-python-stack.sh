#!/bin/sh
# Read-only inventory of Python stack signals. No network, no installs, and no
# file values: secrets are flagged by presence only.
# Usage: detect-python-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== python project =="
[ -f .python-version ] && echo "version: .python-version present"
if [ -f pyproject.toml ]; then
  echo "project: pyproject.toml"
  grep -E '^requires-python' pyproject.toml 2>/dev/null | head -n 1 | sed 's/^/python: /' || true
  grep -q '^\[build-system\]' pyproject.toml 2>/dev/null && echo "build: declared"
else
  echo "project: no pyproject.toml"
fi
[ -f setup.py ] && echo "legacy: setup.py"
[ -f setup.cfg ] && echo "legacy: setup.cfg"
[ -f Pipfile ] && echo "legacy: Pipfile"

echo "== dependency sources =="
lock_count=0
for f in uv.lock poetry.lock Pipfile.lock pdm.lock requirements.txt requirements-dev.txt; do
  if [ -f "$f" ]; then
    lock_count=$((lock_count + 1))
    echo "lock: $f"
  fi
done
[ "$lock_count" -eq 0 ] && echo "lock: none"
[ "$lock_count" -gt 1 ] && echo "conflict: multiple dependency sources; keep one manager"

echo "== lint and format =="
formatters=0
if [ -f pyproject.toml ] && grep -q '^\[tool\.ruff' pyproject.toml 2>/dev/null; then
  echo "lint: ruff"
  formatters=$((formatters + 1))
fi
if [ -f pyproject.toml ] && grep -q '^\[tool\.black' pyproject.toml 2>/dev/null; then
  echo "format: black"
  formatters=$((formatters + 1))
fi
[ -f pyproject.toml ] && grep -q '^\[tool\.isort' pyproject.toml 2>/dev/null && echo "imports: isort"
if [ -f .flake8 ] || { [ -f setup.cfg ] && grep -q '^\[flake8\]' setup.cfg 2>/dev/null; }; then
  echo "lint: flake8"
fi
if [ -f .pylintrc ] || [ -f pylintrc ] || { [ -f pyproject.toml ] && grep -q '^\[tool\.pylint' pyproject.toml 2>/dev/null; }; then
  echo "lint: pylint"
fi
[ -f pyproject.toml ] && grep -q '^\[tool\.yapf' pyproject.toml 2>/dev/null && formatters=$((formatters + 1))
[ "$formatters" -gt 1 ] && echo "conflict: multiple formatters; keep one"

echo "== types =="
if [ -f mypy.ini ] || [ -f .mypy.ini ] || { [ -f pyproject.toml ] && grep -q '^\[tool\.mypy' pyproject.toml 2>/dev/null; }; then
  echo "types: mypy"
fi
if [ -f pyrightconfig.json ] || { [ -f pyproject.toml ] && grep -q '^\[tool\.pyright' pyproject.toml 2>/dev/null; }; then
  echo "types: pyright"
fi
if [ -f ty.toml ] || { [ -f pyproject.toml ] && grep -q '^\[tool\.ty' pyproject.toml 2>/dev/null; }; then
  echo "types: ty (evaluate only)"
fi

echo "== tests =="
if [ -f pytest.ini ] || [ -f tox.ini ] || { [ -f pyproject.toml ] && grep -q '^\[tool\.pytest' pyproject.toml 2>/dev/null; }; then
  echo "test: pytest"
fi
[ -d tests ] && echo "tests: tests/"
[ -f conftest.py ] && echo "tests: conftest.py"
test_files=$(find . -type f \( -name 'test_*.py' -o -name '*_test.py' \) -not -path '*/.git/*' -not -path '*/.venv/*' 2>/dev/null | wc -l | tr -d '[:space:]')
echo "test_files: $test_files"

echo "== ci =="
[ -f .gitlab-ci.yml ] && echo "ci: gitlab"
[ -d .github/workflows ] && echo "ci: github actions"
[ -f Jenkinsfile ] && echo "ci: jenkins"
[ -f Dockerfile ] && echo "infra: Dockerfile"
[ -f mise.toml ] && echo "tooling: mise"

echo "== safety =="
if [ -f .env ]; then
  echo "risk: real .env file present"
else
  echo "env: no .env file"
fi
if [ -f .gitignore ]; then
  if grep -q '^\.env$' .gitignore; then
    echo "ignore: .env ignored"
  else
    echo "risk: .env not ignored"
  fi
else
  echo "risk: no .gitignore"
fi

echo "== python files =="
find . -type f -name '*.py' -not -path '*/.git/*' -not -path '*/.venv/*' 2>/dev/null | head -n 40 || echo "no python files found"

echo "== done =="
