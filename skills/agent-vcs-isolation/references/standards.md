# Standards

Naming, locations, and identity rules that make parallel isolation safe and
predictable. Apply before fan-out.

## Workspace identity

- **One isolated workspace per mutating subagent.** Read-only agents may share
  a workspace only if they make no writes.
- **One branch/change per workspace.** Do not reuse a branch across workspaces.
- **Same base revision for all slices.** Capture once in the parent integration
  workspace and record it in every delegation contract.
- **Unique slice ID.** `<task-id>-<slice>` must be unique within the operation.

## Naming

```text
git branch: agent/<task-id>/<slice>
git worktree: ../.worktrees/<repo>/<task-id>-<slice>
jj workspace: <task-id>-<slice>   # or project convention
```

Allowed characters for `<task-id>` and `<slice>`: `A-Z a-z 0-9 . _ -`.
Reject `/`, `..`, and whitespace to avoid path/branch ambiguity.

## Locations

Preferred:

```text
../.worktrees/<repo>/<slice>                  # outside the checkout
/tmp/opencode/worktrees/<repo>/<slice>        # ephemeral, approved temp area
```

If workspaces must live inside the repository, use a dedicated ignored
directory such as `.worktrees/` and never commit it. The parent checkout is
never a mutating subagent's workspace.

## `.gitignore` standards

- Ignore `.worktrees/`, `.opencode/tmp/`, agent scratch directories, local logs,
  coverage, build outputs, caches, and editor/OS state.
- Ignore `.env`, `.env.*`, and secret files; keep `.env.example` and documented
  placeholders.
- Do not ignore source, tests, migrations, lockfiles, documentation, or
  reproducible build configuration.
- Keep ignore rules scoped; do not hide a whole source tree to avoid reviewing
  generated files.
- If a new tool creates local state, add a narrow ignore rule and document it.

## Ownership and boundaries

- Each delegation contract lists **owned paths** and **forbidden paths**.
- Subagents MUST NOT edit the parent workspace, another workspace, or files
  owned by another active agent.
- Shared files are integration-owned or serialized: lockfiles, schemas,
  generated code, public API indexes, CI config, release metadata.
- No secrets, credentials, private keys, session data, or `.env` files in
  workspaces or commits.

## Handoff identity fields

Every mutating handoff MUST include:

```text
Base revision (SHA/change ID):
Workspace path:
Branch/change identifier:
Head revision / diff reference:
Integration command/path used or recommended:
Cleanup performed (worktree removed/pruned, branch deleted/kept):
```

## Commit policy

- Local commits only in the assigned workspace when the contract allows.
- No push, force-push, rebase of shared branches, remote mutation, or published
  history rewrite.
- Parent integrates sequentially after review and verification.

## Acceptance identity check

- [ ] Workspace path and branch/change ID are unique.
- [ ] Base revision matches the delegation contract.
- [ ] All changed paths are owned by the slice.
- [ ] No secrets/generated artifacts present.
- [ ] Cleanup status is recorded.
