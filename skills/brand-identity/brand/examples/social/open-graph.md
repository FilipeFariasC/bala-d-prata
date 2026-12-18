# Example: Open Graph card

> Status: provisional. This is a specification, not an approved image.

## Asset

- File: `assets/social/open-graph.png`
- Safe zone: keep critical text away from platform crop edges.
- Logo: approved variant with clear space.
- Typography: `font.family.sans`; no one-off font.
- Color: semantic roles from `semantics/roles.json`.

## Metadata

- `og:title`: concise, matching visible page title.
- `og:description`: matching page description; no keyword stuffing.
- `og:image`: absolute HTTPS URL.
- `og:image:alt`: concise description of the card.
- `og:url`: canonical URL.
- `og:type`: page type.

## Rules

- Do not bake volatile prices, dates, or claims into static images.
- Test the rendered preview in target platform debuggers.
- Use locale-specific cards with `hreflang`/localized metadata where needed.
- Record dimensions and checksum in `assets/manifest.json`.

## Review

- [ ] Safe area and small-preview legibility verified.
- [ ] Alt text present.
- [ ] Canonical URL correct.
- [ ] Preview checked in target platforms.
