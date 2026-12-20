# Application Hardening

## Input validation

- Validate at the trust boundary: allowlist types, ranges, lengths, formats,
  and character sets; canonicalize (Unicode, paths, URLs) before matching.
- Reject invalid input; do not "fix" it silently. Mass assignment is
  rejected: bind inputs to explicit field lists.
- Enforce size limits on bodies, arrays, nested depth, and uploads before
  parsing.
- Internal invariants are asserted, not re-validated from scratch; boundary
  validation is not a license to skip typing.

## Injection

- SQL/NoSQL/LDAP/OS/template: parameterized APIs only; never build commands
  or queries by string concatenation with untrusted values.
- Shell: avoid invoking shells with untrusted input; if unavoidable, use
  exec-argument arrays and strict allowlists.
- ORM raw-query escape hatches are treated as injection points and reviewed.
- ORM is not a substitute for authorization checks on the queried objects.

## XSS

- Encode output for its destination context (HTML element, attribute, JS
  string, URL, CSS) automatically via template engines; do not bypass
  autoescaping with raw-html flags on untrusted data.
- Content-Security-Policy with nonces or hashes; no inline handlers; no
  `unsafe-eval`.
- Sanitize rich text server-side with a maintained allowlist library;
  sanitizing with regex is a finding.
- Never trust URLs, `postMessage` origins/payloads, or DOM data.

## CSRF

- Required for state-changing, cookie-authenticated requests.
- Prefer SameSite=Lax/Strict cookies plus synchronizer tokens or double
  submit with strict origin/referer validation.
- SameSite alone is not complete defense; JSON content-type alone is not a
  CSRF defense either.

## SSRF

- Allowlist destinations for server-side fetches; deny link-local, loopback,
  and cloud metadata addresses; re-resolve DNS and connect to the validated
  IP (pin the resolution).
- Do not follow redirects from user-controlled URLs; cap response sizes.
- Webhooks need scheme, port, and host validation; internal schemes are
  blocked.

## CORS and headers

- Explicit origin allowlists; never reflect the caller origin with
  credentials; `Vary: Origin` on conditional responses.
- Security headers: HSTS (with preload decision), CSP,
  `X-Content-Type-Options: nosniff`, `Referrer-Policy`, frame-ancestors,
  `Permissions-Policy`.
- Cookies: `Secure`, `HttpOnly`, `SameSite`; narrowly scoped domain/path;
  rotate session identifiers on privilege change.

## Deserialization, uploads, files

- Prefer data-only formats (JSON with schema); avoid native object
  deserialization of untrusted data.
- Uploads: validate magic bytes/extension/mime against policy, cap size,
  store outside web roots, serve with `Content-Disposition` and safe
  content types, scan for malware where in scope.
- Path handling: normalize and confine to a base directory; reject `..`
  escapes and absolute paths.

## Errors and failsafe

- Fail closed: authorization/parser failures deny the request.
- Client errors: generic, actionable-safe messages; server errors: log
  details internally with correlation IDs, never return stack traces,
  queries, or file paths.
- Error paths are tested: malformed input, expired tokens, unauthorized
  objects, and unavailable dependencies must not open fallback access.
