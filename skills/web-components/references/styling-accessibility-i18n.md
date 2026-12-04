# Styling, Accessibility, and i18n

## Styling API

- **Custom properties:** public theme tokens; define defaults: `color: var(--my-fg, CanvasText)`.
- **`::part(name)`:** expose intentional styling hooks only; document each part. Use `exportparts` to forward nested parts.
- **`adoptedStyleSheets`:** share styles across instances; fallback to `<style>` when unsupported.
- **Avoid deep selectors:** consumers should not depend on shadow internals. No `:host-context()` for critical behavior (unsupported in Firefox/Safari).
- **State styling:** expose states via attributes, custom properties, or `:state()` where supported with fallback.
- **Theming:** support `color-scheme`, `light-dark()`, `prefers-color-scheme`, `prefers-contrast`, and `forced-colors`.
- **Motion:** wrap animations in `prefers-reduced-motion: no-preference`; provide non-motion alternative.
- **Layout:** prefer logical properties; support zoom/reflow; avoid fixed heights that clip content.

## Accessibility

- Use native elements inside shadow DOM first. ARIA only when native semantics are insufficient.
- `ElementInternals`: set default role/states via `this.#internals.role`, `aria*` properties; authors can override with attributes where appropriate.
- **Focus:** `delegatesFocus: true` for composite controls; visible focus indicator; no keyboard traps.
- **IDREF across shadow roots:** `aria-labelledby`/`aria-describedby` by ID are unreliable across shadow boundaries. Keep relationships in the same root or use `ElementInternals`/accessible name patterns.
- **Labels/forms:** associate labels; expose validity with `setValidity`; report errors with clear text and focus management.
- **Live regions:** keep live regions stable in the DOM; avoid creating/removing them rapidly.
- **Disabled/readonly:** mirror native behavior; expose state to accessibility tree.
- **Hidden:** do not hide focusable content; `aria-hidden` only on non-interactive decorative content.
- Test: keyboard-only, screen reader spot check, zoom 200%, reduced motion, forced colors.

## i18n

- Honor host `lang` and `dir`; inherit from document/ancestor. Support `dir="rtl"` and `dir="auto"` where relevant.
- Externalize user-visible strings; accept labels/messages via properties/slots/attributes as appropriate.
- Use `Intl.DateTimeFormat`/`NumberFormat`/`PluralRules`/`RelativeTimeFormat`; explicit time zones for dates.
- CSS logical properties (`margin-inline-start`, `inset-inline-end`) for layout.
- Mirror directional icons/arrows; do not mirror logos, media, or brand marks.
- Avoid string concatenation; support plural/gender/context.
- Test with pseudo-localization, long strings, and RTL.

## References

- `web-frontend/references/semantic-html-accessibility.md`
- `web-frontend/references/i18n.md`
- `web-frontend/references/forms-validation.md`
