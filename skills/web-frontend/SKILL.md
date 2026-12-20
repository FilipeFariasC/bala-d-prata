---
name: web-frontend
description: "Senior frontend policy for browser UI: accessibility/ARIA (WCAG 2.2), Core Web Vitals, SEO, performance budgets, forms and client-side Zod validation, XSS/CSRF handling, reactive patterns, Hotwire/Turbo/Stimulus integration, Playwright, linting/type-checking, and CI/CD. Routes HTML/CSS/JavaScript, Angular/Vue/Svelte/Tailwind, i18n, PWA, Web Components, and backend work to their focused skills. Use when building or reviewing web frontends."
---

# Web Frontend

Senior guidance for frontend development and review. This skill complements
repository rules; it does not replace them. Apply `core-design-values`,
`engineering-practices`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the stack before advising.** Read `package.json`, lockfile,
   `tsconfig`, framework config, Tailwind config, lint/test/CI config, and SSR
   mode. `scripts/detect-frontend-stack.sh` can help.
2. **Apply the version gate.** Do not suggest APIs newer than the project
   target. Detect Angular/Vue/Svelte/Tailwind majors and adjust.
3. **Semantic HTML and accessibility first.** Native elements before ARIA;
   WCAG 2.2 AA baseline. Keyboard, focus, and screen-reader behavior are required.
4. **Client validation is UX; server is authoritative.** Validate at UI
   boundaries with Zod; never treat client checks as security.
5. **Measure performance with data.** Track LCP/INP/CLS at p75; set budgets.
6. **Test user-visible behavior.** Playwright for critical journeys; unit tests
   for logic. Include a11y checks.
7. **Route deep policy.** Use `devsecops`/`ci-cd-security` for supply-chain and
   pipeline hardening; `web-backend` for server enforcement.
8. **Record evidence.** Commands, metrics, budgets, exceptions, and what was not tested.

## Semantic HTML and accessibility

- Use native elements: `button`, `a`, `label`, `input`, `select`, `dialog`,
  `nav`, `main`, `header`, `footer`, `section`.
- One `h1` per page; logical heading order; landmarks; skip link.
- Full keyboard operability; visible focus; no `div` click handlers; no positive
  `tabindex`.
- Forms: explicit labels, help/errors via `aria-describedby`, `aria-invalid`,
  error summary, no placeholder-only labels.
- ARIA only when native semantics are insufficient; correct roles/states; no
  redundant ARIA.
- Async updates: `aria-live`/status roles; focus management for dialogs, route
  changes, and validation errors.
- Contrast 4.5:1 normal text; target size; reduced motion; zoom/reflow; no
  color-only meaning. Details: `references/semantic-html-accessibility.md`.

## Forms and client validation

- Validate UI boundaries with Zod: forms, URL/query, `localStorage`,
  `postMessage`, third-party responses, SSR hydration props.
- Share schemas with backend where possible; infer TS types from schemas.
- Parse once at boundary; `.strict()`/size limits/allowlists; normalize before validate.
- Map errors to safe, localized user messages; keep field-level and summary errors.
- File inputs: type/size/count checks in UI; server enforces for real.
- Progressive enhancement: forms should work without JS when the stack supports it.
  Details: `references/forms-validation.md`, `references/api-client.md`.

## i18n and localization

- Load the `i18n` skill for locale negotiation, ICU messages, pluralization,
  CLDR formatting, time zones, RTL/bidi, routing, and testing rules.
- This skill owns only the frontend integration: `lang`/`dir` markup, localized
  metadata, message loading, and UI layout under text expansion.
- Set `<html lang>` and `dir`; support RTL layout and mirroring.
- Use `Intl` APIs for dates, numbers, plurals, relative time, lists, and sorting.
- Pseudo-localize and test long translations before shipping.

## Performance and Core Web Vitals

- p75 targets: LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1.
- Measure lab (Lighthouse/WebPageTest) and field (RUM/`web-vitals`); budgets by route/device.
- Optimize critical path: SSR/SSG/streaming/hydration strategy as appropriate.
- Images: modern formats, `srcset`/`sizes`, dimensions, lazy below fold, LCP priority.
- Fonts: subset, `font-display`, preload only critical; avoid layout shift.
- JS: code split, tree shake, defer non-critical, review third-party scripts.
- Reserve space for async content; reduce long tasks for INP.
  Details: `references/performance-core-web-vitals.md`.

## SEO

