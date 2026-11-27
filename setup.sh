#!/bin/sh
# Bala D. Prata - tool setup script (POSIX sh).
#
# Configures the project for a single agentic tool by symlinking the tool's
# expected entry points to the canonical artifacts (skills, agents, commands).
# Nothing is copied: the canonical files stay the single source of truth.
#
# Usage: ./setup.sh <tool>

set -eu

usage() {
  cat >&2 <<'EOF'
Usage: ./setup.sh <tool>

Supported tools and aliases:
  cursor                                    -> cursor
  opencode | oc                             -> opencode
  claude-code | claude | claude_code | claudecode
                                            -> claude-code
  codex                                     -> codex
  windsurf | wind                           -> windsurf
  antigravity | anti | ag                   -> antigravity
EOF
}

if [ "$#" -ne 1 ]; then
  echo "Error: no tool specified." >&2
  usage
  exit 1
fi

raw=$1

# Normalize aliases to a canonical tool name.
case "$raw" in
  cursor)
    tool=cursor ;;
  opencode|oc)
    tool=opencode ;;
  claude-code|claude|claude_code|claudecode)
    tool=claude-code ;;
  codex)
    tool=codex ;;
  windsurf|wind)
    tool=windsurf ;;
  antigravity|anti|ag)
    tool=antigravity ;;
  *)
    echo "Error: unsupported tool '$raw'." >&2
    usage
    exit 1 ;;
esac

# Work relative to the script's own directory.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$script_dir"

integration_dir="integrations/$tool"
if [ ! -d "$integration_dir" ]; then
  echo "Error: integration folder '$integration_dir' does not exist." >&2
  exit 1
fi

# Pairs of "destination|source", one per line, for the selected tool.
case "$tool" in
  cursor)
    pairs='
.cursor/skills/ama/SKILL.md|skills/ama/SKILL.md
.cursor/commands/ama.md|commands/ama/COMMAND.md
.cursor/rules/portugues-brasileiro.mdc|policies/portugues-brasileiro/POLICY.md
.cursorrules|integrations/cursor/.cursorrules
'
    ;;
  opencode)
    pairs='
.opencode/skills/ama/SKILL.md|skills/ama/SKILL.md
.opencode/commands/ama.md|commands/ama/COMMAND.md
AGENTS.md|integrations/opencode/AGENTS.md
'
    ;;
  claude-code)
    pairs='
.claude/skills/ama/SKILL.md|skills/ama/SKILL.md
CLAUDE.md|integrations/claude-code/CLAUDE.md
'
    ;;
  codex)
    pairs='
.codex/skills/ama/SKILL.md|skills/ama/SKILL.md
AGENTS.md|integrations/codex/AGENTS.md
'
    ;;
  windsurf)
    pairs='
.windsurf/skills/ama/SKILL.md|skills/ama/SKILL.md
.windsurf/workflows/ama.md|commands/ama/COMMAND.md
.windsurfrules|integrations/windsurf/.windsurfrules
'
    ;;
  antigravity)
    pairs='
.agents/skills/ama/SKILL.md|skills/ama/SKILL.md
.agents/rules/ama.md|integrations/antigravity/rules.md
.agents/rules/portugues-brasileiro.md|policies/portugues-brasileiro/POLICY.md
'
    ;;
esac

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
  rm -f "$dest"
  ln -s "$rel" "$dest"
  echo "Linked $dest -> $rel"
done
IFS=$old_ifs

echo "Configured '$tool' via symlinks from $integration_dir"
exit 0
