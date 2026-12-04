# SSR and Testing

## Declarative Shadow DOM (DSD)

- Use `<template shadowrootmode="open" shadowrootdelegatesfocus>` for SSR'd shadow roots.
- Provide meaningful light-DOM fallback content where possible for no-JS/unsupported cases.
- Hydration: detect existing declarative shadow root before calling `attachShadow()`.
  ```js
  constructor() {
    super();
    const root = this.shadowRoot ?? this.attachShadow({ mode: "open" });
  }
  ```
- Avoid mismatches between server-rendered DSD and client render; test upgrade path.
- Style DSD: include styles in the template or use adopted stylesheets after upgrade.

## FOUC and loading

- Use `:not(:defined)` to style pre-upgrade fallback and prevent layout flash:
  ```css
  my-widget:not(:defined) { /* reserve space / fallback style */ }
  ```
- Register critical components early; lazy-register below-fold/non-critical components.
- `customElements.whenDefined("my-widget")` for dependency sequencing; avoid long upgrade chains.
- Do not block main thread with heavy constructor/connected work; defer non-critical work.

## Performance

- Share styles with `adoptedStyleSheets` where supported; avoid duplicating large `<style>` blocks.
- Minimize DOM size in shadow roots; avoid unnecessary wrappers.
- Avoid CLS: reserve size, use aspect-ratio, do not inject content above existing content after load.
- Avoid INP regressions: keep event handlers fast; defer expensive work.
- Measure with browser devtools/Lighthouse; include component impact in CWV budgets.

## Testing

- **Public contract:** attributes, reflected properties, methods, events, slots, parts, CSS custom properties.
- **Playwright:** `page.locator('my-widget').locator('button')` pierces open shadow roots in Playwright; prefer role/label locators. Wait for definition: `await page.locator('my-widget:defined')`.
- **Upgrade:** test property-before-definition, reconnect, attribute changes, and SSR hydration.
- **No-JS/SSR:** verify fallback content and DSD output where applicable.
- **Accessibility:** keyboard tab order, focus visible, Escape/Enter/Space behavior, labels, ARIA state, axe checks.
- **Visual states:** dark mode, RTL, reduced motion, forced colors, zoom/reflow, long content.
- **Forms:** submit value, reset, disabled, validation message, label association.
- **Events:** assert name, detail, bubbles/composed/cancelable, and timing.
- **Isolation:** deterministic data; no shared state between tests.

## Test matrix

| Case | Required when |
|---|---|
| Keyboard/focus | Always |
| Screen reader semantics | Interactive/semantic components |
| SSR/no-JS fallback | SSR or content-critical components |
| Upgrade/reconnect | Always |
| RTL/lang | User-visible text or layout |
| Reduced motion/contrast | Animated or themed components |
| Form behavior | `formAssociated` components |
