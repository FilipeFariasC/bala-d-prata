---
name: html
description: "Senior HTML guidance following the WHATWG HTML Living Standard: document structure, semantics, landmarks, forms and native controls, metadata, media, embedding, tables, accessibility, security-relevant attributes, and progressive enhancement. Use when authoring or reviewing HTML pages, templates, emails, or component markup."
---

# HTML

Platform guidance for HTML, based on the WHATWG HTML Living Standard. Styling
belongs to `css`; behavior to `javascript`; UI/UX acceptance to `web-frontend`;
brand assets to `brand-identity`.

## Scope and boundaries

- **Owns:** document structure, element semantics, content model, forms,
  metadata, media, tables, embedding, native accessibility, and
  HTML-relevant security behavior.
- **Does not own:** CSS layout, JavaScript APIs, framework component models,
  visual design, or backend validation.
- **Version language.** There is no frozen "HTML5" feature set; HTML is a
  Living Standard. State the retrieval date or the compatibility target when a
  claim depends on browser support.

## Operating contract

1. **Semantics first.** Choose the element by meaning, then style it. Native
   elements before `div` + ARIA.
2. **One coherent document outline.** `doctype`, `lang`, `dir`, title, meta,
   landmarks, one `main`, logical headings.
3. **Correct content model.** Do not nest interactive content inside
   interactive content; respect required children/attributes.
4. **Forms are contracts.** Labels, names, input types, `autocomplete`,
   constraints, error associations, and server validation.
5. **Progressive enhancement.** Essential navigation, content, and forms work
   without JavaScript where practical.
6. **Media is accessible.** Captions, transcripts, alt text, dimensions, and
   poster/fallback behavior.
7. **Treat markup as a security boundary.** Escape output, avoid untrusted
   `innerHTML`, sandbox embeds, and validate URLs.
8. **Validate the real output.** Use the W3C Nu validator or equivalent on
   rendered HTML, not only source templates.
9. **Test with real browsers and assistive technology.**
10. **Record evidence.** Validator output, browser/a11y checks, and what was not
    verified.

## Document structure

```html
<!doctype html>
<html lang="en" dir="ltr">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Page title</title>
    <meta name="description" content="Page description">
  </head>
  <body>
    <a href="#main">Skip to content</a>
    <header>...</header>
    <nav aria-label="Main">...</nav>
    <main id="main">...</main>
    <footer>...</footer>
  </body>
</html>
```

- Set `lang` to the content language and `dir` when direction is not LTR.
- Use one `h1` and a logical heading order; do not skip levels for styling.
- Use `<section>` only with a heading; otherwise prefer `div`.
- `<header>`/`<footer>` are not automatically landmarks inside every ancestor;
  rely on `main`, `nav`, `aside`, `form` with accessible names.
- Keep `<title>` unique and meaningful; prefer server-rendered titles.

## Native elements and accessibility

- Use `button` for actions and `a[href]` for navigation.
- Use `label` with `for`/`id` for every control; never placeholder-only.
- Use `fieldset`/`legend` for related controls.
- Use `details`/`summary`, `dialog`, `table`, `caption`, `th[scope]` natively.
- Do not add ARIA when native semantics suffice; never override native roles
  incorrectly.
- Provide `alt` for meaningful images and `alt=""` for decorative ones.
- Keep DOM order matching reading/focus order.
- Do not use `tabindex` above 0.

## Forms

- Use correct `type` (`email`, `url`, `number`, `date`, `search`, `password`),
  `inputmode`, and `autocomplete` tokens.
- Validate on the server; client constraints are UX.
- Associate errors with `aria-describedby` and `aria-invalid`; provide a summary
  with links to fields.
- Group related inputs; use `name` consistently; avoid duplicate IDs.
- Disable submit only while a request is genuinely pending, with an explanation.
- For destructive actions, name the consequence and require confirmation.

## Tables

- Data tables: `caption`, `thead`/`tbody`, `th[scope]`, and no layout tables.
- Layout tables in email need `role="presentation"` and no semantic damage.
- Responsive behavior belongs to `css`; keep the semantic table intact.

## Media and embedding

- `img`: dimensions, `srcset`/`sizes` where appropriate, `loading`/`fetchpriority`.
- `picture`/`source` for format/art direction.
- `video`/`audio`: controls, captions/transcripts, preload policy, poster.
- `iframe`: `title`, `sandbox`, `allow`, `referrerpolicy`, and a trusted `src`.
- `object`/`embed`: avoid unless required; treat content as untrusted.

## Metadata and SEO

- Unique title/description; canonical links; robots; Open Graph/Twitter cards.
- JSON-LD only for visible, accurate content.
- `hreflang` alternates for localized pages.
- Prefer server-rendered critical content for crawlers.

## Security-relevant HTML

- Escape text and attribute values in server templates; context matters.
- Avoid untrusted `innerHTML`, `document.write`, and template sinks; sanitize
  rich HTML with a maintained library.
- Allowlist URL schemes for `href`/`src`; beware `javascript:` and `data:`.
- Add `rel="noopener"` for `target="_blank"`.
- Use CSP-compatible patterns; avoid inline event handlers.
- Add CSRF tokens to state-changing forms as the backend requires.
- Never embed secrets or personal data in markup, comments, or data attributes.

## Email HTML

- Use table-based layout where clients require it, inline CSS, and a
  single-column fallback.
- Keep role semantics where clients support them; test the rendered message.
- See `brand-identity` for email standards and `bimi` for logo display.

## Validation and testing

- Validate rendered output with the W3C Nu validator or the project's checker.
- Test with keyboard, a screen reader, and at least one mobile viewport.
- Check forms with validation errors and no JavaScript.
- Check RTL and long translations.
- Record browser/AT versions and unverified clients.

## Review checklist

- [ ] Doctype, `lang`, `dir`, title, and metadata correct.
- [ ] One `main`; logical headings; landmarks named.
- [ ] Native elements and correct content models.
- [ ] Labels, errors, autocomplete, and input types complete.
- [ ] Alt text, captions, transcripts, and iframe titles present.
- [ ] Tables semantic; no layout tables outside email.
- [ ] No untrusted HTML sinks, unsafe URLs, or inline handlers.
- [ ] Validator passes on rendered output.
- [ ] Keyboard/screen-reader/mobile checks recorded.
- [ ] No secrets or personal data in markup.

## Anti-patterns

- `div`/`span` with click handlers instead of `button`/`a`.
- Placeholder-only labels and `aria-label` replacing visible labels.
- Multiple `h1`s or heading levels chosen for size.
- `alt` missing or stuffed with keywords.
- Nested interactive elements.
- `target="_blank"` without `rel="noopener"`.
- Unsafe `innerHTML` with server data.
- Using `table` for page layout on the web.
- Quoting "HTML5" as a fixed standard instead of checking the Living Standard.

## References

- `references/document-structure-and-forms.md` - element/landmark reference,
  form patterns, media, tables, and validation workflow.
- `web-frontend` for accessibility acceptance and UX policy.
- `css` for presentation and layout.
- `javascript` for behavior.
- `consortium` for WHATWG/W3C status.
- `brand-identity` for email and brand markup.
