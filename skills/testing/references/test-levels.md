# Test Levels

## Decision table

| If the AC is about... | Prefer | Notes |
|---|---|---|
| Pure rule/calculation/validation | Unit | Fast, many edge cases |
| Component rendering/interaction | Component/slice | UI component or controller slice |
| DB query/migration/transaction | Integration | Real DB/container |
| API schema/consumer-provider compatibility | Contract | OpenAPI/Pact/Microcks |
| Critical user journey across UI+API+data | E2E/acceptance | Minimal, high value |
| Async job/message/retry/idempotency | Integration/contract | Real queue or local emulator |

## Pyramid guidance

- Many unit tests: fast, deterministic, broad case coverage.
- Some integration/slice tests: real wiring, boundaries, persistence.
- Few E2E tests: critical paths, smoke, business-critical acceptance.

Avoid duplicating the same case at every level. If an E2E covers it, do not also add the same slow E2E variant unless risk justifies.

## Mocking boundary

- Mock external systems: third-party APIs, payment, email/SMS, cloud services.
- Prefer real local dependencies for DB/queue when feasible (containers).
- Do not mock the unit under test or internal implementation details.
- For contracts, verify schema/behavior at boundary, not internal calls.

## Selection checklist

- Can it fail for the right reason at a lower level?
- Is the failure signal actionable?
- Is setup cost proportional to risk?
- Will it be stable in CI/local?
- Does it prove the AC's observable outcome?