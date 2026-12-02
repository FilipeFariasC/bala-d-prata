# Docs

Every change must be documented. This rule defines **what** must be recorded and
a pattern for each case; it does not choose a tool, format, location, or who
produces it. Teams, individuals, agents, and skills in the project decide how and
where to record documentation; the pattern must still hold.

This rule is mandatory. Documentation is part of the change, not a follow-up; a
change is not complete until its documentation is updated. Do not prescribe
specific tools or procedures here; keep the pattern; leave execution to the
project.

## Patterns

### New features

- **Purpose / problem:** what it is and why it exists.
- **Behavior:** what the feature does; user-visible outcomes.
- **Contract:** API/schema/event/config changes; inputs, outputs, errors.
- **Usage:** how to use it; example.
- **Rollout:** flags, migrations, deprecations, enablement; scope.
- **Ownership / boundaries:** what it touches; what it must not touch.

### Changes made

- **What changed:** concrete before/after; scope.
- **Why:** motivation; context; requirement.
- **Impact / blast radius:** what is affected; risk; compatibility; what is
  intentionally unchanged.
- **Verification:** checks/tests run; result.
- **Docs updated:** links to updated documentation.

### Bug fixes

- **Symptom:** observed vs expected; how to reproduce.
- **Root cause:** what was actually wrong; evidence.
- **Fix:** what changed and why; scope.
- **Regression proof:** test added; verification; what prevents recurrence.
- **Impact:** severity; who was affected; release notes.

### Refactoring

- **Intent:** what is being restructured and why; no behavior change unless
  stated.
- **Equivalence:** behavior preserved; contracts unchanged; what is guaranteed.
- **Risk / blast radius:** areas touched; safe rollback; tests proving
  equivalence.
- **Structure notes:** before/after internal structure; tradeoffs.
- **Not a behavior change:** explicitly state unless a behavior change is
  intended and documented.

### Testing

- **What is tested:** behavior covered; changed area.
- **Why:** what risk is reduced; what guarantee is added.
- **Kind of test:** unit/integration/contract/e2e; boundaries; isolation.
- **How verified:** command/result summary; no weakened checks; note untested
  risks.
- **Docs updated:** test docs, patterns, fixtures.

### Performance-related

- **Problem:** measured issue; where.
- **Baseline:** measurement before; method; environment.
- **Measurement:** measurement after; delta; evidence; no guessing.
- **Decision:** change made; tradeoffs; why optimized now.
- **Cost / scalability:** resource and cost effect; limits; no premature
  optimization; rollback.
- **Verification:** repeated measurement; no regression.

### Rollbacks

- **Criteria:** when to roll back; triggers; thresholds.
- **Steps:** rollback path; order; verification.
- **Data safety:** migration reversibility; no data loss; backups.
- **Communication:** who is notified; status; ownership.
- **Verification:** post-rollback checks; system back to known state.
- **Lessons:** why rollback was needed; follow-ups.

### CI/CD-related

- **Pipeline change:** what changed in build/test/deploy/publish; stages.
- **Environments:** which environments; separation; config differences.
- **Approvals / gates:** required checks; manual approvals; branch rules.
- **Deployment:** how it deploys; ordering; rollback plan; safe release.
- **Monitoring / verification:** checks after deploy; alerts; smoke checks.
- **Secrets / env:** no secrets/tokens/environment committed; secret sourcing.
- **Rollback:** CI/CD rollback path; known-good release.
