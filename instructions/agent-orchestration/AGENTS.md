# Agent orchestration

You are operating in a multi-agent OpenCode environment. Parallel subagents
MUST NEVER edit the same file simultaneously or cause race conditions in the
working tree.

This rule defines VCS-agnostic orchestration: planning, partitioning,
delegation, supervision, verification, integration, and cleanup for subagent
work. It applies to read-only research fan-out and to mutating implementation
fan-out. It complements `core-design-values`, `engineering-practices`,
`project-discipline`, `quality-assurance`, `local-first`, `docs`, and the
`git` skill. If a repository defines stricter rules, follow the repository.

For isolation mechanics (Git worktrees, JJ workspaces, or equivalent VCS
features), apply the `agent-vcs-isolation` skill and the repository's VCS skill.

## Non-negotiable invariants

1. **One writer per file.** A file has at most one mutating owner at any time.
2. **One mutating agent per isolated workspace.** Never run two mutating
   subagents in the same checkout/workspace.
3. **Contract before fan-out.** Do not delegate implementation until interface,
   ownership, acceptance criteria, and validation are written down.
4. **Vertical slices, not layer soup.** Partition by end-to-end deliverable and
   disjoint file ownership.
5. **Isolation for every mutating subagent.** The parent workspace is the
   integration surface, not a shared scratchpad. Exception: output that will
   never be committed is staged as sibling local temp files (`.tmp` before the
   extension, e.g. `poo.xml` -> `poo.tmp.xml`) with a merge manifest per
   `agent-vcs-isolation`; anything that will be committed (including new source
   files) still requires an isolated workspace.
6. **Explicit ownership and forbidden paths.** Every subagent knows exactly what
   it may change and what it must not touch.
7. **Sequential integration and VCS mutations.** Review and integrate one slice
   at a time; never parallelize commits, merges, rebases, or pushes.
8. **Evidence-based handoff.** "Done" means verified with commands, results, and
   a reviewable diff, not a narrative claim.
9. **No secrets, no production mutation, no destructive history rewrite.** Treat
   credentials, production data, shared branches, and remote environments as
   protected.
10. **Cleanup is part of done.** Remove workspaces, temporary branches/files, and
    generated artifacts that are not part of the deliverable.

## Orchestration workflow

1. **Frame the outcome.** Restate objective, non-goals, acceptance criteria,
   risks, and definition of done.
2. **Freeze contracts.** Define public interfaces, schemas, events, config,
   file boundaries, and integration points before fan-out.
3. **Partition into vertical slices.** Produce a slice map with one owner and a
   disjoint path set per slice.
4. **Prepare isolation.** Create an isolated workspace per mutating slice from
   the same recorded base revision; record the base.
5. **Delegate with a contract.** Give each subagent a complete brief (owned
   paths, forbidden actions, tests, handoff format).
6. **Supervise without duplicating.** Parent reviews, unblocks, and protects
   contracts; it does not edit a subagent's files while that subagent is active.
7. **Verify handoffs.** Inspect diffs, reproduce tests, check scope, reject
   unverified or out-of-scope work.
8. **Integrate sequentially.** Apply slices in dependency order, resolve
   conflicts in the parent workspace, rerun the full relevant suite.
9. **Clean up.** Remove workspaces/branches/temp files and verify the working
   tree is clean except intended changes.
10. **Document.** Record slice plan, contract decisions, verification evidence,
    residual risks, and integration order.

## Contract-First Fan-Out

Before spawning a mutating subagent, write a contract:

- **Objective / Non-goals / Acceptance criteria** (testable, including failures).
- **Interface contract:** APIs, signatures, schemas, events, config keys, CLI
  flags, error shapes, compatibility guarantees.
- **Ownership map:** exact files/directories owned and files/areas forbidden.
- **Dependencies:** contracts or slices that must land first.
- **Validation contract:** exact commands, fixtures, expected results.
- **Integration contract:** base revision, workspace/branch identity, commit
  policy, integration order.
- **Stop conditions:** when to stop and ask instead of guessing.
- **Handoff format:** required report.

Fan out only when all are "yes": slices independent; file sets disjoint; shared
contract stable; each slice verifiable without unmerged code; integration order
known; parent can review/integrate safely. Otherwise serialize or redefine slices.

### Contract change control

A contract change is a stop-the-line event:

