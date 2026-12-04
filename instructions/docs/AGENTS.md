# Docs

Every change must be documented. This rule defines **what** to record and a
pattern per case; it does not choose tool, format, location, or producer.
Teams, individuals, agents, and skills decide how and where to record it; the
pattern must hold.

Documentation is mandatory and part of the change, not a follow-up. A change is
not complete until its documentation is updated.

## Patterns

### New features

- **Purpose/problem:** what it is and why.
- **Behavior:** what it does; user-visible outcomes.
- **Contract:** API/schema/event/config changes; inputs, outputs, errors.
- **Usage:** how to use it; example.
- **Rollout:** flags, migrations, deprecations, enablement, scope.
- **Ownership/boundaries:** what it touches and must not touch.

### Changes made

- **What changed:** concrete before/after; scope.
- **Why:** motivation/context/requirement.
- **Impact/blast radius:** affected areas, risk, compatibility, intentionally unchanged.
- **Verification:** checks/tests run; result.
- **Docs updated:** links to updated documentation.

### Bug fixes

- **Symptom:** observed vs expected; reproduction.
- **Root cause:** what was wrong; evidence.
- **Fix:** what changed and why; scope.
- **Regression proof:** test added/verification; prevention.
- **Impact:** severity; who affected; release notes.

### Refactoring

- **Intent:** what is restructured and why; no behavior change unless stated.
- **Equivalence:** behavior/contracts preserved; guarantees.
- **Risk/blast radius:** areas touched; safe rollback; equivalence tests.
- **Structure notes:** before/after internal structure; tradeoffs.
- **Not a behavior change:** state explicitly unless behavior change is intended and documented.

### Testing

- **What is tested:** behavior covered; changed area.
- **Why:** risk reduced; guarantee added.
- **Kind of test:** unit/integration/contract/e2e; boundaries; isolation.
- **How verified:** command/result summary; no weakened checks; untested risks noted.
- **Docs updated:** test docs, patterns, fixtures.

### Performance-related

- **Problem:** measured issue; where.
- **Baseline:** before measurement; method; environment.
- **Measurement:** after measurement; delta; evidence; no guessing.
- **Decision:** change made; tradeoffs; why now.
- **Cost/scalability:** resource/cost effect; limits; no premature optimization; rollback.
- **Verification:** repeated measurement; no regression.

### Rollbacks

- **Criteria:** when to roll back; triggers; thresholds.
- **Steps:** rollback path; order; verification.
- **Data safety:** migration reversibility; no data loss; backups.
- **Communication:** who notified; status; ownership.
- **Verification:** post-rollback checks; known state restored.
- **Lessons:** why needed; follow-ups.

### CI/CD-related

- **Pipeline change:** build/test/deploy/publish change; stages.
- **Environments:** which environments; separation; config differences.
- **Approvals/gates:** required checks; manual approvals; branch rules.
- **Deployment:** how it deploys; ordering; rollback plan; safe release.
- **Monitoring/verification:** post-deploy checks; alerts; smoke checks.
- **Secrets/env:** no secrets/tokens/env committed; secret sourcing.
- **Rollback:** CI/CD rollback path; known-good release.
