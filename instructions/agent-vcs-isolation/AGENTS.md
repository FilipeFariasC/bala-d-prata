# Agent VCS isolation

VCS-specific isolation rules for multi-agent work. This complements
`instructions/agent-orchestration/AGENTS.md` (VCS-agnostic rules/guardrails).

When multiple agents work in parallel, each mutating agent MUST operate in an
isolated VCS workspace created from the same base revision. The parent workspace
is the integration surface.

## Isolation model

| VCS | Isolated workspace | Notes |
|---|---|---|
| Git | **worktree** (`git worktree add`) | Separate working directory + index; shared object store/refs. |
| Jujutsu (jj) | **workspace** (`jj workspace add`) | Separate working copy; shared repo state. |
| Other | equivalent VCS-native workspace | Use the VCS's supported isolation primitive; do not simulate by copying `.git`/repo metadata manually. |

Rules:

- **One isolated workspace per mutating subagent.** Never share a workspace.
- **One branch/change identity per workspace** when the VCS requires it.
- **Same base revision.** Record base SHA/change ID in the delegation contract.
- **Parent integrates.** Subagents produce local commits/changes; parent reviews
  and integrates sequentially.
- **Read-only agents may share a workspace** only if they make no writes. When in
  doubt, isolate.

## Git worktree isolation

Use Git worktrees for parallel mutating Git agents.

### Create

```sh
# Parent, once per slice
base_sha=$(git rev-parse HEAD)
git worktree add -b "agent/<task-id>/<slice>" \
  "../.worktrees/<repo>/<slice>" "$base_sha"
```

### Rules

- One worktree per mutating subagent; one branch per worktree.
- Do not check out the same branch in two worktrees.
- Record `base_sha` in contract and handoff.
- Subagents may commit locally in their assigned worktree only when contract allows.
- Subagents MUST NOT push, force-push, rebase shared branches, modify remotes,
  or rewrite shared history.
- Parent integrates sequentially (`cherry-pick`, `merge --ff-only`/merge, or a
  reviewed patch) after verification.
- Serialize Git mutations that touch shared refs/state (`commit`, `fetch`,
  `push`, `worktree add/remove/prune`, ref updates). Do not run them in parallel.
- Never run `git clean -fdx`, `git reset --hard`, or branch/worktree deletion in
  a shared/foreign workspace without explicit ownership and confirmation.
- Follow `skills/git/SKILL.md` for commit execution, lock handling, remotes, and
  GitLab Flow.

### Cleanup

```sh
git worktree remove "../.worktrees/<repo>/<slice>"
git branch -d "agent/<task-id>/<slice>"   # only after integrated/abandoned per contract
git worktree prune
git worktree list
git status --short
```

## Jujutsu workspace isolation

When using jj, prefer `jj workspace add` for each mutating subagent. Keep one
change/branch identity per workspace as required by the workflow. Do not use Git
worktree commands inside a jj-managed workflow unless the project explicitly
documents that hybrid mode.

## Worktree/workspace hygiene

Preferred location:

```text
../.worktrees/<repo>/<slice>                  # outside the checkout
/tmp/opencode/worktrees/<repo>/<slice>        # ephemeral, approved temp area
```

If workspaces must live inside the repository, use a dedicated ignored directory
such as `.worktrees/` and never commit it.

Naming:

```text
workspace: ../.worktrees/<repo>/<task-id>-<slice>
git branch: agent/<task-id>/<slice>
```

`.gitignore` standards:

- Ignore `.worktrees/`, `.opencode/tmp/`, agent scratch directories, local logs,
  coverage, build outputs, caches, and editor/OS state.
- Ignore `.env`, `.env.*`, and secret files, but keep `.env.example` and
  documented placeholders.
- Do not ignore source, tests, migrations, lockfiles, documentation, or
  reproducible build configuration.
- Keep ignore rules scoped; do not hide a source tree to avoid reviewing generated files.
- If a new tool creates local state, add a narrow ignore rule and document it.

Hygiene rules:

- Each workspace gets its own dependency install; do not share `node_modules`,
  virtualenvs, or build caches unless the tool explicitly supports safe sharing.
- Never commit workspace metadata, `.git` worktree files, agent logs, or temp fixtures.
- Remove workspaces when the slice is integrated or abandoned.
- Verify no stale workspaces/branches/processes remain.
- Do not leave background servers, watchers, containers, or databases running
  after handoff.

## Handoff fields (VCS)

Include in every mutating handoff:

- Base revision (SHA/change ID)
- Workspace path
- Branch/change identifier
- Head revision / diff reference
- Integration command/path used or recommended
- Cleanup performed (`worktree removed/pruned`, branch deleted/kept)

## Anti-patterns

- Two mutating agents in one checkout/workspace.
- Manual copy of repository metadata to "fake" isolation.
- Reusing a stale worktree for a different task without reset/review.
- Leaving orphan worktrees/branches/processes after merge.
- Parallel Git mutations on shared refs.
- Using Git worktree instructions as if they were jj workspace commands.
