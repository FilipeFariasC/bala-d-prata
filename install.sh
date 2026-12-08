#!/bin/sh
# Bala D. Prata - OpenCode installer (POSIX sh).
#
# Installs agents, commands, skills, and instructions into a selected OpenCode
# directory. Default scope is global: $XDG_CONFIG_HOME/opencode, or
# $HOME/.config/opencode when XDG_CONFIG_HOME is unset. --project selects
# ./.opencode in the current directory.
# Default mode: symlinks to a persistent local checkout.
# Piped mode (curl ... | sh): clones to a temp dir, copies files, then cleans up.
#
# Usage:
#   sh install.sh [--global|--project] [--copy|--link] [--no-instructions] [--with-orca] [--force] [--uninstall|--clean] [--help]
#   curl -fsSL https://ai.filipefariasc.dev/install | "$SHELL"
#   curl -fsSL https://ai.filipefariasc.dev/install | sh -s -- --project

set -eu

# When executed by zsh (e.g. curl ... | $SHELL where SHELL=zsh), make globs
# behave like POSIX sh (no NOMATCH errors on unmatched patterns).
if [ -n "${ZSH_VERSION+x}" ]; then
  emulate sh 2>/dev/null || :
  setopt NO_NOMATCH 2>/dev/null || :
fi

REPO_URL_DEFAULT='https://github.com/FilipeFariasC/bala-d-prata.git'
REPO_URL_FALLBACK='https://gitlab.com/FilipeFariasC/bala-d-prata.git'
REPO_REF_DEFAULT='main'
MANIFEST_NAME='.bala-d-prata.manifest'
BACKUP_DIR_NAME='.bala-d-prata-backups'
JQ_BIN=${BALA_D_PRATA_JQ:-jq}
GLOBAL_CONFIG_STATE='none'     # none | managed | unmanaged | ambiguous
GLOBAL_CONFIG_TARGET=''
GLOBAL_CONFIG_TARGET_REL=''
CONFIG_MERGE_STATUS=''         # merged | unchanged
CONFIG_MERGE_COUNT=0

