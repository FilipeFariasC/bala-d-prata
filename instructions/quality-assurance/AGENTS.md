# Quality assurance

Every change is quality-assured before it is complete. Tests ship with the
change; nothing merges without coverage of changed behavior.

This rule complements `engineering-practices` (TDD mechanics),
`core-design-values` (testing principles), `local-first` (offline execution),
and `docs` (documentation patterns) without duplicating them.

## Obligation

- Every change is quality-assured before complete; tests ship in the same change.
- Follow `project-discipline` definition of done.
- Exceptions only when explicitly justified (e.g., docs-only), never silent;
  record the justification.

## Testing

- **Scenarios/traceability:** cover acceptance criteria, happy paths, edge cases,
  failure modes, boundaries, regressions; each relevant requirement maps to at
  least one test.
- **Applicability:** state which test levels apply (unit, integration, contract,
  e2e) and why, per `engineering-practices`.
- **Environment:** run tests locally/offline per `local-first`; document
  prerequisites, fixtures, and data setup.
- **Evidence:** record commands and results; tests must be able to fail; never
  weaken, skip, or disable tests to pass.

## Self review

Before handoff, review the full diff: scope, readability, naming, dead
code/debug leftovers, secrets, consistency, docs/tests updated, no unrelated
changes. Record what was checked.

## Design review

Validate against `core-design-values`: boundaries, dependency direction,
contracts, data model, failure modes, alternatives, tradeoffs. Peer review when
risk or shared/stable areas warrant it; resolve findings or explicitly accept
residual risk.

## Risk management

Identify technical, security, data, operational, and delivery risks; assess
likelihood/impact; define mitigations and rollback; document residual risk;
escalate blockers. Follow `project-discipline` change control.

## Observability

Runtime changes expose signals: logs, metrics, traces, health checks, error
reporting. Define success/failure signals and alerts for new failure modes; no
secrets/PII in telemetry; verify in test/staging; keep existing monitoring intact.

## Acceptance

Meet `local-first` acceptance for local/offline execution; reviews and risk
notes recorded; failures actionable.
