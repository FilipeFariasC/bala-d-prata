# ADR (Architecture Decision Record)

## Purpose

An ADR records a significant technical/architectural decision, its context, and consequences. It makes decisions discoverable and auditable.

## When to use

- Non-trivial architectural or technology decision
- Security, data model, API, infra, or process choice with tradeoffs
- Decision likely to be questioned later

## Required sections

| Section | Content |
|---|---|
| Title | Short decision name |
| Status | proposed/accepted/rejected/deprecated/superseded |
| Date/deciders | When and who |
| Context | Problem, forces, constraints |
| Decision | What was chosen |
| Consequences | Positive, negative, risks, follow-ups |
| Alternatives | Options considered |

## Template

```markdown
# ADR-<NNN>: <title>

- Status: proposed
- Date: YYYY-MM-DD
- Deciders: <names/teams>
- Related: <issue/spec/PR>

## Context

## Decision

## Consequences

### Positive

### Negative / Risks

## Alternatives Considered

## Follow-up
```

## Lifecycle

- **Proposed:** under discussion.
- **Accepted:** decision made.
- **Rejected:** considered and not chosen.
- **Deprecated:** no longer recommended.
- **Superseded:** replaced by a newer ADR; link both ways.

## Checklist

- [ ] Decision is specific and actionable.
- [ ] Context includes forces and constraints.
- [ ] Tradeoffs and consequences explicit.
- [ ] Alternatives listed.
- [ ] Status and links current.
- [ ] Superseded ADRs cross-linked.

## Anti-patterns

- Writing ADR after the fact with no real decision.
- Editing accepted ADR to hide history; supersede instead.
- Missing consequences or rejected alternatives.
- Storing decisions only in chat/tickets.