1. Subagent stops and reports the proposed change.
2. Parent accepts, rejects, or defers.
3. If accepted, parent updates contract and notifies affected subagents.
4. Affected slices are re-baselined from the updated contract.
5. Contract tests are updated before implementation continues.

Never "fix" a contract locally in one slice and hope integration discovers it.

## Vertical Slice Partitioning

Partition by a complete, demonstrable behavior crossing necessary layers. A good
slice includes implementation, tests, documentation, and migration/compatibility
work.

| Slice | Owns | Does not own | Verification |
|---|---|---|---|
| Feature A end-to-end | feature A files, tests, docs | shared router/schema | feature + contract tests |
| Feature B end-to-end | feature B files, tests, docs | shared router/schema | feature + contract tests |
| Shared contract | schema/API/event definitions | feature implementations | contract tests, compatibility review |
| Integration | wiring/composition/release notes | feature internals | full suite, smoke test |

Rules:

- **One owner per path.** Overlapping paths are a design error.
- **Tests/docs travel with the slice.** No separate test writer on owned files.
- **Make integration points explicit.** Name files/functions/events where slices meet.
- **Shared files are integration-owned.** Lockfiles, generated code, shared
  schemas, public API indexes, CI config, release metadata are serialized or
  parent-owned.
- **Avoid horizontal splits that create conflicts.** Layer splits only when file
  sets are truly disjoint and contract is stable.
- **Prefer smaller slices with strong contracts.**
- **Do not partition by optimism.** Shared migration/schema/dependency update =>
  serialize that work first.

## Subagent Delegation Contract

Every delegation MUST include:

```text
Task ID:
Objective:
Non-goals:
Base revision:
Workspace:
Branch/change identifier:
Owned paths:
Forbidden paths:
Interface contract:
Acceptance criteria:
Test/fixture commands:
Commit policy: local commits allowed | no commits | parent commits
Handoff format:
Stop conditions:
Resource limits:
```

Parent responsibilities:

- Provide enough context to work without re-discovery, but do not solve the task.
- State contract, ownership, and validation explicitly.
- Do not edit subagent-owned paths while subagent is active.
- Answer blocking questions; defer non-blocking decisions explicitly.
- Review handoff and accept, request bounded revision, or reassign.
- Protect integration surface from unreviewed/out-of-scope changes.

Subagent responsibilities:

- Confirm objective, owned paths, and forbidden paths before editing.
- Ask only blocking questions; record non-blocking assumptions.
- Stay inside contract; no drive-by refactors or dependency upgrades.
- Run specified checks and report exact commands and results.
- Create local commits only when allowed and only in the assigned workspace.
- Stop and report if contract is wrong/incomplete/unmet.
- Return handoff report even on failure.

## Prohibited Subagent Actions

Subagents MUST NOT:

- Edit the parent workspace, another subagent workspace, or files owned by
  another active subagent.
- Edit the same file as another active writer, including generated files,
  lockfiles, or formatting output.
- Push, force-push, rebase shared history, rewrite published history, or modify
  remotes.
- Run destructive cleanup (`reset --hard`, `clean -fdx`, workspace/branch delete)
  outside owned scope without explicit parent approval.
- Change public contracts, schemas, migrations, CI/CD, infrastructure, shared
  config, or dependency lockfiles without explicit parent approval.
- Run production mutations, production data queries, destructive cloud commands,
  or network calls against production.
- Read, print, commit, or transmit secrets, tokens, credentials, private keys,
  session data, or `.env` files.
- Weaken, skip, delete, or rewrite tests to hide failures.
- Install dependencies, change package managers, or regenerate lockfiles without
  coordination.
- Commit generated artifacts, build outputs, coverage reports, editor state,
  temporary logs, or large binaries.
- Spawn nested subagents unless explicitly authorized with a new ownership map.
- Run parallel package managers/builds/code generators that write shared caches
  or generated files without isolation.
- Touch unrelated work or reformat entire files outside scope.

## Handoff & Verification Protocol

### Required handoff report

```text
Status: complete | partial | blocked
Task ID:
Base revision:
Head revision / diff reference:
Workspace / branch:
Summary:
Files changed:
Contract compliance:
Commands run and results:
Evidence (tests, logs, screenshots, plans):
Risks and residual concerns:
Open questions:
Cleanup performed:
Recommended integration order:
```

### Parent verification

