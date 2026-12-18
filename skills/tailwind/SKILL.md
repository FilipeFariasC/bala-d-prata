---
name: tailwind
description: "Senior Tailwind CSS guidance for v3/v4 configuration, design tokens, utility usage, responsive and state variants, dark mode, content detection, purge safety, component extraction, accessibility, and performance. Use when setting up, reviewing, or migrating Tailwind in web projects."
---

# Tailwind CSS

Framework-specific guidance for Tailwind. Visual identity and tokens belong to
`brand-identity`; CSS fundamentals belong to `css`; browser/UX policy belongs to
`web-frontend`.

## Scope and boundaries

- **Owns:** Tailwind version detection, configuration (v3 JS config vs v4
  CSS-first), content sources, theme extension, variants, plugins, component
  extraction, migration, and build output.
- **Does not own:** brand palette decisions, CSS cascade/layout theory,
  accessibility acceptance, or JavaScript framework behavior.
- **Detect first.** Check `package.json`, `tailwind.config.*`,
  `postcss.config.*`, CSS imports (`@import "tailwindcss"` for v4), and the
  framework integration.

## Operating contract

1. **Version gate.** Tailwind 3 and 4 differ: v4 is CSS-first, uses
   `@import "tailwindcss"`, `@theme`, and automatic content detection. Do not
   apply v4 syntax to a v3 project or vice versa.
2. **Tokens before arbitrary values.** Map brand tokens into the theme; avoid
   unexplained bracket values.
3. **Utilities compose; components repeat.** Extract a component or `@apply`
   only when a pattern is genuinely reused.
4. **Content sources are explicit.** Ensure every template path is scanned;
   never rely on guessing in deployment.
5. **Accessibility is not optional.** Focus-visible, contrast, reduced motion,
   and semantic HTML still apply.
6. **Responsive by design.** Mobile-first variants; test breakpoints, zoom,
   and RTL.
7. **Dark mode is a policy.** Choose media or class strategy deliberately and
   test contrast in both themes.
8. **Keep output lean.** Measure CSS size and purge correctness.
9. **Record evidence.** Build output size, browser checks, lint/type tests, and
   what was not verified.

## Configuration

- v3: `tailwind.config.{js,ts,cjs}`, `content`, `theme.extend`, plugins,
  `darkMode`, `prefix` if required.
- v4: CSS entry with `@import "tailwindcss"`, `@theme` for tokens, `@source` for
  explicit content paths, `@plugin` for plugins, and `@custom-variant` for
  custom variants.
- Put brand values in one place and reference them from components; do not
  scatter hex values.
- Avoid disabling preflight without reviewing form and heading regressions.
- Pin the Tailwind version and commit lockfiles.

## Utility usage

- Prefer readable class groups: layout, spacing, typography, color, state.
- Avoid 30+ class walls; extract a component when a pattern repeats.
- Use `@apply` sparingly and only in a component layer, not as a parallel CSS
  system.
- Use variants for state (`hover:`, `focus-visible:`, `disabled:`) instead of
  custom JS classes.
- Use arbitrary values only with a documented reason.
- Do not encode content in class names; keep semantic markup intact.

## Responsive, state, and RTL

- Mobile-first: base styles, then `sm:`, `md:`, `lg:`.
- Test at 320 px, zoom 200%, and long translations.
- Use logical utilities (`ms-`, `me-`, `ps-`, `pe-`, `start-`, `end-`) for RTL.
- Respect `motion-reduce:` and `motion-safe:`.
- Ensure `focus-visible` styles are not removed.

## Accessibility

- Maintain contrast for text and UI.
- Do not remove outlines without a visible replacement.
- Keep native elements and labels.
- Use `sr-only` correctly and avoid `hidden` for essential content.
- Test keyboard and screen-reader behavior after styling changes.

## Performance

- Check the generated CSS size and unused classes.
- Ensure content paths include every template and exclude generated junk.
- Avoid dynamic class construction that purge cannot detect; use safelists or
  explicit maps.
- Split CSS where the framework supports it.
- Measure before adding plugins or huge theme extensions.

## Migration v3 → v4

- Read the official upgrade guide and use the upgrade tool where available.
- Move config from JS to `@theme`/`@source`/`@plugin`.
- Re-check content detection and any `safelist`.
- Re-test dark mode, forms, typography plugin, and arbitrary variants.
- Compare visual output and CSS size before/after.

## Review checklist

- [ ] Tailwind major detected; config model matches.
- [ ] Brand tokens mapped; no unexplained arbitrary values.
- [ ] Content sources complete for production templates.
- [ ] Responsive, RTL, reduced motion, and dark mode tested.
- [ ] Focus, contrast, labels, and semantics preserved.
- [ ] Repeated patterns extracted; class lists readable.
- [ ] Generated CSS size measured.
- [ ] Build and tests pass with recorded evidence.

## Anti-patterns

- Dynamically concatenating class names that purge cannot see.
- Copying v4 examples into v3 (or the reverse).
- `!important` and arbitrary values everywhere.
- Removing focus styles for aesthetics.
- Using Tailwind as an excuse to skip semantic HTML.
- Missing content paths that silently drop production styles.
- Huge `@apply` abstractions that recreate a second CSS architecture.

## References

- `references/tailwind.md` - detailed Tailwind v3/v4 notes.
- `brand-identity` for tokens and visual identity.
- `css` for cascade, layout, and responsive fundamentals.
- `web-frontend` for browser/UX policy.
