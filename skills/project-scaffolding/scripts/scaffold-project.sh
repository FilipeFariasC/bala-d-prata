#!/bin/sh
# Defensive template-driven project scaffolder. Dry-run by default.
# Requires --write to materialize files. No installs, generators, VCS, or network.
# Usage: scaffold-project.sh --stack <stack> --name <name> --target <dir> [options]

set -eu

usage() {
  cat <<'USAGE'
Usage: scaffold-project.sh --stack <stack> --name <name> --target <dir> [options]

Required:
  --stack <stack>       java-spring|go|python|typescript|shell|rails|godot
  --name <name>         project name (safe identifier)
  --target <dir>        '.' for a project-empty directory or a new child path

Optional:
  --version <version>   confirmed primary language/runtime version
                         required for all stacks except shell
  --module <path>       module path/namespace; required for go, optional for java
  --variant <variant>   stack variant; defaults to stack's standard variant
  --baseline            typescript only: add the reviewed baseline modules
                         (env validation, logger, security headers, health route,
                         entry points) and their tests; default output is
                         configuration only
  --no-mise             omit mise.toml
  --write               materialize files; without this, only print the manifest
  --help                show this help

Variants:
  java-spring: gradle (default), maven
  go:          service (default), library
  python:      app (default), library
  typescript:  api (default), spa, monorepo
  shell:       minimal
  rails:       app
  godot:       game

Safety:
  Dry-run is the default. Existing files are never overwritten. No lockfiles,
  application source (except approved typescript --baseline modules),
  dependencies, tools, VCS state, or network resources are created or modified.
USAGE
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 2
}

stack=''
name=''
target=''
version=''
module_path=''
variant=''
baseline=0
no_mise=0
write=0

while [ $# -gt 0 ]; do
  case "$1" in
    --stack|--name|--target|--version|--module|--variant)
      [ $# -ge 2 ] || die "$1 requires a value"
      case "$1" in
        --stack) stack=$2 ;;
        --name) name=$2 ;;
        --target) target=$2 ;;
        --version) version=$2 ;;
        --module) module_path=$2 ;;
        --variant) variant=$2 ;;
      esac
      shift 2
      ;;
    --baseline) baseline=1; shift ;;
    --no-mise) no_mise=1; shift ;;
    --write) write=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) die "unknown argument: $1 (use --help)" ;;
  esac
done

[ -n "$stack" ] || die "--stack is required"
[ -n "$name" ] || die "--name is required"
[ -n "$target" ] || die "--target is required"

case "$stack" in
  java-spring)
    [ -n "$variant" ] || variant='gradle'
    case "$variant" in gradle|maven) ;; *) die "invalid java-spring variant: $variant" ;; esac
    ;;
  go)
    [ -n "$variant" ] || variant='service'
    case "$variant" in service|library) ;; *) die "invalid go variant: $variant" ;; esac
    ;;
  python)
    [ -n "$variant" ] || variant='app'
    case "$variant" in app|library) ;; *) die "invalid python variant: $variant" ;; esac
    ;;
  typescript)
    [ -n "$variant" ] || variant='api'
    case "$variant" in api|spa|monorepo) ;; *) die "invalid typescript variant: $variant" ;; esac
    ;;
  shell)
    [ -n "$variant" ] || variant='minimal'
    [ "$variant" = 'minimal' ] || die "invalid shell variant: $variant"
    ;;
  rails)
    [ -n "$variant" ] || variant='app'
    [ "$variant" = 'app' ] || die "invalid rails variant: $variant"
    ;;
  godot)
    [ -n "$variant" ] || variant='game'
    [ "$variant" = 'game' ] || die "invalid godot variant: $variant"
    ;;
  *) die "unsupported stack: $stack" ;;
esac

if [ "$stack" != 'shell' ] && [ -z "$version" ]; then
  die "--version is required for stack: $stack"
fi
if [ "$stack" = 'go' ] && [ -z "$module_path" ]; then
  die "--module is required for go"
fi
if [ "$stack" = 'java-spring' ] && [ -z "$module_path" ]; then
  module_path=$name
