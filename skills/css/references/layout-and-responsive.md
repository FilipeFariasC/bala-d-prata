# Layout and responsive behavior

## Choosing a layout method

| Need | Use |
|---|---|
| Document flow, paragraphs, articles | Normal flow |
| One-dimensional row/column distribution | Flexbox |
| Two-dimensional page/component layout | Grid |
| Overlay, tooltip, sticky UI | Positioning |
| Reusable component responding to its container | Container queries |

Do not use tables for web layout. Do not use absolute positioning to fake flow.

## Flexbox patterns

```css
.toolbar {
  display: flex;
  align-items: center;
  gap: var(--space-2);
  flex-wrap: wrap;
}

.toolbar > .search {
  flex: 1 1 20rem;
  min-inline-size: 12rem;
}
```

- `gap` replaces margin hacks.
- `min-width: auto` on flex items can prevent shrinking; set `min-inline-size: 0`
  deliberately for truncation.
- `margin-inline-start: auto` pushes an item to the end.
- Align items and justify content are different axes; check both.

## Grid patterns

```css
.page {
  display: grid;
  grid-template-areas:
    "header header"
    "sidebar main"
    "footer footer";
  grid-template-columns: minmax(12rem, 16rem) minmax(0, 1fr);
  gap: var(--space-4);
}

.cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 18rem), 1fr));
  gap: var(--space-4);
}
```

- `minmax(0, 1fr)` prevents overflow in grid children.
- `auto-fit` collapses empty tracks; `auto-fill` keeps them.
- Named areas document page structure.
- Use `grid-column: 1 / -1` for full-width children.
- Keep DOM order matching visual order.

## Positioning and stacking

- `sticky` requires a scrolling ancestor and a `top` offset; sticky headers can
  obscure focus, so add scroll padding.
- `fixed` UI must account for mobile browser chrome and safe areas.
- `z-index` only works within a stacking context; use `isolation: isolate`
  rather than inflating values.
- Dialogs should use the native `<dialog>` or a tested focus trap, with
  `::backdrop`.

## Breakpoints

- Choose breakpoints where content breaks, not where devices are.
- Keep few breakpoints and document them as tokens.
- Mobile-first: base styles first, `@media (min-width: ...)` to enhance.
- Test between breakpoints, not only at them.

## Container queries

```css
.card-list { container-type: inline-size; }

@container (min-width: 40rem) {
  .card { display: grid; grid-template-columns: 8rem 1fr; }
}
```

- Use for reusable components that must respond to their slot.
- Provide a media-query fallback where support matters.
- Name containers when nesting multiple.

## User preferences

```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}

@media (forced-colors: active) {
  .icon { forced-color-adjust: auto; }
}
```

- Test dark mode, high contrast, forced colors, and reduced motion.
- Do not disable all motion blindly; provide an equivalent state change.

## Reflow and zoom

Test:

- 320 CSS px width.
- 200% text zoom.
- Text spacing overrides (line height 1.5, letter spacing 0.12em, word spacing
  0.16em, paragraph spacing 2em).
- Long unbreakable strings and translated text.
- RTL direction.

No horizontal scrolling for normal content; content must not be clipped.

## Email layout

Email clients are not modern browsers:

- Use table-based layout, inline CSS, and simple properties.
- Avoid flex/grid for essential structure.
- Test in the supported clients and record versions.
- See `brand-identity` for email standards.
