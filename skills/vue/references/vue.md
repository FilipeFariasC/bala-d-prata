# Vue

## Version-aware

Detect Vue major (Vue 3.x expected). Use Composition API and `<script setup>` for new code unless project convention differs. Vue 2 is EOL; migration advice should be explicit.

## Architecture

- Single File Components; feature/domain organization.
- Props down, events up; use Pinia for shared app state.
- Composables for reusable stateful logic; keep side effects explicit.

## Reactivity

- `ref` for primitives, `reactive` for objects (be careful with destructuring); `computed` for derivation.
- `watch`/`watchEffect` for side effects; cleanup in `onUnmounted`/watch cleanup.
- Avoid mutating props; avoid deep watchers unless necessary.
- Use `shallowRef`/`shallowReactive` for large structures when appropriate.

## Templates and a11y

- Semantic HTML in templates; `eslint-plugin-vuejs-accessibility`.
- Avoid `v-html` unless sanitized and necessary.
- Use `:key` correctly in `v-for`; never use index as key for mutable lists.
- Manage focus on route/dialog/form error transitions.

## Routing/SSR

- Vue Router: lazy routes, navigation guards, meta/title management.
- Nuxt for SSR/SSG: use `useHead`, `useSeoMeta`, `useFetch`/`useAsyncData` correctly; avoid client-only APIs during SSR.
- Hydration: keep initial state deterministic.

## i18n

- `vue-i18n` or Nuxt i18n module; message catalogs, pluralization, lazy locale loading.
- Set `lang`/`dir`; localized routes and `hreflang`.

## Testing

- Vitest + Vue Testing Library for components; Playwright for E2E.
- `vue-tsc` for type checking in CI.
- Test keyboard/focus behavior and a11y with axe.
