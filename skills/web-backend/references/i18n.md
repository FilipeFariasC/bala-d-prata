# Backend i18n

## Locale negotiation

- Determine locale from URL, user preference, or `Accept-Language` as product requires.
- Fallback chain explicit; default locale stable.
- Persist locale choice safely (cookie/profile) with CSRF/SameSite considerations.

## Messages

- Use message catalogs/ICU formatting; no string concatenation.
- Translate validation errors, API error messages (user-facing), emails, notifications.
- Keep internal log messages stable; do not depend on localized text for logic.

## Time, number, currency

- Store timestamps in UTC; convert at edges for display.
- Handle time zones explicitly (`tzinfo`); test DST boundaries.
- Use locale-aware currency/number formatting; store money in minor units/decimal as appropriate.

## Email/content

- Localize subject/body; include plain text where needed.
- Date/time/currency in recipient locale and time zone.

## Rails

- `I18n.t`, locale files, pluralization, lazy lookup.
- `available_locales`, `default_locale`, fallback config.
- Test missing translations in CI.