- Crawlable semantic content; SSR/SSG/prerender for SEO-critical pages.
- Unique title/description; canonical; robots; sitemap; correct status codes.
- JSON-LD structured data only for visible, accurate content.
- Open Graph/Twitter metadata; localized metadata and `hreflang`.
- Avoid cloaking and client-only critical content. Details: `references/seo.md`.

## Browser security

- **XSS:** contextual encoding; avoid raw HTML sinks (`innerHTML`, `v-html`,
  `{@html}`, `dangerouslySetInnerHTML`); sanitize rich text with maintained libs;
  CSP nonce/hash; Trusted Types where supported.
- **CSRF:** include CSRF token/header as backend requires; `SameSite` cookies;
  do not use GET for state changes.
- **Cookies/storage:** no secrets in `localStorage`; prefer `HttpOnly` cookies for
  sessions; clear on logout.
- **Third-party scripts:** minimize, sandbox/allowlist, SRI where possible.
- **Navigation:** allowlist redirects; `rel="noopener"` for external targets.
  Details: `references/browser-security.md`.

## Reactive patterns

- Single source of truth; derive state; effects only for side effects.
- Cancel async work (`AbortController`, framework cleanup); handle races/stale responses.
- Keep framework state in the framework's own primitive; load `angular`, `vue`,
  or `svelte` for version-specific reactivity rules.
- SSR/hydration: avoid browser-only APIs during render; match server/client state.
  Details: `references/reactive-patterns.md`.

## Hotwire/Turbo/Stimulus (Rails frontend)

- Turbo Drive/Frames/Streams for progressive enhancement; preserve focus/scroll.
- Announce dynamic updates with `aria-live`; manage focus after stream replacements.
- Stimulus controllers for keyboard, focus trap, ARIA state, and cleanup.
- Turbo forms: accessible validation errors, disabled states, idempotent submits.
- For full-stack Rails tasks, load `rails` and `ruby` for server conventions.
  Details: `references/hotwire-turbo-stimulus.md`.

## Testing with Playwright

- E2E for critical journeys; component/API tests for faster feedback.
- User-facing locators: `getByRole`, `getByLabel`, `getByText`; no brittle CSS/XPath.
- Web-first assertions and auto-waiting; no arbitrary sleeps.
- Fixtures/page objects; isolated data; auth storage state; mock external services.
- A11y checks with axe; keyboard/focus assertions; visual snapshots for stable UI.
- CI: sharding, browser cache, traces/video on failure. Details:
  `references/testing-playwright.md`.

## Tooling and CI/CD

- TypeScript strict; `tsc --noEmit`; no unchecked `any`.
- ESLint flat config + typescript-eslint + framework + a11y + import/promise rules.
- Prettier, Stylelint, Tailwind lint plugin.
- Framework checks: `vue-tsc`, `svelte-check`, Angular strict templates/build.
- CI: install(lockfile) → lint → typecheck → unit → build → Playwright → a11y →
  Lighthouse/bundle budget → security scans. Details: `references/tooling-ci.md`.

## Skill routing

| Need | Load |
|---|---|
| HTML semantics, forms, media, embedding | `html` |
| Cascade, layout, responsive, theming | `css` |
| Language, DOM, async, browser APIs | `javascript` |
| Angular | `angular` |
| Vue/Nuxt | `vue` |
| Svelte/SvelteKit | `svelte` |
| Tailwind | `tailwind` |
| Localization | `i18n` |
| Rails Hotwire/Turbo/Stimulus | `rails` + this skill |
| Custom elements, Shadow DOM, Web Components | `web-components` |
| PWA, service worker, offline, installability, push, background sync | `pwa` |
| Security controls (XSS, CSP, supply chain, secrets) | `security` |
| Personal data in UI state, analytics, consent UI | `privacy` |
| Express/NestJS/Rails server | `web-backend` (+ `nestjs`/`rails`) |

This skill owns cross-cutting frontend policy. Framework and platform skills
own their mechanics; do not duplicate their rules here.

## Review checklist

- [ ] Semantic HTML; keyboard/focus/a11y verified; no invalid/redundant ARIA.
- [ ] Forms have labels, errors, focus management, and server-authoritative validation.
- [ ] i18n/RTL/lang/dir and localized metadata handled.
- [ ] CWV budgets measured; no avoidable CLS/long tasks/oversized bundles.
- [ ] No raw HTML sinks or unsafe third-party script patterns.
- [ ] CSRF/cookies/storage handled safely.
- [ ] Playwright covers critical journeys; a11y checks included.
- [ ] Lint/typecheck/build/tests pass in CI with evidence.
