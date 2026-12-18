---
name: i18n
description: "Senior internationalization and localization guidance for locale negotiation, message catalogs and ICU messages, pluralization and gender, Unicode and CLDR formatting, dates and time zones, RTL and bidirectional text, locale-aware routing, translation workflows, testing, and fallback policy. Use when adding locales, translating UI, emails, or API messages, or reviewing language and direction handling."
---

# Internationalization and Localization

Shared guidance for every user-facing surface: web UI, server-rendered pages,
emails, notifications, API messages, CLI output, documents, and marketing copy.
Brand voice belongs to `brand-identity`; HTML `lang`/`dir` markup to `html`;
framework integration to Angular/Vue/Svelte/Rails/NestJS skills.

## Scope and boundaries

- **Owns:** locale model, negotiation, message design, pluralization,
  formatting with CLDR data, time zones, Unicode handling, bidi/RTL strategy,
  routing/SEO integration, fallback, translation workflow, and i18n testing.
- **Does not own:** brand terminology decisions, framework-specific APIs,
  backend request policy, or CSS layout mechanics.
- **Distinguish i18n from l10n.** Internationalization is the design that
  supports locales; localization is the translated, locale-specific content.

## Operating contract

1. **Define supported locales and their variants.** Use BCP 47 tags
   (`pt-BR`, `en-US`, `zh-Hant-TW`) and a canonical fallback chain.
2. **Externalize all user-visible strings.** No hardcoded copy in components,
   controllers, emails, or errors shown to users.
3. **Use ICU MessageFormat or the project's equivalent.** Support arguments,
   plurals, selects, and nested messages; never concatenate translated fragments.
4. **Format with `Intl` or CLDR-backed libraries.** Dates, numbers, currency,
   percent, relative time, lists, and collation.
5. **Store instants in UTC; render in the user's time zone.** Persist the zone
   explicitly; test DST boundaries.
6. **Design for text expansion and RTL.** Logical CSS properties, flexible
   layouts, mirrored directional icons, and bidi isolation for mixed content.
7. **Translate context, not just words.** Provide keys with context, screenshots,
   character limits, and placeholders for translators.
8. **Negotiate locale explicitly.** URL > user preference > `Accept-Language`
   > default, as the product defines; document the order.
9. **Fallback is visible.** Missing translations should be detected and logged,
   not silently mixed forever.
10. **Test pseudo-locales and real locales.** Include long strings, CJK, Arabic,
    Hebrew, Hindi, and locale-specific dates/numbers.
11. **Record evidence.** Locale matrix, formatting checks, screenshots, and what
    was not verified by native speakers.

## Locale model

- Language, script, region, and variants are distinct: `sr` vs `sr-Latn` vs
  `sr-Latn-RS`.
- Do not infer time zone from locale.
- Do not infer language from country.
- Support a documented fallback chain, for example
  `pt-BR → pt → en`.
- Normalize and validate tags; reject untrusted locale input against an
  allowlist.

## Message catalogs

```json
{
  "cart.items": "{count, plural, =0 {Your cart is empty} one {# item} other {# items}}",
  "invite.sent": "Invitation sent to {email}",
  "account.deleted": "{name} deleted the account on {date, date, long}"
}
```

Rules:

- Stable keys by domain and meaning, not by English text.
- Keep messages complete sentences with named placeholders.
- Do not reuse a key for different meanings.
- Preserve placeholder names across locales.
- Escape untrusted arguments at render time; do not translate HTML.
- Version catalogs and validate placeholder parity in CI.

## Plurals, gender, and select

CLDR plural categories are language-specific: English has `one`/`other`,
Polish has `one`/`few`/`many`/`other`, Arabic has six. Use the runtime's
`Intl.PluralRules` or the message library's CLDR data. For gendered or
contextual messages, use `select`:

```text
{role, select, admin {Administrator} other {Member}} updated the project
```

Never build plurals with `count === 1 ? ... : ...`.

## Formatting

```js
new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeZone }).format(date);
new Intl.NumberFormat(locale, { style: "currency", currency }).format(amount);
new Intl.RelativeTimeFormat(locale, { numeric: "auto" }).format(-3, "day");
new Intl.ListFormat(locale, { type: "conjunction" }).format(names);
```

