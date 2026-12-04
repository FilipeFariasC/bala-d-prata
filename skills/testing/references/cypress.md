# Cypress

## When to use

- Browser E2E or component tests in projects already using Cypress.
- Good for app-centric flows with strong debugging UI.

## Patterns

- Prefer `cy.findByRole`/Testing Library queries if installed; otherwise stable `data-cy`/semantic selectors.
- Avoid brittle CSS selectors and arbitrary `cy.wait(ms)`.
- Use `cy.intercept()` for external/network control; wait on aliases.
- Use `cy.session()` for auth caching; keep session isolated.
- Control clock with `cy.clock()`/`cy.tick()` for time-dependent UI.

## Data isolation

- Reset DB/state via API/task before tests; avoid UI setup for all data.
- Use unique data; clean side effects.
- Avoid depending on previous spec order.

## Local commands

```sh
npx cypress run
npx cypress open
npx cypress run --spec "cypress/e2e/checkout.cy.ts"
```

Use project scripts if present.

## Flakiness

- Do not retry blindly; fix race conditions.
- Use Cypress retries only as temporary quarantine with tracking.
- Assert final user-visible state; avoid chaining through unstable intermediate DOM.