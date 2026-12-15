#!/bin/sh
# Detect Varlock/dotenv environment configuration signals.
# Read-only; no network; no installs.
# Usage: detect-varlock-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== env files =="
if [ -f .env.schema ]; then
  echo "schema: .env.schema"
fi
find . -maxdepth 4 -name '.env*' -type f 2>/dev/null | head -n 60 | sed 's#^\./##' | while IFS= read -r f; do
  echo "envfile: $f"
done

has_schema=0
[ -f .env.schema ] && has_schema=1

has_env_files=0
if find . -maxdepth 4 -name '.env*' -type f 2>/dev/null | grep -q .; then
  has_env_files=1
fi

echo "== dependencies =="
varlock_dep=0
dotenv_dep=0
plugin_dep=0
if [ -f package.json ]; then
  if grep -Eq '"varlock"[[:space:]]*:' package.json; then
    varlock_dep=1
    echo "dep: varlock"
  fi
  if grep -Eq '"dotenvx?"[[:space:]]*:' package.json; then
    dotenv_dep=1
    echo "dep: dotenv"
  fi
  if grep -Eq '"@varlock/[^"]+"[[:space:]]*:' package.json; then
    plugin_dep=1
    grep -Eo '"@varlock/[^"]+"[[:space:]]*:[[:space:]]*"[^"]+"' package.json | head -n 30 || true
  fi
fi
printf 'varlock_dependency=%s\n' "$varlock_dep"
printf 'dotenv_dependency=%s\n' "$dotenv_dep"
printf 'plugin_dependency=%s\n' "$plugin_dep"

echo "== code signals =="
for pat in 'varlock/auto-load' 'dotenv/config' 'process\.env\.' 'import\.meta\.env\.' '@generate[A-Za-z]*Env' '@currentEnv' '@sensitive' '@plugin\(' 'varlock run' 'varlock scan'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== ci signals =="
ci_files='.github/workflows .gitlab-ci.yml .circleci bitbucket-pipelines.yml Dockerfile docker-compose.yml'
for pat in 'varlock (load|run|scan|freeze|flatten|init|codegen)' 'dotenvx? run'; do
  count=$(grep -RInE -- $ci_files "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "ci-signal: $pat=$count"
  fi
done

echo "== recommendation =="
if [ "$has_schema" -eq 1 ] && [ "$dotenv_dep" -eq 1 ]; then
  echo "recommendation: review-mixed-loader (schema present but dotenv dependency remains)"
elif [ "$has_schema" -eq 1 ]; then
  echo "recommendation: varlock (schema present; validate and complete integration)"
elif [ "$varlock_dep" -eq 1 ] || [ "$plugin_dep" -eq 1 ]; then
  echo "recommendation: configure-schema (Varlock dependency present without .env.schema)"
elif [ "$has_env_files" -eq 1 ]; then
  echo "recommendation: migrate-to-varlock (raw env files detected)"
else
  echo "recommendation: none (no environment configuration detected)"
fi

echo "== done =="
