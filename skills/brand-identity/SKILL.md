---
name: brand-identity
description: "Enforces end-to-end brand identification, design tokens, and UI/UX consistency across websites, web apps, HTML emails, logos/SVGs, social assets, and microcopy. Load whenever creating or modifying UI components, stylesheets, landing pages, email templates, brand assets, design systems, or user-facing copy."
---

# Brand Identity and UI/UX Consistency

Senior guidance for applying an existing brand system consistently without
inventing a new one. This skill owns brand intent, design tokens, visual and
interaction consistency, asset standards, email branding, and voice. It does
not replace framework, email-authentication, BIMI, legal, or privacy guidance.

Apply repository rules plus `core-design-values`, `engineering-practices`,
`project-discipline`, `quality-assurance`, `local-first`, `docs`, and applicable
standards guidance. Route implementation detail to `web-frontend`,
`web-components`, `pwa`, `bimi`, `privacy`, `devsecops`, and `testing` where those
concerns dominate; use the email reference here for email mechanics.

## Scope and boundaries

- **Owns:** brand source-of-truth discovery, visual identity, color and type
  systems, design tokens, component and page consistency, logo/SVG standards,
  HTML email branding, extended touchpoints, voice, tone, and microcopy.
- **Does not own:** framework selection, application architecture, email
  deliverability infrastructure, BIMI evidence, legal review, or marketing
  strategy. Delegate those to the relevant skill or owner.
- **Existing brand wins.** Do not redesign, rename, recolor, or "modernize" a
  brand unless the request explicitly authorizes it.
- **No source, no claim.** If an authoritative brand source is missing, state
  the gap, use the smallest defensible provisional system, and label assumptions
  as provisional. Never claim official brand compliance without evidence.
- **Brand is a system, not a palette.** Colors, type, spacing, imagery, motion,
  wording, and component behavior must reinforce the same identity.

## Operating contract

1. **Discover before designing.** Locate brand guidelines, token files,
   component libraries, asset libraries, live templates, and owned examples.
2. **Freeze the source.** Record which files, versions, and owners are
   authoritative before changing UI or assets.
3. **Tokens before values.** Use semantic tokens for color, type, spacing,
   radii, elevation, motion, and breakpoints. No unexplained raw values.
4. **Preserve accessibility.** Treat WCAG 2.2 AA as the baseline for web and
   email; keyboard, focus, contrast, semantics, and reduced motion are required.
5. **Reuse the system.** Extend existing components and patterns before adding a
   new one. Every new component needs a reason, owner, and states.
6. **Design for real content.** Test long, short, empty, error, loading,
   localized, RTL, and enlarged-text cases; not only the ideal mockup.
7. **Keep channels coherent.** Web, product UI, email, social, docs, and app
   icons may adapt layout but must share identity and voice.
8. **Verify in the target.** Use browser, email-client, SVG, contrast, and
   responsive checks where available; record what could not be tested.
9. **No secrets or personal data.** Do not put credentials, customer data,
   private URLs, or production personal data in assets, examples, or audits.
10. **Stop on conflict.** When sources disagree, report the conflict and ask for
    an owner decision instead of silently choosing a new direction.

## Discovery protocol

Search in this order and record paths and versions:

1. Explicit brand guidelines, brand book, design-system documentation, and
   approved naming/voice guidance.
2. Token source: DTCG JSON, CSS custom properties, theme files, Tailwind/theme
   config, or generated token packages.
3. Component library, Storybook, design-system package, and usage examples.
4. Approved logo, icon, illustration, photography, and social-asset libraries.
5. Email templates, transactional templates, and ESP/brand settings.
6. Production UI and marketing pages, used as evidence of current behavior,
   not as authority when they contradict the approved source.
7. Screenshots and third-party copies, used only as last-resort evidence.

Treat an approved, current source as authoritative for brand intent. Treat
token/component code as authoritative for implementation behavior. If they
conflict, report both and ask which one is being changed. Never sample a brand
color from a compressed screenshot when a source asset or token exists.

## Design token system

Use a three-layer model:

- **Primitive tokens:** raw palette, type scale, spacing scale, radii, shadows,
  durations, and breakpoints. Not used directly by product components.
- **Semantic tokens:** role-based aliases such as `color.text.primary`,
  `color.surface.canvas`, `space.inline.md`, and `motion.feedback.short`.
