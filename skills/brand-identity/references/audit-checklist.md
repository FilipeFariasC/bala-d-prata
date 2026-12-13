# Pre-Delivery Brand and UI/UX Audit

Run this checklist before handing off a website, product UI, email, asset set,
or design-system change. The audit is evidence-based and read-only by default;
implementation requires a separate scope, approval, and rollback plan.

## Severity

| Severity | Use when | Examples |
|---|---|---|
| `[Blocking]` | Brand misrepresentation, legal/accessibility/security failure, or broken essential content | Wrong logo, unreadable text, missing unsubscribe, unsafe SVG, broken checkout |
| `[Warning]` | Material inconsistency or unverified claim that should be fixed before broad release | Off-token color, missing focus state, unlabeled image, untested dark mode |
| `[Suggestion]` | Polish or maintainability improvement with no immediate user harm | Token cleanup, copy tightening, asset naming |

Do not downgrade a blocking issue because the change is small. Do not claim
conformance from a checklist alone; record the evidence and what was not tested.

## Source of truth

- [ ] Approved brand guide, token source, component source, and asset library
      identified with paths, versions, and owner.
- [ ] Generated outputs distinguished from editable sources.
- [ ] Current UI/templates compared with the approved source.
- [ ] Conflicts, stale guidance, and provisional decisions reported.
- [ ] No silent rebrand, invented palette, or unapproved logo variant.
- [ ] Asset provenance, license, and approval recorded.

## Tokens and visual consistency

- [ ] Color, type, spacing, radii, elevation, motion, and breakpoints use the
      established token system.
- [ ] No unexplained hardcoded values in components or templates.
- [ ] Primitive, semantic, and component token layers are not inverted.
- [ ] Light/dark/high-contrast themes have complete token coverage.
- [ ] Hover, focus, active, selected, disabled, error, success, and warning
      states are defined and consistent.
- [ ] Typography scale, weights, line heights, and fallback stacks are
      intentional.
- [ ] Image, icon, and illustration styles match the brand.
- [ ] Token/generated-file versions are recorded; changed tokens have a rollback
      path.

## UI and accessibility

- [ ] Semantic HTML and native controls are used before ARIA.
- [ ] Headings, landmarks, page titles, and reading order are logical.
- [ ] Full keyboard operation works; focus is visible and not obscured.
- [ ] WCAG 2.2 AA contrast and target-size checks pass for changed surfaces.
- [ ] The UI reflows at 320 CSS px and supports 200% text zoom/text spacing.
- [ ] Loading, empty, error, success, disabled, and permission states are
      designed.
- [ ] Forms have persistent labels, programmatic errors, and recovery.
- [ ] Destructive actions name the consequence and offer confirmation or undo.
- [ ] `prefers-reduced-motion` is respected; no unavoidable flashing/autoplay.
- [ ] RTL, long translations, `Intl` formatting, and locale-specific content
      reviewed.
- [ ] Performance budgets (LCP/INP/CLS, images, fonts, CSS/JS) measured.

## Logo and vector assets

- [ ] Approved logo variant is used for the surface and background.
- [ ] Clear space and minimum size are respected.
- [ ] No stretching, recoloring, effects, crowding, or unauthorized redraw.
- [ ] SVG has a correct `viewBox`, dimensions, and `preserveAspectRatio`.
- [ ] Inline SVG has an accessible name or is correctly hidden as decorative.
- [ ] SVG is sanitized and free of scripts, handlers, external references, and
      unsafe embedded content.
- [ ] IDs are unique; defs/gradients/clip paths render correctly.
- [ ] Raster, favicon, app-icon, social, and email variants exist where needed.
- [ ] Rendering checked in browser, email, installed app, and social preview.

## Email

- [ ] Transactional vs marketing classification and consent are correct.
- [ ] Table-based critical layout, single-column fallback, and supported width
      are used.
- [ ] CSS is appropriate for the supported client matrix; no essential
      JavaScript/external CSS dependency.
- [ ] Plain-text alternative, preheader, subject, sender, and footer are
      complete.
- [ ] Links, buttons, contrast, headings, alt text, language, and direction are
      accessible.
- [ ] Images are non-essential, sized, optimized, and have dark-mode fallbacks.
- [ ] SPF, DKIM, and DMARC are configured; BIMI is delegated to the `bimi` skill
      where applicable.
- [ ] Unsubscribe/preference links work and are visible.
- [ ] Tracking is minimized, disclosed, and free of personal data in URLs.
- [ ] Supported clients and exact versions were tested; untested clients are
      listed.

## Voice and microcopy

- [ ] Voice attributes and tone match the context.
- [ ] Buttons, labels, hints, errors, confirmations, and empty states are
      actionable.
- [ ] One term per concept across product, email, support, and docs.
- [ ] Product/company/feature capitalization matches the approved naming.
- [ ] Copy is inclusive, localizable, and free of unexplained idioms.
- [ ] Deprecated names and migration notes are recorded.
- [ ] Legal, privacy, pricing, and regulated claims have the required review.

## Performance, privacy, and operations

- [ ] Brand assets are optimized for their rendered size and cached/versioned.
- [ ] No avoidable layout shift or long task from fonts, images, banners, or
      embeds.
- [ ] Tracking, cookies, and third-party requests are disclosed and consented
      where required.
- [ ] No secrets, customer data, private URLs, or personal data in assets,
      examples, logs, or reports.
- [ ] Accessibility, visual regression, link, SVG, and email checks run where
      available.
- [ ] Rollback assets (previous logo/token/template) are available.
- [ ] Owner, residual risk, and follow-up decisions are recorded.

## Evidence

Capture enough evidence to reproduce the finding:

- file path/line, URL, template ID, or design-system component;
- source version/commit and asset version;
- browser/client and version, viewport, zoom, and theme;
- locale and text direction;
- screenshots or recordings, with personal data redacted;
- commands/tests run and their results;
- explicit list of what could not be verified offline or without an account.

Do not include secrets, production personal data, or unredacted customer content
in the audit record.

## Report format

Use a severity-ordered report:

```markdown
### [Blocking] Title

- Location: `path/to/file:line` or template/URL
- Evidence: what was observed and how it was reproduced
- Impact: user, brand, accessibility, legal, security, or operational effect
- Fix: required change and owner
- Verification: check that proves the fix
```

Add a short scope/evidence section, a brand-consistency summary, and a residual
risk section. Use `[Warning]` for material but non-blocking inconsistencies and
`[Suggestion]` for polish.

## Release gate

Ship only when:

- no unresolved `[Blocking]` findings remain;
- every `[Warning]` has an owner and either a fix or accepted residual risk;
- required accessibility, email, SVG, and responsive checks are recorded;
- the source/token/asset versions are captured;
- rollback is possible and tested for high-risk brand changes;
- no secrets or personal data were introduced;
- the final diff contains only the intended brand/UI changes.
