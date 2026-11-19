#!/bin/sh
# Bala D. Prata - tool setup script (POSIX sh).
#
# Configures the project for a single agentic tool by symlinking the tool's
# expected entry point to its adapter under integrations/<tool>/.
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

# Map each tool to its entry point and the adapter it should point to.
case "$tool" in
  cursor)
    dest=".cursorrules"
    src="integrations/cursor/.cursorrules" ;;
  opencode)
    dest="AGENTS.md"
    src="integrations/opencode/AGENTS.md" ;;
  claude-code)
    dest="CLAUDE.md"
    src="integrations/claude-code/CLAUDE.md" ;;
  codex)
    dest="AGENTS.md"
    src="integrations/codex/AGENTS.md" ;;
  windsurf)
    dest=".windsurfrules"
    src="integrations/windsurf/.windsurfrules" ;;
  antigravity)
    dest=".antigravity/rules.md"
    src="integrations/antigravity/rules.md" ;;
esac

# Single confirmation for the whole operation when a target already exists.
if [ -e "$dest" ] || [ -L "$dest" ]; then
  echo "Existing setup detected: '$dest' already exists."
  printf "Continue and replace all? [y/N] "
  answer=""
  read -r answer || answer=""
  case "$answer" in
    y|Y|yes|YES) ;;
    *)
      echo "Aborted. No changes made." >&2
      exit 1 ;;
  esac
fi

# Create the entry point as a relative symlink so it stays in sync.
dest_dir=$(dirname -- "$dest")
if [ "$dest_dir" != "." ]; then
  mkdir -p "$dest_dir"
fi

rm -f "$dest"
ln -s "$src" "$dest"

echo "Configured '$tool': $dest -> $src"
exit 0
