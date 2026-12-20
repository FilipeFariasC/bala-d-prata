#!/bin/sh
# Bala D. Prata - OpenCode setup script (POSIX sh).
#
# Creates the OpenCode entry points as relative symlinks to the canonical
# artifacts. Nothing is copied: the canonical files stay the single source of
# truth.
#
# Usage:
#   ./setup/opencode.sh           # install/update symlinks
#   ./setup/opencode.sh --clean   # remove dangling symlinks among known entry points

set -eu

usage() {
  cat <<'USAGE'
Usage: ./setup/opencode.sh [--clean] [--help]

Options:
  --clean  Remove dangling symlinks among known OpenCode entry points
  --help   Show this help
USAGE
}

CLEAN=0
SHOW_HELP=0
while [ $# -gt 0 ]; do
  case "$1" in
    --clean) CLEAN=1 ;;
    --help|-h) SHOW_HELP=1 ;;
    *) printf 'Error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
  shift
done

if [ "$SHOW_HELP" -eq 1 ]; then
  usage
  exit 0
fi

# Work relative to the repository root, wherever the script is invoked from.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)
cd "$repo_dir"

# Pairs of "destination|source", one per line.
# Skill destinations are linked as directories so references/scripts resolve.
pairs='
.opencode/agents/ama.md|agents/ama/ama.md
.opencode/agents/arch.md|agents/arch/arch.md
.opencode/agents/dba.md|agents/dba/dba.md
.opencode/agents/dev.md|agents/dev/dev.md
.opencode/agents/privacy.md|agents/privacy/privacy.md
.opencode/agents/sec.md|agents/sec/sec.md
.opencode/agents/spec.md|agents/spec/spec.md
.opencode/agents/start-project.md|agents/start-project/start-project.md
.opencode/agents/sysadmin.md|agents/sysadmin/sysadmin.md
.opencode/skills/ama|skills/ama
.opencode/skills/git|skills/git
.opencode/skills/agent-vcs-isolation|skills/agent-vcs-isolation
.opencode/skills/java|skills/java
.opencode/skills/spring|skills/spring
.opencode/skills/gradle|skills/gradle
.opencode/skills/mise|skills/mise
.opencode/skills/node-package-manager|skills/node-package-manager
.opencode/skills/varlock|skills/varlock
.opencode/skills/openrpc|skills/openrpc
.opencode/skills/project-scaffolding|skills/project-scaffolding
.opencode/skills/bimi|skills/bimi
.opencode/skills/design-patterns|skills/design-patterns
.opencode/skills/consortium|skills/consortium
.opencode/skills/rest|skills/rest
.opencode/skills/graphql|skills/graphql
.opencode/skills/realtime-streams|skills/realtime-streams
.opencode/skills/soap-xml|skills/soap-xml
.opencode/skills/http|skills/http
.opencode/skills/devsecops|skills/devsecops
.opencode/skills/containers|skills/containers
.opencode/skills/kubernetes|skills/kubernetes
.opencode/skills/infrastructure-as-code|skills/infrastructure-as-code
.opencode/skills/cloud-security|skills/cloud-security
.opencode/skills/aws|skills/aws
.opencode/skills/cloudflare|skills/cloudflare
.opencode/skills/gcp|skills/gcp
.opencode/skills/digitalocean|skills/digitalocean
.opencode/skills/ci-cd-security|skills/ci-cd-security
.opencode/skills/zero-trust-access|skills/zero-trust-access
.opencode/skills/web-frontend|skills/web-frontend
.opencode/skills/brand-identity|skills/brand-identity
.opencode/skills/html|skills/html
.opencode/skills/css|skills/css
.opencode/skills/javascript|skills/javascript
.opencode/skills/i18n|skills/i18n
.opencode/skills/angular|skills/angular
.opencode/skills/vue|skills/vue
.opencode/skills/svelte|skills/svelte
.opencode/skills/tailwind|skills/tailwind
.opencode/skills/web-backend|skills/web-backend
.opencode/skills/nestjs|skills/nestjs
.opencode/skills/ruby|skills/ruby
.opencode/skills/rails|skills/rails
.opencode/skills/web-components|skills/web-components
.opencode/skills/pwa|skills/pwa
.opencode/skills/testing|skills/testing
.opencode/skills/documentation|skills/documentation
.opencode/skills/versioning|skills/versioning
.opencode/skills/dba|skills/dba
.opencode/skills/incident|skills/incident
.opencode/skills/project-todo|skills/project-todo
.opencode/skills/shell|skills/shell
.opencode/skills/multitenant|skills/multitenant
.opencode/skills/reactive|skills/reactive
.opencode/skills/rpc|skills/rpc
.opencode/skills/network|skills/network
.opencode/skills/golang|skills/golang
.opencode/skills/python|skills/python
.opencode/skills/godot|skills/godot
.opencode/skills/identity-auth-architect|skills/identity-auth-architect
.opencode/skills/security|skills/security
.opencode/skills/privacy|skills/privacy
.opencode/skills/openspec-setup|skills/openspec-setup
.opencode/commands/ama.md|commands/ama/ama.md
.opencode/commands/arch.md|commands/arch/arch.md
.opencode/commands/dba.md|commands/dba/dba.md
.opencode/commands/dev.md|commands/dev/dev.md
.opencode/commands/privacy.md|commands/privacy/privacy.md
.opencode/commands/sec.md|commands/sec/sec.md
.opencode/commands/spec.md|commands/spec/spec.md
.opencode/commands/start-project.md|commands/start-project/start-project.md
.opencode/commands/sysadmin.md|commands/sysadmin/sysadmin.md
.opencode/commands/todo.md|commands/todo/todo.md
opencode.jsonc|config/opencode.jsonc
'

