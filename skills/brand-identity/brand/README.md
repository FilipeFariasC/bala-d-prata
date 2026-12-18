# Brand specification package

This directory is a scaffoldable brand specification for humans and AI agents.
It packages brand intent, identity metadata, tokens, semantics, assets, voice,
examples, and SEO metadata in one reviewable place.

## What this is

- A **structure**, not permission to invent a brand.
- A **source-of-truth package** after the brand owner approves it.
- A **human guide** for designers, developers, writers, and reviewers.
- An **AI contract** for agents that create or modify brand-dependent work.

The template ships with placeholders and `status: provisional`. It is not an
official brand specification until it is reviewed and approved.

## Authority

Existing approved brand sources remain authoritative. Do not create this package
to replace an approved brand guide without an explicit migration decision.

If existing guidance conflicts with this package:

1. Record both sources in `manifest.json`.
2. Keep the approved source as authoritative for brand intent.
3. Ask the brand owner which source should change.
4. Never silently choose a new palette, typeface, logo, or voice.

## Read order

1. `manifest.json` — status, owner, sources, generated outputs.
2. `style-tiles/` — provisional visual directions when identity is undecided.
3. `design/` — visual intent and rules.
4. `identity/` — canonical brand and organization metadata.
5. `tokens/` — raw palette, spacing scale, typography, themes.
6. `semantics/` — intent and role aliases.
7. `assets/` — approved files and provenance.
8. `voice-and-tone/` — voice, tone, terminology, microcopy.
9. `examples/` — concrete implementations.
10. `seo/` — page and structured-data metadata.

Read `style-tiles/` only when exploring or deciding a new identity. If a brand
direction is already approved, follow `design/` and the canonical topics.

## Status model

| Status | Meaning |
|---|---|
| `provisional` | Template or draft; placeholders allowed; not an official source. |
| `approved` | Owner-reviewed; required for release; no unresolved placeholders. |
| `deprecated` | Kept only for migration and history. |

## Editing rules

- Edit **source** files, not generated files.
- Use IDs and references; do not duplicate values across topics.
- Treat generated files as read-only; regenerate with the project tooling.
- Add provenance, license, and approval for every asset.
- Validate before handoff:

  ```sh
  sh skills/brand-identity/scripts/validate-brand.sh brand --require-approved
  ```

- Keep secrets, personal data, and unlicensed assets out of this directory.

## Generated outputs

Files marked `generated: true` in `manifest.json` are derived from source files.
Do not hand-edit them. Regenerate them when their source changes.

## Topic map

| Topic | Purpose |
|---|---|
| `style-tiles/` | Provisional visual directions and decision evidence before brand commitment. |
| `design/` | Visual intent, prose rationale, and explicit do's and don'ts. |
| `identity/` | Brand metadata, canonical organization, Schema.org JSON-LD. |
| `tokens/` | Raw palette, spacing scale, typography, themes. |
| `semantics/` | Intent/role aliases, states, component tokens. |
| `assets/` | Approved assets with provenance, license, and checksums. |
| `voice-and-tone/` | Voice attributes, tone matrix, terminology, microcopy. |
| `examples/` | Human and AI examples tied to tokens, assets, and copy rules. |
| `seo/` | Page metadata, Open Graph/Twitter, hreflang, JSON-LD usage. |
| `schemas/` | Offline validation schemas for machine-readable files. |
