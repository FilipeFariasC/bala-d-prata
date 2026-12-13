# Source of Truth and Discovery

Use this reference before changing a color, typeface, logo, component, email, or
piece of interface copy. The goal is to find the brand system that already
exists, identify who owns it, and avoid turning an implementation detail into a
silent rebrand.

## Discovery order

Search in this order, from most authoritative to least authoritative:

1. **Approved brand guidance.** Brand book, identity guidelines, voice and tone
   guide, naming policy, accessibility policy, and design-system principles.
2. **Token source.** DTCG JSON, CSS custom properties, theme files, Tailwind or
   design-system config, generated token packages, and documented aliases.
3. **Component and pattern source.** Component library, Storybook, design-system
   package, page templates, and documented usage rules.
4. **Approved asset library.** Logos, marks, icons, illustrations, photography,
   social cards, favicons, and app icons with provenance and license.
5. **Channel templates.** Email templates, landing-page templates, docs themes,
   presentation templates, and support macros.
6. **Production behavior.** Current UI and marketing pages. Treat these as
   evidence of what users see, not as authority when they conflict with an
   approved source.
7. **Screenshots and copies.** Last-resort evidence only. Compression, color
   profiles, scaling, and third-party edits make them unreliable for exact
   values.

Record what you found even when you cannot use it. A missing source is a finding,
not permission to invent one.

## Repository search

Use the repository's search tooling. A typical first pass:

```sh
rg -n --hidden -S \
  'brand|identity|design system|design token|logo|wordmark|type scale|voice' \
  -g '!node_modules' -g '!.git' -g '!dist' -g '!build' -g '!vendor' .
```

Look for common locations and files:

- `BRAND.md`, `brand/`, `branding/`, `identity/`, and `design-system/`
- `tokens/`, `tokens.json`, `theme/`, `themes/`, `styles/tokens.css`
- `tailwind.config.*`, `src/styles/`, `src/theme/`, and component-library docs
- `public/`, `static/`, `assets/`, `icons/`, `logos/`, and `social/`
- `emails/`, `email-templates/`, `templates/`, and ESP-specific template files
- `docs/`, `README`, contribution guides, and release notes

If the repository is large, exclude generated output and dependencies. Do not
search secrets, private customer assets, or unrelated repositories.

## Authority and conflicts

There are two different questions:

- **Brand intent:** what the brand is supposed to be.
- **Implementation truth:** what the current code or template actually does.

Use the approved brand source for intent and the token/component source for
implementation behavior. If they disagree, report both instead of choosing a
new design.

| Conflict | Resolution |
|---|---|
| Brand guide vs. production UI | Guide defines intent; production may be drift. Report and ask for the owner's decision. |
| Token source vs. component hardcoded values | Token source wins for implementation; hardcoded values are defects unless documented. |
| Two token files | Determine which is generated, which is canonical, and which environment consumes each. Do not merge silently. |
| Two logo variants | Use the approved variant for the target; never invent a third variant to bridge them. |
| Marketing copy vs. product copy | Preserve the approved product term unless the brand owner says otherwise; report inconsistencies. |
| Screenshot vs. source asset | Source asset or approved token wins. Screenshots are evidence of rendering, not color specification. |
| Old template vs. new guide | Prefer the current guide, but verify the template's consumers and migration status before changing it. |

When the conflict is material, stop at the decision boundary: state the options,
the evidence, the impact, and who must choose. Do not resolve a brand-owner
decision by personal preference.

## Evidence capture

For every authoritative source, record:

- path, URL, or asset identifier;
- version, commit, or retrieval date;
- owner or approving team, if known;
- scope and platform;
- status: approved, draft, legacy, generated, or unknown;
- relevant excerpts or token names;
- known exceptions and their approval.

For rendered evidence, record:

- browser/client and version;
- viewport, zoom, and device pixel ratio;
- light/dark/high-contrast mode;
- locale and text direction;
- screenshot or recording location;
- what the evidence does and does not prove.

Never put secrets, customer data, private URLs, or personal data in evidence
files. Redact identifiers that are not needed to explain the finding.

## Missing or stale guidance

If the brand source is missing:

1. Inventory the values and patterns already used by the product.
2. Separate stable evidence from one-off drift.
3. Use the smallest provisional system needed for the change.
4. Label it provisional in the change report, with the missing decision and
   owner.
5. Ask for the approved source before making a broad visual change.

If the source is stale:

- Check the date, owner, and whether a newer token/component source supersedes it.
- Do not silently modernize the brand.
- Preserve compatibility for existing consumers and document the migration path.
- Record the verified status and any standards/source that could not be checked
  offline.

## Repository checklist

- [ ] Brand guidance, token source, component source, and asset library located.
- [ ] Canonical source and generated outputs distinguished.
- [ ] Owner and version/date recorded.
- [ ] Current UI compared with the approved source.
- [ ] Conflicts and stale guidance reported, not silently resolved.
- [ ] Existing assets and licenses identified before reuse.
- [ ] Assumptions labeled provisional; no official compliance claimed without
      evidence.
- [ ] No secrets, personal data, or customer assets copied into the repository
      or audit report.