- **Component tokens:** only where a component needs a stable override, such as
  `button.background.primary`; keep the set small and derived from semantics.

Prefer CSS custom properties for runtime theming and a versioned JSON source for
cross-platform generation. The W3C Design Tokens Community Group format is a
community specification; verify its current status before treating it as a
final standard. Generated CSS, TypeScript, iOS, Android, or email token files
must not be edited by hand.

Cover light, dark, and high-contrast modes; hover, focus, active, selected,
disabled, error, success, warning, and informational states. Text and essential
non-text contrast must meet WCAG 2.2. Never use color as the only carrier of
meaning.

## UI and UX governance

- Use semantic HTML and native controls before ARIA. One main landmark, logical
  headings, visible focus, keyboard operability, and a skip link where relevant.
- Define layout constraints and breakpoints in tokens. Support 320 CSS px
  reflow, 200% text zoom, text spacing, and long translations without clipping
  or horizontal scrolling.
- Design loading, empty, partial, error, success, disabled, and permission
  states. Prevent duplicate submissions and explain recovery.
- Forms need persistent labels, programmatic errors, input purpose, sensible
  autocomplete, and destructive-action confirmation.
- Use logical CSS properties and `dir` for RTL. Format dates, numbers,
  currencies, names, and addresses with `Intl` or the platform equivalent.
- Respect `prefers-reduced-motion`; keep motion informative, short, and
  interruptible. Avoid autoplay and parallax that cannot be disabled.
- Reuse the design system's spacing, type, radius, elevation, icon, and focus
  conventions. A one-off component is a brand inconsistency unless justified.
- Measure Core Web Vitals and image/font cost. Brand polish must not regress
  LCP, INP, CLS, or email weight without an explicit tradeoff.

## Logos and vector assets

- Use approved logo variants only: primary, compact, monochrome, reversed, and
  platform-specific. Do not redraw, recolor, stretch, rotate, outline, or add
  effects.
- Preserve clear space and minimum size. Use the supplied SVG when possible and
  a reviewed raster fallback when the target cannot render SVG reliably.
- Every SVG needs a `viewBox`, safe dimensions, intentional `preserveAspectRatio`,
  and no external dependencies at render time.
- Inline SVGs need accessible names when meaningful and `aria-hidden="true"`
  when decorative. Use `<title>` plus `role="img"` or an equivalent label.
- Treat SVG as executable content: remove scripts, event handlers, external
  references, `foreignObject`, and untrusted embedded data. Sanitize any SVG
  that is not from the approved asset library.
- Optimize with a reviewed tool and compare before/after rendering. Do not strip
  IDs, accessibility metadata, or necessary defs blindly.
- Provide favicon, Apple touch icon, maskable icon, social card, and app-icon
  variants where the product requires them. Keep safe zones for maskable icons.
- Record provenance, license, and approval for every brand asset.

## Email standards

- Separate transactional and marketing email. Transactional mail must remain
  useful without marketing consent; marketing mail needs unsubscribe and
  preference handling.
- Use resilient, table-based structure for critical layout and inline or
  embedded CSS where the client requires it. Do not depend on JavaScript,
  forms, external stylesheets, flexbox, or grid for essential content.
- Keep a readable single-column fallback, a 600 px-class content width unless
  the template system says otherwise, and tested dark-mode behavior.
- Include a plain-text alternative, meaningful subject/preheader, visible
  sender identity, logical headings, alt text, sufficient contrast, and
  touch-friendly links.
- Do not put essential information only in images. Use alt text for meaning and
  empty alt text for decorative images.
- Authenticate sending domains with SPF, DKIM, and DMARC. Use the `bimi` skill
  for BIMI, SVG Tiny PS, VMC/CMC, and provider-specific logo display.
- Add `List-Unsubscribe` and one-click `List-Unsubscribe-Post` where required,
  honor preferences promptly, and keep legal footer/address requirements.
- Minimize tracking, disclose it, and avoid personal data in URLs, pixels,
  subject lines, or third-party parameters.
- Test in the supported client matrix and record exact clients/versions; never
  claim universal email rendering.

## Extended touchpoints and voice

- Social cards, Open Graph images, favicons, app icons, PDFs, presentations,
  documentation, and support macros use the same identity, naming, and legal
  constraints as the product.
