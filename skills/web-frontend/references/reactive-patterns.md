# Frontend Reactive Patterns

## Principles

- Single source of truth. Derive state; do not duplicate it.
- Effects are for side effects (DOM, network, logging), not state derivation.
- Keep state minimal and serializable where possible.
- Make data flow explicit; avoid hidden global mutable state.

## Async and races

- Cancel stale requests with `AbortController`.
- Handle loading, success, empty, and error states.
- Debounce/throttle only with clear UX intent; clean up timers.
- Avoid race conditions on route changes/typeahead/autocomplete.

## Angular

- Prefer signals, `computed`, and `effect` for local/UI state.
- Use RxJS for streams, event composition, HTTP, websocket, complex operators.
- `takeUntilDestroyed`/`DestroyRef` for cleanup. Avoid manual subscription leaks.
- Use `async` pipe or explicit subscription management.

## Vue

- `ref`/`reactive` for state, `computed` for derivation, `watch`/`watchEffect` for side effects.
- Pinia for shared app state; keep stores focused.
- Cleanup watchers/listeners on unmount.

## Svelte

- Svelte 5: `$state`, `$derived`, `$effect`, `$props`; cleanup in effects.
- Svelte 4: stores and reactive declarations; unsubscribe/cleanup.
- Avoid effect chains that create feedback loops.

## SSR/hydration

- Avoid browser-only APIs (`window`, `document`, `localStorage`) during server render.
- Ensure server/client initial state matches to prevent hydration mismatches.
- Be explicit about what runs on server, client, or both.
