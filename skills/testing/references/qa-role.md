# QA Role Workflow

## Workflow

1. **Understand AC/spec.** Clarify ambiguous criteria; identify risks.
2. **Inspect codebase.** Find affected flows, existing tests, test commands, fixtures.
3. **Plan coverage.** Build AC traceability matrix; select levels.
4. **Design cases.** Happy/negative/boundary/permission/error/regression.
5. **Implement tests.** Stable, isolated, behavior-focused.
6. **Run locally.** Targeted first, then broader suite; capture evidence.
7. **Triage.** Product bug vs test bug vs environment/flake; report honestly.
8. **Report.** Coverage, evidence, gaps, risks, not-run checks.

## Sign-off checklist

- [ ] Relevant ACs mapped to tests or justified gaps.
- [ ] Critical journeys covered at appropriate level.
- [ ] Tests deterministic and isolated.
- [ ] Local commands run and recorded.
- [ ] Failures/flakes/pre-existing issues reported clearly.
- [ ] No production data/secrets used.

## Report template

```markdown
## Acceptance criteria coverage
| AC | Test | Level | Status |

## Tests added/updated
## Checks run
## Checks not run
## Gaps and risks
## Flaky/pre-existing failures
```