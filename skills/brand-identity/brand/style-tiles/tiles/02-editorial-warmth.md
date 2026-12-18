# Style tile: editorial warmth

Status: provisional
Stage: exploration
Review outcome: pending

## Hypothesis

A more human, editorial visual direction for story-led marketing, documentation,
and onboarding where trust and approachability matter more than density.

## Audience and evidence

- Audience: `<audience>`
- Primary tasks: `<tasks>`
- Evidence: `<research or constraints>`
- Open questions: `<questions>`

## Visual rationale

Warmth is expressed through generous spacing, editorial hierarchy, and calm
imagery. The direction should feel considered and credible, not sentimental or
decorative. Content is the primary visual material.

## Color direction

Exploratory only; not approved tokens.

- Warm neutral surfaces referencing primitive neutrals where possible.
- One accent role for links and actions.
- Status roles remain consistent with the shared semantics.
- Dark mode must preserve contrast and tone, not simply invert colors.

## Typography direction

- Serif display or heading stack if licensed and readable.
- Sans body stack from `../tokens/typography.json`.
- Generous line height and body measure.
- Avoid serif body at small sizes unless tested.

## Composition and spacing

- Editorial grid with larger margins.
- Slower rhythm and clear section breaks.
- Images support the story; they do not replace content.

## UI specimens

- Button: `Read the guide` or `Get started`, sentence case.
- Link: descriptive editorial link with visible focus.
- Form: label, hint, error summary, and calm recovery copy.
- Alert: concise and non-alarmist, with next step.
- Card: story headline, short summary, one action.

## Voice and tone samples

- Hero: `<human value proposition>`
- CTA: `Read the guide`
- Empty: `Nothing here yet. Explore the getting-started guide.`
- Error: `We could not load this article. Check your connection and try again.`
- Success: `Saved. You can continue where you left off.`

## Accessibility

- Verify serif heading and body contrast at all sizes.
- Focus and link states remain obvious against warm backgrounds.
- Avoid decorative fonts in essential labels.
- Keyboard, target size, reduced motion, zoom, and forced-color checks apply.
- Do not use low-contrast "soft" text.

## Localization and RTL

- Confirm serif font coverage for required scripts.
- Test long translations and RTL headings.
- Do not rely on English typographic rhythm for other locales.

## Performance and resilience

- Self-host or subset licensed fonts with `font-display: swap`.
- Measure CLS from font loading.
- Limit large editorial imagery on LCP paths.
- Email adaptation must retain hierarchy without web fonts.

## Risks and open questions

- Font licensing and script coverage may constrain the direction.
- Editorial density may not fit operational dashboards.

## Evaluation

See `../evaluation-matrix.json` row `02-editorial-warmth`.

## Outcome

Pending owner review. Do not promote without an approved decision record.