- Define voice attributes and a tone matrix: default, success, warning, error,
  empty, destructive, and recovery. Tone may adapt; personality and terminology
  must not drift.
- Microcopy is interface content: buttons name the action, errors explain what
  happened and how to recover, confirmations name the consequence, and empty
  states offer a next step.
- Use one term per concept across product, marketing, support, email, and code.
  Record deprecated names and migration guidance.
- Write inclusively and globally: avoid idioms, gendered defaults, violent
  metaphors, and culture-specific examples where a neutral alternative works.
- Localize content, not just strings. Check text expansion, pluralization,
  gender, honorifics, address formats, and reading direction.

## Pre-delivery audit

Run the checklist in `references/audit-checklist.md` before handoff. At minimum:

- Source and version recorded; no unexplained divergence or silent rebrand.
- Tokens used for color, type, spacing, radii, elevation, motion, and breakpoints.
- WCAG 2.2 AA checks pass for the changed surfaces; keyboard and focus verified.
- Responsive, zoom, long-content, RTL, and dark/high-contrast cases reviewed.
- Logo/SVG variants, clear space, dimensions, sanitization, and alt behavior pass.
- Email structure, plain text, dark mode, unsubscribe, authentication, and
  tracked-link behavior were tested in the supported clients.
- Voice, terminology, microcopy, and localized variants are consistent.
- Asset provenance, licensing, privacy, performance, and rollback are recorded.

## Review output format

1. **Scope and evidence.** Files, URLs/templates, browsers/clients, source
   versions, and anything that could not be verified.
2. **Findings.** Severity-ordered `[Blocking]`, `[Warning]`, or `[Suggestion]`
   with location, evidence, impact, required fix, and verification.
3. **Brand consistency.** Token coverage, component reuse, typography, color,
   spacing, imagery, logo treatment, and cross-channel coherence.
4. **Accessibility and content.** Semantics, keyboard/focus, contrast, responsive
   behavior, localization, voice, and terminology.
5. **Verification and residual risk.** Checks run, screenshots/client previews,
   accepted exceptions, owners, and follow-up decisions.

## Anti-patterns

- Sampling brand colors from screenshots or memory instead of source tokens.
- Inventing a palette, typeface, logo variant, or voice because the source was
  not found.
- Raw hex values, arbitrary spacing, or one-off components beside a tokenized
  system.
- Low-contrast "subtle" text, color-only status, invisible focus, or motion that
  ignores reduced-motion preferences.
- Stretching, recoloring, outlining, or crowding a logo; using the wordmark as
  a generic icon.
- Unsafe SVG handling, hidden external references, or unlicensed assets.
- Email layouts that depend on JavaScript, external CSS, or a single client.
- Missing unsubscribe, misleading subject lines, image-only content, or
  tracking personal data without disclosure.
- Different product names, capitalization, or error-message tone per channel.
- Claiming brand or accessibility conformance without source evidence and tests.

## Scripts

```sh
sh scripts/check-brand-identity.sh
```

The checker is offline and read-only. It verifies the skill contract, linked
references, required headings, repository registration, and documentation
wiring.

## References

- `references/source-of-truth.md` - discovery order, authority, conflicts,
  evidence, missing guidance, and repository checks.
- `references/design-tokens.md` - token layers, formats, color, type, spacing,
  states, themes, motion, versioning, and validation.
- `references/ui-ux-governance.md` - page/component governance, responsive
  layout, accessibility, states, forms, navigation, i18n, and performance.
- `references/logos-svg.md` - marks, variants, clear space, SVG construction,
  security, accessibility, optimization, platform variants, and licensing.
- `references/email-standards.md` - transactional/marketing rules, layout,
  client compatibility, accessibility, deliverability, privacy, and testing.
- `references/touchpoints-and-voice.md` - social assets, icons, documents,
  voice, tone, microcopy, terminology, and inclusive language.
- `references/audit-checklist.md` - severity model, pre-delivery checks,
  evidence, report format, and release gate.

## Related skills

- `web-frontend`, `web-components`, and `pwa` for implementation, browser
  behavior, components, and installability.
- `bimi` for BIMI, SVG Tiny PS, DMARC-gated logos, and provider evidence.
- `consortium` when available for standards selection, WCAG/W3C/WHATWG/IETF
  status, and conformance evidence.
- `privacy`, `devsecops`, `testing`, and `documentation` for tracking, security,
  verification, and release records.
