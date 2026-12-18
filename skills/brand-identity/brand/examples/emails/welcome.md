# Example: welcome email

> Status: provisional. Replace with approved email content.

## Header

- Subject: `Welcome to <Product Name>`
- Preheader: `Your workspace is ready. Start by creating a project.`
- From: approved sender identity.
- Logo: approved light/dark variant from `assets/manifest.json`.

## Body

1. Greeting using approved voice.
2. One primary action: `Create your first project`.
3. Short support path.
4. Footer with legal/address, unsubscribe/preference links, and locale link.

## Layout

- Resilient table structure; single-column fallback.
- Readable without images and in dark mode.
- Sufficient contrast, alt text, touch-friendly links.
- Plain-text alternative included.

## Trust

- No invented promotions or claims.
- No personal data in tracking URLs or pixels.
- SPF, DKIM, and DMARC handled by the sending platform.
- BIMI deferred to the `bimi` skill.

## Review

- [ ] Supported client matrix tested.
- [ ] Unsubscribe and preferences work.
- [ ] Plain text matches HTML intent.
- [ ] Dark mode and blocked images reviewed.
