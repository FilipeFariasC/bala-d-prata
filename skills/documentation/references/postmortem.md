# Postmortem

## Purpose

A postmortem captures what happened during an incident, why, and what will prevent recurrence. It is blameless and action-oriented.

For incident triage, evidence preservation, RCA methods, and SRE/infra analysis quality, use the `incident` skill and `incident/references/postmortem-analysis.md`. This reference remains the canonical postmortem template.

## When to use

- Production/service incidents with user, data, security, or availability impact
- Near-misses with significant learning value
- Repeated operational failures

## Required sections

| Section | Content |
|---|---|
| Summary | What happened, impact, status |
| Impact | Users/systems affected, duration, severity |
| Timeline | Key timestamps in UTC/local clearly labeled |
| Detection | How detected, alert/gap |
| Response | Mitigation, containment, recovery |
| Root cause | Technical root cause(s), evidence |
| Contributing factors | Process, tooling, design, gaps |
| What went well / poorly | Balanced review |
| Corrective actions | Action, owner, priority, due date, status |
| Lessons learned | Prevent recurrence |

## Template

```markdown
# Postmortem: <incident title>

- Status: draft/review/closed
- Severity: SEV-1/2/3
- Date: YYYY-MM-DD
- Owner: <name/team>
- Related: incident ticket, PRs, alerts

## Summary

## Impact

- Duration:
- Affected users/systems:
- Data/security impact:

## Timeline

| Time (UTC) | Event |
|---|---|

## Detection

## Response and Recovery

## Root Cause

## Contributing Factors

## What Went Well

## What Went Poorly

## Corrective Actions

| Action | Owner | Priority | Due date | Status |
|---|---|---|---|---|

## Lessons Learned
```

## Checklist

- [ ] Blameless: focuses on system/process, not individuals.
- [ ] Timeline factual and timestamped.
- [ ] Root cause supported by evidence.
- [ ] Corrective actions have owners and due dates.
- [ ] Sensitive data/secrets redacted.
- [ ] Follow-up tracked to closure.

## Anti-patterns

- Blame narrative.
- No corrective actions or owners.
- Vague root cause ("human error") with no system fix.
- Leaking secrets, PII, or exploit details inappropriately.
