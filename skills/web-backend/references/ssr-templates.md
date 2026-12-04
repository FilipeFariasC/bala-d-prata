# SSR and Templates

## Rendering safety

- Escape output by default. Treat all user data as untrusted.
- Avoid raw HTML sinks: Rails `raw`/`html_safe`, EJS unescaped output, unsafe template helpers.
- If HTML is required, sanitize with strict allowlist and audit.

## CSRF and forms

- Include CSRF tokens in browser forms and AJAX requests as framework requires.
- Rails: `csrf_meta_tags`, `protect_from_forgery`.
- Express/NestJS: csurf/csrf-csrf or framework pattern, depending on stack and session model.

## Metadata and SEO

- Set unique title/description/canonical/Open Graph per page.
- Return correct status codes for not found, gone, redirects, unauthorized.
- Include `lang` and `dir`; localized content and `hreflang` as needed.

## Hydration

- Do not embed secrets, tokens, or unnecessary PII in hydration payloads.
- Ensure server/client render same initial state to avoid hydration mismatch.
- Guard browser-only APIs during SSR.

## Performance

- Stream HTML where beneficial; cache fragments/pages carefully.
- Avoid N+1 queries in template rendering.
- Compress responses; set cache headers intentionally.
