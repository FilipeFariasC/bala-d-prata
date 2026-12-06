# Patterns

Isolation patterns for parallel agents. These are implementation patterns for
`agent-orchestration` contracts, not orchestration rules themselves.

## Isolation model

| VCS | Isolated workspace | Notes |
|---|---|---|
| Git | worktree (`git worktree add`) | Separate working dir + index; shared object store/refs. |
| Jujutsu (jj) | workspace (`jj workspace add`) | Separate working copy; shared repo state. |
| Other | VCS-native workspace equivalent | Use supported primitive; never copy metadata manually. |

Choose the VCS-native primitive. Keep one mutating agent per workspace and one
workspace per mutating agent.

## Parent-integrates

```text
Parent workspace (integration surface)
  |  base revision recorded
  +--> workspace A (slice A) -- local commits --+
  +--> workspace B (slice B) -- local commits --+
                                               |
Parent reviews evidence, integrates sequentially, reruns tests
```

Subagents never push or rebase shared branches. They produce a reviewable diff
or local commits; the parent owns integration, conflict resolution, and shared
ref updates.

## Read-only fan-out

Read-only agents may share a checkout **only if they make no writes**. If a
read-only agent later needs to mutate, create an isolated workspace first. When
in doubt, isolate.

## Delegation handoff shape

Include workspace identity in the standard delegation contract:

```text
Task ID:
Objective / Non-goals / Acceptance criteria:
Base revision:
Workspace path:
Branch/change identifier:
Owned paths / Forbidden paths:
Validation contract:
Commit policy: local | none | parent
Handoff report: status, summary, files, commands/results, evidence, risks,
                workspace identity, cleanup
Stop conditions:
```

## Sequential integration

1. Verify handoff (diff, scope, evidence, contract compliance).
2. Apply one slice: `cherry-pick`, merge, or reviewed patch.
3. Resolve conflicts in the parent workspace only.
4. Rerun full relevant suite and smoke test.
5. Record integration result and residual risks.
6. Clean up the workspace/branch.

Never merge a partial slice to "keep moving".

## Shared-ref serialization

Even with separate indexes, worktrees share refs and object storage. Serialize:

- `git worktree add/remove/prune`
- `git branch -d/-D`
- `git commit` (per workspace, but avoid parallel tool-call batches)
- `git fetch` / `git push`
- `git merge` / `rebase` / `cherry-pick`

Read-only commands (`status`, `log`, `diff`, `show`, `rev-parse`,
`worktree list`) may run in parallel.

## Stale base handling

- Prefer the original recorded base. If a slice must rebase, the parent
  approves and records the new base.
- Re-run contract tests after rebase.
- Do not silently rebase a slice onto an integration branch that has diverged.

## Conflict resolution

- Subagent reports conflict; parent resolves in integration workspace.
- Do not force-push or rewrite shared history to make a conflict disappear.
- Record conflict cause and resolution in docs/follow-ups.

## JJ equivalence

- Use `jj workspace add` instead of Git worktree commands in a jj workflow.
- Keep one change identity per workspace.
- Parent integrates via jj's native rebase/merge workflow, sequentially.
- Do not mix Git worktree mechanics unless the project explicitly documents
  hybrid mode.
