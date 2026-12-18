---
name: css
description: "Senior CSS guidance for the cascade, inheritance and specificity, cascade layers, selectors, box model, Flexbox and Grid layout, positioning, responsive design, container queries, media and user-preference queries, transitions and reduced motion, theming, and performance. Use when authoring or reviewing stylesheets, design systems, or responsive layouts."
---

# CSS

Platform guidance for CSS. Design tokens and brand identity belong to
`brand-identity`; HTML semantics to `html`; component behavior to framework
skills; browser acceptance to `web-frontend`.

## Scope and boundaries

- **Owns:** cascade, inheritance, specificity, layers, selectors, box model,
  layout, positioning, responsive behavior, media queries, animations,
  theming mechanics, and CSS performance.
- **Does not own:** brand palette decisions, HTML semantics, JavaScript
  behavior, or accessibility acceptance criteria.
- **Version language.** CSS is a collection of modules, not one "CSS3"
  specification. Check browser support (for example with Baseline or MDN)
  instead of assuming a version.

## Operating contract

1. **Start from tokens.** Use design-system custom properties for color,
   spacing, type, radius, shadow, motion, and breakpoints.
2. **Let the cascade work.** Prefer low specificity, source order, and cascade
   layers over `!important`.
3. **Layout with Flexbox/Grid.** Use normal flow for documents; Flexbox for one
   dimension; Grid for two dimensions.
4. **Mobile-first and intrinsic.** Start narrow; use `min-width`,
   `clamp()`, `minmax()`, and container queries where appropriate.
5. **Respect user preferences.** `prefers-reduced-motion`, `prefers-color-scheme`,
   `prefers-contrast`, `forced-colors`, and zoom/reflow.
6. **Logical properties.** Use `margin-inline`, `padding-block`, `inset-inline`,
   and `border-start-*` for RTL support.
7. **Accessible by default.** Maintain contrast, visible focus, target size,
   readable text, and no color-only meaning.
8. **Progressive enhancement.** Declare fallbacks before modern features; use
   `@supports` deliberately.
9. **Measure performance.** Avoid overly broad selectors, huge stylesheets,
   and layout-thrashing animations.
10. **Record evidence.** Browser/viewport checks, computed styles, and what was
    not verified.

## Cascade, inheritance, and specificity

- Source order matters; keep layers intentional:
  `@layer reset, tokens, base, layout, components, utilities;`
- Prefer class selectors; avoid IDs and deep descendant chains.
- Keep specificity flat; do not escalate with `!important`.
- Use `:where()` for zero-specificity resets and `:is()` for readable grouping.
- Inherit only what should inherit; reset what should not.
- Global resets must not remove focus outlines or meaningful defaults.

## Selectors

- Prefer explicit, component-scoped classes.
- Use attribute selectors for real states, not as brittle content checks.
- `:focus-visible` for keyboard focus; never `outline: none` without replacement.
- `:has()` only with a fallback where support matters.
- Avoid styling by element type alone in component systems.
- Beware `:nth-child` coupling to markup order.

## Box model and sizing

- Set `box-sizing: border-box` globally with a documented reset.
- Prefer `max-inline-size` for measure; avoid fixed heights.
- Use `min()`, `max()`, `clamp()` for fluid sizing with bounds.
- Use `aspect-ratio` for media/cards.
- Control overflow deliberately; test text zoom and long words.

## Layout

### Flexbox

- One-dimensional distribution and alignment.
- `flex: 1 1 auto` semantics; beware default `min-width: auto` overflow.
- Use `gap` rather than margins for spacing.
- Set `flex-wrap` deliberately.

### Grid

- Two-dimensional layout; `grid-template-areas` for page structure.
- Use `minmax()` and `auto-fit`/`auto-fill` for responsive cards.
- Name areas for readability; keep DOM order logical.
- Use subgrid where supported and needed.

### Positioning

- Normal flow first; `position: relative` for anchors, absolute for overlays,
  fixed for persistent UI, sticky for scroll constraints.
- Stacking contexts (`z-index`, transforms, isolation) are intentional.
- Do not remove content from flow without reserving space.

## Responsive design

- Mobile-first `min-width` media queries.
- Use content-driven breakpoints, not device names.
- Container queries for reusable components; media queries for page context.
- Test 320 px, 768 px, 1024 px, large screens, 200% zoom, and long translations.
- Avoid fixed-width email-style layouts on the web.

## Color, typography, and theming

- Use semantic tokens (`--color-text`, `--color-surface`) rather than raw hex.
- Meet WCAG 2.2 contrast; test every state and theme.
- Respect dark mode and forced colors; use `color-scheme` where appropriate.
- Font loading: `font-display`, subsetting, fallback metrics, no invisible text.
- Keep line length ~45-75ch for prose.
- Do not rely on color alone for state.

## Motion

- Motion for feedback and continuity, not decoration on critical paths.
- Respect `prefers-reduced-motion` with a non-motion equivalent.
- Animate `transform`/`opacity` where possible; avoid layout properties.
- Keep durations short and interruptible; no flashing above safe thresholds.
- Test performance with the browser profiler.

## Performance

- Ship only used CSS; split by route/component when beneficial.
- Avoid expensive selectors and huge unused frameworks.
- Minify and fingerprint assets; set long cache headers.
- Avoid layout thrash and large repaint areas.
- `content-visibility` only after measuring.
- Use `@import` sparingly; prefer build-time bundling.

## Review checklist

- [ ] Tokens used; no unexplained raw values.
- [ ] Specificity flat; no `!important` escape hatches.
- [ ] Layout is Flexbox/Grid where appropriate; DOM order logical.
- [ ] Responsive at 320 px, zoom, long text, and RTL.
- [ ] Contrast, focus, target size, and reduced motion respected.
- [ ] Dark/forced-colors behavior checked.
- [ ] Fallbacks and `@supports` used for modern features.
- [ ] CSS size and render performance measured.
- [ ] Browser evidence recorded.

## Anti-patterns

- `!important` everywhere to beat specificity.
- Fixed heights for text containers.
- `position: absolute` for normal document layout.
- Removing focus outlines.
- Animating `width`, `height`, `top`, or `left` on hot paths.
- Assuming a "CSS3" feature is universally supported.
- Physical `left`/`right` in components that must support RTL.
- Huge global resets that break native controls.

## References

- `references/layout-and-responsive.md` - Flexbox, Grid, positioning,
  breakpoints, container queries, and testing matrix.
- `brand-identity` for tokens and visual identity.
- `html` for semantics.
- `web-frontend` for browser acceptance.
- `tailwind` when a utility framework owns the styles.
