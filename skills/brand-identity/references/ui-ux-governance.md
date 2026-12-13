# UI/UX Governance

Brand consistency is a product behavior, not only a stylesheet. This reference
covers page and component governance, responsive behavior, accessibility,
interaction states, forms, navigation, internationalization, and performance.
It does not replace `web-frontend`, `web-components`, `pwa`, or the repository's
testing guidance.

## Page and component governance

- Start from the approved page template, layout, and component inventory.
  Identify the component's owner, contract, supported variants, and states.
- Reuse an existing component before creating a new one. A new component needs a
  documented gap, an owner, and a plan for tokens, accessibility, tests, and
  documentation.
- Keep components composable: layout, content, and behavior should not be
  entangled in one one-off block.
- Define the component's anatomy: required slots/children, optional parts,
  states, responsive behavior, and forbidden combinations.
- Name components and variants by purpose, not by appearance. `InlineAlert` is
  more durable than `YellowBox`.
- Do not fork a component for a single page. Use documented variants or fix the
  shared component with regression coverage.
- Keep brand-level decisions in tokens and design-system primitives; keep page
  composition in templates and patterns.
- Treat a design-system change as a versioned API change when consumers depend
  on it.

## Layout and responsive behavior

- Define content width, grid, gutters, spacing, and breakpoints in the design
  system. Do not invent a new breakpoint for one screen.
- Start with a narrow, single-column layout and enhance for wider viewports.
  Support at least 320 CSS px reflow without horizontal scrolling for normal
  content.
- Test 200% text zoom, text spacing overrides, long labels, long words, and
  localized strings. Do not clip, overlap, or hide essential content.
- Use fluid layout and intrinsic sizing before fixed heights. Avoid fixed-height
  cards and buttons that break with larger text.
- Keep reading order and focus order aligned with visual order.
- Respect safe areas, notches, and mobile browser chrome where relevant.
- Use sticky headers and overlays carefully; they must not obscure focus or
  essential content.
- Measure layout shift from late fonts, images, ads, and embeds. Brand assets
  must not create avoidable CLS.

## Accessibility

WCAG 2.2 AA is the baseline for web and email:

- Use native semantic elements first; add ARIA only when native semantics cannot
  express the pattern.
- Provide one main landmark, logical heading order, descriptive page titles,
  and skip navigation where appropriate.
- Ensure full keyboard operability, no keyboard traps, and visible focus that is
  not obscured by sticky content (2.4.11).
- Meet contrast requirements for normal/large text and essential non-text
  content. Do not rely on color alone.
- Support 200% text resize and 1.4.10 reflow, 1.4.12 text spacing, and 2.5.8
  target size (24×24 CSS px minimum, with documented exceptions).
- Provide accessible names, descriptions, error identification, and suggestions
  for correction.
- Respect `prefers-reduced-motion`; avoid flashing, autoplay, and unavoidable
  motion.
- Ensure custom controls expose role, state, value, and keyboard interaction.
- Test with a screen reader and keyboard for changed journeys, not only an
  automated scanner.

## Interaction states

Every interactive component needs:

- default, hover, focus-visible, active/pressed, selected, disabled;
- loading or pending, where the action can take time;
- error and recovery;
- success/confirmation;
- empty/no-data and permission-denied, where applicable.

State changes must be perceivable without color alone. Do not remove focus
outlines without a visible replacement. Do not disable a control as the only
way to explain why an action is unavailable; provide an explanation and a path
forward.

## Forms and validation

- Use persistent visible labels, not placeholder-only labels.
- Connect hints and errors programmatically; do not rely on color or position.
- Validate on the client for UX and on the server for authority. Never treat
  client validation as security.
- Preserve entered values after validation failure, except sensitive values that
  must be cleared.
- Explain what is wrong and how to fix it. Avoid blame and internal codes in
  user-facing errors.
- Use appropriate input types, autocomplete tokens, and input modes.
- Confirm destructive or irreversible actions with the consequence and a safe
  default.
- Prevent duplicate submission and show a clear pending state.
- Test error summaries, field-level errors, and recovery with keyboard and
  screen reader.

## Navigation and destructive actions

- Keep primary navigation, breadcrumbs, search, and account actions consistent
  across pages and breakpoints.
- Mobile menus must expose the same destinations, focus management, escape
  behavior, and current-page indication as desktop.
- Use links for navigation and buttons for actions. Do not attach click handlers
  to non-interactive elements.
- Destructive actions need clear labels (`Delete project`, not `OK`), scope,
  consequence, and a confirmation or undo path proportional to risk.
- Do not use brand color to make a destructive action look primary when it is
  not the safe choice.
- Preserve deep links and browser back/forward behavior.

## Internationalization and RTL

- Use logical CSS properties and `dir` rather than left/right assumptions.
- Allow text expansion of at least 30-50% for translated UI; test German,
  Finnish, Arabic, Hebrew, Japanese, and other relevant locales.
- Use `Intl` or platform APIs for dates, times, numbers, currencies, plural
  rules, lists, and relative time.
- Do not concatenate translated fragments; use complete messages with
  placeholders and plural/gender variants.
- Keep images, icons, charts, and diagrams culturally appropriate and
  localizable. Avoid text embedded in images.
- Check mirrored icons and directional affordances in RTL. Not every icon should
  mirror (for example, a play triangle or a clock).
- Verify fonts cover the required scripts and weights; provide fallbacks.
- Record locale and direction in test evidence.

## Performance

- Set budgets for LCP, INP, CLS, image weight, font weight, CSS, and
  JavaScript. Brand assets are part of the budget.
- Optimize hero imagery, social images, and logos for the rendered size. Do not
  ship a 4000 px asset for a 40 px slot.
- Prefer modern image formats with fallbacks; provide dimensions and responsive
  sources.
- Subset and preload only necessary fonts; measure the cost of brand typography.
- Avoid layout-shifting banners, late-inserted consent UI, and oversized
  third-party embeds.
- Re-measure after visual changes; keep a baseline and document regressions.
- Do not trade accessibility or content clarity for a marginal aesthetic gain.

## Content hierarchy

- Establish one primary message per page or email, then supporting details and
  actions.
- Use headings to describe structure, not to style text. Keep visual hierarchy
  and document outline consistent.
- Put the most important action where it can be found with keyboard and screen
  reader, not only in a visual hero.
- Write scannable paragraphs and meaningful link text. Avoid "click here" and
  raw URLs.
- Keep legal, privacy, consent, and safety information visible and legible; do
  not bury it in low-contrast footer text.

## Review checklist

- [ ] Approved template/component reused; new component justified and owned.
- [ ] Layout works at 320 px, wide viewports, 200% zoom, and long content.
- [ ] Keyboard, focus, screen reader, contrast, and target-size checks pass.
- [ ] Loading, empty, error, success, disabled, and permission states covered.
- [ ] Forms have labels, programmatic errors, and recovery paths.
- [ ] Destructive actions are explicit and reversible or confirmed.
- [ ] RTL, locale, text expansion, and `Intl` behavior reviewed.
- [ ] Performance budgets measured; no unexplained regression.
- [ ] Brand tokens and design-system patterns used; no unexplained one-offs.
