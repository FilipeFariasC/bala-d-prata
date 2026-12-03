# Quality assurance

Every change is quality-assured before it is complete, not after. Tests ship
with the change; nothing merges without test coverage of the changed behavior.

This rule is broad: it combines testing, self review, design review, risk
management, and observability into one mandatory quality rule per change. It
complements `engineering-practices` (TDD practices) without duplicating it,
references `local-first` for offline execution, and `docs` for documentation
patterns.

## Obligation

- No change is complete without tests; tests ship in the same change.
- Definition of done: implemented, verified, documented, reviewed as required,
  and ready to integrate/deploy safely.
- Exceptions only when explicitly justified (for example docs-only changes),
  never silent; record the justification.

## Testing

- **Detailed scenarios:** happy paths, edge cases, failure modes, boundaries,
  regressions, and acceptance criteria tied to the feature requirements.
- **Environment setup:** how to run tests locally and offline per `local-first`;
  prerequisites, fixtures, and data setup documented.
- **Applicability:** define which test levels apply (unit, integration,
  contract, e2e) and why; cover the changed behavior at each level.
- **Requirements traceability:** each relevant requirement or acceptance
  criterion maps to at least one test.
- **Evidence:** record commands and results; tests must be able to fail; never
  weaken, skip, or disable tests to pass; fix wrong tests openly with reason.

## Self review

Before handoff the author reviews the full diff: scope, readability, naming,
dead code or debug leftovers, secrets, consistency with project patterns, docs
and tests updated, no unrelated changes. Record what was checked.

## Design review

Validate the design against `core-design-values`: boundaries, dependency
direction, contracts, data model, failure modes, alternatives, and tradeoffs.
Peer review when risk or shared/stable areas warrant it; resolve findings or
explicitly accept residual risk.

## Risk management

Identify technical, security, data, operational, and delivery risks; assess
likelihood and impact; define mitigations and rollback; document residual risk;
escalate blockers. Follows `project-discipline` change control instead of
duplicating it.

## Observability

Runtime changes expose signals: logs, metrics, traces, health checks, and error
reporting. Define success and failure signals and alerts for new failure modes;
no secrets or PII in telemetry; verify in test/staging; keep existing
monitoring intact.

## Acceptance

Fresh environment with networking disabled: setup and full test suite pass;
reviews and risk notes are recorded; failures are actionable.
