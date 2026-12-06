# Setup core logic

Executable mechanics for VCS workspace isolation. Keep this as the single
source of truth for isolation commands; `git` skill links here instead of
duplicating them.

## Detect the VCS

```sh
# Git (repo root and base)
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo git
repo_root=$(git rev-parse --show-toplevel)
base_sha=$(git -C "$repo_root" rev-parse HEAD)

# Jujutsu
command -v jj >/dev/null 2>&1 && echo jj
```

If neither is available, stop and ask. Do not create a "workspace" by copying
`.git` or repository metadata manually.

## Git worktree

### Create

```sh
base_sha=$(git rev-parse HEAD)
repo_root=$(git rev-parse --show-toplevel)
repo_name=$(basename "$repo_root")
branch="agent/<task-id>/<slice>"
workspace_root="../.worktrees/$repo_name"
path="$workspace_root/<task-id>-<slice>"

git worktree add -b "$branch" "$path" "$base_sha"
```

Rules:

- One worktree per mutating subagent; one branch per worktree.
- Never check out the same branch in two worktrees.
- Record `base_sha`, `branch`, and `path` in the contract and handoff.
- Prefer a workspace root outside the checkout; use `--help` on the helper
  script for the supported layout.
- If Git reports `.git/index.lock`, check for a running Git process, wait, and
  retry once. Do not delete the lock blindly.

### Work inside

- Subagent commits only in the assigned worktree when the contract allows.
- No push, force-push, rebase of shared branches, remote mutation, or history
  rewrite.
- Run checks/tests in the worktree; report exact commands and results.
- Do not run `git clean -fdx` or `git reset --hard` in a foreign workspace.

### Integrate

Parent integrates sequentially after verification:

```sh
git -C <workspace> log --oneline "$base_sha"..HEAD   # review commits
git cherry-pick <sha>                                # or reviewed patch/merge
git status --short
git log -1 --oneline
```

Rerun the full relevant suite plus a smoke test after integration. Resolve
conflicts in the parent workspace only.

### Remove / clean up

```sh
git worktree remove <path>
git branch -d <branch>        # only if integrated/abandoned and safe
git worktree prune
git worktree list
git status --short
```

Use `--force` only with explicit approval; it can discard dirty/unmerged work.
With `--force`, use `git worktree remove --force` and `git branch -D`.

## Jujutsu workspace

Use the VCS's native workspace primitive:

```sh
jj workspace add <path>          # from the parent workspace
jj workspace list
jj workspace forget <name>       # when safe/approved
```

Keep one change/branch identity per workspace as required by the project. Do
not mix Git worktree commands into a jj-managed workflow unless the project
explicitly documents hybrid mode.

## Helper script

`scripts/agent-workspace.sh` wraps the Git mechanics with safe defaults:

```sh
skills/agent-vcs-isolation/scripts/agent-workspace.sh create <task-id> <slice>
skills/agent-vcs-isolation/scripts/agent-workspace.sh list
skills/agent-vcs-isolation/scripts/agent-workspace.sh remove <task-id> <slice> [--force]
skills/agent-vcs-isolation/scripts/agent-workspace.sh --help
```

- `create` captures base SHA, creates branch `agent/<task-id>/<slice>` and a
  worktree under `../.worktrees/<repo>/<task-id>-<slice>` (override with
  `AGENT_WORKTREE_ROOT`).
- `remove` refuses if the worktree is dirty or has commits not in the current
  `HEAD` unless `--force` is given. It never removes the parent checkout.
- No network, no remote, no push.

The script is a convenience; the commands above remain authoritative.

## Failure handling

- Stop on VCS errors, ambiguous repo state, or dirty workspace surprises.
- Report the exact command, exit code, and evidence; do not mask failures.
- After two failed attempts with the same approach, change approach or ask.
