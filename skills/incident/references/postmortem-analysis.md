# Postmortem Analysis

## Canonical template

Use `documentation/references/postmortem.md` as the single source of truth for postmortem structure, template, checklist, and anti-patterns. Do not create a divergent template.

This reference adds incident-analysis quality checks for SRE/infra incidents.

## Quality checks

### Timeline

- [ ] Timestamps normalized (UTC or clearly labeled timezone).
- [ ] Key events included: first symptom, detection, escalation, mitigation, recovery, resolution.
- [ ] Actions attributed to system/team role, not blamed individuals.
- [ ] Change correlation included: deploys, config, infra, dependency, traffic, cert/DNS.

### Impact

- [ ] User/tenant impact quantified where possible.
- [ ] Duration and severity clear.
- [ ] SLO/error-budget impact included if applicable.
- [ ] Data/security impact explicitly stated, even if none.

### RCA quality

- [ ] Trigger, root cause, and contributing factors distinguished.
- [ ] Claims supported by evidence (logs/metrics/traces/events/commands).
- [ ] "Human error" not used as terminal cause.
- [ ] Detection and response gaps analyzed.

### Corrective actions

- [ ] Specific, preventive, and verifiable.
- [ ] Owner, priority, due date, status.
- [ ] Includes detection, mitigation, and prevention actions.
- [ ] Regression test/alert/runbook/doc updates considered.

## Handoff

After drafting the postmortem with the canonical template, hand off:

- Code/test fixes to `dev`.
- Infra/runbook/alert/config remediation to `sysadmin`.
- Architecture/risk decisions to `arch`.
- Documentation quality/structure to `documentation`.