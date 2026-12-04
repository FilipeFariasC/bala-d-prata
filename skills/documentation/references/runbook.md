# Runbook

## Purpose

A runbook is a step-by-step operational guide for a known procedure: alert response, deployment, rollback, maintenance, recovery, or troubleshooting.

## When to use

- On-call/operational procedures
- Repeated or high-risk manual tasks
- Deployment, rollback, failover, restore, or incident mitigation steps

## Required sections

| Section | Content |
|---|---|
| Purpose/scope | What this runbook covers and does not |
| Trigger | Alert, symptom, schedule, or request |
| Owner | Team/person, review date |
| Prerequisites | Access, tools, permissions, env |
| Safety checks | Impact, backups, approvals, comms |
| Procedure | Ordered steps with commands |
| Verification | How to confirm success |
| Rollback/mitigation | How to recover if it fails |
| Escalation | Who to contact, when |
| References | Dashboards, logs, ADRs, docs |

## Template

```markdown
# Runbook: <name>

- Owner: <team>
- Last reviewed: YYYY-MM-DD
- Severity/risk: low/medium/high

## Purpose

## Trigger

## Prerequisites

- Access/permissions:
- Tools:
- Environment:

## Safety Checks

- [ ] Confirm scope and impact
- [ ] Notify stakeholders if needed
- [ ] Ensure rollback path available

## Procedure

1. Step
   ```sh
   command
   ```
   Expected: ...

## Verification

- [ ] Health checks
- [ ] Metrics/logs normal
- [ ] User-facing behavior confirmed

## Rollback / Mitigation

## Escalation

## References

- Dashboard:
- Logs:
- Related docs:
```

## Checklist

- [ ] Steps are ordered and testable.
- [ ] Commands include expected outcomes.
- [ ] Dangerous steps have warnings and rollback.
- [ ] No secrets or personal credentials embedded.
- [ ] Access/permissions stated.
- [ ] Owner and review date present.

## Anti-patterns

- Tribal-knowledge steps ("just fix it").
- Missing verification/rollback.
- Commands with hidden assumptions.
- Stale dashboard/runbook links.