# Compute the source path relative to the destination's directory, so the
# symlink stays valid wherever the repository is checked out.
relative_source() {
  dest=$1
  src=$2
  prefix=''
  dir=$(dirname -- "$dest")
  while [ "$dir" != '.' ] && [ "$dir" != '/' ]; do
    prefix="../$prefix"
    dir=$(dirname -- "$dir")
  done
  printf '%s%s' "$prefix" "$src"
}

if [ "$CLEAN" -eq 1 ]; then
  removed=0
  old_ifs=$IFS
  IFS='
'
  for pair in $pairs; do
    [ -z "$pair" ] && continue
    dest=${pair%%|*}
    if [ -L "$dest" ] && [ ! -e "$dest" ]; then
      rm -f -- "$dest"
      printf 'Removed dangling symlink: %s\n' "$dest"
      removed=$((removed + 1))
    fi
  done
  IFS=$old_ifs
  if [ "$removed" -eq 0 ]; then
    echo "No dangling known symlinks found."
  else
    printf 'Removed %s dangling symlink(s).\n' "$removed"
  fi
  exit 0
fi

# Single confirmation for the whole operation when any target already exists.
existing=''
old_ifs=$IFS
IFS='
'
for pair in $pairs; do
  [ -z "$pair" ] && continue
  dest=${pair%%|*}
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    existing="$existing $dest"
  fi
done
IFS=$old_ifs

if [ -n "$existing" ]; then
  echo "Existing setup detected for the following target(s):$existing"
  printf "Continue and replace all? [y/N] "
  answer=''
  read -r answer || answer=''
  case "$answer" in
    y|Y|yes|YES) ;;
    *)
      echo "Aborted. No changes made." >&2
      exit 1 ;;
  esac
fi

# Create the entry points as relative symlinks.
old_ifs=$IFS
IFS='
'
for pair in $pairs; do
  [ -z "$pair" ] && continue
  dest=${pair%%|*}
  src=${pair#*|}

  if [ ! -e "$src" ]; then
    echo "Error: source '$src' does not exist." >&2
    exit 1
  fi

  dest_dir=$(dirname -- "$dest")
  if [ "$dest_dir" != '.' ]; then
    mkdir -p "$dest_dir"
  fi

  rel=$(relative_source "$dest" "$src")
  if [ -L "$dest" ] || [ -f "$dest" ]; then
    rm -f "$dest"
  elif [ -d "$dest" ]; then
    rm -rf "$dest"
  fi
  ln -s "$rel" "$dest"
  echo "Linked $dest -> $rel"
done
IFS=$old_ifs

echo "Configured OpenCode entry points via symlinks."
exit 0
