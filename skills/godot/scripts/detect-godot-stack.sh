#!/bin/sh
# Detect Godot project signals. Read-only; no network; no installs.
# Usage: detect-godot-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== godot stack =="

if [ -f project.godot ]; then
  echo "project: project.godot"
  grep -E '^config/name=' project.godot 2>/dev/null | head -n 1 || true
  grep -E '^config/features=' project.godot 2>/dev/null | head -n 1 || true
  grep -E '^run/main_scene=' project.godot 2>/dev/null | head -n 1 || true
  grep -E '^config_version=' project.godot 2>/dev/null | head -n 1 || true
  echo "autoloads:"
  grep -E '^\[autoload\]' -A 20 project.godot 2>/dev/null | grep -E '^[A-Za-z0-9_]+=' | head -n 20 || true
else
  echo "project: no project.godot found"
fi

gd_count=$(find . -type f -name '*.gd' -not -path '*/.godot/*' -not -path '*/addons/*' 2>/dev/null | wc -l | tr -d '[:space:]')
tscn_count=$(find . -type f -name '*.tscn' -not -path '*/.godot/*' -not -path '*/addons/*' 2>/dev/null | wc -l | tr -d '[:space:]')
tres_count=$(find . -type f -name '*.tres' -not -path '*/.godot/*' -not -path '*/addons/*' 2>/dev/null | wc -l | tr -d '[:space:]')
echo "gd_files: $gd_count"
echo "tscn_files: $tscn_count"
echo "tres_files: $tres_count"

[ -d addons ] && echo "addons: present"
[ -f export_presets.cfg ] && echo "export: export_presets.cfg"

echo "== gdscript signals =="
for pat in '@export' '@onready' '@rpc' 'class_name' 'extends CharacterBody' 'extends Node' 'signal ' 'func _ready' 'func _physics_process' 'func _process' 'move_and_slide' 'NavigationAgent' 'RayCast' 'TileMap' 'AnimationTree' 'Input\.get' 'Resource'; do
  count=$(grep -RIn --exclude-dir=.godot --exclude-dir=.git --exclude-dir=addons --include='*.gd' -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== tests =="
test_count=$(find . -type f \( -name '*_test.gd' -o -name 'test_*.gd' \) -not -path '*/.godot/*' 2>/dev/null | wc -l | tr -d '[:space:]')
echo "test_files: $test_count"
grep -RIl --exclude-dir=.godot --exclude-dir=.git 'gdunit\|GutTest\|GUT' . 2>/dev/null | head -n 20 || true

echo "== files =="
find . -type f -name '*.gd' -not -path '*/.godot/*' -not -path '*/addons/*' 2>/dev/null | head -n 60 || echo "no gd files found"

echo "== done =="
