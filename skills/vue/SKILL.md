---
name: vue
description: "Senior Vue.js guidance for Composition API, reactivity, components, props and events, Pinia, Vue Router, forms, data fetching, Nuxt SSR/hydration, testing, and migration. Use when building, reviewing, or upgrading Vue or Nuxt applications."
---

# Vue.js

Framework-specific guidance for Vue and Nuxt. General browser, accessibility,
and performance policy belongs to `web-frontend`; HTML/CSS/JavaScript rules
belong to `html`, `css`, and `javascript`; test strategy belongs to `testing`.

## Scope and boundaries

- **Owns:** Vue project structure, version-specific APIs, reactivity,
  components, Composition API, Pinia, Vue Router, forms, data fetching,
  Nuxt SSR/hydration, Vue testing, build tooling, and upgrades.
- **Does not own:** general accessibility acceptance, CWV policy, CSS layout
  fundamentals, ECMAScript semantics, backend authorization, or i18n theory.
- **Detect first.** Read `package.json`, lockfile, `vite.config`, Nuxt config,
  `tsconfig`, and test tooling. Check the Vue/Nuxt major before advising.

## Operating contract

1. **Version gate.** Vue 3 Composition API is the default for new code; keep
   Options API when the project or a legacy component depends on it.
2. **TypeScript where supported.** Use `<script setup lang="ts">`, typed props,
   typed emits, and typed stores.
3. **Single source of truth.** Derive state with `computed`; use `watch` only
   for side effects; avoid duplicating state.
4. **Component contracts.** Explicit props, emits, slots, and `v-model`
   contracts; one reason to change per component.
5. **Accessibility required.** Semantic templates, labels, focus, keyboard, and
   live regions; use `web-frontend` for acceptance rules.
6. **Server remains authoritative.** Client validation is UX; validate and
   authorize again on the server.
7. **SSR correctness.** Guard browser APIs, keep server and client render
   deterministic, and handle hydration mismatches.
8. **Route deliberately.** Lazy loading, guards, error/not-found handling, and
   typed route params.
9. **Test behavior.** Vitest + Vue Test Utils/Testing Library for components,
   Playwright for journeys, and a11y checks.
10. **Measure performance.** Bundle size, LCP/INP/CLS, hydration cost, and
    unnecessary reactivity.
11. **Record evidence.** Commands, versions, lint/type/test/build results, and
    what was not verified.

## Components

- Prefer `<script setup>` for concise, typed components.
- Declare props with types and defaults; validate runtime inputs when needed.
- Declare emits explicitly; do not mutate props.
- Use slots for composition; avoid brittle `$refs` chains.
- Keep templates declarative; move complex logic into composables/pure functions.
- Use `v-for` with a stable `:key`.
- Avoid `v-html` unless the content is sanitized and necessary.
- Keep global components rare; import explicitly.

## Reactivity and composables

- `ref` for primitives, `reactive` for object graphs when appropriate; do not
  mix both for the same state.
- `computed` for derived values; never mutate inside a computed.
- `watch`/`watchEffect` for side effects only; clean up timers, listeners, and
  subscriptions with `onCleanup`/`onUnmounted`.
- Reuse logic in composables named `useX`, with explicit inputs and outputs.
- Use `shallowRef`/`markRaw` for large non-reactive objects when measured.
- Cancel async work with `AbortController` and handle stale responses.

## State

- Local component state first; lift only when shared.
- Pinia for application state: one store per domain, typed state, actions for
  writes, getters for derived values.
- Keep server data separate from UI state; use a data-fetching layer rather than
  copying everything into Pinia.
- Persist only non-sensitive, necessary state; never tokens or personal data in
  `localStorage`.

## Routing

- Use Vue Router or Nuxt file-based routing deliberately.
- Lazy-load route components; handle loading, error, and not-found routes.
- Guard authentication with server-backed authorization, not only client guards.
- Validate and type route params; do not reflect untrusted values into HTML.
- Preserve scroll/focus behavior on navigation.

## Forms and data fetching

- Use accessible labels, error associations, and focus management.
- Prefer a schema library for client validation; share rules with the server.
- Handle loading, empty, error, and retry states; prevent duplicate submits.
- Use composables/`useFetch` for requests, with cancellation and caching rules.
- Do not expose secrets through `import.meta.env` or client runtime config.

## Nuxt SSR

- Guard `window`/`document`/`localStorage`; use `onMounted` or client-only
  components where appropriate.
- Keep server and client render deterministic; fix hydration warnings instead
  of suppressing them.
- Use `useAsyncData`/`useFetch` for SSR-safe data and define caching keys.
- Set security headers and review server routes separately.
- Test the production SSR build, not only the SPA dev server.

## Performance

- Split routes and heavy components; measure bundle output.
- Avoid deep reactive graphs and unnecessary watchers.
- Optimize images/fonts; defer non-critical scripts.
- Measure CWV before/after; keep a baseline.
- Review Nuxt payload size and hydration cost.

## Testing and tooling

- Vitest + Vue Test Utils or Testing Library for units/components.
- Pinia and router tests with explicit mocks.
- Playwright for journeys, keyboard, and a11y.
- ESLint with `eslint-plugin-vue` and accessibility rules; `vue-tsc` for types.
- CI: install (lockfile) → lint → typecheck → unit → build → e2e → a11y →
  bundle budget → security scans.

## Migration

- Read the Vue/Nuxt upgrade guide; migrate one major at a time.
- Prefer the official migration helpers and codemods where available.
- Remove deprecated APIs deliberately; keep a rollback tag.
- Re-test SSR, hydration, router, and Pinia after each step.

## Review checklist

- [ ] Vue/Nuxt major detected; APIs fit the target.
- [ ] Props/emits/slots typed and documented; no prop mutation.
- [ ] One source of truth; watchers only for side effects; cleanup present.
- [ ] Accessibility, keyboard, and focus verified.
- [ ] Routes, guards, lazy loading, and errors handled.
- [ ] Forms accessible and server-validated.
- [ ] SSR/hydration deterministic; browser globals guarded.
- [ ] Bundle/CWV measured; no avoidable reactivity cost.
- [ ] Lint, typecheck, unit, build, and e2e evidence recorded.
- [ ] No secrets in client config or storage.

## Anti-patterns

- Mutating props or computed values.
- Duplicating state between props, Pinia, and local refs.
- `v-html` with untrusted content.
- Watchers that trigger other watchers indefinitely.
- Client-only authorization.
- Ignoring hydration warnings.
- Loading Pinia for data that belongs to a fetch cache.
- Global components and mixins hiding dependencies.

## References

- `references/vue.md` - detailed Vue/Nuxt notes.
- `web-frontend` for browser/UX policy.
- `html`, `css`, `javascript` for platform fundamentals.
- `i18n` for localization.
- `testing` for test strategy.
- `pwa` for installability and offline behavior.