fi

case "$name" in
  *[!A-Za-z0-9._-]*|.*|-*) die "invalid project name: $name" ;;
esac
if [ -n "$version" ]; then
  case "$version" in
    *[!A-Za-z0-9._+-]*|.*) die "invalid version: $version" ;;
  esac
fi
if [ "$stack" = 'typescript' ]; then
  case "$version" in
    *[!0-9.]*|.*|*.) die "invalid Node version (expected a major such as 26): $version" ;;
  esac
fi
if [ "$baseline" -eq 1 ] && [ "$stack" != 'typescript' ]; then
  die "--baseline is only supported for stack: typescript"
fi
if [ -n "$module_path" ]; then
  case "$module_path" in
    /*|*/|*//*|*..*) die "invalid module path: $module_path" ;;
    *[!A-Za-z0-9._/-]*) die "invalid module path: $module_path" ;;
  esac
fi

case "$target" in
  /*|..|../*|*/../*|*/..) die "unsafe target path: $target" ;;
esac

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
template_root=$(CDPATH= cd -- "$script_dir/../templates" && pwd)
stack_template="$template_root/$stack/$variant"
common_template="$template_root/common"
[ -d "$stack_template" ] || die "missing stack template: $stack/$variant"
[ -d "$common_template" ] || die "missing common template"

package_name=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | tr '.-' '__')
package_name=$(printf '%s' "$package_name" | sed 's/[^a-z0-9_]//g')
[ -n "$package_name" ] || die "could not derive package name from: $name"
package_path=$(printf '%s' "$module_path" | tr '.' '/')
[ -n "$package_path" ] || package_path=$package_name

project_title=$name

# Build command rendered into package.json. With --baseline the variant's real
# build runs; configuration-only output has nothing to build yet, so it stays a
# documented no-op that keeps the local ci graph green.
build_command="echo 'No sources yet: build starts with the first implementation slice.'"
if [ "$stack" = 'typescript' ] && [ "$baseline" -eq 1 ]; then
  case "$variant" in
    api) build_command='tsc -p tsconfig.build.json' ;;
    spa) build_command='vite build' ;;
    monorepo) build_command='turbo run build' ;;
  esac
fi

render_value() {
  printf '%s' "$1" | sed \
    -e "s|__PROJECT_NAME__|$name|g" \
    -e "s|__PROJECT_TITLE__|$project_title|g" \
    -e "s|__PACKAGE_NAME__|$package_name|g" \
    -e "s|__PACKAGE_PATH__|$package_path|g" \
    -e "s|__MODULE_PATH__|$module_path|g" \
    -e "s|__VERSION__|$version|g" \
    -e "s|__VARIANT__|$variant|g" \
    -e "s|__BUILD_COMMAND__|$build_command|g"
}

render_file() {
  _render_source=$1
  sed \
    -e "s|__PROJECT_NAME__|$name|g" \
    -e "s|__PROJECT_TITLE__|$project_title|g" \
    -e "s|__PACKAGE_NAME__|$package_name|g" \
    -e "s|__PACKAGE_PATH__|$package_path|g" \
    -e "s|__MODULE_PATH__|$module_path|g" \
    -e "s|__VERSION__|$version|g" \
    -e "s|__VARIANT__|$variant|g" \
    -e "s|__BUILD_COMMAND__|$build_command|g" \
    "$_render_source"
}

is_project_empty() {
  scan_root=$PWD
  if [ "$target" != '.' ]; then
    return 1
  fi
  for entry in "$scan_root"/* "$scan_root"/.[!.]* "$scan_root"/..?*; do
    if [ -e "$entry" ] || [ -L "$entry" ]; then
      base=${entry##*/}
      case "$base" in
        .git|.opencode) continue ;;
        *) return 1 ;;
      esac
    fi
  done
  return 0
}

if [ "$target" = '.' ]; then
  is_project_empty || die "current directory is not project-empty"
