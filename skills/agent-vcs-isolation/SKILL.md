---
name: agent-vcs-isolation
description: "VCS workspace isolation for parallel mutating agents: one isolated workspace per subagent (Git worktree, jj workspace), shared base revision, tracked vs non-tracked content staging (sibling .tmp files with a merge manifest for output that is never committed), setup/cleanup logic, naming and .gitignore standards, integration patterns, and hygiene/anti-pattern guidance. Trigger when running parallel subagents that mutate a repository, staging content changes across agents, creating or removing Git worktrees or jj workspaces, or defining multi-agent isolation conventions."
---

# Agent VCS Isolation

Senior guidance for isolating parallel mutating agents at the VCS boundary.
This skill is the VCS-specific companion to the `agent-orchestration`
instruction; it complements `skills/git/SKILL.md` (Git workflow) and repository
rules. Apply `core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

Git worktree is the primary reference implementation; Jujutsu (`jj workspace`)
is the portable equivalent. Other VCSs should use their native workspace
primitive. Do not simulate isolation by copying repository metadata.

## Operating contract

1. **One isolated workspace per mutating subagent.** Never share a workspace
   between two writers.
2. **Same base revision.** Record the base SHA/change ID in the delegation
   contract and handoff.
3. **VCS-native isolation only.** Use `git worktree`, `jj workspace`, or the
   VCS's supported equivalent — not manual copies of `.git`.
4. **Parent workspace is the integration surface.** Subagents produce local
   commits/changes; the parent reviews and integrates sequentially.
5. **Local commits only.** No push, force-push, shared-branch rebase, remote
   mutation, or published-history rewrite by subagents.
6. **Serialize shared-state mutations.** Worktree add/remove/prune, branch
   updates, fetch, and push touch shared refs: run them one at a time.
7. **No destructive cleanup in foreign workspaces.** Never `git clean -fdx`
   or `git reset --hard` in another agent's workspace without ownership.
8. **Secrets and production stay protected.** No credential reads, no
   production mutations, no secrets in workspaces or commits.
9. **Cleanup is part of done.** Remove workspaces, branches, temp files, and
   background processes after integration or abandonment.
10. **Document the isolation contract.** Record base, workspace path, branch,
    integration method, and cleanup evidence.
11. **Stage by change intent.** Tracked content (anything that will be
    committed, including new source files) goes through an isolated workspace;
    output that will never be committed uses sibling `.tmp` files registered in
    a merge manifest. Details:
    `references/multi-agent-workspace-content.md`.

## Workflow

1. **Detect the VCS.** Identify Git / jj / other and the repo root.
2. **Establish the base.** Capture `HEAD` (or jj change ID) in the parent
   integration workspace.
3. **Choose the slice workspace.** Derive a unique task/slice identifier.
4. **Isolate.** Create the worktree/workspace from the recorded base.
5. **Delegate.** Hand the workspace path, branch/change ID, owned paths,
   forbidden actions, and handoff fields to the subagent.
6. **Verify.** Review diff/evidence; ensure no out-of-scope or secret content.
7. **Integrate sequentially.** Cherry-pick/merge/reviewed patch into the
   parent; rerun tests and smoke checks.
8. **Clean up.** Remove the workspace/branch and verify no leftovers.
9. **Document.** Record decisions, evidence, residual risks, and follow-ups.

## Setup core logic

The executable mechanics of isolation (VCS detection, base capture, Git
worktree / jj workspace creation and removal, integration commands, and the
`scripts/agent-workspace.sh` helper) are defined in
`references/setup-core-logic.md`. Read it before creating or removing a
workspace.

Quick reference (Git):

```sh
base_sha=$(git rev-parse HEAD)
git worktree add -b "agent/<task-id>/<slice>" \
  "../.worktrees/<repo>/<slice>" "$base_sha"
# ... review and integrate ...
git worktree remove "../.worktrees/<repo>/<slice>"
git branch -d "agent/<task-id>/<slice>"
git worktree prune
```

Never push, force-push, or rebase shared branches from a subagent workspace.

## Standards

Naming, locations, `.gitignore` rules, ownership, base identity, branch identity,
and handoff fields are defined in `references/standards.md`. Apply them before
fan-out so slice ownership is unambiguous.

## Patterns

The isolation model (Git worktree vs jj workspace), parent-integrates flow,
read-only sharing, delegation contract, sequential integration, and shared-ref
serialization are defined in `references/patterns.md`.

## Good practices

Hygiene, cleanup steps, dependency isolation, anti-patterns, and the review
checklist are defined in `references/good-practices.md`.

## References

| File | Purpose |
|---|---|
| `references/setup-core-logic.md` | Commands/mechanics for Git worktree and jj workspace setup, integration, cleanup, and the helper script. |
| `references/standards.md` | Naming, workspace locations, `.gitignore`, ownership, base/branch identity, handoff fields. |
| `references/multi-agent-workspace-content.md` | Tracked vs non-tracked content staging: worktrees for committed work, sibling `.tmp` files with a merge manifest for output never committed. |
| `references/patterns.md` | Isolation model, parent-integrates, read-only sharing, delegation, sequential integration. |
| `references/good-practices.md` | Hygiene, cleanup, dependency isolation, anti-patterns, review checklist. |
| `scripts/agent-workspace.sh` | POSIX helper: `create`, `list`, `remove` for Git worktree isolation. |

## Relationship to other rules

- `agent-orchestration` instruction: VCS-agnostic rules, contracts, fan-out,
  handoff, and verification.
- `git` skill: Git remotes, commit execution, serialization, GitLab Flow;
  delegates detailed parallel-isolation mechanics to this skill.
- `project-discipline` / `quality-assurance`: scope, change control, evidence,
  and review obligations.
