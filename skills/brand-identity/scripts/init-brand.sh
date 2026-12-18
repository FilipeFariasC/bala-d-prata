#!/bin/sh
# Scaffold the brand specification package into a target project.
# Read-only template; new files only unless --force is explicitly approved.
set -eu

usage() {
  echo "Usage: $0 [--target <dir>] [--force]" >&2
  exit 2
}

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
BRAND_TEMPLATE="$SKILL_DIR/brand"

TARGET='.'
FORCE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --target)
      [ $# -ge 2 ] || usage
      TARGET=$2
      shift 2
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      ;;
  esac
done

[ -d "$BRAND_TEMPLATE" ] || { echo "Error: brand template not found: $BRAND_TEMPLATE" >&2; exit 1; }
[ -d "$TARGET" ] || { echo "Error: target is not a directory: $TARGET" >&2; exit 1; }

DEST="$TARGET/brand"
if [ -e "$DEST" ] || [ -L "$DEST" ]; then
  if [ "$FORCE" -ne 1 ]; then
    echo "Error: $DEST already exists. Use --force to back it up and replace." >&2
    exit 1
  fi
  stamp=$(date -u +%Y%m%dT%H%M%SZ 2>/dev/null || echo unknown)
  backup="$TARGET/brand.backup.$stamp"
  suffix=1
  while [ -e "$backup" ] || [ -L "$backup" ]; do
    backup="$TARGET/brand.backup.$stamp.$suffix"
    suffix=$((suffix + 1))
  done
  mv -- "$DEST" "$backup"
  echo "Backed up existing brand directory to: $backup"
fi

mkdir -p -- "$DEST"
cp -R "$BRAND_TEMPLATE/." "$DEST/"

echo "Created: $DEST"
echo "Next: sh \"$SKILL_DIR/scripts/validate-brand.sh\" \"$DEST\""
