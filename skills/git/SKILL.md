---
name: git
description: "Git workflow for repositories using GitLab Flow, dual GitLab/GitHub remotes, commit conventions, and safe pull/push. Use when initializing Git projects, configuring remotes, branching, committing, pulling, pushing, or resolving Git workflow questions."
---

# VCS: Git (GitLab Flow)

Apply this skill to Git repositories when no stricter repository-specific
standard overrides it. It extends project discipline with Git/GitLab
conventions. The project selects tools; use the scripts below as the default
POSIX shell implementation when appropriate.

## Scripts

Scripts live in `scripts/` next to this file. Run them from the repository root
or pass an explicit directory.

- `scripts/git-init-project.sh <directory> <gitlab-url> <github-url> [default-branch]`
  - Creates/initializes a Git project on `main` and configures remotes.
- `scripts/git-setup-remotes.sh <gitlab-url> <github-url> [directory]`
  - Configures `gitlab`, `github`, and dual-push `origin` in an existing repo.

Before configuring remotes, confirm URLs with the user. Do not assume or create
remotes silently.

## Remotes

- Configure at least two remotes: `gitlab` (primary source of truth) and
  `github` (mirror).
- Configure `origin` with push URLs for both GitLab and GitHub, so
  `git push origin` updates both destinations.
- Push every change to both destinations; do not leave either behind.
- Do not force-push shared branches without explicit approval.

## Commit execution

- Run one mutating Git command at a time. Never issue parallel commits or
  parallel `git add`/`git commit` sequences.
- Never start the next commit until the previous commit command exits
  successfully. Wait for the result, then verify with `git status --short`
  and/or `git log -1 --oneline`.
- Serialize index/worktree-mutating commands: `add`, `commit`, `reset`,
  `restore`, `checkout`, `switch`, `merge`, `rebase`, `cherry-pick`, `stash`,
  `rm`, `mv`, `apply`, `am`, `worktree add`, `worktree remove`, `worktree prune`,
  `fetch`, `push`. Read-only commands (`status`, `log`, `diff`, `show`,
  `rev-parse`, `ls-files`, `blame`, `grep`, `worktree list`) may run in parallel.
- Never place two commits in the same parallel tool-call batch.
- If Git reports `.git/index.lock`, do not delete it blindly. Check for a
  running Git process, wait for it to finish, and retry once. If the lock
  remains and no Git process holds it, report the stale lock and ask before
  removing it.
- Keep one logical change per commit. When multiple commits are needed, create
  them sequentially in the intended order.

## Pull order

- Do not pull on every change: pull only when the user asks or when a push is
  rejected because the remote has diverged.
- When triggered, and only if both remotes are configured: pull `gitlab` first,
  resolve conflicts and verify; then pull `github` (even if only one rejected),
  resolve conflicts and verify again.
- Treat GitLab as priority when remotes disagree.
- After resolving, push the result to both destinations.

## Commit messages

- Format: `${type}: ${description}`.
- Types: `feature`, `fix`, `docs`, `testing`, `perf`, `cicd`.
- Keep the `${type}: ${description}` subject within 50 characters.
- Put details in additional `-m` arguments, not the subject.

## Parallel agent isolation (Git worktrees)

Use this when `instructions/agent-orchestration/AGENTS.md` and the
`agent-vcs-isolation` skill require isolated mutating work. Detailed setup
logic, standards, patterns, and good practices live in that skill; this
section stays as the Git-specific command reference.

- The parent checkout is the integration worktree. Each mutating subagent gets
  its own worktree and branch from the same base SHA.
- Create: `base_sha=$(git rev-parse HEAD)` then
  `git worktree add -b "agent/<task-id>/<slice>" ../.worktrees/<repo>/<slice> "$base_sha"`.
- Do not share a worktree or check out the same branch in two worktrees.
- Subagents commit only in their assigned worktree when the contract allows;
  they do not push, force-push, rebase shared branches, or modify remotes.
- Parent integrates sequentially after review (`cherry-pick`/merge/reviewed patch),
  then reruns verification.
- Cleanup after integration/abandonment:
  `git worktree remove <path>`, `git branch -d <branch>` (if safe), `git worktree prune`,
  verify with `git worktree list` and `git status --short`.
- Never use `git clean -fdx` or `git reset --hard` in a foreign/shared worktree.
- Jujutsu equivalent is a workspace (`jj workspace add`), not a Git worktree.

## GitLab Flow (environment branches)

- `main` is the integration branch; no `develop` branch.
- Branch prefixes: `feature/`, `fix/`, `docs/`, `testing/`, `perf/`, `cicd/`,
  `release/`, `hotfix/`. Name as `<prefix>/<short-description>`; delete after merge.
- Create work branches from `main`; merge back to `main` via merge request with
  review and passing CI.
- `release/<version>`: from `main` for stabilization; only release fixes; merge
  back to `main`; do not promote environment branches from a release branch.
- Environment branches: `pre-production`, `production`.
- Promote upstream-first: `main` -> `pre-production` -> `production`. Do not skip
  an environment unless an emergency hotfix explicitly requires it.
- Hotfix: branch `hotfix/<description>` from affected environment, merge into it,
  then merge back upstream (`production` -> `pre-production` -> `main`) so `main`
  stays source of truth.
- Do not commit directly to `main` or environment branches; integrate through the
  matching branch type.
- Resolve conflicts locally, verify after each merge, and push to both remotes.
