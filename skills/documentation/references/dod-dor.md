# DoD / DoR

## Purpose

Definition of Ready (DoR) and Definition of Done (DoD) make work intake and completion explicit. They are team agreements, not bureaucracy.

## When to use

- Team/project working agreements
- Backlog refinement and sprint/flow readiness
- PR/MR/release completion criteria

## Definition of Ready (DoR)

Work is ready when it can be started without avoidable ambiguity.

Typical DoR checklist:

- [ ] Problem and value clear
- [ ] Scope and non-goals understood
- [ ] Acceptance criteria testable
- [ ] Dependencies identified
- [ ] Risks/constraints known
- [ ] Design/spec/UX input available if needed
- [ ] Test/data/environment needs known

## Definition of Done (DoD)

Work is done when it is deliverable and supportable.

Typical DoD checklist:

- [ ] Acceptance criteria met
- [ ] Code/config reviewed as required
- [ ] Tests added/updated and passing locally as applicable
- [ ] Docs updated (README, spec, runbook, changelog, API, etc.)
- [ ] Security/observability/rollback considered
- [ ] CI checks pass or exceptions recorded
- [ ] No secrets/debug leftovers
- [ ] Deployment/release notes/hand-off complete if applicable

## Guidelines

- Tailor by work type: bug, feature, infra, docs, incident.
- Keep checklists short and enforceable.
- Link AC to tests/evidence; see `quality-assurance` and `testing`.
- DoR/DoD should be visible in repo/team docs and reviewed periodically.

## Template

```markdown
# Definition of Ready / Done

## DoR
- [ ] ...

## DoD
- [ ] ...

## Exceptions
- Document reason, owner, and follow-up.
```

## Anti-patterns

- Checkbox theater: checked but not true.
- Overly long lists nobody uses.
- No exception process.
- DoD that ignores docs, tests, or rollback.