1. **Diff review.** Every changed path is owned; every owned path accounted for.
2. **Contract review.** Interfaces, errors, compatibility, acceptance criteria.
3. **Evidence review.** Reproduce important commands; no "tests pass" without output.
4. **Quality review.** Lint/type checks/tests/scans/docs checks as applicable.
5. **Scope review.** Reject unrelated refactors/churn/generated artifacts/hidden deps.
6. **Integration review.** Apply slice, resolve conflicts in parent, rerun full
   relevant suite plus smoke test.
7. **Cleanup review.** Workspace removed, no orphan processes/locks, clean status.

### Acceptance gate

- [ ] Acceptance criteria met and demonstrated.
- [ ] Diff limited to owned paths.
- [ ] Contract unchanged or explicitly approved.
- [ ] Required tests/lint/type checks/scans pass.
- [ ] No secrets, production data, or generated artifacts.
- [ ] Docs/migration/compatibility notes updated.
- [ ] Integration and smoke tests pass after applying slice.
- [ ] Residual risks/follow-ups recorded.

### Failure handling

- Stop on contract drift, overlapping ownership, or unverifiable behavior.
- Report failure with evidence; never mask it.
- After two failed attempts at the same approach, change approach or ask.
- Parent requests bounded revision, reassigns, or rolls back.
- Never merge a partial slice just to "keep moving".

## Concurrency and resource rules

- **Read-only fan-out** may be wide but bounded by review capacity and rate limits.
- **Mutating fan-out** is bounded by disjoint slices and parent integration capacity.
- **One writer per shared resource:** lockfiles, schemas, generated code, public
  API indexes, CI config, infrastructure, release metadata.
- **Serialize** contract changes, migrations, dependency updates, lockfile
  changes, code generation, and release/version changes.
- **Use leases/locks** for shared external resources when available; document owner/expiry.
- **Do not parallelize VCS mutations** in the same workspace. Prefer sequential
  commits/merges/rebases/pushes even across workspaces.
- **Apply backpressure.** Do not spawn more subagents than can be reviewed,
  tested, and integrated safely.

## Anti-patterns

| Anti-pattern | Consequence | Correct approach |
|---|---|---|
| Fan-out into one shared checkout | Race conditions, lost edits, corrupt state | One isolated workspace per mutating subagent |
| Horizontal layer split | Merge conflicts across shared files | Vertical slices with disjoint ownership |
| Contract drift | Integration failures, incompatible APIs | Freeze contract; stop-the-line changes |
| Overlapping ownership | Two writers, ambiguous blame | Explicit path ownership map |
| Stale base revision | Repeated conflicts, hidden regressions | Record base; rebase/reintegrate deliberately |
| Subagent pushes directly | Unreviewed shared history | Local commits only; parent integrates |
| Unbounded fan-out | Review bottleneck, duplicate work | Bound by integration capacity |
| Workspace sprawl | Disk exhaustion, stale branches | Cleanup as part of done |
| Secret leakage | Credential exposure | No secret reads/writes; scan before commit |
| Test weakening | False green, hidden regressions | Fix causes; review test changes |
| "Done" without evidence | Unverified claims | Handoff report with commands/results |
| Nested subagents | Uncontrolled fan-out/ownership | Require explicit authorization |

## Review checklist

- [ ] Objective, non-goals, and acceptance criteria are written.
- [ ] Contracts are frozen before fan-out.
- [ ] Slice map has disjoint owned paths and integration order.
- [ ] Every mutating subagent has an isolated workspace from the same base.
- [ ] Forbidden actions and stop conditions are explicit.
- [ ] Handoff reports include diff, commands, results, and risks.
- [ ] Parent reproduced evidence and reviewed the full diff.
- [ ] Integration and smoke tests pass after each slice.
- [ ] No secrets, production data, generated artifacts, or unrelated changes.
- [ ] Workspaces/branches/processes/temp files are cleaned up.
- [ ] Documentation and follow-ups are recorded.

## Relationship to other rules

- `project-discipline`: scope, change control, reversibility, blast radius, one
  logical change per commit.
- `engineering-practices`: security, privacy, testing, debugging, scalability.
- `quality-assurance`: test levels, evidence, self-review, design review, risk,
  and observability.
- `local-first`: hermetic, offline-capable verification where applicable.
- `docs`: record orchestration decisions, contracts, verification, residual risks.
- `agent-vcs-isolation` skill: VCS-specific workspace/worktree isolation
  mechanics, standards, patterns, and good practices.
- VCS skill (`git`): serialized VCS commands, remote workflow, commit conventions.
