# Risk Management

## Register fields

- Risk ID, title, system/component.
- Description and threat scenario.
- Likelihood (low/medium/high) and impact (low/medium/high).
- Existing controls.
- Residual risk rating.
- Owner, mitigation, deadline.
- Acceptance: approver, rationale, compensating controls, expiry.

## Handling

- **Avoid:** remove risky feature/exposure.
- **Mitigate:** add controls, tests, monitoring.
- **Transfer:** vendor/insurance only where appropriate; still own residual risk.
- **Accept:** explicit, time-bound, reviewed; never silent.

## Rules

- No permanent risk acceptance for critical unauthenticated exposure, active
  secret leakage, or unpatched critical exploitable vulnerabilities.
- Tie risks to evidence: scan report, ticket, test, log, review.
- Reassess on architecture change, incident, or expiry.
