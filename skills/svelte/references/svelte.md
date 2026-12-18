# Svelte / SvelteKit

## Version-aware

Detect Svelte 4 vs Svelte 5. Svelte 5 uses runes (`$state`, `$derived`, `$effect`, `$props`); Svelte 4 uses stores/reactive declarations. Follow project version.

## Svelte 5 patterns

- `$state` for reactive state, `$derived` for computed values, `$effect` for side effects with cleanup.
- `$props` for component inputs; avoid mutating props unless explicitly bindable.
- Keep effects small; avoid feedback loops.

## Svelte 4 patterns

- Reactive declarations `$:` for derivation; stores for shared/async state.
- Cleanup subscriptions and lifecycle effects.

## SvelteKit

- File-based routing; `+page.server.ts` for server-only logic; `+page.ts` for universal load.
- Form actions for progressive enhancement; return validation errors with proper status.
- SSR by default; use `browser` guard or `onMount` for client-only APIs.
- Handle errors with `+error.svelte`; set headers/status appropriately.

## Accessibility

- Svelte has compile-time a11y warnings; treat them seriously, do not suppress blindly.
- Semantic HTML, labels, keyboard handlers, focus management.
- Manage focus after navigation and form actions.

## Styling

- Scoped styles by default; Tailwind integration common.
- Respect reduced motion in transitions/animations.

## Testing

- Vitest + Testing Library/Svelte testing utilities for components.
- Playwright for E2E and form actions/SSR flows.
- `svelte-check` in CI for type and Svelte diagnostics.
