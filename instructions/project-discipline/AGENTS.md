# Project discipline

Agile and process standards for software projects. Apply unless the repository
defines stricter standards; when it does, follow the repository. More specific
rules in this collection refine and take precedence. This rule guides process
and workflow; software development good practices live in `core-design-values`
and `engineering-practices`.

## Scope and boundaries

- **Ownership.** Define explicit boundaries between modules, packages, services,
  and repositories. One responsible party per boundary; document ownership.
- **Technical boundaries.** Follow `core-design-values` for contracts, dependency
  direction, boundary isolation, and decoupling.
- **Environment boundaries.** Dev/test/staging/production are separate; never
  share secrets, data, or state across environments; production data must not
  flow into non-production.
- **Access boundaries.** Least privilege and explicit permissions per
  `engineering-practices`; no reading or writing outside task scope, no
  privilege escalation, no touching others' work or shared infrastructure
  without authorization.
- **Scope tight.** Do only what was asked. No scope creep, unrelated rewrites,
  or drive-by changes. Smallest sufficient change; explain if more is needed.
  Revert anything outside scope.

## Privacy by design

- **Personal data as scope.** Treat personal and special-category data (health,
  biometric, genetic, children's, financial, precise location, racial/ethnic,
  political, religious) as first-class scope and change-control concerns.
- **Define before building.** Before implementation, identify purpose, lawful
  basis/consent, data minimization, retention/deletion, processors/sharing,
  international transfers, and data-subject rights impact.
- **High-risk review.** Require privacy review and, where applicable, a DPIA for
  high-risk processing, new tracking, large-scale special-category/children's data,
  cross-border transfers, or invasive profiling. Record decisions, residual risk,
  owner, and review date.
- **Process controls.** Keep records of processing, DPAs/processor assessments,
  and breach/incident escalation paths current. Apply `engineering-practices`
  "Privacy by design" for implementation controls and verification.

## Change control

- **Minimize blast radius.** Small, atomic, reversible changes. One logical
  change per commit/changeset. Short-lived branches from stable base; prefer
  trunk-based integration with feature flags for incomplete/risky work.
- **Be reversible.** Safe rollback path. Additive before subtractive;
  backward-compatible before breaking. Data migrations: safe, idempotent,
  reversible (expand -> migrate -> contract). Removable feature flags; never
  leave partial/broken changesets when a clean one is feasible.
- **Protect stable areas.** Shared/critical/hard-to-undo areas (schemas, public
  APIs, infra, CI/CD, shared libs) need extra scrutiny, tests, review, and
  justification. Never rewrite shared history or overwrite others' work; no
  force-push on shared branches without approval.
- **Verify the change.** Run checks/tests and review the final diff before
  integrating. No silent changes. Document why; record non-obvious decisions; no
  speculative changes.
- **Dependency hygiene.** Prefer no new dependency; check existing code/std lib
  first. Evaluate need, maturity, maintenance, license, security posture, size,
  and transitive deps. Pin versions; commit lockfile; audit/scan; remove
  unused/duplicate deps.
- **Cost discipline (FinOps).** Every change has cost. Estimate and measure;
  right-size; clean up unused/idle/orphaned resources; tag/own resources; watch
  unit economics; avoid over-provisioning; set budgets/alerts.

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

- **Clear intent.** Commit messages state intent and reason, not just what
  changed. Follow VCS-specific rules when applicable (see `git` skill).
- **Clean state.** No dead code, debug leftovers, trailing whitespace, or
  accidental changes. No committing generated output, secrets, or environment
  files; follow `engineering-practices` security controls.
- **Reproducibility.** Document setup; pin toolchain; commit lockfile; no
  machine-specific reliance; CI reproduces locally. Local/offline bootstrap
  follows `local-first`.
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
