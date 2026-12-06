#!/bin/sh
# Create/list/remove isolated Git worktrees for parallel mutating agents.
# POSIX sh; local-only; no network; no pushes; no remote mutation.
# Usage: agent-workspace.sh <create|list|remove|help> ...

set -eu

usage() {
  cat <<'USAGE'
Usage: agent-workspace.sh <command> [args]

Commands:
  create <task-id> <slice>          Create a worktree from HEAD
  list                              List worktrees
  remove <task-id> <slice> [--force] Remove worktree and branch
  help                              Show this help

Environment:
  AGENT_WORKTREE_ROOT               Override worktree root directory

Safety:
  No network, no push, no remote mutation. remove refuses dirty or unmerged
  work unless --force is given explicitly.
USAGE
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

validate_id() {
  case "$1" in
    ''|*..*|*[!A-Za-z0-9._-]*) die "invalid identifier: $1 (use letters, digits, dot, underscore, hyphen)" ;;
  esac
}

require_git() {
  command -v git >/dev/null 2>&1 || die "git not found"
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not inside a Git work tree"
}

repo_root() {
  git rev-parse --show-toplevel
}

branch_name() {
  printf 'agent/%s/%s' "$1" "$2"
}

worktree_path() {
  task=$1
  slice=$2
  root=$(repo_root)
  name=$(basename "$root")
  default_root=$(dirname "$root")/.worktrees/$name
  printf '%s/%s-%s' "${AGENT_WORKTREE_ROOT:-$default_root}" "$task" "$slice"
}

cmd_create() {
  [ $# -eq 2 ] || { usage >&2; exit 2; }
  validate_id "$1"
  validate_id "$2"
  require_git

  root=$(repo_root)
  base_sha=$(git -C "$root" rev-parse HEAD)
  branch=$(branch_name "$1" "$2")
  path=$(worktree_path "$1" "$2")

  [ ! -e "$path" ] || die "worktree path already exists: $path"
  if git -C "$root" show-ref --verify --quiet "refs/heads/$branch"; then
    die "branch already exists: $branch"
  fi

  mkdir -p "$(dirname "$path")"
  git -C "$root" worktree add -b "$branch" "$path" "$base_sha"

  printf 'workspace: %s\n' "$path"
  printf 'branch: %s\n' "$branch"
  printf 'base: %s\n' "$base_sha"
  printf 'next: delegate with base/branch/workspace recorded in the contract\n'
}

cmd_list() {
  [ $# -eq 0 ] || { usage >&2; exit 2; }
  require_git
  git -C "$(repo_root)" worktree list
}

cmd_remove() {
  force=0
  if [ "${3:-}" = '--force' ]; then force=1; fi
  [ $# -eq 2 ] || [ $# -eq 3 ] || { usage >&2; exit 2; }
  validate_id "$1"
  validate_id "$2"
  require_git

  root=$(repo_root)
  branch=$(branch_name "$1" "$2")
  path=$(worktree_path "$1" "$2")

  [ -d "$path" ] || die "worktree not found: $path"
  root_real=$(cd "$root" && pwd -P)
  path_real=$(cd "$path" && pwd -P)
  [ "$path_real" != "$root_real" ] || die "refusing to remove the parent checkout"

  if [ -n "$(git -C "$path" status --porcelain 2>/dev/null)" ] && [ "$force" -eq 0 ]; then
    die "worktree has uncommitted changes; use --force only with approval"
  fi

  if git -C "$root" show-ref --verify --quiet "refs/heads/$branch"; then
    unmerged=$(git -C "$root" rev-list --count "HEAD..$branch" 2>/dev/null || printf '0')
    if [ "$unmerged" != "0" ] && [ "$force" -eq 0 ]; then
      die "branch has commits not in HEAD; integrate/abandon explicitly before removal"
    fi
  fi

  if [ "$force" -eq 1 ]; then
    git -C "$root" worktree remove --force "$path"
    if git -C "$root" show-ref --verify --quiet "refs/heads/$branch"; then
      git -C "$root" branch -D "$branch"
    fi
  else
    git -C "$root" worktree remove "$path"
    if git -C "$root" show-ref --verify --quiet "refs/heads/$branch"; then
      git -C "$root" branch -d "$branch" || printf 'warning: branch not deleted (not fully merged): %s\n' "$branch" >&2
    fi
  fi

  git -C "$root" worktree prune
  printf 'removed workspace: %s\n' "$path"
  printf 'current worktrees:\n'
  git -C "$root" worktree list
}

[ $# -ge 1 ] || { usage >&2; exit 2; }
command=$1
shift
case "$command" in
  create) cmd_create "$@" ;;
  list) cmd_list "$@" ;;
  remove) cmd_remove "$@" ;;
  help|--help|-h) usage ;;
  *) usage >&2; exit 2 ;;
esac
