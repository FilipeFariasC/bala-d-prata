# Good practices

Hygiene, safety, and review patterns for VCS workspace isolation.

## Workspace hygiene

- Use a unique `<task-id>-<slice>` name; never reuse a stale workspace without
  review and re-baselining.
- Keep workspaces outside the checkout (`../.worktrees/<repo>/...`) or in an
  ignored `.worktrees/` directory.
- Each workspace gets its own dependency install; do not share `node_modules`,
  virtualenvs, or build caches unless the tool explicitly supports safe sharing.
- Never commit workspace metadata, `.git` worktree files, agent logs, temporary
  fixtures, coverage, or build outputs.
- Bound disk and process usage; stop idle agents and remove stale workspaces.
- Do not leave background servers, watchers, containers, or databases running
  after handoff.

## Cleanup steps

```sh
git worktree remove <path>          # after integration/abandonment
git branch -d <branch>              # safe delete only
git worktree prune
git worktree list
git status --short
```

- Use `--force` only with explicit approval; it can discard dirty/unmerged work.
- Verify no orphan workspaces/branches/processes remain.
- Record cleanup in the handoff report.

## Safety rules

- Never push, force-push, rebase shared branches, modify remotes, or rewrite
  published history from a subagent workspace.
- Never run `git clean -fdx` or `git reset --hard` in a foreign/shared workspace
  without explicit ownership.
- No secrets, tokens, credentials, private keys, session data, or `.env` files
  in workspaces or commits.
- Do not weaken or skip tests, suppress failures, or hide unverified behavior.
- Do not change public contracts, schemas, migrations, CI/CD, infrastructure,
  shared config, or lockfiles without explicit parent approval.

## Anti-patterns

| Anti-pattern | Consequence | Correct approach |
|---|---|---|
| Two mutating agents in one workspace | Race conditions, lost edits | One workspace per mutating subagent |
| Manual copy of `.git` | Corrupt metadata, shared state confusion | VCS-native worktree/workspace |
| Reusing a stale workspace | Hidden changes, wrong base | Re-baseline with approval |
| Orphan worktrees/branches | Disk waste, accidental reuse | Cleanup as part of done |
| Parallel Git mutations on shared refs | Lock contention, race conditions | Serialize VCS mutations |
| Subagent push/force-push | Unreviewed shared history | Local commits only; parent integrates |
| Shared dependency caches | Cache corruption, flaky tests | Per-workspace installs |
| Git worktree commands in jj | Mixed metadata, unsupported state | Use `jj workspace` |
| Dirty-force cleanup without approval | Data loss | Ask; record decision |
| No cleanup evidence | Hidden leftovers | Handoff cleanup fields |

## Review checklist

- [ ] Base revision recorded and shared by all slices.
- [ ] Workspace path and branch/change ID unique.
- [ ] One mutating agent per workspace.
- [ ] Owned/forbidden paths explicit and respected.
- [ ] No shared-ref mutation done in parallel.
- [ ] Handoff includes diff, commands/results, evidence, risks, cleanup.
- [ ] Parent reviewed evidence and diff before integration.
- [ ] Integration sequential; conflicts resolved in parent.
- [ ] Full relevant suite and smoke test pass after integration.
- [ ] No secrets, generated artifacts, or unrelated changes.
- [ ] Workspaces/branches/processes/temp files cleaned up.
- [ ] Documentation and follow-ups recorded.

## Resource limits

- Bound fan-out by review/integration capacity.
- Use leases/locks for shared external resources; document owner and expiry.
- Stop idle subagents and remove stale workspaces promptly.