usage() {
  cat <<'USAGE'
Usage: install.sh [options]

Install Bala D. Prata OpenCode artifacts into the selected OpenCode directory.
Default scope is global: $XDG_CONFIG_HOME/opencode, or $HOME/.config/opencode
when XDG_CONFIG_HOME is unset. Use --project for ./.opencode in the current
directory.

Options:
  --global           Install into the global XDG OpenCode directory (default)
  --project          Install into ./.opencode in the current directory
  --copy             Copy files instead of creating symlinks
  --link             Create symlinks (default; requires a persistent checkout)
  --no-instructions  Skip instructions and generated opencode.jsonc
  --with-orca        Install the documented Orca skills with the Orca CLI
  --force            Back up conflicting paths and replace them
  --uninstall        Remove only manifest-owned artifacts from the selected scope
  --clean            Remove only dangling manifest-owned symlinks
  --help             Show this help

Environment:
  XDG_CONFIG_HOME    Base directory for the global install (default: $HOME/.config)
  HOME               Used for the global fallback when XDG_CONFIG_HOME is unset
  BALA_D_PRATA_JQ    jq executable used for config merge (default: jq)
  BALA_D_PRATA_REPO  Git clone URL (default: GitHub; GitLab fallback)
  BALA_D_PRATA_REF   Git branch/tag/commit to install (default: main)
  ORCA_CLI_COMMAND   Orca CLI executable for --with-orca
                     (default: orca-ide on Linux, orca elsewhere)

Global config:
  An existing unmanaged global opencode.json or opencode.jsonc is preserved.
  When jq is available and can safely parse it, instruction entries are merged
  automatically after a backup. Otherwise a merge snippet is generated.

Orca skills:
  --with-orca is opt-in and installs orca-cli, orchestration,
  orca-computer-use, orca-linear, orca-emulator, orca-emulator-android,
  orca-per-workspace-env, and orca-plugin-authoring through the Orca CLI.
  The scope follows --global (default) or --project (--local). The Orca
  application and CLI must already be installed; only skill packages are
  installed. Orca installs into its shared .agents/skills folder and the agent
  folders it detects; this collection does not add them to .opencode/skills.
  Orca manages updates and removal, so --uninstall does not remove these skills.

Piped mode:
  When run as: curl -fsSL https://ai.filipefariasc.dev/install | "$SHELL"
  the script clones to a temporary directory, copies files into the selected
  OpenCode directory, and deletes the temporary clone. Symlink mode is not
  available in piped mode.
USAGE
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

info() {
  printf '%s\n' "$*"
}

warn() {
  printf 'Warning: %s\n' "$*" >&2
}

is_tty() {
  [ -t 1 ]
}

# Portable temp dir creation.
make_tmpdir() {
  if command -v mktemp >/dev/null 2>&1; then
    mktemp -d "${TMPDIR:-/tmp}/bala-d-prata.XXXXXX" 2>/dev/null && return 0
    mktemp -d 2>/dev/null && return 0
  fi
  d="${TMPDIR:-/tmp}/bala-d-prata.$$.$(date +%s)"
  mkdir -p "$d" || return 1
  printf '%s\n' "$d"
}

# Detect whether the script is being piped into a shell.
# Heuristic: $0 is a shell name (possibly absolute/login form), '-', empty, or
# not an existing regular file.
is_piped() {
  _ip_name=${0##*/}
  _ip_name=${_ip_name#-}
  case "$_ip_name" in
    ''|sh|bash|dash|ksh|zsh|ash|mksh|busybox|yash|posh) return 0 ;;
  esac
  if [ ! -f "${0:-}" ]; then
    return 0
  fi
  return 1
}

# Compute a source path relative to a destination's directory.
# Both dest and src may be absolute or relative.
relative_source() {
  _rs_dest=$1
  _rs_src=$2
  _rs_dest_dir=$(dirname -- "$_rs_dest")

  case "$_rs_src" in
    /*)
      # Both absolute: prefer python3/realpath -m (no existence requirement), then POSIX fallback.
      if command -v python3 >/dev/null 2>&1; then
        python3 -c "import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))" "$_rs_src" "$_rs_dest_dir" 2>/dev/null && return 0
      fi
      if command -v realpath >/dev/null 2>&1; then
        realpath -m --relative-to="$_rs_dest_dir" -- "$_rs_src" 2>/dev/null && return 0
      fi
      _relpath_abs "$_rs_dest_dir" "$_rs_src"
      return
      ;;
  esac

  # src is relative to current dir (repo root style). Make dest_dir relative too if absolute.
  case "$_rs_dest_dir" in
    /*)
      # Should not happen in normal use, but handle it.
      if command -v python3 >/dev/null 2>&1; then
        python3 -c "import os,sys; print(os.path.relpath(os.path.join(os.getcwd(), sys.argv[1]), sys.argv[2]))" "$_rs_src" "$_rs_dest_dir" 2>/dev/null && return 0
      fi
      ;;
  esac

  _rs_prefix=''
  _rs_dir=$_rs_dest_dir
  while [ "$_rs_dir" != '.' ] && [ "$_rs_dir" != '/' ]; do
    _rs_prefix="../$_rs_prefix"
    _rs_dir=$(dirname -- "$_rs_dir")
  done
  printf '%s%s' "$_rs_prefix" "$_rs_src"
}

# POSIX fallback: relative path from absolute dir to absolute target.
_relpath_abs() {
  _ra_from=$1
  _ra_to=$2
  _ra_from=$(printf '%s' "$_ra_from" | sed 's:/*$::')
  _ra_to=$(printf '%s' "$_ra_to" | sed 's:/*$::')
  [ -n "$_ra_from" ] || _ra_from='/'

  _ra_common=$_ra_from
  _ra_up=''
  while :; do
    if [ "$_ra_common" = "/" ]; then
      case "$_ra_to" in /*) break ;; esac
    else
      case "$_ra_to/" in "$_ra_common"/*) break ;; esac
    fi
    if [ -n "$_ra_up" ]; then _ra_up="../$_ra_up"; else _ra_up=".."; fi
    _ra_parent=$(dirname -- "$_ra_common")
    [ "$_ra_parent" = "$_ra_common" ] && break
    _ra_common=$_ra_parent
  done

  if [ "$_ra_common" = "/" ]; then
    _ra_down=${_ra_to#/}
  elif [ "$_ra_to" = "$_ra_common" ]; then
    _ra_down=''
  else
    _ra_down=${_ra_to#"$_ra_common"/}
  fi

  if [ -n "$_ra_up" ] && [ -n "$_ra_down" ]; then
    printf '%s/%s\n' "$_ra_up" "$_ra_down"
  elif [ -n "$_ra_up" ]; then
    printf '%s\n' "$_ra_up"
  elif [ -n "$_ra_down" ]; then
    printf '%s\n' "$_ra_down"
  else
    printf '.\n'
  fi
}

timestamp() {
  date +%Y%m%d%H%M%S 2>/dev/null || echo "$$"
}

# --- argument parsing ---
MODE=''            # link | copy
SCOPE=''           # global | project
SCOPE_GLOBAL=0
SCOPE_PROJECT=0
FORCE=0
UNINSTALL=0
CLEAN=0
NO_INSTRUCTIONS=0
WITH_ORCA=0
SHOW_HELP=0

# Orca ships these eight skills as hybrid discovery stubs. The Orca CLI
# installs version-matched copies and keeps them current; this repository does
# not vendor or link them.
ORCA_SKILLS='orca-cli orchestration orca-computer-use orca-linear orca-emulator orca-emulator-android orca-per-workspace-env orca-plugin-authoring'
ORCA_BIN=''
ORCA_SKILL_COUNT=0

while [ $# -gt 0 ]; do
  case "$1" in
    --global)
      [ "$SCOPE_PROJECT" -eq 0 ] || die "--global and --project cannot be used together"
      SCOPE='global'
      SCOPE_GLOBAL=1
      ;;
    --project)
      [ "$SCOPE_GLOBAL" -eq 0 ] || die "--global and --project cannot be used together"
      SCOPE='project'
      SCOPE_PROJECT=1
      ;;
    --copy) MODE='copy' ;;
    --link) MODE='link' ;;
    --force) FORCE=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --clean) CLEAN=1 ;;
    --no-instructions) NO_INSTRUCTIONS=1 ;;
    --with-orca) WITH_ORCA=1 ;;
    --help|-h) SHOW_HELP=1 ;;
    --) shift; break ;;
    -*) die "unknown option: $1 (use --help)" ;;
    *) die "unexpected argument: $1 (use --help)" ;;
  esac
  shift
done

if [ $# -gt 0 ]; then
  die "unexpected argument: $1 (use --help)"
fi

if [ "$SHOW_HELP" -eq 1 ]; then
  usage
  exit 0
fi

if [ -z "$SCOPE" ]; then
  SCOPE='global'
fi

if [ "$UNINSTALL" -eq 1 ] && [ "$CLEAN" -eq 1 ]; then
  die "--uninstall and --clean cannot be used together"
fi

if [ "$WITH_ORCA" -eq 1 ] && { [ "$UNINSTALL" -eq 1 ] || [ "$CLEAN" -eq 1 ]; }; then
  die "--with-orca is only valid when installing"
fi

PIPED=0
if is_piped; then
  PIPED=1
fi

if [ -z "$MODE" ]; then
  if [ "$PIPED" -eq 1 ]; then
    MODE='copy'
  else
    MODE='link'
  fi
fi

if [ "$PIPED" -eq 1 ] && [ "$MODE" = 'link' ] && [ "$UNINSTALL" -eq 0 ] && [ "$CLEAN" -eq 0 ]; then
  die "symlink mode requires a persistent checkout; rerun with --copy"
fi

case "$SCOPE" in
  project)
    TARGET_ROOT=$(pwd)
    OPENCODE_DIR="$TARGET_ROOT/.opencode"
    ;;
  global)
    if [ -n "${XDG_CONFIG_HOME:-}" ]; then
      case "$XDG_CONFIG_HOME" in
        /*) CONFIG_HOME=$XDG_CONFIG_HOME ;;
        *) die "XDG_CONFIG_HOME must be an absolute path: $XDG_CONFIG_HOME" ;;
      esac
    else
      [ -n "${HOME:-}" ] || die "HOME or XDG_CONFIG_HOME must be set for a global install"
      CONFIG_HOME="$HOME/.config"
    fi
    OPENCODE_DIR="$CONFIG_HOME/opencode"
    ;;
  *)
    die "unknown install scope: $SCOPE"
    ;;
esac

GLOBAL_CONFIG_PATH="$OPENCODE_DIR/opencode.jsonc"
GLOBAL_LEGACY_CONFIG_PATH="$OPENCODE_DIR/opencode.json"
MANIFEST_PATH="$OPENCODE_DIR/$MANIFEST_NAME"
BACKUP_ROOT="$OPENCODE_DIR/$BACKUP_DIR_NAME"

REPO_URL=${BALA_D_PRATA_REPO:-$REPO_URL_DEFAULT}
REPO_REF=${BALA_D_PRATA_REF:-$REPO_REF_DEFAULT}

# --- manifest helpers ---
manifest_exists() {
  [ -f "$MANIFEST_PATH" ]
}

manifest_entries() {
  # prints: <type> <path>
  [ -f "$MANIFEST_PATH" ] || return 0
  sed -n '/^#/d;/^[[:space:]]*$/d;p' "$MANIFEST_PATH"
}

manifest_has_path() {
  needle=$1
  manifest_entries | while IFS=' ' read -r mtype mpath; do
    [ -n "${mpath:-}" ] || continue
    if [ "$mpath" = "$needle" ]; then
      printf 'yes\n'
      exit 0
    fi
  done | grep -q '^yes$'
}

manifest_type_for() {
  needle=$1
  manifest_entries | while IFS=' ' read -r mtype mpath; do
    [ -n "${mpath:-}" ] || continue
    if [ "$mpath" = "$needle" ]; then
      printf '%s\n' "$mtype"
      exit 0
    fi
  done | sed -n '1p'
}

detect_global_config_state() {
  GLOBAL_CONFIG_STATE='none'
  GLOBAL_CONFIG_TARGET=''
  GLOBAL_CONFIG_TARGET_REL=''
  [ "$SCOPE" = 'global' ] || return 0

  # Only a config generated by this installer is owned by the manifest. A
  # "merge" manifest entry records an in-place edit, not ownership.
  if [ "$(manifest_type_for 'opencode.jsonc')" = 'config' ]; then
    GLOBAL_CONFIG_STATE='managed'
    GLOBAL_CONFIG_TARGET="$GLOBAL_CONFIG_PATH"
    GLOBAL_CONFIG_TARGET_REL='opencode.jsonc'
    return 0
  fi

  found=0
  if [ -e "$GLOBAL_CONFIG_PATH" ] || [ -L "$GLOBAL_CONFIG_PATH" ]; then
    found=$((found + 1))
    GLOBAL_CONFIG_TARGET="$GLOBAL_CONFIG_PATH"
    GLOBAL_CONFIG_TARGET_REL='opencode.jsonc'
  fi
  if [ -e "$GLOBAL_LEGACY_CONFIG_PATH" ] || [ -L "$GLOBAL_LEGACY_CONFIG_PATH" ]; then
    found=$((found + 1))
    GLOBAL_CONFIG_TARGET="$GLOBAL_LEGACY_CONFIG_PATH"
    GLOBAL_CONFIG_TARGET_REL='opencode.json'
  fi

  if [ "$found" -gt 1 ]; then
    GLOBAL_CONFIG_STATE='ambiguous'
    GLOBAL_CONFIG_TARGET=''
    GLOBAL_CONFIG_TARGET_REL=''
    return 0
  fi
  if [ "$found" -eq 1 ]; then
    GLOBAL_CONFIG_STATE='unmanaged'
    return 0
  fi
  return 0
}

global_config_unmanaged() {
  [ "$NO_INSTRUCTIONS" -eq 0 ] || return 1
  [ "$GLOBAL_CONFIG_STATE" = 'unmanaged' ] || [ "$GLOBAL_CONFIG_STATE" = 'ambiguous' ] || return 1
  return 0
}

# jq cannot parse JSONC comments/trailing commas and must not rewrite an
# ambiguous, symlinked, or incorrectly shaped config. Those cases use the
# snippet fallback instead.
global_config_merge_possible() {
  global_config_unmanaged || return 1
  command -v "$JQ_BIN" >/dev/null 2>&1 || return 1
  [ -f "$GLOBAL_CONFIG_TARGET" ] && [ ! -L "$GLOBAL_CONFIG_TARGET" ] || return 1
  "$JQ_BIN" -e '
    if type == "object" and (.instructions? == null or (.instructions | type) == "array")
    then true else false end
  ' "$GLOBAL_CONFIG_TARGET" >/dev/null 2>&1 || return 1
  return 0
}

MANIFEST_TMP=''
manifest_begin() {
  MANIFEST_TMP="$OPENCODE_DIR/.${MANIFEST_NAME}.tmp.$$"
  mkdir -p "$OPENCODE_DIR"
  {
    echo '# bala-d-prata-manifest-v1'
    printf '# mode: %s\n' "$MODE"
  } > "$MANIFEST_TMP"
}

manifest_add() {
  printf '%s %s\n' "$1" "$2" >> "$MANIFEST_TMP"
}

manifest_commit() {
  mv -f "$MANIFEST_TMP" "$MANIFEST_PATH"
  MANIFEST_TMP=''
}

# --- backup / removal helpers ---
BACKUP_SESSION=''
CONFIG_SNIPPET_CREATED=0
ensure_backup_session() {
  if [ -z "$BACKUP_SESSION" ]; then
    BACKUP_SESSION="$BACKUP_ROOT/$(timestamp)-$$"
    mkdir -p "$BACKUP_SESSION"
  fi
}

backup_path() {
  _bp_target=$1
  ensure_backup_session
  # preserve relative path under .opencode when possible
  case "$_bp_target" in
    "$OPENCODE_DIR"/*)
      _bp_rel=${_bp_target#"$OPENCODE_DIR"/}
      ;;
    *)
      _bp_rel=$(basename -- "$_bp_target")
      ;;
  esac
  _bp_dest="$BACKUP_SESSION/$_bp_rel"
  mkdir -p "$(dirname -- "$_bp_dest")"
  mv -- "$_bp_target" "$_bp_dest"
  info "Backed up: $_bp_target -> $_bp_dest"
}

# Copy (rather than move) a file before an in-place merge.
copy_backup_path() {
  _cb_target=$1
  ensure_backup_session
  case "$_cb_target" in
    "$OPENCODE_DIR"/*)
      _cb_rel=${_cb_target#"$OPENCODE_DIR"/}
      ;;
    *)
      _cb_rel=$(basename -- "$_cb_target")
      ;;
  esac
  _cb_dest="$BACKUP_SESSION/$_cb_rel"
  mkdir -p "$(dirname -- "$_cb_dest")"
  cp -p -- "$_cb_target" "$_cb_dest"
  info "Backed up: $_cb_target -> $_cb_dest"
}

remove_path() {
  target=$1
  if [ -L "$target" ] || [ -f "$target" ]; then
    rm -f -- "$target"
  elif [ -d "$target" ]; then
    rm -rf -- "$target"
  elif [ -e "$target" ]; then
    rm -f -- "$target"
  fi
}

is_managed_path() {
  needle=$1
  manifest_has_path "$needle"
}

# Check if a destination is already the desired symlink.
link_value() {
  # Print symlink target. POSIX has no readlink; use ls -ld fallback.
  if command -v readlink >/dev/null 2>&1; then
    readlink "$1" 2>/dev/null && return 0
  fi
  ls -ld "$1" 2>/dev/null | sed 's/^.* -> //'
}

is_same_symlink() {
  _iss_dest=$1
  _iss_want=$2
  [ -L "$_iss_dest" ] || return 1
  _iss_current=$(link_value "$_iss_dest")
  [ "$_iss_current" = "$_iss_want" ]
}

# --- clean mode ---
do_clean() {
  if ! manifest_exists; then
    info "No bala-d-prata manifest found in $OPENCODE_DIR; nothing to clean."
    return 0
  fi
  removed=0
  while IFS=' ' read -r mtype mpath || [ -n "${mtype:-}" ]; do
    [ -n "${mtype:-}" ] || continue
    case "$mtype" in '#'*) continue ;; esac
    [ -n "${mpath:-}" ] || continue
    [ "$mtype" = "link" ] || continue
    target="$OPENCODE_DIR/$mpath"
    if [ -L "$target" ]; then
      if [ ! -e "$target" ]; then
        rm -f -- "$target"
        info "Removed dangling symlink: $mpath"
        removed=$((removed + 1))
      fi
    elif [ -e "$target" ]; then
      warn "Manifest entry is link but path is not a symlink, skipping: $mpath"
    fi
  done <<ENTRIES
$(manifest_entries)
ENTRIES
  if [ "$removed" -eq 0 ]; then
    info "No dangling manifest-owned symlinks found."
  else
    info "Removed $removed dangling symlink(s)."
  fi
}

# --- uninstall mode ---
do_uninstall() {
  if ! manifest_exists; then
    info "No bala-d-prata manifest found in $OPENCODE_DIR; nothing to uninstall."
    return 0
  fi
  removed=0
  skipped=0
  while IFS=' ' read -r mtype mpath || [ -n "${mtype:-}" ]; do
    [ -n "${mtype:-}" ] || continue
    case "$mtype" in '#'*) continue ;; esac
    [ -n "${mpath:-}" ] || continue
    target="$OPENCODE_DIR/$mpath"
    case "$mtype" in
      link)
        if [ -L "$target" ]; then
          rm -f -- "$target"
          info "Removed symlink: $mpath"
          removed=$((removed + 1))
        elif [ ! -e "$target" ] && [ ! -L "$target" ]; then
          skipped=$((skipped + 1))
        else
          warn "Expected symlink but found different path, skipping: $mpath"
          skipped=$((skipped + 1))
        fi
        ;;
      file|config)
        if [ -f "$target" ] && [ ! -L "$target" ]; then
          rm -f -- "$target"
          info "Removed file: $mpath"
          removed=$((removed + 1))
        elif [ -L "$target" ]; then
          warn "Expected file but found symlink, skipping: $mpath"
          skipped=$((skipped + 1))
        elif [ ! -e "$target" ]; then
          skipped=$((skipped + 1))
        else
          warn "Expected file but found different path, skipping: $mpath"
          skipped=$((skipped + 1))
        fi
        ;;
      copydir)
        if [ -d "$target" ] && [ ! -L "$target" ]; then
          rm -rf -- "$target"
          info "Removed directory: $mpath"
          removed=$((removed + 1))
        elif [ -L "$target" ]; then
          warn "Expected directory but found symlink, skipping: $mpath"
          skipped=$((skipped + 1))
        elif [ ! -e "$target" ]; then
          skipped=$((skipped + 1))
        else
          warn "Expected directory but found different path, skipping: $mpath"
          skipped=$((skipped + 1))
        fi
        ;;
      mode|merge)
        # merge records an in-place edit; it does not transfer file ownership.
        ;;
      *)
        warn "Unknown manifest entry type '$mtype', skipping: $mpath"
        skipped=$((skipped + 1))
        ;;
    esac
  done <<ENTRIES
$(manifest_entries)
ENTRIES

  # Remove manifest itself.
  rm -f -- "$MANIFEST_PATH"
  info "Removed manifest: $MANIFEST_PATH"

  # Clean empty parent directories inside .opencode (best effort).
  for d in "$OPENCODE_DIR/agents" "$OPENCODE_DIR/commands" "$OPENCODE_DIR/skills" "$OPENCODE_DIR/bala-d-prata/instructions" "$OPENCODE_DIR/bala-d-prata" "$OPENCODE_DIR"; do
    if [ -d "$d" ]; then
      rmdir "$d" 2>/dev/null || true
    fi
  done

  info "Uninstall complete. Removed $removed item(s), skipped $skipped."
}
# --- early dispatch ---
if [ "$CLEAN" -eq 1 ]; then
  do_clean
  exit 0
fi

if [ "$UNINSTALL" -eq 1 ]; then
  do_uninstall
  exit 0
fi
# --- source resolution ---
TMP_CLONE=''
cleanup_tmp() {
  if [ -n "$TMP_CLONE" ] && [ -d "$TMP_CLONE" ]; then
    rm -rf -- "$TMP_CLONE"
    TMP_CLONE=''
  fi
}

resolve_source() {
  if [ "$PIPED" -eq 1 ]; then
    command -v git >/dev/null 2>&1 || die "git is required for piped install"
    TMP_CLONE=$(make_tmpdir) || die "could not create temporary directory"
    trap cleanup_tmp EXIT INT TERM

    info "Cloning Bala D. Prata ($REPO_REF)..."
    if GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "$REPO_REF" --single-branch "$REPO_URL" "$TMP_CLONE/repo" >/dev/null 2>&1; then
      :
    elif [ "$REPO_URL" = "$REPO_URL_DEFAULT" ] && GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "$REPO_REF" --single-branch "$REPO_URL_FALLBACK" "$TMP_CLONE/repo" >/dev/null 2>&1; then
      warn "GitHub clone failed; used GitLab mirror."
    else
      die "failed to clone repository (tried: $REPO_URL)"
    fi
    REPO_DIR="$TMP_CLONE/repo"
  else
    script_path=$0
    case "$script_path" in
      /*) ;;
      *) script_path="$PWD/$script_path" ;;
    esac
    script_dir=$(CDPATH= cd -- "$(dirname -- "$script_path")" && pwd)
    REPO_DIR=$(CDPATH= cd -- "$script_dir" && pwd)
  fi

  # Sanity checks
  [ -d "$REPO_DIR/agents" ] || die "source checkout missing agents/: $REPO_DIR"
  [ -d "$REPO_DIR/commands" ] || die "source checkout missing commands/: $REPO_DIR"
  [ -d "$REPO_DIR/skills" ] || die "source checkout missing skills/: $REPO_DIR"
  [ -d "$REPO_DIR/instructions" ] || die "source checkout missing instructions/: $REPO_DIR"
  [ -f "$REPO_DIR/config/opencode.jsonc" ] || die "source checkout missing config/opencode.jsonc: $REPO_DIR"
}

# --- enumeration ---
list_agent_files() {
  # Prints repo-relative paths like agents/ama/ama.md
  for d in "$REPO_DIR"/agents/*; do
    [ -d "$d" ] || continue
    for f in "$d"/*.md; do
      [ -f "$f" ] || continue
      printf '%s\n' "${f#"$REPO_DIR"/}"
    done
  done | sort
}

list_command_files() {
  for d in "$REPO_DIR"/commands/*; do
    [ -d "$d" ] || continue
    for f in "$d"/*.md; do
      [ -f "$f" ] || continue
      printf '%s\n' "${f#"$REPO_DIR"/}"
    done
  done | sort
}

list_skill_dirs() {
  # Prints repo-relative skill dirs that contain SKILL.md
  for d in "$REPO_DIR"/skills/*; do
    [ -d "$d" ] || continue
    if [ -f "$d/SKILL.md" ]; then
      printf '%s\n' "${d#"$REPO_DIR"/}"
    fi
  done | sort
}

list_instruction_files() {
  for d in "$REPO_DIR"/instructions/*; do
    [ -d "$d" ] || continue
    if [ -f "$d/AGENTS.md" ]; then
      printf '%s\n' "${d#"$REPO_DIR"/AGENTS.md}"
    fi
  done | sort
}
# --- planning ---
PLAN_FILE=''

plan_add() {
  printf '%s\t%s\t%s\n' "$1" "$2" "$3" >> "$PLAN_FILE"
}

build_plan() {
  PLAN_FILE="$TMP_WORK/plan.tsv"
  : > "$PLAN_FILE"

  # Agents
  list_agent_files | while IFS= read -r src; do
    [ -n "$src" ] || continue
    base=$(basename -- "$src")
    if [ "$MODE" = "link" ]; then
      plan_add "linkfile" "agents/$base" "$src"
    else
      plan_add "copyfile" "agents/$base" "$src"
    fi
  done

  # Commands
  list_command_files | while IFS= read -r src; do
    [ -n "$src" ] || continue
    base=$(basename -- "$src")
    if [ "$MODE" = "link" ]; then
      plan_add "linkfile" "commands/$base" "$src"
    else
      plan_add "copyfile" "commands/$base" "$src"
    fi
  done

  # Skills
  list_skill_dirs | while IFS= read -r src; do
    [ -n "$src" ] || continue
    name=$(basename -- "$src")
    if [ "$MODE" = "link" ]; then
      plan_add "linkdir" "skills/$name" "$src"
    else
      plan_add "copydir" "skills/$name" "$src"
    fi
  done

  # Instructions
  if [ "$NO_INSTRUCTIONS" -eq 0 ]; then
    if [ "$MODE" = "link" ]; then
      plan_add "linkdir" "bala-d-prata/instructions" "instructions"
    else
      plan_add "copydir" "bala-d-prata/instructions" "instructions"
    fi
    if global_config_merge_possible; then
      plan_add "configmerge" "$GLOBAL_CONFIG_TARGET_REL" "config/opencode.jsonc"
    elif global_config_unmanaged; then
      plan_add "configsnippet" "bala-d-prata/opencode.instructions.jsonc" "config/opencode.jsonc"
    else
      plan_add "configfile" "opencode.jsonc" "config/opencode.jsonc"
    fi
  fi
}
# --- preflight ---
preflight() {
  conflicts=''
  while IFS=$(printf '\t') read -r kind dest_rel src_rel || [ -n "${kind:-}" ]; do
    [ -n "$kind" ] || continue
    [ "$kind" = 'configmerge' ] && continue
    dest="$OPENCODE_DIR/$dest_rel"

    # Determine desired state for idempotency check
    want_link=''
    if [ "$kind" = "linkfile" ] || [ "$kind" = "linkdir" ]; then
      want_link=$(relative_source "$dest" "$REPO_DIR/$src_rel")
    fi

    if [ ! -e "$dest" ] && [ ! -L "$dest" ]; then
      continue
    fi

    # Idempotent symlink?
    if [ -n "$want_link" ] && is_same_symlink "$dest" "$want_link"; then
      continue
    fi

    # Manifest-owned?
    if manifest_has_path "$dest_rel"; then
      continue
    fi

    # Existing path not owned by us.
    conflicts="${conflicts}  $dest_rel
"
  done < "$PLAN_FILE"

  # Also detect stale manifest entries (owned but no longer planned) - not conflicts, just cleanup.
  STALE_FILE="$TMP_WORK/stale.tsv"
  : > "$STALE_FILE"
  if manifest_exists; then
    manifest_entries | while IFS=' ' read -r mtype mpath || [ -n "${mtype:-}" ]; do
      [ -n "${mtype:-}" ] || continue
      case "$mtype" in '#'|mode|merge) continue ;; esac
      [ -n "${mpath:-}" ] || continue
      # Is it in plan?
      found=0
      while IFS=$(printf '\t') read -r pk pd ps || [ -n "${pk:-}" ]; do
        [ "$pd" = "$mpath" ] && found=1 && break
      done < "$PLAN_FILE"
      if [ "$found" -eq 0 ]; then
        printf '%s\t%s\n' "$mtype" "$mpath" >> "$STALE_FILE"
      fi
    done
  fi

  if [ -n "$conflicts" ]; then
    if [ "$FORCE" -eq 1 ]; then
      warn "Existing paths will be backed up and replaced:"
      printf '%s' "$conflicts" >&2
    else
      printf 'Error: existing paths conflict with installation (use --force to back up and replace):\n%s' "$conflicts" >&2
      exit 1
    fi
  fi
}
# --- apply ---
apply_plan() {
  mkdir -p "$OPENCODE_DIR"
  manifest_begin

  # Remove stale managed entries first (old artifacts no longer in plan).
  if [ -f "$STALE_FILE" ]; then
    while IFS=$(printf '\t') read -r mtype mpath || [ -n "${mtype:-}" ]; do
      [ -n "${mtype:-}" ] || continue
      [ -n "${mpath:-}" ] || continue
      target="$OPENCODE_DIR/$mpath"
      case "$mtype" in
        link)
          if [ -L "$target" ]; then
            rm -f -- "$target"
            info "Removed stale managed symlink: $mpath"
          elif [ -e "$target" ]; then
            if [ "$FORCE" -eq 1 ]; then
              backup_path "$target"
            else
              warn "Stale manifest entry exists but is not a symlink, skipping: $mpath"
            fi
          fi
          ;;
        file|config)
          if [ -f "$target" ] && [ ! -L "$target" ]; then
            rm -f -- "$target"
            info "Removed stale managed file: $mpath"
          elif [ -e "$target" ] || [ -L "$target" ]; then
            if [ "$FORCE" -eq 1 ]; then
              backup_path "$target"
            else
              warn "Stale manifest entry exists but type mismatch, skipping: $mpath"
            fi
          fi
          ;;
        copydir)
          if [ -d "$target" ] && [ ! -L "$target" ]; then
            rm -rf -- "$target"
            info "Removed stale managed directory: $mpath"
          elif [ -e "$target" ] || [ -L "$target" ]; then
            if [ "$FORCE" -eq 1 ]; then
              backup_path "$target"
            else
              warn "Stale manifest entry exists but type mismatch, skipping: $mpath"
            fi
          fi
          ;;
      esac
    done < "$STALE_FILE"
  fi

  while IFS=$(printf '\t') read -r kind dest_rel src_rel || [ -n "${kind:-}" ]; do
    [ -n "$kind" ] || continue
    dest="$OPENCODE_DIR/$dest_rel"
    src="$REPO_DIR/$src_rel"

    case "$kind" in
      linkfile|linkdir)
        [ -e "$src" ] || die "source missing: $src_rel"
        want=$(relative_source "$dest" "$src")
        if is_same_symlink "$dest" "$want"; then
          manifest_add "link" "$dest_rel"
          info "OK (unchanged): $dest_rel"
          continue
        fi
        if [ -e "$dest" ] || [ -L "$dest" ]; then
          if manifest_has_path "$dest_rel" || [ "$FORCE" -eq 1 ]; then
            if [ "$FORCE" -eq 1 ] && ! manifest_has_path "$dest_rel"; then
              backup_path "$dest"
            else
              remove_path "$dest"
            fi
          else
            die "conflict (not managed): $dest_rel (use --force)"
          fi
        fi
        mkdir -p "$(dirname -- "$dest")"
        ln -s "$want" "$dest"
        manifest_add "link" "$dest_rel"
        info "Linked: $dest_rel -> $want"
        ;;

      copyfile)
        [ -f "$src" ] || die "source missing: $src_rel"
        if [ -e "$dest" ] || [ -L "$dest" ]; then
          if manifest_has_path "$dest_rel" || [ "$FORCE" -eq 1 ]; then
            if [ "$FORCE" -eq 1 ] && ! manifest_has_path "$dest_rel"; then
              backup_path "$dest"
            else
              remove_path "$dest"
            fi
          else
            die "conflict (not managed): $dest_rel (use --force)"
          fi
        fi
        mkdir -p "$(dirname -- "$dest")"
        cp -p -- "$src" "$dest"
        manifest_add "file" "$dest_rel"
        info "Copied: $dest_rel"
        ;;

      copydir)
        [ -d "$src" ] || die "source missing: $src_rel"
        if [ -e "$dest" ] || [ -L "$dest" ]; then
          if manifest_has_path "$dest_rel" || [ "$FORCE" -eq 1 ]; then
            if [ "$FORCE" -eq 1 ] && ! manifest_has_path "$dest_rel"; then
              backup_path "$dest"
            else
              remove_path "$dest"
            fi
          else
            die "conflict (not managed): $dest_rel (use --force)"
          fi
        fi
        mkdir -p "$(dirname -- "$dest")"
        cp -R -p -- "$src" "$dest"
        manifest_add "copydir" "$dest_rel"
        info "Copied dir: $dest_rel"
        ;;

      configfile)
        if [ -e "$dest" ] || [ -L "$dest" ]; then
          if manifest_has_path "$dest_rel" || [ "$FORCE" -eq 1 ]; then
            if [ "$FORCE" -eq 1 ] && ! manifest_has_path "$dest_rel"; then
              backup_path "$dest"
            else
              remove_path "$dest"
            fi
          else
            die "conflict (not managed): $dest_rel (use --force)"
          fi
        fi
        mkdir -p "$(dirname -- "$dest")"
        generate_config "$src" > "$dest"
        manifest_add "config" "$dest_rel"
        info "Generated: $dest_rel"
        ;;

      configmerge)
        merge_global_config "$src" "$dest"
        manifest_add "merge" "$dest_rel"
        ;;

      configsnippet)
        if [ -e "$dest" ] || [ -L "$dest" ]; then
          if manifest_has_path "$dest_rel" || [ "$FORCE" -eq 1 ]; then
            if [ "$FORCE" -eq 1 ] && ! manifest_has_path "$dest_rel"; then
              backup_path "$dest"
            else
              remove_path "$dest"
            fi
          else
            die "conflict (not managed): $dest_rel (use --force)"
          fi
        fi
        mkdir -p "$(dirname -- "$dest")"
        generate_config_snippet "$src" > "$dest"
        manifest_add "file" "$dest_rel"
        CONFIG_SNIPPET_CREATED=1
        info "Generated config snippet: $dest_rel"
        ;;

      *)
        die "unknown plan entry: $kind"
        ;;
    esac
  done < "$PLAN_FILE"

  manifest_commit
}
generate_config() {
  _gc_src=$1
  if [ "$SCOPE" = 'global' ]; then
    _gc_prefix="$OPENCODE_DIR/bala-d-prata/instructions/"
  else
    _gc_prefix=".opencode/bala-d-prata/instructions/"
  fi
  awk -v prefix="$_gc_prefix" '
    {
      needle = "\"instructions/"
      rest = $0
      output = ""
      while (1) {
        pos = index(rest, needle)
        if (pos == 0) break
        output = output substr(rest, 1, pos - 1) "\"" prefix
        rest = substr(rest, pos + length(needle))
      }
      print output rest
    }
  ' "$_gc_src"
}

generate_config_snippet() {
  _gcs_src=$1
  _gcs_target="$GLOBAL_CONFIG_PATH"
  if [ ! -e "$GLOBAL_CONFIG_PATH" ] && [ ! -L "$GLOBAL_CONFIG_PATH" ]; then
    if [ -e "$GLOBAL_LEGACY_CONFIG_PATH" ] || [ -L "$GLOBAL_LEGACY_CONFIG_PATH" ]; then
      _gcs_target="$GLOBAL_LEGACY_CONFIG_PATH"
    fi
  fi
  printf '# Merge these instructions entries into %s\n' "$_gcs_target"
  printf '{\n  "instructions": [\n'
  awk -v prefix="$OPENCODE_DIR/bala-d-prata/instructions/" '
    function json_escape(value) {
      gsub(/\\/, "\\\\", value)
      gsub(/"/, "\\\"", value)
      return value
    }
    {
      needle = "\"instructions/"
      rest = $0
      while (1) {
        pos = index(rest, needle)
        if (pos == 0) break
        rest = substr(rest, pos + length(needle))
        end = index(rest, "\"")
        if (end == 0) break
        item = substr(rest, 1, end - 1)
        if (count++) printf ",\n"
        printf "    \"%s\"", json_escape(prefix item)
        rest = substr(rest, end + 1)
      }
    }
    END { if (count) printf "\n" }
  ' "$_gcs_src"
  printf '  ]\n}\n'
}

generate_required_json() {
  _grj_src=$1
  awk -v prefix="$OPENCODE_DIR/bala-d-prata/instructions/" '
    function json_escape(value) {
      gsub(/\\/, "\\\\", value)
      gsub(/"/, "\\\"", value)
      return value
    }
    BEGIN { printf "[" }
    {
      needle = "\"instructions/"
      rest = $0
      while (1) {
        pos = index(rest, needle)
        if (pos == 0) break
        rest = substr(rest, pos + length(needle))
        end = index(rest, "\"")
        if (end == 0) break
        item = substr(rest, 1, end - 1)
        if (count++) printf ","
        printf "\"%s\"", json_escape(prefix item)
        rest = substr(rest, end + 1)
      }
    }
    END { printf "]" }
  ' "$_grj_src"
}

merge_global_config() {
  _mgc_src=$1
  _mgc_dest=$2
  _mgc_required="$TMP_WORK/global-instructions.json"
  _mgc_rel=${_mgc_dest#"$OPENCODE_DIR"/}

  generate_required_json "$_mgc_src" > "$_mgc_required" || die "failed to build required instruction list"
  missing=$("$JQ_BIN" -r --slurpfile required "$_mgc_required" '
    (.instructions // []) as $current
    | [$required[0][] | select(. as $entry | ($current | index($entry)) == null)]
    | length
  ' "$_mgc_dest" 2>/dev/null) || die "failed to inspect global config: $_mgc_rel"

  if [ "$missing" -eq 0 ]; then
    CONFIG_MERGE_STATUS='unchanged'
    CONFIG_MERGE_COUNT=0
    info "OK (instructions already present): $_mgc_rel"
    return 0
  fi

  copy_backup_path "$_mgc_dest"
  _mgc_tmp="$OPENCODE_DIR/.$_mgc_rel.merge.$$"
  cp -p -- "$_mgc_dest" "$_mgc_tmp" || die "failed to prepare config merge: $_mgc_rel"
  if ! "$JQ_BIN" --slurpfile required "$_mgc_required" '
    .instructions = (
      reduce $required[0][] as $entry
      ( (.instructions // []); if index($entry) == null then . + [$entry] else . end)
    )
  ' "$_mgc_dest" > "$_mgc_tmp"; then
    rm -f -- "$_mgc_tmp"
    die "failed to merge global config: $_mgc_rel"
  fi
  if ! mv -f -- "$_mgc_tmp" "$_mgc_dest"; then
    rm -f -- "$_mgc_tmp"
    die "failed to replace global config: $_mgc_rel"
  fi

  CONFIG_MERGE_STATUS='merged'
  CONFIG_MERGE_COUNT=$missing
  info "Merged $missing instruction entry/entries into $_mgc_rel"
  return 0
}

# --- Orca skills (opt-in) ---
# The Orca CLI is the supported installer for its own skills. Resolving it
# before any writes keeps a missing executable from leaving a partial install.
resolve_orca_cli() {
  if [ -n "${ORCA_CLI_COMMAND:-}" ]; then
    ORCA_BIN=$ORCA_CLI_COMMAND
  elif [ -n "${ORCA_DEV_REPO_ROOT:-}" ]; then
    ORCA_BIN='orca-dev'
  else
    case "$(uname -s 2>/dev/null)" in
      Linux) ORCA_BIN='orca-ide' ;;
      *) ORCA_BIN='orca' ;;
    esac
  fi

  if ! command -v "$ORCA_BIN" >/dev/null 2>&1; then
    die "Orca CLI executable not found: $ORCA_BIN (install Orca from https://orca.dev/download or set ORCA_CLI_COMMAND)"
  fi
}

install_orca_skills() {
  info "Installing Orca skills with $ORCA_BIN ($SCOPE scope)..."
  set -- skills install
  for _ios_skill in $ORCA_SKILLS; do
    set -- "$@" --skill "$_ios_skill"
  done
  if [ "$SCOPE" = 'project' ]; then
    set -- "$@" --local
  fi

  if ! "$ORCA_BIN" "$@"; then
    die "Orca skill installation failed; fix the error above and rerun with --with-orca"
  fi

  ORCA_SKILL_COUNT=0
  for _ios_skill in $ORCA_SKILLS; do
    ORCA_SKILL_COUNT=$((ORCA_SKILL_COUNT + 1))
  done
  info "Installed $ORCA_SKILL_COUNT Orca skills."
  info "Orca manages these skills; --uninstall does not remove them."
}

# --- main install flow ---
if [ "$WITH_ORCA" -eq 1 ]; then
  resolve_orca_cli
fi

resolve_source

if [ -n "$TMP_CLONE" ]; then
  # Piped mode: TMP_CLONE is already a temp root with trap.
  TMP_WORK="$TMP_CLONE/work"
  mkdir -p "$TMP_WORK"
else
  TMP_WORK=$(make_tmpdir) || die "could not create temporary directory"
  trap 'if [ -n "${TMP_WORK:-}" ] && [ -d "$TMP_WORK" ]; then rm -rf -- "$TMP_WORK"; fi' EXIT INT TERM
fi

detect_global_config_state
build_plan
preflight
apply_plan

if [ "$WITH_ORCA" -eq 1 ]; then
  install_orca_skills
fi

# Summary
agent_count=$(list_agent_files | wc -l | tr -d '[:space:]')
command_count=$(list_command_files | wc -l | tr -d '[:space:]')
skill_count=$(list_skill_dirs | wc -l | tr -d '[:space:]')
inst_count=0
if [ "$NO_INSTRUCTIONS" -eq 0 ]; then
  inst_count=$(list_instruction_files | wc -l | tr -d '[:space:]')
fi

info ""
info "Bala D. Prata installed to $OPENCODE_DIR ($MODE mode, $SCOPE scope)."
info "  agents:       $agent_count"
info "  commands:     $command_count"
info "  skills:       $skill_count"
info "  instructions: $inst_count"
if [ "$CONFIG_MERGE_STATUS" = 'merged' ]; then
  info "  config:       merged $CONFIG_MERGE_COUNT instruction entries into $GLOBAL_CONFIG_TARGET (backup retained)"
elif [ "$CONFIG_MERGE_STATUS" = 'unchanged' ]; then
  info "  config:       instruction entries already present in $GLOBAL_CONFIG_TARGET"
fi
if [ "$CONFIG_SNIPPET_CREATED" -eq 1 ]; then
  info "  config:       existing global config preserved; merge entries from $OPENCODE_DIR/bala-d-prata/opencode.instructions.jsonc"
fi
if [ "$WITH_ORCA" -eq 1 ]; then
  info "  orca:         $ORCA_SKILL_COUNT skills installed with $ORCA_BIN (Orca-managed)"
fi
if [ "$PIPED" -eq 1 ]; then
  info "  source:       temporary clone (removed)"
else
  info "  source:       $REPO_DIR"
fi
if [ -n "${BACKUP_SESSION:-}" ]; then
  info "  backups:      $BACKUP_SESSION"
fi

exit 0
