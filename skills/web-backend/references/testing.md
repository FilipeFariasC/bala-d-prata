# Backend Testing

## Levels

- **Unit:** pure logic, validators, services with fakes.
- **Request/integration:** HTTP routing, validation, authz, status codes, error envelope, DB behavior.
- **Contract:** OpenAPI/schema tests; consumer/provider contracts where needed.
- **System/E2E:** critical user flows; Playwright or Capybara depending on stack.

## Practices

- Deterministic tests: fixed clock, seeded randomness, no sleeps, isolated state.
- DB isolation: transaction rollback or truncation strategy; clean fixtures/factories.
- Test authz (401/403), validation (422), not-found, conflict, and idempotency.
- Test jobs/mailers/webhooks/retries with fakes/adapters.
- Mock external HTTP at boundary; do not mock internal logic you need to verify.

## Security and regressions

- Add regression test for every bug fix.
- Test CSRF protection, CORS behavior, rate limits, and mass-assignment defenses as applicable.
- Include negative tests for IDOR/object-level authorization.

## CI

- Run unit/integration in CI; E2E smoke on critical paths.
- Publish test reports; fail on flaky tests, don't retry blindly.
- Use ephemeral DB/services (containers) for integration tests per `local-first`.
