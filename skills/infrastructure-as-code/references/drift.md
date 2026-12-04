# Drift Detection

## Sources of drift

- Manual console changes, emergency hotfixes, out-of-band scripts.
- Provider behavior changes or failed partial applies.
- External systems modifying tags/resources.

## Controls

- Scheduled `plan`/drift detection in CI; alert on unexpected changes.
- GitOps/reconcile model where platform supports it.
- Restrict console write access; audit cloud admin actions.
- After emergency manual fix, codify in IaC and run full plan/apply.

## Response

1. Identify drift scope and actor/change source.
2. Assess security impact (public exposure, IAM, encryption, logging).
3. Reconcile: update IaC or revert resource to desired state.
4. Record incident/exception if emergency path used.
