# Style tile: technical precision

Status: provisional
Stage: exploration
Review outcome: pending

## Hypothesis

A compact, systematic visual direction for technical products, data-dense
interfaces, and expert users who need precision, traceability, and fast scanning.

## Audience and evidence

- Audience: `<audience>`
- Primary tasks: `<tasks>`
- Evidence: `<research or constraints>`
- Open questions: `<questions>`

## Visual rationale

The interface should feel like a reliable instrument. Information is structured,
statuses are explicit, and hierarchy comes from alignment and typographic
discipline rather than decoration.

## Color direction

Exploratory only; not approved tokens.

- High-contrast neutral surfaces.
- Distinct semantic status roles.
- One accent for selection and primary action.
- Focus ring must remain visible on dense backgrounds.

## Typography direction

- Sans stack for UI text from `../tokens/typography.json`.
- Monospace accents for identifiers, code, and numeric data only.
- Compact scale with careful line-height.
- Tabular numerals where supported.

## Composition and spacing

- Tight grid and predictable alignment.
- Dense but scannable tables and cards.
- Borders and separators used sparingly and consistently.

## UI specimens

- Button: `Run check`, `Apply change`, or `Retry job`.
- Link: descriptive action link with clear focus.
- Form: label, hint, validation error, and machine-readable field ID.
- Alert: explicit status, timestamp, and recovery action.
- Card: title, metadata, status, and one action.

## Voice and tone samples

- Hero: `<precise technical value proposition>`
- CTA: `Run check`
- Empty: `No results for this filter. Change the filter or run a new check.`
- Error: `The job failed at 14:32 UTC because the API returned 401. Retry with a valid token.`
- Success: `Check complete. 12 issues found.`

## Accessibility

- Dense layouts must pass text and non-text contrast.
- Do not rely on color for status; use labels/icons.
- Focus must not be obscured by sticky headers or toolbars.
- Support 200% zoom without horizontal scrolling for primary content.
- Respect reduced motion; avoid flashing status effects.

## Localization and RTL

- Ensure monospace accents do not break with translated identifiers.
- Test long labels in dense tables.
- Use logical properties for RTL alignment.

## Performance and resilience

- Avoid heavy imagery; prioritize fast rendering and stable layout.
- Virtualize very large tables only with accessible keyboard behavior.
- Keep log/status updates bounded and observable.
- Email adaptation should prefer plain, structured summaries.

## Risks and open questions

- Density may reduce usability for novices.
- Technical tone may feel cold for marketing or support contexts.

## Evaluation

See `../evaluation-matrix.json` row `03-technical-precision`.

## Outcome

Pending owner review. Do not promote without an approved decision record.