else
  current='.'
  old_ifs=$IFS
  IFS='/'
  for part in $target; do
    [ -n "$part" ] || continue
    current="$current/$part"
    if [ -L "$current" ]; then
      die "symlink in target path: $current"
    fi
  done
  IFS=$old_ifs
  if [ -e "$target" ] || [ -L "$target" ]; then
    die "target already exists: $target"
  fi
fi

work=$(mktemp -d "${TMPDIR:-/tmp}/project-scaffold.XXXXXX")
trap 'rm -rf -- "$work"' EXIT INT TERM
manifest="$work/manifest.tsv"
created="$work/created.txt"
: > "$manifest"
: > "$created"

list_file="$work/templates.txt"
: > "$list_file"
for base in "$common_template" "$stack_template"; do
  find "$base" -type f >> "$list_file"
done
LC_ALL=C sort "$list_file" > "$work/templates.sorted"

while IFS= read -r source; do
  [ -n "$source" ] || continue
  case "$source" in
    "$common_template"/*) base=$common_template ;;
    "$stack_template"/*) base=$stack_template ;;
    *) die "template outside expected roots: $source" ;;
  esac
  rel=${source#"$base"/}
  case "$rel" in
    baseline/*)
      [ "$baseline" -eq 1 ] || continue
      rel=${rel#baseline/}
      ;;
  esac
  final_rel=$(render_value "$rel")
  case "$final_rel" in
    /*|*'..'*) die "unsafe rendered path: $final_rel" ;;
  esac
  if [ "$no_mise" -eq 1 ] && [ "$final_rel" = 'mise.toml' ]; then
    continue
  fi
  if cut -f1 "$manifest" | grep -Fxq "$final_rel"; then
    die "duplicate scaffold target: $final_rel"
  fi
  printf '%s\t%s\n' "$final_rel" "$source" >> "$manifest"
done < "$work/templates.sorted"

[ -s "$manifest" ] || die "empty scaffold manifest"

printf '== scaffold manifest ==\n'
cut -f1 "$manifest" | while IFS= read -r rel; do
  printf '%s\n' "$rel"
done

if [ "$write" -ne 1 ]; then
  printf 'Dry run: no files written. Re-run with --write to materialize.\n'
  exit 0
fi

if [ "$target" != '.' ]; then
  mkdir -p -- "$target"
fi

total=$(wc -l < "$manifest" | tr -d '[:space:]')
processed=0

partial() {
  reason=$1
  printf 'Error: %s\n' "$reason" >&2
  printf 'Scaffold partially completed.\n' >&2
  printf 'Created files:\n' >&2
  if [ -s "$created" ]; then
    cat "$created" >&2
  else
    printf '(none)\n' >&2
  fi
  printf 'Failed: %s\n' "$reason" >&2
  printf 'Pending files:\n' >&2
  tail -n "+$((processed + 1))" "$manifest" | cut -f1 >&2 || true
  exit 1
}

while IFS=$(printf '\t') read -r rel source || [ -n "${rel:-}" ]; do
  [ -n "$rel" ] || continue
  dest="$target/$rel"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    partial "target already exists: $rel"
  fi
  parent=${dest%/*}
  if [ "$parent" = "$dest" ]; then
    parent='.'
  fi
  if ! mkdir -p -- "$parent"; then
    partial "could not create parent directory: $parent"
  fi
  base=${rel##*/}
  temp_dest="$parent/.$base.scaffold.$$"
  if ! render_file "$source" > "$temp_dest"; then
    rm -f -- "$temp_dest"
    partial "could not render template: $rel"
  fi
  if grep -q '__[A-Z_][A-Z_]*__' "$temp_dest"; then
    rm -f -- "$temp_dest"
    partial "unreplaced template placeholder: $rel"
  fi
  if ! mv -f -- "$temp_dest" "$dest"; then
    rm -f -- "$temp_dest"
    partial "could not write file: $rel"
  fi
  printf '%s\n' "$rel" >> "$created"
  processed=$((processed + 1))
done < "$manifest"

printf 'Scaffold completed: %s file(s) created in %s\n' "$total" "$target"
