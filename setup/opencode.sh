#!/bin/sh
# Bala D. Prata - OpenCode setup script (POSIX sh).
#
# Creates the OpenCode entry points as relative symlinks to the canonical
# artifacts. Nothing is copied: the canonical files stay the single source of
# truth.
#
# Usage: ./setup/opencode.sh

set -eu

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
.opencode/agents/sysadmin.md|agents/sysadmin/sysadmin.md
.opencode/skills/ama|skills/ama
.opencode/skills/git|skills/git
.opencode/skills/java-spring|skills/java-spring
.opencode/skills/devsecops|skills/devsecops
.opencode/skills/containers|skills/containers
.opencode/skills/kubernetes|skills/kubernetes
.opencode/skills/infrastructure-as-code|skills/infrastructure-as-code
.opencode/skills/cloud-security|skills/cloud-security
.opencode/skills/ci-cd-security|skills/ci-cd-security
.opencode/skills/zero-trust-access|skills/zero-trust-access
.opencode/skills/web-frontend|skills/web-frontend
.opencode/skills/web-backend|skills/web-backend
.opencode/skills/web-components|skills/web-components
.opencode/skills/pwa|skills/pwa
.opencode/skills/testing|skills/testing
.opencode/skills/documentation|skills/documentation
.opencode/skills/versioning|skills/versioning
.opencode/skills/dba|skills/dba
.opencode/skills/incident|skills/incident
.opencode/commands/ama.md|commands/ama/ama.md
.opencode/commands/arch.md|commands/arch/arch.md
.opencode/commands/dba.md|commands/dba/dba.md
.opencode/commands/dev.md|commands/dev/dev.md
.opencode/commands/privacy.md|commands/privacy/privacy.md
.opencode/commands/sec.md|commands/sec/sec.md
.opencode/commands/spec.md|commands/spec/spec.md
.opencode/commands/sysadmin.md|commands/sysadmin/sysadmin.md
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
