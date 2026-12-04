# Angular

## Version-aware

Detect Angular major in `package.json`/`angular.json`. Prefer modern Angular (17+): standalone components, signals, control flow, built-in SSR/hydration improvements. Do not suggest APIs newer than the project version.

## Architecture

- Standalone components by default in modern Angular; NgModules only where project uses them.
- Feature-based structure; lazy-load routes; keep components small and presentational where possible.
- Smart/container components handle data; dumb components render inputs/outputs.

## Reactivity

- Signals for local/UI state; `computed` for derived values; `effect` sparingly for side effects.
- RxJS for async streams, HTTP, router events, complex composition.
- `takeUntilDestroyed()`/`DestroyRef` for subscription cleanup.
- Avoid manual `subscribe` in components when `async` pipe or signal interop works.

## Forms

- Typed reactive forms preferred for complex forms; template-driven acceptable for simple cases.
- Centralize validators; show accessible errors and focus management.
- Use `ControlValueAccessor` for reusable custom controls with proper labels/ARIA.

## Templates and a11y

- Use Angular control flow (`@if`, `@for`, `@switch`) in modern versions.
- Angular strict template checks; avoid `$any` unless justified.
- Use CDK a11y primitives (`FocusTrap`, `LiveAnnouncer`, `cdkTrapFocus`) where helpful.
- Do not bypass sanitization with `bypassSecurityTrust*` unless reviewed and safe.

## Routing/SSR

- Lazy routes; route guards/resolvers with clear UX.
- Angular SSR/hydration: avoid direct DOM/browser APIs during server render; use `isPlatformBrowser`.
- Manage title/meta with `Title`/`Meta` services.

## i18n

- Angular i18n (`@angular/localize`) or runtime i18n library per project; be consistent.
- Handle pluralization, locale formats, RTL layout.

## Testing

- Unit: Jest/Vitest/Karma per project; TestBed for component integration.
- E2E: Playwright. Use `getByRole` locators; test hydration/SSR behavior when relevant.
- ESLint Angular rules, template accessibility lint.
