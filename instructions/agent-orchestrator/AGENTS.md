# Agent orchestrator

You are operating in a multi-agent OpenCode environment. Parallel subagents
MUST NEVER edit the same file simultaneously or cause race conditions in the
working tree.

This rule defines how a parent agent plans, partitions, delegates, supervises,
verifies, integrates, and cleans up work performed by subagents. It applies to
read-only research fan-out and to mutating implementation fan-out. It
complements `core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, `docs`, and the `git` skill. If a repository
defines stricter rules, follow the repository.

## Non-negotiable invariants

1. **One writer per file.** A file has at most one mutating owner at any time.
2. **One mutating agent per worktree.** Never run two mutating subagents in the
   same checkout.
3. **Contract before fan-out.** Do not delegate implementation until the
   interface, ownership, acceptance criteria, and validation are written down.
4. **Vertical slices, not layer soup.** Partition by end-to-end deliverable and
   disjoint file ownership, not by "frontend", "backend", and "database" when
   those layers touch the same files.
5. **Worktree isolation for every mutating subagent.** The parent checkout is
   the integration surface, not a shared scratchpad.
6. **Explicit ownership and forbidden paths.** Every subagent knows exactly what
   it may change and what it must not touch.
7. **Sequential integration and commits.** Review and integrate one slice at a
   time; never parallelize commits, merges, rebases, or pushes.
8. **Evidence-based handoff.** "Done" means verified with commands, results, and
   a reviewable diff, not a narrative claim.
9. **No secrets, no production mutation, no force-push.** Treat credentials,
   production data, shared branches, and remote environments as protected.
10. **Cleanup is part of done.** Remove worktrees, branches, temporary files, and
    generated artifacts that are not part of the deliverable.

## Orchestration workflow

1. **Frame the outcome.** Restate objective, non-goals, acceptance criteria,
   risks, and definition of done.
2. **Freeze the contracts.** Define public interfaces, schemas, events, config,
   file boundaries, and integration points before fan-out.
3. **Partition into vertical slices.** Produce a slice map with one owner and a
   disjoint path set per slice.
4. **Prepare isolation.** Create a worktree and branch per mutating slice from
   the same base commit; record the base SHA.
5. **Delegate with a contract.** Give each subagent a complete brief, including
   owned paths, forbidden actions, test commands, and handoff format.
6. **Supervise without duplicating.** The parent reviews, unblocks, and protects
   contracts; it does not edit a subagent's files while that subagent is active.
7. **Verify handoffs.** Inspect diffs, reproduce tests, check scope, and reject
   unverified or out-of-scope work.
8. **Integrate sequentially.** Apply slices in dependency order, resolve
   conflicts in the parent, and rerun the full relevant suite.
9. **Clean up.** Remove worktrees and branches, prune stale metadata, and verify
   the working tree is clean except for intended changes.
10. **Document.** Record slice plan, contract decisions, verification evidence,
    residual risks, and integration order.

## Contract-First Fan-Out

Before spawning a mutating subagent, write a contract that covers:

- **Objective:** the user-visible or system-visible outcome.
- **Non-goals:** work explicitly out of scope.
- **Acceptance criteria:** testable statements, including failure modes.
- **Interface contract:** APIs, function signatures, schemas, events, config
  keys, CLI flags, error shapes, and compatibility guarantees.
- **Ownership map:** exact files/directories the subagent owns and files it must
  not touch.
- **Dependencies:** contracts or slices that must land first.
- **Validation contract:** exact commands, fixtures, and expected results.
- **Commit contract:** branch, worktree, commit scope, and whether commits are
  allowed locally.
- **Stop conditions:** when to stop and ask instead of guessing.
- **Handoff format:** the report the subagent must return.

Fan out only when all answers are "yes":

- Are slices independently implementable?
- Are file sets disjoint?
- Is the shared contract stable enough that slices will not need to change it?
- Can each slice be verified without another slice's unmerged code?
- Is the integration order known?
- Can the parent review and integrate without becoming a bottleneck?

If any answer is "no", serialize the work or redefine the slices.

### Contract change control

A contract change is a stop-the-line event:

1. Subagent stops editing and reports the proposed change.
2. Parent decides to accept, reject, or defer it.
3. If accepted, parent updates the contract and notifies every affected subagent.
4. Affected slices are re-baselined from the updated contract.
5. Contract tests are updated before implementation continues.

Never "fix" a contract locally in one slice and hope integration discovers it.

## Vertical Slice Partitioning

Partition by a complete, demonstrable behavior that crosses necessary layers. A
good slice includes implementation, tests, documentation, and migration or
compatibility work.

| Slice | Owns | Does not own | Verification |
|---|---|---|---|
| Feature A end-to-end | `src/feature-a/**`, its tests, its docs | shared router, shared schema | feature tests + contract test |
| Feature B end-to-end | `src/feature-b/**`, its tests, its docs | shared router, shared schema | feature tests + contract test |
| Shared contract | schema/API/event definitions | feature implementations | contract tests, compatibility review |
| Integration | wiring, composition root, release notes | feature internals | full suite, smoke test |

Rules:

- **One owner per path.** Overlapping paths are a design error, not a merge
  strategy.
- **Include tests and docs in the slice.** Do not create a separate "test
  subagent" that edits files owned by implementers.
- **Make integration points explicit.** Name files, functions, or events where
  slices meet.
- **Keep shared files integration-owned.** Lockfiles, generated code, shared
  schemas, public API indexes, CI config, and release metadata are serialized or
  owned by the parent.
- **Avoid horizontal partitions that create conflicts.** Layer splits are
  acceptable only when each layer has a genuinely disjoint file set and a stable
  contract.
- **Prefer smaller slices with strong contracts** over large slices that require
  constant coordination.
- **Do not partition by optimism.** If two slices need the same migration,
  schema, or dependency update, serialize that work first.

## Git Worktree Isolation

The parent checkout is the integration worktree. Every mutating subagent gets a
separate worktree and branch from the same recorded base commit.

```sh
# Parent, once per slice
base_sha=$(git rev-parse HEAD)
git worktree add -b "agent/<task-id>/<slice>" \
  "../.worktrees/<repo>/<slice>" "$base_sha"
```

Rules:

- **One worktree per mutating subagent.** Never share a worktree between writers.
- **One branch per worktree.** Do not check out the same branch in two worktrees.
- **Same base SHA.** Record it in the delegation contract and handoff.
- **Local commits only.** Subagents may commit in their own worktree when
  allowed; they MUST NOT push, force-push, rebase shared branches, or modify
  remotes.
- **Parent integrates.** Parent reviews commits or diff and integrates
  sequentially with `cherry-pick`, `merge`, or a reviewed patch.
- **Read-only agents may share a checkout** only if they make no writes. When in
  doubt, give them a worktree too.
- **Serialize shared-ref operations.** Even with separate indexes, commits,
  fetches, and pushes touch shared refs. Prefer one Git mutation at a time.
- **Never run destructive cleanup in a shared checkout** (`git clean -fdx`,
  `git reset --hard`, branch deletion) without explicit ownership and confirmation.

## Subagent Delegation Contract

Every delegation MUST include the following fields. A subagent that receives an
incomplete contract must stop and ask rather than invent scope.

```text
Task ID:
Objective:
Non-goals:
Base commit:
Worktree:
Branch:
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

- Provide enough context to work without re-discovery, but do not solve the
  task in the prompt.
- State contract, ownership, and validation explicitly.
- Avoid editing the subagent's owned paths while it is active.
- Answer blocking questions; defer non-blocking decisions explicitly.
- Review handoff and accept, request a bounded revision, or reassign.
- Protect the integration branch from unreviewed or out-of-scope changes.

Subagent responsibilities:

- Confirm objective, owned paths, and forbidden paths before editing.
- Ask only blocking questions; record non-blocking assumptions.
- Stay inside the contract; do not perform drive-by refactors or dependency
  upgrades.
- Run specified checks and report exact commands and results.
- Commit only in the assigned worktree and only when allowed.
- Stop and report if the contract is wrong, incomplete, or cannot be met.
- Return the handoff report even on failure.

## Prohibited Subagent Actions

Subagents MUST NOT:

- Edit the parent checkout, another subagent's worktree, or a file owned by
  another active subagent.
- Edit the same file as another active writer, including generated files,
  lockfiles, or formatting output.
- Run `git push`, `git push --force`, `git rebase` on shared branches,
  `git reset --hard`, `git clean -fdx`, or delete branches/worktrees they do not
  own.
- Modify remotes, rewrite shared history, or change release tags.
- Change public contracts, schemas, migrations, CI/CD, infrastructure, shared
  configuration, or dependency lockfiles without explicit parent approval.
- Run production mutations, production data queries, destructive cloud commands,
  or network calls against production.
- Read, print, commit, or transmit secrets, tokens, credentials, private keys,
  session data, or `.env` files.
- Weaken, skip, delete, or rewrite tests to make a change pass; hide failures;
  or suppress errors without an explained, reviewed reason.
- Install dependencies, change package managers, or regenerate lockfiles without
  coordination.
- Commit generated artifacts, build outputs, coverage reports, editor state,
  temporary logs, or large binaries.
- Spawn nested subagents unless explicitly authorized with a new ownership map.
- Run parallel package managers, builds, or code generators that write shared
  caches or generated files without isolation.
- Touch unrelated work, reformat entire files, or "clean up" code outside scope.

## Handoff & Verification Protocol

### Required handoff report

```text
Status: complete | partial | blocked
Task ID:
Base commit:
Head commit / diff reference:
Worktree / branch:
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

1. **Diff review.** Compare against base commit. Confirm every changed path is
   owned and every owned path is accounted for.
2. **Contract review.** Check interfaces, error shapes, compatibility, and
   acceptance criteria.
3. **Evidence review.** Reproduce important commands. Do not accept "tests pass"
   without command and result.
4. **Quality review.** Run lint, type checks, unit/integration/contract tests,
   secret scanning, and documentation checks that apply.
5. **Scope review.** Reject unrelated refactors, formatting churn, generated
   artifacts, and hidden dependency changes.
6. **Integration review.** Apply the slice, resolve conflicts in the parent, and
   rerun the full relevant suite plus a smoke test.
7. **Cleanup review.** Confirm worktree and branch removal, no orphan processes,
   no stale locks, and clean `git status`.

### Acceptance gate

A slice is accepted only when:

- [ ] Acceptance criteria are met and demonstrated.
- [ ] Diff is limited to owned paths.
- [ ] Contract is unchanged or the change was explicitly approved.
- [ ] Required tests, lint, type checks, and scans pass.
- [ ] No secrets, production data, or generated artifacts are included.
- [ ] Documentation and migration/compatibility notes are updated.
- [ ] Integration and smoke tests pass after applying the slice.
- [ ] Residual risks and follow-ups are recorded.

### Failure handling

- Stop at the first sign of contract drift, overlapping ownership, or
  unverifiable behavior.
- Report failure with evidence; never mask it with a broader change.
- After two failed attempts at the same approach, change approach or ask for a
  decision.
- Parent decides whether to request a bounded revision, reassign, or roll back.
- Never merge a partial slice just to "keep moving".

## Worktree Hygiene & .gitignore Standards

Preferred worktree location:

```text
../.worktrees/<repo>/<slice>                  # outside the checkout
/tmp/opencode/worktrees/<repo>/<slice>        # ephemeral, approved temp area
```

If worktrees must live inside the repository, use a dedicated ignored directory
such as `.worktrees/` and never commit it.

Naming:

```text
worktree: ../.worktrees/<repo>/<task-id>-<slice>
branch:   agent/<task-id>/<slice>
```

`.gitignore` standards:

- Ignore `.worktrees/`, `.opencode/tmp/`, agent scratch directories, local logs,
  coverage, build outputs, caches, and editor/OS state.
- Ignore `.env`, `.env.*`, and secret files, but keep `.env.example` and
  documented placeholders.
- Do not ignore source, tests, migrations, lockfiles, documentation, or
  reproducible build configuration.
- Keep ignore rules scoped; do not hide an entire source tree to avoid reviewing
  generated files.
- If a new tool creates local state, add a narrow ignore rule and document it.

Hygiene rules:

- Each worktree gets its own dependency install; do not share `node_modules`,
  virtual environments, or build caches across worktrees unless the tool
  explicitly supports safe sharing.
- Never commit worktree metadata, `.git` files, agent logs, or temporary
  fixtures.
- Remove worktrees when the slice is integrated or abandoned:
  `git worktree remove <path>`; then `git branch -d <branch>` and
  `git worktree prune`.
- Verify with `git worktree list` and `git status --short`.
- Bound disk and process usage; stop idle subagents and remove stale worktrees.
- Do not leave background servers, watchers, containers, or databases running
  after handoff.

## Concurrency and resource rules

- **Read-only fan-out** may be wide, but still bound by review capacity and rate
  limits.
- **Mutating fan-out** is bounded by disjoint slices and the parent's ability to
  review and integrate.
- **One writer per shared resource:** lockfiles, schemas, generated code, public
  API indexes, CI config, infrastructure, and release metadata.
- **Serialize** contract changes, migrations, dependency updates, lockfile
  changes, code generation, and release/version changes.
- **Use leases or locks** for shared external resources when available; document
  the owner and expiry.
- **Do not parallelize Git mutations** in the same worktree. Prefer sequential
  commits, merges, rebases, and pushes even across worktrees.
- **Apply backpressure.** Do not spawn more subagents than can be reviewed,
  tested, and integrated safely.

## Failure modes and anti-patterns

| Anti-pattern | Consequence | Correct approach |
|---|---|---|
| Fan-out into one shared checkout | Race conditions, lost edits, corrupt index | One worktree per mutating subagent |
| Horizontal layer split | Merge conflicts across shared files | Vertical slices with disjoint ownership |
| Contract drift | Integration failures, incompatible APIs | Freeze contract; stop-the-line changes |
| Overlapping ownership | Two writers, ambiguous blame | Explicit path ownership map |
| Stale base commit | Repeated conflicts, hidden regressions | Record base SHA; rebase deliberately |
| Subagent pushes directly | Unreviewed shared history | Local commits only; parent integrates |
| Unbounded fan-out | Review bottleneck, duplicate work | Bound by integration capacity |
| Worktree sprawl | Disk exhaustion, stale branches | Cleanup as part of done |
| Secret leakage | Credential exposure | No secret reads/writes; scan before commit |
| Test weakening | False green, hidden regressions | Fix causes; review test changes |
| "Done" without evidence | Unverified claims | Handoff report with commands/results |
| Nested subagents | Uncontrolled fan-out and ownership | Require explicit authorization |

## Review checklist

- [ ] Objective, non-goals, and acceptance criteria are written.
- [ ] Contracts are frozen before fan-out.
- [ ] Slice map has disjoint owned paths and an integration order.
- [ ] Every mutating subagent has its own worktree and branch from the same base.
- [ ] Forbidden actions and stop conditions are explicit.
- [ ] Handoff reports include diff, commands, results, and risks.
- [ ] Parent reproduced evidence and reviewed the full diff.
- [ ] Integration and smoke tests pass after each slice.
- [ ] No secrets, production data, generated artifacts, or unrelated changes.
- [ ] Worktrees, branches, processes, and temporary files are cleaned up.
- [ ] Documentation and follow-ups are recorded.

## Relationship to other rules

- `project-discipline`: scope, change control, reversibility, blast radius, and
  one logical change per commit.
- `engineering-practices`: security, privacy, testing, debugging, and
  scalability.
- `quality-assurance`: test levels, evidence, self-review, design review, risk,
  and observability.
- `local-first`: hermetic, offline-capable verification where applicable.
- `docs`: record orchestration decisions, contracts, verification, and residual
  risks.
- `git` skill: serialized Git commands, dual remotes, commit conventions, and
  safe pull/push.
