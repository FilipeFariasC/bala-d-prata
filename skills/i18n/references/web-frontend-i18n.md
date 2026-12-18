# Frontend i18n and Localization

## Basics

- Set `<html lang="...">` and `dir="ltr|rtl"` per locale.
- Externalize user-visible strings into message catalogs; no hardcoded UI copy.
- Use stable keys; include context for translators.

## Formatting

Use Intl APIs, not manual formatting:
- `Intl.DateTimeFormat` for dates/times; include time zone.
- `Intl.NumberFormat` for numbers/currency/percent.
- `Intl.PluralRules` for plural categories.
- `Intl.RelativeTimeFormat` for "3 days ago".
- `Intl.Collator` for locale-aware sorting.

## Content

- Support pluralization, gender, and variable interpolation safely.
- Avoid string concatenation; sentence structure varies by locale.
- Translate alt text, labels, errors, empty states, metadata, notifications.
- No text in images; ensure font coverage.
- Pseudo-localize in development to catch truncation/overflow/hardcoded strings.

## RTL

- Use logical CSS properties (`margin-inline-start`) where possible.
- Mirror directional icons/layout; do not mirror logos/media/playback.
- Test bidirectional content (user input mixed LTR/RTL).

## Routing/SEO

- Locale-aware routes; persist user locale choice appropriately.
- `hreflang` alternates and localized canonical/sitemap.
- Localize title/description/Open Graph and structured data.
