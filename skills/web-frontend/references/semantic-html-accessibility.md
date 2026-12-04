# Semantic HTML and Accessibility (WCAG 2.2 AA)

## Baseline

- Target WCAG 2.2 AA. Automated tools catch ~30-40%; do manual keyboard and screen-reader checks.
- Prefer native HTML semantics before ARIA. "No ARIA is better than bad ARIA."

## Structure

- One `<h1>` per page; headings in logical order (no skipping levels for style).
- Landmarks: `<header>`, `<nav>`, `<main>`, `<aside>`, `<footer>`.
- Skip link to main content; visible on focus.
- Lists for lists (`ul/ol/li`), tables for tabular data with headers/scope.

## Keyboard and focus

- All interactive controls reachable and operable by keyboard.
- Visible focus indicator (never `outline: none` without replacement).
- No positive `tabindex`. Use `tabindex="0"` only when making a custom interactive element necessary.
- Focus management: move focus into dialogs, return focus on close, move focus after route changes and form submission errors.
- No keyboard traps; Escape closes modals/menus when appropriate.

## Forms

- Every input has a visible `<label>` or equivalent accessible name.
- Group related controls with `<fieldset>`/`<legend>`.
- Help text via `aria-describedby`; errors via `aria-describedby` and `aria-invalid="true"`.
- Error summary at top with links/focus to invalid fields.
- Do not rely on placeholder as label; do not disable submit as the only validation signal.

## ARIA

- Use ARIA roles/states/properties only when native elements cannot express semantics.
- Keep accessible name, role, value/state consistent with behavior.
- `aria-live="polite"` for non-urgent updates, `assertive` only for critical alerts.
- `aria-hidden="true"` removes from accessibility tree; never on focusable content.

## Visual/design

- Text contrast: 4.5:1 normal, 3:1 large text and UI components.
- Target size minimum 24x24 CSS px where practical (WCAG 2.2).
- Support 200% zoom/reflow; no horizontal scroll at narrow widths.
- Respect `prefers-reduced-motion`; provide non-motion alternatives.
- Do not use color alone to convey meaning.

## Media and content

- Images: meaningful `alt`; decorative images `alt=""`.
- Video: captions; audio descriptions where needed.
- Links/buttons have descriptive names; avoid "click here".

## Testing

- Automated: axe-core/playwright-axe, eslint-plugin-jsx-a11y / framework a11y lint.
- Manual: keyboard-only pass, screen reader spot check (NVDA/VoiceOver), zoom 200%, reduced motion.
- Include a11y assertions in Playwright critical journeys.
