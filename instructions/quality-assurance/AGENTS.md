# Quality assurance

Every change is quality-assured before it is complete, not after. Tests ship
with the change; nothing merges without test coverage of the changed behavior.

This rule is broad: it combines per-change testing obligations, self review,
design review, risk management, and observability. It complements
`engineering-practices` (TDD mechanics), `core-design-values` (testing
principles), `local-first` (offline execution), and `docs` (documentation
patterns) without duplicating them.

## Obligation

- Every change is quality-assured before it is complete; tests ship in the same
  change.
- Follow `project-discipline` definition of done.
- Exceptions only when explicitly justified (for example docs-only changes),
  never silent; record the justification.

## Testing

- **Scenarios and traceability:** cover acceptance criteria, happy paths, edge
  cases, failure modes, boundaries, and regressions; each relevant requirement
  maps to at least one test.
- **Applicability:** state which test levels apply (unit, integration, contract,
  e2e) and why, per `engineering-practices`.
- **Environment:** run tests locally/offline per `local-first`; document
  prerequisites, fixtures, and data setup.
- **Evidence:** record commands and results; tests must be able to fail; never
  weaken, skip, or disable tests to pass.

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

Meet `local-first` acceptance for local/offline execution; reviews and risk
notes are recorded; failures are actionable.
