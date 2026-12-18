---
name: angular
description: "Senior Angular guidance for standalone components, signals, templates and control flow, dependency injection, routing, forms, HTTP, SSR/hydration, testing, and migrations. Use when building, reviewing, or upgrading Angular applications and libraries."
---

# Angular

Framework-specific guidance for Angular. General browser, accessibility, and
performance policy belongs to `web-frontend`; HTML, CSS, and JavaScript rules
belong to `html`, `css`, and `javascript`; test strategy belongs to `testing`.
This skill complements repository rules; it does not replace them.

## Scope and boundaries

- **Owns:** Angular project structure, version-specific APIs, component and
  template mechanics, DI, signals/RxJS integration, routing, forms, HTTP,
  SSR/hydration, Angular testing utilities, build configuration, and upgrades.
- **Does not own:** general accessibility acceptance, Core Web Vitals policy,
  browser security theory, CSS layout fundamentals, JavaScript language rules,
  or backend authorization.
- **Detect first.** Read `package.json`, `angular.json`, `tsconfig`, SSR setup,
  and test tooling. Check the Angular major before recommending APIs. Do not
  suggest APIs newer than the project version.

## Operating contract

1. **Version gate.** Prefer modern standalone APIs and signals where the project
   supports them; keep NgModule patterns when the project targets them.
2. **Strict TypeScript.** Keep `strict`, strict templates, and no unchecked
   `any`. Run `ng build` and `ng test` as configured.
3. **Component boundaries.** One reason to change per component; move policy
   into services and pure functions; keep templates declarative.
4. **Signals first for local state.** Use `signal`, `computed`, and `effect` only
   for real side effects; interop with RxJS deliberately.
5. **RxJS lifecycle safety.** Use `takeUntilDestroyed`, `toSignal`, async pipe,
   or explicit cleanup; never leave subscriptions open.
6. **Accessibility is required.** Semantic HTML, labels, focus management,
   keyboard behavior, and live regions; use `web-frontend` for acceptance rules.
7. **Route and lazy-load deliberately.** Standalone routes, guards, resolvers,
   error handling, and preloading strategy.
8. **Validate forms.** Typed reactive forms where practical; server remains
   authoritative for validation and authorization.
9. **SSR correctness.** No browser globals during render; handle hydration,
   transfer state, and browser-only APIs in guarded lifecycle code.
10. **Test behavior.** Component tests with Testing Library/Angular TestBed,
    service tests, HTTP tests with mocks, and Playwright for journeys.
11. **Measure performance.** Budget bundle size, LCP/INP/CLS, and hydration
    cost; avoid unnecessary change detection work.
12. **Record evidence.** Commands, lint/typecheck/test/build results, and what
    was not verified.

## Project structure

- Prefer feature folders with clear presentation, domain, and data-access
  boundaries.
- Keep shared UI in a design-system or shared library only when it is genuinely
  reused.
- Use path aliases and enforce import boundaries.
- Separate environment configuration from code; never commit secrets.

## Components and templates

- Use standalone components and `imports` directly when supported.
- Keep inputs/outputs typed; prefer `input()`, `output()`, and model signals
  where the version supports them.
- Avoid heavy expressions in templates; precompute with signals or pipes.
- Use built-in control flow (`@if`, `@for`, `@switch`) when supported; otherwise
  use structural directives consistently.
- Always track items in `@for`/`*ngFor` by stable identity.
- Project content with `ng-content`; avoid brittle DOM queries.
- Do not access global state directly from templates.

## State and reactivity

- Local state: signals or component fields.
- Derived state: `computed`, pure pipes, or selectors; do not duplicate state.
- Effects: only for external synchronization (storage, logging, imperative APIs).
- Services: own shared state and I/O; expose read-only signals and explicit
  commands.
- RxJS: model streams explicitly, handle errors inside the stream, and clean up
  with `takeUntilDestroyed`.
- Avoid mixing signals and observables for the same value without a one-way
  source of truth.

## Dependency injection

- Provide services at the narrowest correct scope (`root`, route, component).
- Use injection tokens for configuration and test seams.
- Avoid service locators and circular dependencies.
- Keep constructors minimal; prefer `inject()` where the project uses it.

## Routing

- Lazy-load feature routes; protect with functional guards.
- Define typed route params and resolve data before rendering when needed.
- Handle not-found and error routes explicitly.
- Keep redirects allowlisted; never reflect untrusted URLs.
- Test navigation, guards, and deep links.

## Forms

- Choose typed reactive forms for complex flows; template-driven only for
  simple cases.
- Map server errors to fields and a summary; manage focus after submission.
- Validate on the client for UX; enforce the same rules on the server.
- Use `autocomplete`, correct input types, and accessible error associations.
- Prevent duplicate submits and show pending state.

## HTTP and data

- Keep HTTP calls in data-access services; map external payloads at the boundary.
- Handle errors, loading, empty, and retry states explicitly.
- Use interceptors for cross-cutting auth, correlation IDs, and error policy.
- Avoid storing secrets or long-lived tokens in `localStorage`.
- Cancel in-flight requests when navigating away.

## SSR and hydration

- Guard `window`, `document`, `localStorage`, and other browser globals.
- Use transfer state to avoid duplicate fetches.
- Keep server and client rendering deterministic.
- Test the SSR path, not only the client dev server.
- Review security headers, cookie handling, and auth on the server.

## Performance

- Track bundle budgets and lazy boundaries.
- Use `OnPush`/signals-compatible change detection patterns.
- Optimize images and fonts; defer non-critical scripts.
- Avoid layout thrashing and long template expressions.
- Measure with Lighthouse and real-user data before optimizing.

## Testing and tooling

- Unit/component: TestBed, spectator or Testing Library per project convention.
- HTTP: `HttpTestingController` or mocked services.
- E2E: Playwright for critical journeys and accessibility checks.
- Lint with Angular ESLint; run `ng build`, `ng test`, and the project's
  formatter before handoff.
- Keep CI order: install (lockfile) → lint → typecheck/build → unit → e2e → a11y →
  bundle budget → security scans.

## Migration and upgrades

- Read the official update guide for each major; use `ng update` in small steps.
- Check third-party peer dependencies and standalone migrations.
- Remove deprecated APIs deliberately; keep a rollback branch/tag.
- Re-run tests, SSR, and performance checks after each upgrade.

## Review checklist

- [ ] Angular major detected; APIs fit the target version.
- [ ] Components have clear boundaries; templates are declarative.
- [ ] Signals/RxJS have one source of truth and subscriptions are cleaned up.
- [ ] Accessibility, keyboard, and focus behavior verified.
- [ ] Routes, guards, lazy loading, and errors handled.
- [ ] Forms typed, accessible, and server-validated.
- [ ] SSR/hydration browser-global and transfer-state issues addressed.
- [ ] Bundle, CWV, and change-detection cost measured.
- [ ] Lint, typecheck, tests, build, and e2e evidence recorded.
- [ ] No secrets in source, templates, or client storage.

## Anti-patterns

- Subscribing without cleanup.
- Duplicating derived state across signals and RxJS.
- Business logic in templates or constructors.
- `any` to silence template/type errors.
- Direct DOM manipulation where bindings suffice.
- Ignoring SSR/hydration errors.
- Lazy-loading everything or nothing without measurement.
- Upgrading Angular and third-party libraries in one uncontrolled change.

## References

- `references/angular.md` - detailed Angular stack notes, version detection,
  templates, signals, DI, routing, forms, SSR, and testing.
- `web-frontend` for browser/UX policy.
- `html`, `css`, `javascript` for platform fundamentals.
- `i18n` for localization.
- `testing` for test strategy.
