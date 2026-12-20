---
name: testing
description: "Guidance for writing and running automated acceptance and end-to-end tests derived from acceptance criteria in any repository. Covers choosing the right test level, writing stable tests against user-visible behavior, test data isolation, anti-flakiness rules, and local-only execution using the project's existing tooling (e.g., Playwright, Cypress, JUnit5, Mockito, Microcks, RSpec, Pytest, or API integration/contract tests). Use in the QA role or whenever adding tests that prove acceptance criteria across components, screens, or services."
---

# Testing

Guidance for automated acceptance and end-to-end tests derived from acceptance criteria. Complements `quality-assurance`, `local-first`, `engineering-practices`, and `docs`; does not replace them. Security and privacy test scenarios are co-designed with `security` and `privacy`.

## Operating contract

1. **Detect the stack first.** Read package/build/test config and CI. Use `scripts/detect-test-stack.sh`. Use the project's existing tooling and commands.
2. **Derive tests from acceptance criteria.** Every AC maps to at least one automated test or an explicitly justified manual check.
3. **Choose the lowest reliable level.** Prove the AC at unit/component/integration/contract level when possible; reserve E2E for critical cross-component journeys.
4. **Test user-visible behavior.** Assert observable outcomes, contracts, and side effects; avoid coupling to implementation details.
5. **Isolate test data.** Deterministic, independent, parallel-safe. No production data, PII, or secrets.
6. **Eliminate flakiness at root cause.** No arbitrary sleeps; no blind retries.
7. **Run locally/offline.** Use local services/containers/mocks. Report missing tools; do not install without approval.
8. **Record evidence.** Commands, results, AC coverage, gaps, flakes, and not-run checks.

## Acceptance criteria to tests

- Parse Given/When/Then: actor, precondition, action, observable outcome.
- Cover happy path, negative path, boundaries, permissions/authz, errors, and regressions.
- Keep one behavior per test; name tests by behavior.
- Build traceability: `AC -> test level -> test file/case -> status`.
- If AC is ambiguous, record assumption or blocking question before encoding it as truth.
- Details: `references/acceptance-criteria.md`.

## Choose the right test level

| Level | Proves | Use when | Avoid when |
|---|---|---|---|
| Unit | Pure logic, rules | Fast feedback, many cases | Needs real wiring |
| Component/slice | One UI/API/data slice | Framework behavior matters | Cross-service journey |
| Integration | Real wiring, DB, queues | Persistence/contracts/migrations | Simple pure logic |
| Contract | Provider/consumer/schema | Service boundaries, APIs, messages | Internal-only behavior |
| E2E/acceptance | Critical user journey | Cross-component value/risk | Can be proven lower |

Default to pyramid/trophy shape: many fast tests, fewer integration, minimal E2E. Details: `references/test-levels.md`.

## Stable user-visible tests

- Prefer role/label/text/data-testid only as last resort; avoid brittle CSS/XPath.
- Use web-first assertions/auto-wait; never `sleep`/fixed timeout as synchronization.
- Assert what the user/system can observe: rendered state, API response, DB effect, emitted event.
- Control nondeterminism: clock, randomness, locale/time zone, animation, network.
- Keep tests independent and order-agnostic. Details: `references/stable-tests.md`.

## Test data isolation

- Create unique data per test; use factories/builders/fixtures deliberately.
- Isolate DB state with transactions, truncation, ephemeral schema, or containers.
- Isolate auth/session state; avoid shared accounts in parallel runs.
- Clean up files, queues, caches, and external mocks.
- Use synthetic data only. Details: `references/test-data-isolation.md`.

## Anti-flakiness

- Common causes: timing, async races, shared state, order dependence, network, time zones, animations, resource contention.
- Fix root cause; do not mask with retries.
- Quarantine only with owner, issue, expiry, and visibility; never hide from CI signal.
- Retries only for known external flake with tracking.
- Capture traces/screenshots/logs/artifacts on failure. Details: `references/anti-flakiness.md`.

## Local-only execution

- Prefer project-defined commands from README, Makefile, package scripts, task runners, CI.
- Run offline by default: local DB/container, mock/stub external APIs, MiniStack for AWS.
- No live third-party calls in default suite; no production data; no remote env mutation.
- If tools/services are missing, report as not run and suggest install/start command; do not install without approval.
- Run targeted tests first, then broader suite as appropriate. Details: `references/local-execution.md`.

## QA role

- Read spec/AC, inspect codebase, define traceability, select level, design cases, implement, run locally, triage failures/flakes, report gaps.
- Sign-off requires: AC coverage, evidence, known gaps/risks, and honest not-run/flaky reporting.
- Details: `references/qa-role.md`.

## Tool routing

| Tool | Reference | Use |
|---|---|---|
| Playwright | `references/playwright.md` | Browser E2E/acceptance, a11y, visual, traces |
| Cypress | `references/cypress.md` | Browser E2E/component, intercepts, sessions |
| JUnit 5 + Mockito | `references/junit5-mockito.md` | Java unit/slice/integration |
| Microcks | `references/microcks.md` | API/AsyncAPI contract mocks and tests |
| RSpec | `references/rspec.md` | Ruby/Rails request/system/model tests |
| Pytest | `references/pytest.md` | Python unit/integration/API tests |
| API integration/contract | `references/api-contracts.md` | HTTP/API/schema/consumer-provider contracts |

Cross-references: `web-frontend/references/testing-playwright.md`, `web-backend/references/testing.md`, `java/references/testing.md`, `spring/references/testing-recipes.md`, `quality-assurance`, `local-first`.

## Review checklist

- [ ] Every relevant AC mapped to a test or justified gap.
- [ ] Test level is the lowest reliable one.
- [ ] Assertions target user-visible behavior/contracts.
- [ ] Data isolated; deterministic; no sleeps/shared state.
- [ ] External services mocked or local; no prod data.
- [ ] Commands run locally with evidence; not-run/flaky/pre-existing failures reported honestly.
- [ ] Docs/report updated as needed.

## References

- `references/acceptance-criteria.md` - AC parsing, traceability, coverage.
- `references/test-levels.md` - level selection and pyramid.
- `references/stable-tests.md` - stable locators/assertions.
- `references/test-data-isolation.md` - isolation and cleanup.
- `references/anti-flakiness.md` - flake diagnosis and policy.
- `references/local-execution.md` - local/offline commands and tooling.
- `references/qa-role.md` - QA workflow and sign-off.
- `references/playwright.md`, `references/cypress.md`, `references/junit5-mockito.md`, `references/microcks.md`, `references/rspec.md`, `references/pytest.md`, `references/api-contracts.md`.
