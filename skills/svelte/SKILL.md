---
name: svelte
description: "Senior Svelte and SvelteKit guidance for runes or stores, components, reactivity, routing, load functions, form actions, SSR/adapters, testing, and migration. Use when building, reviewing, or upgrading Svelte or SvelteKit applications."
---

# Svelte

Framework-specific guidance for Svelte and SvelteKit. General frontend policy
belongs to `web-frontend`; HTML/CSS/JavaScript rules belong to `html`, `css`, and
`javascript`; test strategy belongs to `testing`.

## Scope and boundaries

- **Owns:** Svelte component mechanics, reactivity (runes or stores),
  SvelteKit routing/load/actions/hooks, SSR and adapters, Svelte testing, build
  configuration, and upgrades.
- **Does not own:** general accessibility acceptance, CWV policy, CSS layout
  fundamentals, backend authorization, or i18n theory.
- **Detect first.** Read `package.json`, `svelte.config.js`, Vite config,
  `tsconfig`, and test tooling. Check Svelte/SvelteKit majors; Svelte 5 runes
  differ from Svelte 4 stores.

## Operating contract

1. **Version gate.** Use runes (`$state`, `$derived`, `$effect`, `$props`) for
   Svelte 5; use stores and `export let` patterns for Svelte 4.
2. **TypeScript where configured.** Type props, events, load data, and actions.
3. **Single source of truth.** Derive with `$derived` or stores; use effects only
   for external synchronization.
4. **Component contracts.** Explicit props, snippets/slots, events, and
   bindings; no hidden stores.
5. **Accessibility required.** Semantic markup, labels, focus, keyboard, and
   live regions; use `web-frontend` for acceptance rules.
6. **Server is authoritative.** Form actions and endpoints validate and
   authorize on the server; client validation is UX.
7. **SSR correctness.** No browser globals during render; use `browser` from
   `$app/environment` or `onMount`; keep server/client output deterministic.
8. **Route and load deliberately.** Define `+page`, `+layout`, `+server`,
   `+error`, deps, invalidation, and caching behavior.
9. **Test behavior.** Vitest + Testing Library for components, Playwright for
   journeys, and a11y checks.
10. **Measure performance.** Bundle/hydration cost, LCP/INP/CLS, and payload size.
11. **Record evidence.** Commands, versions, lint/type/test/build results, and
    what was not verified.

## Components and reactivity

- Use `$props()` and typed props in Svelte 5; `export let` in Svelte 4.
- Keep `$effect` for DOM/browser/external sync, with cleanup; never use it to
  derive state.
- Use snippets/render tags or slots for composition.
- Avoid mutating props and shared module state.
- Key each blocks by stable identity.
- Prefer `{@html}` only for sanitized, trusted content.
- Bind to form elements deliberately; validate bound values.

## SvelteKit

- Keep server-only code in `+page.server.ts`/`+server.ts`/`$lib/server`; never
  import secrets into client modules.
- Use `load` for data with explicit dependencies; handle errors with `error()`
  and redirects with `redirect()`.
- Use form actions for progressive enhancement; validate with a schema on the
  server and return field errors.
- Set `hooks.server.ts` for auth, security headers, and request policy with clear
  ordering.
- Define adapter and deployment target; test the built SSR output.
- Configure `csrf`/cookie settings deliberately; use secure cookies.

## SSR and hydration

- Guard `window`, `document`, and `localStorage`.
- Avoid non-deterministic values during render (time, random).
- Test with JavaScript disabled for essential content where applicable.
- Review hydration warnings instead of suppressing them.

## Performance

- Split heavy routes/components; measure output.
- Stream where the adapter supports it.
- Optimize images/fonts and payload data returned from load functions.
- Avoid unnecessary reactive graphs and large stores.
- Measure CWV and SvelteKit payload before/after.

## Testing and tooling

- Vitest + Testing Library for components.
- Playwright for critical journeys, forms, keyboard, and a11y.
- `svelte-check` for diagnostics; ESLint + Prettier.
- CI: install (lockfile) → lint → check → unit → build → e2e → a11y → bundle
  budget → security scans.

## Migration

- Read the Svelte 4 → 5 and SvelteKit migration guides.
- Migrate component-by-component; run both test suites while in transition.
- Replace stores with runes deliberately, not mechanically.
- Keep a rollback tag and re-test SSR after adapter changes.

## Review checklist

- [ ] Svelte/SvelteKit major detected; runes vs stores consistent.
- [ ] Props typed; no prop mutation; effects cleaned up.
- [ ] Accessibility, keyboard, and focus verified.
- [ ] Server-only code isolated from client bundles.
- [ ] Load/actions validate and authorize on the server.
- [ ] SSR/hydration deterministic.
- [ ] Payload/bundle/CWV measured.
- [ ] Lint, check, unit, build, and e2e evidence recorded.
- [ ] No secrets in client modules.

## Anti-patterns

- Using `$effect` to compute derived state.
- Mixing stores and runes for the same value.
- Importing server modules into client code.
- Trusting client-side form validation.
- Suppressing hydration warnings.
- Unkeyed each blocks.
- Shipping every dependency to the client.

## References

- `references/svelte.md` - detailed Svelte/SvelteKit notes.
- `web-frontend` for browser/UX policy.
- `html`, `css`, `javascript` for platform fundamentals.
- `i18n` for localization.
- `testing` for test strategy.
