# Example: landing page

> Status: provisional. This is a specification, not approved content.

## Composition

1. Header: approved logo, primary navigation, primary action.
2. Hero: one primary message and one primary action.
3. Proof: approved claims with evidence; no invented numbers.
4. Features: benefit-led sections using one term per concept.
5. Footer: legal, privacy, contact, and locale links.

## Content rules

- One `h1`; logical heading order.
- Hero copy from approved messaging; no hype beyond evidence.
- Buttons use action verbs from `voice-and-tone/microcopy.md`.
- Images use approved assets with alt text from `assets/manifest.json`.
- No essential information only in images.

## Visual rules

- Use semantic roles for color and type, not raw values.
- Respect spacing scale and responsive tokens.
- Test 320 px, 200% zoom, long translations, RTL, dark mode, and reduced motion.
- Keep LCP image and font cost within the project performance budget.

## Metadata

Use `seo/metadata-template.json`. Page title and description must match visible
content. Generate organization JSON-LD from `identity/organization.json`.

## Review

- [ ] Approved logo variant and clear space.
- [ ] Semantic token coverage.
- [ ] Accessibility checks recorded.
- [ ] Metadata and Open Graph preview verified.
- [ ] No unapproved claims or invented terms.
