# Testing with Playwright

## Scope

- E2E for critical user journeys: auth, checkout, forms, permissions, key workflows.
- Use component tests or unit tests for logic that doesn't need full browser flow.

## Locators and assertions

- Prefer user-facing locators: `getByRole`, `getByLabel`, `getByPlaceholder`, `getByText`, `getByTestId` as last resort.
- Avoid brittle CSS/XPath tied to layout.
- Use web-first assertions (`await expect(locator).toBeVisible()`); no manual sleeps.
- Assert accessible names/roles where meaningful.

## Test design

- Isolate tests; no order dependence; deterministic data.
- Use fixtures and page objects/helpers sparingly for readability.
- Auth: use `storageState` or API setup; avoid logging in through UI in every test.
- Mock external third-party APIs; do not mock the app under test unless intentional.
- Cover error, empty, loading, and permission-denied states for critical flows.

## Accessibility

- Integrate `@axe-core/playwright` for automated checks on key pages/states.
- Add keyboard tests: tab order, focus visible, Escape closes dialog, Enter/Space activates controls.
- Verify focus management after route changes, form errors, and modal close.

## Visual/regression

- Visual snapshots for stable components/pages; mask dynamic content.
- Update snapshots intentionally; review diffs.

## CI

- Install browsers with `playwright install --with-deps` in CI image.
- Shard tests for speed; collect traces/screenshots/videos on failure.
- Retry only for known flakiness with tracking; fix root cause.
- Publish HTML report as artifact.
