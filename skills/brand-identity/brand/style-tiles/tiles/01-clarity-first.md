# Style tile: clarity first

Status: provisional
Stage: exploration
Review outcome: pending

## Hypothesis

A restrained, highly readable visual direction for task-heavy product work where
users need to scan, decide, and act quickly.

## Audience and evidence

- Audience: `<audience>`
- Primary tasks: `<tasks>`
- Evidence: `<research or constraints>`
- Open questions: `<questions>`

## Visual rationale

Clarity is the promise. The system favors legible type, consistent spacing,
clear state changes, and restrained decoration. Personality comes from precision
and confidence rather than ornament.

## Color direction

Exploratory only; not approved tokens.

- Surface: neutral, quiet background.
- Text: high-contrast primary and muted roles from `../tokens/primitives.json`.
- Action: one primary color role from `../semantics/roles.json`.
- Status: distinct roles paired with text and icon, never color alone.

## Typography direction

- Sans stack from `../tokens/typography.json`.
- Compact type scale with strong hierarchy.
- Sentence-case headings and action labels.
- Body measure between 45–75 characters.

## Composition and spacing

- Grid-led, predictable alignment.
- Moderate density with generous focus and error space.
- Spacing from the existing scale; no arbitrary gaps.

## UI specimens

- Button: `Save changes` using `color.action.primary`.
- Link: descriptive text, visible focus, no underline-only ambiguity.
- Form: persistent label, hint, error summary, and field-level error.
- Alert: concise message with icon and recovery action.
- Card: one heading, one purpose, one primary action.

## Voice and tone samples

- Hero: `<plain value proposition>`
- CTA: `Create project`
- Empty: `No projects yet. Create your first project.`
- Error: `We could not save the project because the name is already used. Choose another name.`
- Success: `Project saved.`

## Accessibility

- Text contrast 4.5:1; large text and non-text at least 3:1.
- Visible `focus-visible` ring using `color.focus.ring`.
- Keyboard order matches visual order.
- Target size at least 24x24 CSS px.
- Reduced-motion alternative for all transitions.
- Test 200% zoom, 320 px reflow, forced colors, and long translations.

## Localization and RTL

- Logical spacing properties.
- No text in images.
- Test long German strings, CJK line wrapping, and Arabic RTL.

## Performance and resilience

- Minimal hero imagery; preload only critical fonts.
- No large decorative media above the fold.
- Keep layout stable with reserved dimensions.
- Ensure email layout works without images.

## Risks and open questions

- May feel too neutral without a distinctive brand story.
- Needs evidence that users value speed and clarity over expressiveness.

## Evaluation

See `../evaluation-matrix.json` row `01-clarity-first`.

## Outcome

Pending owner review. Do not promote without an approved decision record.
