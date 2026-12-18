# Tailwind CSS

## Version-aware

Detect Tailwind 3 vs 4. Config model differs (JS config vs CSS-first in v4). Check `tailwind.config.*`, `postcss.config.*`, and CSS imports before advising.

## Principles

- Use design tokens/utilities consistently; avoid arbitrary values when a token exists.
- Extract components/patterns when class lists become unreadable or repeated.
- Prefer semantic HTML + utilities; do not let utility classes replace semantics.

## Accessibility

- Do not remove focus outlines without visible replacement (`focus-visible`).
- Ensure contrast meets WCAG 2.2 AA; check dark mode variants.
- Use `sr-only` for screen-reader-only text when needed.
- Respect `motion-reduce`; avoid motion-only cues.

## Responsive/RTL

- Mobile-first breakpoints; test zoom/reflow.
- Use logical properties/utilities for RTL where supported; test `dir="rtl"`.
- Container queries where appropriate (v3 plugin/v4 native depending on version).

## Dynamic classes

- Do not construct class names dynamically in ways purge/content scanning cannot detect.
- Use safelist only with justification; prefer complete class strings or variant maps.

## Performance

- Ensure content/purge paths include all template sources.
- Avoid large generated CSS from over-broad safelists.
- Use code splitting and component-level loading; Tailwind is not a substitute for JS/CSS budgeting.

## Maintainability

- Use `@apply` sparingly; prefer components/templates or design-system abstractions.
- Keep theme tokens centralized; avoid one-off magic numbers.
- For Rails, integrate via `tailwindcss-rails` or build pipeline as project uses.
