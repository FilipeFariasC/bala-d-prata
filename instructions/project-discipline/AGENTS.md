# Project discipline

Agile and process standards for software projects. Apply unless the repository
defines stricter standards; when it does, follow the repository. More specific
rules in this collection refine and take precedence. This rule guides process
and workflow; software development good practices live in `core-design-values`
and `engineering-practices`.

## Scope and boundaries

- **Ownership.** Define explicit boundaries between modules, packages, services,
  and repositories. One responsible party per boundary; document ownership.
- **Contracts.** Publish stable contracts at boundaries (API, schema, event,
  data type). Change deliberately, version, never break silently; prefer
  additive, backward-compatible evolution.
- **No cross-boundary reach.** Consumers depend on contracts, not internals.
  No shared mutable state, hidden global side effects, or ambient singletons
  across boundaries. Keep dependency direction correct; no cycles.
- **Environment boundaries.** Dev/test/staging/production are separate; never
  share secrets, data, or state across environments; production data must not
  flow into non-production.
- **Access boundaries.** Least privilege, explicit permissions, no reading or
  writing outside task scope, no privilege escalation, no touching others' work
  or shared infrastructure without authorization.
- **Scope tight.** Do only what was asked. No scope creep, unrelated rewrites,
  or drive-by changes. Smallest sufficient change; explain if more is needed.
  Revert anything outside scope.

## Change control

- **Minimize blast radius.** Small, atomic, reversible changes. One logical
  change per commit/changeset. Short-lived branches from stable base; avoid
  long-running divergence. Prefer trunk-based integration with feature flags for
  incomplete/risky work. Release small, frequent increments.
- **Be reversible.** Safe rollback path. Additive before subtractive;
  backward-compatible before breaking. Data migrations: safe, idempotent,
  reversible; expand -> migrate -> contract. Removable feature flags. Never leave
  partial/broken changesets when a clean one is feasible.
- **Protect stable areas.** Shared/critical/hard-to-undo areas (schemas, public
  APIs, infra, CI/CD, shared libs) need extra scrutiny, tests, review, and
  justification. Never rewrite shared history or overwrite others' work; no
  force-push on shared branches without approval.
- **Verify the change.** Run checks/tests and review final diff before
  integrating. No silent changes. Document why; record non-obvious decisions. No
  speculative changes.
- **Dependency hygiene.** Prefer no new dependency; check existing code/std lib
  first. Evaluate need, maturity, maintenance, license, security posture, size,
  transitive deps. Pin versions; commit lockfile; audit/scan; remove
  unused/duplicate; keep direct deps low; avoid heavy deps for trivial needs.
- **Cost discipline (FinOps).** Every change has cost. Estimate and measure;
  right-size; clean up unused/idle/orphaned resources; tag/own resources; watch
  unit economics; avoid over-provisioning; set budgets/alerts; measure before
  spending.

## Agile delivery

- **Incremental value.** Deliver small, working, verifiable increments. Prefer
  vertical slices over big-bang delivery.
- **Definition of done.** A change is done only when implemented, verified,
  documented, reviewed as required, and ready to integrate/deploy safely.
  Quality assurance (`instructions/quality-assurance/AGENTS.md`) and local /
  offline testability (`instructions/local-first/AGENTS.md`) are mandatory
  per-change obligations.
- **Backlog hygiene.** Keep work visible, scoped, and prioritized; split large
  work into small deliverable items; avoid hidden work.
- **Feedback loops.** Shorten feedback: CI, code review, demos, monitoring, and
  retrospectives. Act on feedback; do not ignore repeated signals.
- **Continuous improvement.** Inspect process and outcomes; fix systemic causes,
  not only symptoms.

## Collaboration and workflow

- **Atomic, focused changes.** One commit/changeset per reasonable real change.
  Do not mix unrelated tasks. Keep generated artifacts/local state out of VCS.
  Respect existing naming, structure, and commit style.
- **Clear intent.** Commit messages state intent and reason, not just what
  changed. Follow VCS-specific rules when applicable (see `vcs-git` skill).
- **Verify before integrating.** Run project checks/tests/lint; review final
  diff; report failures, including your own. Do not claim done without checking.
- **Clean state.** No dead code, empty catches without comment, trailing
  whitespace, leftover debug. Revert accidental changes. No committing generated
  output, secrets, or environment files.
- **Reproducibility.** Document setup; pin toolchain; commit lockfile; no
  machine-specific reliance; CI reproduces locally.
- **Synchronize and resolve.** Sync frequently; integrate small batches; resolve
  conflicts locally; verify after integration; never silently discard others'
  work.
- **Communication.** Be explicit about assumptions, risks, tradeoffs, and what
  was/was not verified.

## Documentation

Documentation is mandatory and process-critical. Apply the `docs` rule
(`instructions/docs/AGENTS.md`) for required patterns: new features, changes
made, bug fixes, refactoring, testing, performance-related changes, rollbacks,
and CI/CD-related changes. The rule is tool-agnostic; teams, individuals,
agents, and skills choose how to record it.
