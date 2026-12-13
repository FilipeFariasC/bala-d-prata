# Extended Brand Touchpoints and Voice

Brand identity extends beyond the website and product shell. Social cards,
icons, documents, support content, and every line of interface copy either
reinforce or erode the same system. Adapt the surface, not the identity.

## Social and sharing assets

- Use the approved Open Graph/ social-card template, logo variant, type, and
  safe area. Keep the primary title readable at small preview sizes.
- Provide `og:title`, `og:description`, `og:image`, `og:url`, and image alt text
  where supported. Use the platform's current card documentation; common image
  dimensions are not a guarantee.
- Do not bake volatile prices, dates, or claims into a static card unless the
  card is regenerated with the page.
- Keep text out of the outer crop zone. Test square, landscape, and mobile
  previews.
- Use absolute HTTPS image URLs and stable cache names for social previews.
- Verify the rendered card in the target platform's debugger/preview where
  available.
- Do not use a logo as a decorative background at low contrast or behind text.

## Favicons and app icons

- Provide an SVG favicon where supported and an ICO/PNG fallback for older
  clients.
- Provide Apple touch icons and Android/maskable icons with the required safe
  zone. Do not let a platform crop the mark.
- Keep the icon legible at 16×16, 32×32, and store sizes. Test on light and dark
  browser themes.
- Use the approved icon, not the full wordmark, when the surface is too small.
- Update the manifest, HTML links, cache version, and store metadata together.
- Check installed PWA, browser tab, bookmark, and share-sheet rendering.

## Documents and presentations

- Use the approved document and presentation templates for title, body, tables,
  charts, footers, and legal text.
- Embed fonts only when licensing permits; otherwise use approved fallbacks.
- Produce tagged, accessible PDFs where the format supports it: reading order,
  headings, alt text, table headers, language, and document title.
- Keep source files and exported PDFs versioned and reviewable. Do not ship a
  deck that cannot be edited by the owner.
- Export charts with accessible colors, labels, and a text summary. Do not rely
  on color alone.
- Use the same terminology and claims as the product and website.
- Remove speaker notes, customer data, and internal metadata before external
  distribution.

## Voice and tone

Define voice as a small set of durable attributes, then vary tone by context.
For example:

| Context | Tone | Example rule |
|---|---|---|
| Default product UI | Calm, direct, helpful | Lead with the action and result |
| Success | Brief, specific | Confirm what changed, not just "Success!" |
| Warning | Clear, non-alarmist | State the risk, the trigger, and the next step |
| Error | Accountable, actionable | Explain what happened and how to recover |
| Destructive | Explicit, cautious | Name the object and consequence; offer undo where possible |
| Empty state | Encouraging, practical | Explain the value and offer one next action |
| Marketing | Expressive but truthful | Keep claims and urgency defensible |

- Write in the brand's approved person and point of view. Do not mix "we", "you",
  and impersonal constructions without a reason.
- Prefer concrete verbs and short sentences. Remove filler, hype, and internal
  jargon.
- Use sentence case consistently unless the brand guide says otherwise.
- Avoid idioms, puns, and cultural references that do not localize safely.
- Keep personality in word choice and rhythm, not in unclear labels.

## Microcopy

Microcopy is part of the interface contract:

- **Buttons:** name the action (`Save changes`, `Delete project`), not `OK` or
  `Submit` when a specific verb is possible.
- **Labels:** describe the data, not the widget. Keep labels visible.
- **Hints:** explain format or consequence before the user acts.
- **Errors:** identify the field, the problem, and the recovery. Do not blame the
  user or expose stack traces/internal codes.
- **Confirmations:** name what will happen and whether it can be undone.
- **Empty states:** explain why the state exists and offer one useful next step.
- **Notifications:** lead with the change and keep the action close.
- **Legal/consent:** use plain language; do not hide meaning in links or
  preselected options.

Keep microcopy consistent across web, email, support macros, app stores, and
error telemetry shown to users. If the same concept has different names, pick
one and document the migration.

## Terminology and naming

- Maintain a glossary of product names, features, roles, plans, and legal
  entities.
- Preserve capitalization, spacing, and punctuation exactly as approved.
- Distinguish product name, company name, feature name, and generic noun.
- Use the same term in navigation, headings, buttons, emails, docs, and error
  messages.
- Record deprecated names and aliases so search, support, and redirects can
  handle them.
- Do not rename a feature for a campaign without a product-owner decision and a
  migration plan.
- Check trademarks, third-party marks, and regional naming constraints with the
  appropriate owner.

## Inclusive and global language

- Avoid gendered defaults, ableist metaphors, violent language, and idioms that
  do not translate.
- Use person-first or identity-first language according to the community's
  preference and the brand's guidance.
- Do not use color, ability, race, gender, or culture as a shortcut for
  personality or status.
- Provide neutral alternatives for names, titles, honorifics, and family
  structures.
- Test pluralization, gender, honorifics, address formats, and reading direction
  in the target locales.
- Keep examples and imagery representative without tokenism.
- Check that accessibility text, alt text, and error messages are localized too.

## Review checklist

- [ ] Social cards use approved assets, safe areas, alt text, and stable URLs.
- [ ] Favicon and app icons are legible at small sizes and platform-safe.
- [ ] Documents/presentations use approved templates and accessible exports.
- [ ] Voice attributes and tone are consistent with the context.
- [ ] Buttons, labels, errors, confirmations, and empty states are actionable.
- [ ] One term per concept across product, email, support, and docs.
- [ ] Copy is inclusive, localizable, and free of unexplained idioms.
- [ ] Deprecated names and migration notes are recorded.
- [ ] No customer data, secrets, or internal metadata in shared assets.
