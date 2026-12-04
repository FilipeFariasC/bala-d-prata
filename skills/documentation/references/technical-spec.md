# Technical Spec

## Purpose

A technical spec describes how a non-trivial change will be designed, implemented, verified, and rolled out. It aligns stakeholders before costly implementation.

## When to use

- New feature or significant behavior change
- Cross-component or cross-team change
- Risky migration, data model change, or public contract change
- Work with meaningful security, performance, or operational impact

## Required sections

| Section | Content |
|---|---|
| Summary | Problem, proposed solution, status, owner, date |
| Context | Current state, constraints, links |
| Goals / Non-goals | What is in and out of scope |
| Requirements | Functional/non-functional requirements, AC |
| Design | Architecture, components, data flow, contracts |
| Data model / API changes | Schema, migrations, endpoints, compatibility |
| Security/privacy | Threats, authz, data handling, secrets |
| Observability | Logs, metrics, traces, alerts, SLOs |
| Performance/cost | Expected impact, budgets, limits |
| Rollout/rollback | Flags, migration plan, rollback, backout criteria |
| Testing | Test levels, evidence, gaps |
| Alternatives | Options considered and tradeoffs |
| Risks/open questions | Unknowns, owners, deadlines |

## Template

```markdown
# Technical Spec: <title>

- Status: draft/review/approved/implemented/superseded
- Owner: <name/team>
- Date: YYYY-MM-DD
- Related: issue/ADR/PR

## Summary

## Context

## Goals

## Non-goals

## Requirements / Acceptance Criteria

## Proposed Design

## Data Model / Contract Changes

## Security and Privacy

## Observability

## Performance and Cost

## Rollout Plan

## Rollback Plan

## Testing Plan

## Alternatives Considered

## Risks and Open Questions
```

## Checklist

- [ ] Goals and non-goals explicit.
- [ ] AC are testable.
- [ ] Compatibility/migration impact described.
- [ ] Security, observability, and rollback covered.
- [ ] Alternatives and tradeoffs recorded.
- [ ] Open questions have owners/dates.

## Anti-patterns

- Implementation diary with no decision.
- No non-goals or rollback.
- Vague AC that cannot be tested.
- Spec not updated when design changes.
