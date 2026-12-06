#!/bin/sh
# Detect mise project signals. Read-only; offline; no credentials; no installs.
# Usage: detect-mise-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== mise files =="
for f in mise.toml .mise.toml mise/config.toml mise.local.toml .mise.local.toml mise.lock .mise.lock mise.local.lock .mise.local.lock .tool-versions .nvmrc .node-version .python-version; do
  [ -e "$f" ] && echo "found: $f"
done
for d in mise .mise .config/mise .mise/tasks .mise/locks .github/workflows; do
  [ -d "$d" ] && echo "dir: $d"
done

echo "== config roots =="
config_count=0
for f in mise.toml .mise.toml mise/config.toml .mise/config.toml; do
  [ -f "$f" ] || continue
  config_count=$((config_count + 1))
  echo "root: $f"
done
[ "$config_count" -eq 0 ] && echo "root: none"
[ -f mise.toml ] && grep -n 'monorepo_root\|config_roots\|path_aliases' mise.toml | sed 's/^/monorepo: /' || true

echo "== tool requests =="
if [ -f mise.toml ]; then
  tool_count=$(awk '
    /^[[:space:]]*\[tools\][[:space:]]*$/ { in_tools = 1; next }
    /^[[:space:]]*\[/ { in_tools = 0 }
    in_tools && /^[[:space:]]*[A-Za-z0-9._-]+[[:space:]]*=/ { count++ }
    END { if (count == "") count = 0; print count }
  ' mise.toml)
  echo "tools in mise.toml: $tool_count"
  grep -n '^node[[:space:]]*=\|^python[[:space:]]*=\|^go[[:space:]]*=\|^rust[[:space:]]*=\|^java[[:space:]]*=' mise.toml | sed 's/^/tool: /' || true
  if [ ! -f mise.lock ]; then
    echo "risk: mise.toml has no mise.lock"
  fi
fi

echo "== task names =="
if [ -f mise.toml ]; then
  sed -n 's/^[[:space:]]*\[tasks\.\([^]"].*\)\][[:space:]]*$/\1/p' mise.toml | sed 's/^/task: /' || true
fi

echo "== lockfile signals =="
if [ -f mise.toml ]; then
  grep -nE 'lockfile[[:space:]]*=|locked[[:space:]]*=|tool_config' mise.toml | sed 's/^/lock: /' || true
  if [ -f mise.lock ]; then
    grep -nE 'checksum[[:space:]]*=|provenance[[:space:]]*=' mise.lock | head -n 10 | sed 's/^/lock-entry: /' || true
  fi
fi

echo "== environment shape (names only) =="
if [ -f mise.toml ]; then
  awk '
    /^[[:space:]]*\[env\][[:space:]]*$/ { in_env = 1; next }
    /^[[:space:]]*\[/ { in_env = 0 }
    in_env && /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=/ {
      sub(/[[:space:]]*=.*$/, "")
      sub(/^[[:space:]]*/, "")
      print "env-name: " $0
    }
  ' mise.toml || true
fi

echo "== security and sandbox signals =="
for f in mise.toml .mise.toml mise/config.toml; do
  [ -f "$f" ] || continue
  for pat in 'latest' 'ref:' 'rev:' 'path:' 'postinstall' '\[hooks\]' 'include' 'git::' 'oci::' 'zip::' '\[plugins\]' 'allow_net' 'deny_net' 'deny_write' 'deny_read' 'deny_env' 'allow_env' 'deny_all' 'allow_write' 'allow_read' 'trusted_config_paths' 'ignored_config_paths' 'MISE_SAFE' 'minimum_release_age'; do
    count=$(grep -nE "$pat" "$f" 2>/dev/null | wc -l | tr -d '[:space:]')
    [ "$count" != '0' ] && echo "signal: $pat=$count"
  done
  if grep -nE 'allow_env[[:space:]]*=[[:space:]]*\[["'"'"']?\*["'"'"']?\]' "$f" >/dev/null 2>&1; then
    echo "risk: broad allow_env wildcard"
  fi
  if grep -nE '^http://' "$f" >/dev/null 2>&1; then
    echo "risk: insecure HTTP source"
  fi
  if grep -nE 'secrets[[:space:]]*=' "$f" >/dev/null 2>&1; then
    echo "signal: task secrets reference present"
  fi
done

echo "== CI signals =="
if [ -d .github/workflows ]; then
  find .github/workflows -type f -exec grep -nE 'mise install|mise lock|mise run|mise-action' {} + 2>/dev/null | sed 's/^/ci: /' || true
else
  echo "no GitHub workflows found"
fi

echo "== done =="