- Pass the locale explicitly; do not rely on the host default in SSR or tests.
- Store money in minor units or decimal types; format only at presentation.
- Include time zone in date-time output where ambiguity matters.
- Use ISO 8601 for machine-readable dates.

## Unicode and text

- Normalize input deliberately (NFC for storage/comparison where appropriate).
- Count grapheme clusters, not UTF-16 code units, for user-visible length.
- Case folding and sorting are locale-sensitive; use `Intl.Collator`.
- Avoid truncating by slicing code units; use `Intl.Segmenter` where supported.
- Sanitize and validate untrusted text; beware bidi override characters in
  security-sensitive displays.
- Ensure font coverage for the scripts you claim to support.

## RTL and bidi

- Set `dir` on `html` or the nearest container; use logical CSS properties.
- Mirror directional icons (back/forward, progress) but not logos, media, or
  playback controls.
- Isolate user-generated mixed-direction text with `<bdi>` or `dir="auto"`.
- Test forms, tables, code blocks, and charts in RTL.
- Do not reverse strings manually.

## Routing and SEO

- Choose URL strategy: path prefix (`/pt-BR/`), subdomain, or query; document it.
- Persist user choice in a cookie/profile with consent and CSRF care.
- `hreflang` alternates, localized canonical, sitemap, title, description,
  Open Graph, and structured data.
- Redirect negotiation carefully; avoid redirect loops and cache poisoning.
- Keep locale in links and emails; do not depend on session-only locale.

## Backend and email integration

- Negotiate from the URL, authenticated user preference, then
  `Accept-Language`, with an allowlisted fallback.
- Localize user-facing API errors, validation messages, emails, and
  notifications; keep internal logs and metrics stable and unlocalized.
- Do not switch logic on translated strings; use stable codes.
- Localize subject, preheader, body, alt text, and date/currency per recipient.
- Ensure email links carry the locale and remain valid.

## Rails integration

- `I18n.t`, `config/locales`, lazy lookup, `available_locales`,
  `default_locale`, and fallbacks.
- Localize mailers, errors, dates, and currencies.
- Test missing translations in CI.
- Details belong to the `rails` skill; shared rules live here.

## Translation workflow

1. Extract messages into the catalog.
2. Provide context, screenshots, limits, and glossary.
3. Translate with a professional or community workflow.
4. Review by a native/fluent speaker for critical surfaces.
5. Run placeholder/ICU validation and pseudo-localization.
6. Test the locale matrix.
7. Publish and monitor missing-key reports.

Do not machine-translate legal, medical, security, or high-risk content without
human review.

## Testing

- Pseudo-locale for truncation and hardcoded strings.
- Placeholder parity tests per locale.
- Snapshot or targeted tests for formatting with fixed locale and time zone.
- RTL screenshots and keyboard checks.
- Plural-category tests for representative counts.
- Email client checks for localized messages.
- Missing-key detection in CI.

## Review checklist

- [ ] Locale tags, supported set, and fallback chain documented.
- [ ] No hardcoded user-visible strings.
- [ ] ICU messages with placeholder parity and plural categories.
- [ ] Dates, numbers, currency, lists, and relative time via CLDR data.
- [ ] UTC storage, explicit time zone display, DST tested.
- [ ] Text expansion, long words, and bidi/RTL verified.
- [ ] `lang`/`dir`, hreflang, canonical, and localized metadata.
- [ ] Backend errors, emails, and notifications localized; logs stable.
- [ ] Translation workflow includes context and review.
- [ ] Locale test matrix and unverified areas recorded.

## Anti-patterns

- String concatenation or translated fragments.
- Manual pluralization.
- Storing localized text in the database as the only value.
- Using locale to infer time zone or country.
- Translating log messages used for logic/alerting.
- Reversing text for RTL.
- Placeholder-only or hardcoded UI strings.
- Assuming English text length when designing layout.
- Machine translation without review for high-risk content.

## References

- `references/web-frontend-i18n.md` - frontend Intl, catalogs, RTL, routing, and SEO.
- `references/web-backend-i18n.md` - backend negotiation, messages, time zones, currency, and email.
- `html`, `css`, and `javascript` for platform mechanics.
- `web-frontend` and `web-backend` for application policy.
- `angular`, `vue`, `svelte`, `rails`, and `nestjs` for framework integration.
- `brand-identity` for voice and terminology.
- `consortium` for Unicode, CLDR, BCP 47, and W3C status.
