# Transactional and Marketing Email Standards

Email is a constrained, client-dependent brand surface. The same brand system
applies, but layout, CSS, images, and interactivity must degrade safely. This
reference covers HTML email standards and practical compatibility. Use `bimi`
for BIMI-specific logo, evidence, and provider rules, and the sending platform's
current documentation for deliverability configuration.

## Channel rules

| Concern | Transactional | Marketing |
|---|---|---|
| Trigger | User action or account event | Campaign or lifecycle intent |
| Consent | Necessary for the transaction; still honor preferences | Requires applicable consent and preference management |
| Unsubscribe | Follow applicable law/policy | Required, visible, and functional |
| Personalization | Use only data needed for the transaction | Use only consented, necessary data |
| Tracking | Minimize; disclose where required | Consent-aware; honor opt-outs |
| Content | Receipt, reset, alert, confirmation, status | Promotion, newsletter, announcement, nurture |

Do not disguise marketing as transactional, and do not make a transactional
message depend on marketing consent. Follow the stricter of applicable law,
contract, provider policy, and company standard.

## Structure and layout

- Use a resilient table-based structure for critical layout. Do not depend on
  JavaScript, forms, external stylesheets, flexbox, or grid for essential
  content.
- Keep a single-column fallback and a content width around 600 px unless the
  approved template system specifies otherwise.
- Put the preheader immediately after the subject/header area, hide it visually,
  and prevent it from leaking into the body.
- Use `role="presentation"` on layout tables; do not use tables for semantic
  content structure.
- Keep the primary message and call to action in the first screenful without
  images. Do not make the email useless when images are blocked.
- Use one clear primary action per message. Secondary actions should not compete
  visually.
- Provide a plain-text alternative with the same information, links, and legal
  footer. Do not send HTML-only mail when a text part is expected.
- Keep the footer consistent: sender identity, contact path, preference/
  unsubscribe link, legal address where required, and privacy link.

## CSS and client compatibility

- Inline critical CSS where the target clients require it; use a `<style>` block
  for media queries and progressive enhancement.
- Use supported properties and simple selectors. Avoid CSS variables for
  critical rendering unless the supported client matrix proves fallbacks.
- Use conditional comments only where the support policy explicitly includes
  the target, such as older Outlook on Windows. Do not let a hack become the
  only layout.
- Test web fonts with fallback stacks; do not let text disappear while a font
  loads. Consider system fonts for reliability.
- Use `max-width`, percentage widths, and `width` attributes carefully. Test
  Outlook's rendering and mobile scaling behavior.
- Avoid negative margins, absolute positioning, and complex nesting for critical
  content.
- Keep CSS and HTML weight under a documented budget. Remove unused template
  branches and oversized comments.
- Do not use CSS animations as the only signal; respect `prefers-reduced-motion`
  where the client supports it.

## Accessibility

- Use a meaningful `lang` and `dir` on the document/body where supported.
- Keep heading structure logical even when visual styling differs.
- Use sufficient contrast for text, links, buttons, and focus indicators.
- Provide descriptive alt text for meaningful images and empty alt text for
  decorative images.
- Do not use image-only text for essential information. If an image contains
  text, repeat the meaning in real text.
- Make links descriptive and large enough to tap. Avoid adjacent links with no
  separation.
- Use real text for the unsubscribe and preference links; do not hide them in an
  image.
- Test with images blocked, CSS disabled, zoomed text, screen readers, and
  keyboard navigation where the client supports it.
- Do not claim email accessibility conformance without testing the actual
  rendered message.

## Content and personalization

- Write a truthful subject line and preheader that match the body. Avoid
  misleading urgency and deceptive sender names.
- Personalize with fallbacks for missing names or data. Escape dynamic values and
  never interpolate untrusted HTML.
- Keep personal data out of subject lines, preheaders, URLs, image filenames,
  and third-party tracking parameters unless necessary and approved.
- Localize dates, currencies, addresses, names, and plural forms. Do not
  concatenate translated fragments.
- Keep transactional copy calm and actionable. Marketing copy can be expressive
  but must preserve the brand's voice and claims discipline.
- Review legal, pricing, health, financial, and regulated claims with the
  appropriate owner.

## Deliverability and authentication

- Authenticate the sending domain with SPF, DKIM, and DMARC. Align the visible
  From domain with the authenticated domain where required.
- Use a dedicated subdomain or IP strategy appropriate to volume and reputation;
  do not improvise infrastructure in a brand change.
- Keep links on branded, trusted domains; avoid URL shorteners that obscure the
  destination or break authentication.
- Monitor bounces, complaints, blocklists, and engagement. Do not trade list
  hygiene for reach.
- Use BIMI only after DMARC enforcement and provider requirements are met; see
  the `bimi` skill.
- Do not claim inbox placement or universal logo display. Providers decide.

## Privacy and tracking

- Minimize tracking pixels, click parameters, and third-party requests.
- Disclose tracking where required and honor consent/opt-out signals.
- Do not put personal data in URLs, pixels, subject lines, or analytics
  dimensions.
- Use first-party or approved domains for tracking where possible.
- Provide a preference center and honor unsubscribe requests promptly.
- Keep retention and deletion rules for email events and personalization data.
- Redact personal data from screenshots, test reports, and audit evidence.

## Dark mode and images

- Test the message in light and dark modes with the supported clients.
- Declare `color-scheme`/`supported-color-schemes` where supported, but do not
  rely on it alone.
- Provide light/dark logo variants when the brand requires them; ensure the mark
  remains legible.
- Avoid transparent PNGs that disappear on dark backgrounds. Use a controlled
  background or approved variant.
- Set image dimensions to prevent layout shift. Provide alt text and a text
  fallback for critical information.
- Optimize image weight and use HTTPS-hosted assets with cache-friendly names.
- Do not use background images for essential content.

## Testing matrix

Test the actual rendered message, not only the HTML source:

- Gmail web, iOS, and Android;
- Apple Mail on macOS and iOS;
- Outlook on Windows, macOS, and web where supported;
- Yahoo Mail and the organization's primary regional clients;
- mobile narrow width, desktop width, and dark mode;
- images blocked, external CSS blocked, and plain-text view;
- screen reader and keyboard where the client supports them;
- link destinations, unsubscribe, preference center, and authentication headers.

Record exact clients/versions and what was not tested. Client behavior changes;
do not turn a one-time test into a permanent compatibility claim.

## Review checklist

- [ ] Transactional/marketing classification and consent are correct.
- [ ] Table-based critical layout, single-column fallback, and 600 px-class width.
- [ ] Inline/embedded CSS appropriate to the supported clients.
- [ ] Plain-text alternative and visible unsubscribe/preference path.
- [ ] Accessible headings, contrast, alt text, links, and language/direction.
- [ ] Images are non-essential, sized, optimized, and have fallbacks.
- [ ] SPF, DKIM, and DMARC configured; BIMI delegated to the `bimi` skill.
- [ ] Tracking minimized, disclosed, and free of personal data.
- [ ] Dark mode and blocked-image rendering checked.
- [ ] Supported client matrix tested and recorded.
