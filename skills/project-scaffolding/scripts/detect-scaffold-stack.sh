#!/bin/sh
# Read-only scaffolding inventory. No installs, generators, VCS, or network.
# Usage: detect-scaffold-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== target =="
printf 'path: %s\n' "$PWD"

echo "== top-level entries =="
entries=0
for entry in "$PWD"/* "$PWD"/.[!.]* "$PWD"/..?*; do
  [ -e "$entry" ] || [ -L "$entry" ] || continue
  base=${entry##*/}
  case "$base" in
    .|..) continue ;;
  esac
  entries=$((entries + 1))
  printf 'entry: %s\n' "$base"
done

project_empty=1
for entry in "$PWD"/* "$PWD"/.[!.]* "$PWD"/..?*; do
  [ -e "$entry" ] || [ -L "$entry" ] || continue
  base=${entry##*/}
  case "$base" in
    .git|.opencode) continue ;;
  esac
  project_empty=0
done
if [ "$project_empty" -eq 1 ]; then
  echo "eligibility: project-empty current directory"
else
  echo "eligibility: non-empty target (use a new child directory)"
fi

echo "== stack files =="
for f in pom.xml build.gradle build.gradle.kts settings.gradle settings.gradle.kts gradle/libs.versions.toml go.mod go.work pyproject.toml uv.lock requirements.txt requirements-dev.txt setup.cfg tox.ini noxfile.py .python-version Gemfile Gemfile.lock .ruby-version project.godot package.json pnpm-lock.yaml yarn.lock package-lock.json pnpm-workspace.yaml tsconfig.json tsconfig.base.json biome.json turbo.json vite.config.ts vitest.config.ts mise.toml mise.lock .tool-versions; do
  [ -e "$f" ] && echo "file: $f"
done

for d in src cmd internal pkg app apps packages config lib test tests scenes scripts assets addons bin docs; do
  [ -d "$d" ] && echo "dir: $d"
done

echo "== stack signals =="
signal_count() {
  pattern=$1
  found=0
  for f in README.md pyproject.toml go.mod pom.xml build.gradle.kts Gemfile project.godot package.json tsconfig.json mise.toml .python-version .ruby-version; do
    [ -f "$f" ] || continue
    if grep -nE "$pattern" "$f" >/dev/null 2>&1; then
      found=$((found + 1))
    fi
  done
  printf '%s\n' "$found"
}

spring=$(signal_count 'spring|Spring')
godot=$(signal_count 'godot|GDScript|project.godot')
rails=$(signal_count 'rails|Rails')
pytest=$(signal_count 'pytest')
shell=$(signal_count 'POSIX|/bin/sh')
node=$(signal_count 'node|Node|typescript|TypeScript|pnpm')

echo "signal: spring=$spring godot=$godot rails=$rails pytest=$pytest shell=$shell node=$node"

echo "== lockfiles =="
lock_count=0
for f in uv.lock go.sum Gemfile.lock package-lock.json pnpm-lock.yaml yarn.lock mise.lock gradle.lockfile; do
  if [ -f "$f" ]; then
    lock_count=$((lock_count + 1))
    echo "lock: $f"
  fi
done
[ "$lock_count" -eq 0 ] && echo "lock: none"

echo "== risk signals =="
for f in .env mise.local.toml mise.local.lock .python-version .ruby-version pyproject.toml go.mod Gemfile project.godot; do
  if [ -f "$f" ]; then
    case "$f" in
      .env) echo "risk: real .env file present" ;;
      mise.l*.toml|mise.l*.lock) echo "risk: personal mise file present; do not commit" ;;
    esac
  fi
done
if [ -f .gitignore ]; then
  grep -nE '^\.env$|^mise\.local|^__pycache__|^\.venv|^\.godot' .gitignore | sed 's/^/ignore: /' || true
else
  echo "risk: no .gitignore"
fi

echo "== done =="
