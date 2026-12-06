#!/bin/sh
# Detect Node package-manager signals. Read-only; offline; no credentials; no installs.
# Usage: detect-node-package-manager.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== manifest =="
if [ -f package.json ]; then
  grep -n '"packageManager"' package.json | sed 's/^/manifest: /' || true
  grep -n '"workspaces"' package.json | sed 's/^/manifest: /' || true
  grep -n '"engines"' package.json | sed 's/^/manifest: /' || true
else
  echo "manifest: package.json not found"
fi

echo "== lockfiles and config =="
lock_count=0
lock_names=''
for f in pnpm-lock.yaml yarn.lock package-lock.json; do
  if [ -f "$f" ]; then
    lock_count=$((lock_count + 1))
    lock_names="$lock_names $f"
    echo "lockfile: $f"
  fi
done
[ "$lock_count" -eq 0 ] && echo "lockfile: none"
for f in pnpm-workspace.yaml .pnpmfile.cjs .npmrc .yarnrc .yarnrc.yml; do
  [ -e "$f" ] && echo "config: $f"
done
[ -d .yarn/releases ] && echo "dir: .yarn/releases"
[ -d .yarn/cache ] && echo "dir: .yarn/cache"
[ -d .github/workflows ] && echo "dir: .github/workflows"

echo "== package manifests =="
package_count=$(find . \
  \( -type d \( -name .git -o -name node_modules -o -name .yarn -o -name dist -o -name build \) -prune \) -o \
  \( -type f -name package.json -print \) 2>/dev/null | wc -l | tr -d '[:space:]')
echo "package.json count: $package_count"

echo "== node version =="
for f in .nvmrc .node-version; do
  [ -f "$f" ] && sed 's/^/node-version: /' "$f"
done

echo "== config values (review secrets manually) =="
for f in .npmrc .yarnrc .yarnrc.yml; do
  [ -f "$f" ] || continue
  grep -nE 'registry|nodeLinker|ignore-scripts|hoist|cache|_auth|token|password' "$f" | sed "s|^|$f: |" || true
done

echo "== package manager metadata =="
pm_value=''
if [ -f package.json ]; then
  pm_value=$(sed -n 's/.*"packageManager"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' package.json | head -n 1)
fi
[ -n "$pm_value" ] && echo "packageManager: $pm_value" || echo "packageManager: absent"

echo "== expected policy =="
workspace_signal=0
[ -f pnpm-workspace.yaml ] && workspace_signal=1
if [ -f package.json ] && grep -q '"workspaces"' package.json; then
  workspace_signal=1
fi

expected=''
if [ "$lock_count" -gt 1 ]; then
  expected='blocked: multiple lockfiles; ask which manager owns the workspace'
elif [ -n "$pm_value" ]; then
  case "$pm_value" in
    pnpm@*) expected='pnpm (explicit packageManager)' ;;
    yarn@*) expected='Yarn (explicit packageManager)' ;;
    npm@*) expected='npm (explicit packageManager; existing workspace only)' ;;
    *) expected='unknown manager in packageManager; verify manually' ;;
  esac
elif [ -f pnpm-lock.yaml ]; then
  expected='pnpm (existing lockfile; do not migrate)'
elif [ -f yarn.lock ]; then
  expected='Yarn (existing lockfile; do not migrate)'
elif [ -f package-lock.json ]; then
  expected='npm (existing lockfile; do not migrate)'
elif [ "$workspace_signal" -eq 1 ] || [ "$package_count" -ge 5 ]; then
  expected='Yarn (new larger/workspace project recommendation)'
else
  expected='pnpm (new small project recommendation)'
fi
echo "selection: $expected"
echo "note: npm is not recommended for new projects by this skill"

echo "== dependency signals =="
if [ -f package.json ]; then
  for pat in '"latest"' '"*"' '"preinstall"' '"install"' '"postinstall"' '"prepare"' '"resolutions"' '"overrides"' '"optionalDependencies"' 'workspace:' 'file:' 'git+'; do
    count=$(grep -nF "$pat" package.json 2>/dev/null | wc -l | tr -d '[:space:]')
    [ "$count" != '0' ] && echo "signal: $pat=$count"
  done
fi

echo "== CI install signals =="
if [ -d .github/workflows ]; then
  find .github/workflows -type f -exec grep -nE 'pnpm install|yarn install|npm (ci|install)|corepack' {} + 2>/dev/null | sed 's/^/ci: /' || true
else
  echo "no GitHub workflows found"
fi

echo "== done =="
