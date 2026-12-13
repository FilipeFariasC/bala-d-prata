# Design Tokens

Design tokens are the shared vocabulary between brand intent and implementation.
They make color, type, spacing, shape, elevation, motion, and breakpoints
repeatable across web, product, email, and native surfaces. Tokens are not a
substitute for brand judgment, and a token file is not authoritative if it
contradicts the approved brand source.

## Token layers

Use three layers and keep the dependency direction one-way:

| Layer | Purpose | Examples | Consumers |
|---|---|---|---|
| Primitive | Raw values and scales | `color.blue.600`, `font.size.400`, `space.4` | Semantic tokens and generation tools |
| Semantic | Role and meaning | `color.text.primary`, `color.surface.canvas`, `space.inline.md` | Components, pages, email |
| Component | Stable component-specific override | `button.background.primary`, `input.border.focus` | One component family |

- Components consume semantic tokens, not primitive values.
- Component tokens must derive from semantic tokens unless a documented
  exception exists.
- Do not create a component token for every property; that recreates hardcoded
  design with extra steps.
- Keep primitive names descriptive and stable. A palette change should not
  require renaming every component.
- Keep semantic names about purpose, not appearance: `color.text.danger` is
  better than `color.red` when the role is an error.

## Naming and formats

Use dot-separated token paths and map them predictably to platform names:

```text
color.text.primary      -> --color-text-primary
space.inline.md         -> --space-inline-md
font.family.sans        -> --font-family-sans
radius.control.md       -> --radius-control-md
motion.feedback.short   -> --motion-feedback-short
```

The W3C Design Tokens Community Group (DTCG) format is a community
specification; verify its current status before treating it as a final standard.
A minimal DTCG-style source can look like:

```json
{
  "color": {
    "blue": {
      "600": { "$type": "color", "$value": "#0057b8" }
    },
    "text": {
      "primary": { "$type": "color", "$value": "{color.blue.600}" }
    }
  },
  "space": {
    "inline": {
      "md": { "$type": "dimension", "$value": "1rem" }
    }
  }
}
```

Use placeholders or project values, not secrets. Generated CSS, TypeScript,
native, or email token files must not be edited by hand. Document the generator,
input file, output paths, and review process.

## Color

- Define brand, neutral, semantic, and surface palettes separately.
- Use semantic roles for text, background, border, focus, overlay, and status.
- Test text at WCAG 2.2 AA: 4.5:1 for normal text, 3:1 for large text, and 3:1
  for essential non-text UI and graphics.
- Do not use color alone to communicate status, selection, error, or required
  fields. Pair it with text, iconography, pattern, or position.
- Check hover, focus, active, selected, disabled, visited, and dark-mode
  contrast, not only the default state.
- Disabled controls may have relaxed contrast under WCAG, but must still be
  perceivable and identifiable; do not hide critical information in disabled
  text.
- Test in light, dark, and high-contrast modes. Do not assume a CSS filter or
  automatic inversion preserves brand colors or contrast.
- Use sRGB values for web tokens unless the project has a managed color
  pipeline. Do not sample production colors from compressed screenshots.
- APCA and other contrast models can inform review, but WCAG 2.2 remains the
  baseline unless the project adopts a stricter policy.

## Typography

- Define family, fallback stack, weight, size, line height, letter spacing,
  measure, and responsive behavior as tokens where possible.
- Use system/local fallbacks that preserve metrics reasonably and avoid invisible
  text during font loading. Prefer `font-display: swap` unless the brand
  requires otherwise; measure CLS.
- Keep a small, intentional type scale. Fluid type with `clamp()` needs minimum
  and maximum checks, not just a wide desktop preview.
- Body measure is typically 45-75 characters; long-form and dense UI may need
  different tokens. Do not force one line length on every surface.
- Define heading hierarchy independent of visual size. Heading level and visual
  size are different decisions.
- Check bold, italic, small caps, numerals, punctuation, and languages with
  different glyph sets. Verify licensed weights and subsets.
- Do not use letter spacing to fix a font's poor legibility; fix the type choice
  or size.

## Spacing, sizing, radii, elevation

- Use a spacing scale with a documented base and allowed increments. Avoid
  arbitrary values such as `13px` unless a component constraint requires them.
- Separate inset, inline, stack, and section spacing roles. One numeric scale
  does not imply one semantic use.
- Define control heights, icon sizes, touch targets, and content widths as
  tokens or documented component constraints.
- Keep radii and elevation consistent with the brand's visual language. Do not
  add a new shadow for every component.
- Verify focus rings and borders remain visible over every surface and in
  forced-colors mode.
- Use logical properties (`margin-inline`, `padding-block`, `inset-inline`) so
  spacing survives RTL.

## States and themes

Define tokens for:

- default, hover, focus-visible, active/pressed, selected, disabled;
- error, success, warning, information, and neutral status;
- surface, raised surface, overlay, backdrop, and skeleton;
- border, divider, focus ring, and selection;
- empty, loading, partial, offline, and permission-denied states where relevant.

Theme switching must not require component rewrites. Prefer semantic tokens and
a root theme selector such as `data-theme="dark"` or a media-query fallback.
Persist user choice where the product supports it, and respect system preference
until the user chooses otherwise. Test theme transitions for flash-of-wrong-theme
and image/logo contrast.

## Motion

- Define duration, easing, distance, and choreography tokens.
- Keep feedback motion short and purposeful; avoid decorative motion on critical
  paths.
- Respect `prefers-reduced-motion` and provide a non-motion equivalent.
- Do not animate layout properties when transform/opacity can achieve the same
  effect. Measure long tasks and interaction latency.
- Motion must not be the only signal of state change or success.

## Versioning and migration

Token changes are interface changes:

- Add before removing; keep aliases for a deprecation window.
- Document old name, new name, reason, owner, and removal date.
- Regenerate all platform outputs together; never hand-edit one target.
- Run visual regression, contrast, and component tests for changed tokens.
- Review broad changes such as font family, base spacing, or primary color as
  brand changes, not routine refactors.
- Record the token version in generated artifacts and release notes.
- Keep a rollback path: previous token file, generated outputs, and theme assets.

## Validation

- Lint for hardcoded colors, spacing, radii, type sizes, and durations in
  components.
- Check every semantic token has a value in every supported theme.
- Check contrast for text, icons, focus rings, borders, and status colors.
- Check for unused and orphaned tokens; do not delete aliases still consumed by
  downstream packages.
- Snapshot or visually review changed components and email templates.
- Verify generated files match their source and are reproducible in CI.
- Record what could not be verified offline, including licensed fonts, native
  rendering, and email-client behavior.

## Anti-patterns

- Components importing primitive palette values directly.
- Raw hex, `px`, or cubic-bezier values scattered through stylesheets.
- One token per component property with no semantic layer.
- A "dark mode" that is only an inverted filter.
- Reusing a status color for an unrelated brand accent.
- Changing a token globally to fix one component.
- Hand-editing generated CSS or native token files.
- Treating a community-group token format as a final W3C Recommendation without
  checking its status.
