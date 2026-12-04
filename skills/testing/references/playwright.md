# Playwright

## When to use

- Browser acceptance/E2E for critical user journeys.
- Cross-browser smoke, accessibility checks, visual regression, trace debugging.

## Patterns

- Locators: `getByRole`, `getByLabel`, `getByText`; `getByTestId` last.
- Web-first assertions: `await expect(locator).toBeVisible()`.
- No `waitForTimeout`; wait for UI/API condition.
- Isolate tests; use fixtures and `storageState` for auth.
- Mock external third-party APIs with `page.route` when appropriate; do not mock app under test.
- Capture trace/screenshot/video on failure.

## Local commands

```sh
npx playwright test
npx playwright test tests/checkout.spec.ts --project=chromium
npx playwright test --ui
npx playwright show-report
```

Use project scripts if present (`npm run test:e2e`).

## CI/local stability

- Install browsers: `npx playwright install --with-deps` in CI image.
- Freeze viewport/locale/timezone where needed.
- Disable animations for visual tests.
- Shard large suites; keep critical smoke small.

## Cross-reference

For full frontend Playwright guidance, see `web-frontend/references/testing-playwright.md`. This skill adds AC traceability, test-level selection, and isolation/flakiness policy.