# Document structure and forms

## Landmarks and structure

| Element | Role | Rule |
|---|---|---|
| `header` | banner when top-level | Not a landmark inside `main`/`section` |
| `nav` | navigation | Name multiple navs with `aria-label` |
| `main` | main | Exactly one visible `main` per page |
| `aside` | complementary | Use for tangential content |
| `footer` | contentinfo when top-level | Not a landmark inside `main`/`section` |
| `section` | region only with a name | Use a heading; otherwise `div` |
| `form` | form landmark only with a name | Not every form needs a landmark |

Headings must describe structure, not visual size. Use CSS for appearance.

## Text and inline semantics

- `p` for paragraphs; do not use `br` for spacing.
- `strong` for importance, `em` for stress, `b`/`i` only for typographic convention.
- `code`, `kbd`, `samp`, `var` for technical text.
- `time[datetime]`, `del`/`ins`, `mark`, `abbr[title]` when meaningful.
- `blockquote` with `cite` where appropriate.
- Avoid `small` for legal-only content that users need; keep it legible.

## Forms

```html
<form method="post" action="/settings">
  <input type="hidden" name="csrf_token" value="...">
  <fieldset>
    <legend>Contact</legend>

    <label for="email">Email</label>
    <input id="email" name="email" type="email" autocomplete="email"
           required aria-describedby="email-help email-error"
           aria-invalid="true">
    <p id="email-help">We use this only for account notices.</p>
    <p id="email-error" role="alert">Enter a valid email address.</p>
  </fieldset>

  <button type="submit">Save changes</button>
</form>
```

- Every control needs a label; `aria-label` is acceptable only when a visible
  label is impossible.
- Use `autocomplete` for identity, address, payment, and one-time codes.
- Use `novalidate` only if the client validation UI is fully replaced.
- Group radios with `fieldset`/`legend` and the same `name`.
- Checkboxes need labels and clear group headings.
- File inputs: `accept` is a hint, not enforcement.
- Include CSRF tokens as required by the backend.
- Show errors inline and in a summary; focus the summary or first invalid field.

## Media

```html
<img src="chart.avif" width="800" height="450" alt="Revenue rose 12% in Q3">

<video controls preload="metadata" poster="poster.jpg">
  <source src="demo.mp4" type="video/mp4">
  <track kind="captions" src="captions.vtt" srclang="en" label="English">
  Your browser does not support video. <a href="transcript.html">Transcript</a>.
</video>
```

- Provide dimensions to prevent layout shift.
- Do not autoplay audio; if video autoplays, mute it and provide controls.
- Captions are required for spoken video; transcripts for audio-only.

## Tables

```html
<table>
  <caption>Quarterly revenue</caption>
  <thead>
    <tr><th scope="col">Quarter</th><th scope="col">Revenue</th></tr>
  </thead>
  <tbody>
    <tr><th scope="row">Q1</th><td>$10k</td></tr>
  </tbody>
</table>
```

Never use tables for page layout on the web. In email, table layout is a
compatibility technique; keep `role="presentation"` and provide semantic
content inside cells.

## Validation workflow

1. Render the actual page/template.
2. Run the Nu validator (`vnu`) or the project's validator.
3. Fix structural errors before styling issues.
4. Check headings, landmarks, labels, and duplicate IDs.
5. Test keyboard order and a screen reader.
6. Test mobile viewport, 200% zoom, RTL, and long translations.
7. Record what was validated and what was not.
