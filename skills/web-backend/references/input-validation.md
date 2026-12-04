# Backend Input Validation

## Boundary rule

Validate all external input at the boundary: body, query, params, headers, cookies, files, webhooks, queue messages, third-party responses. Server is authoritative.

## Node/Zod

```ts
const QuerySchema = z.object({
  page: z.coerce.number().int().min(1).max(1000).default(1),
  q: z.string().trim().max(200).optional(),
}).strict();
```

- Use `.strict()` for objects; reject unknown keys where possible.
- Size limits for strings, arrays, files, request bodies.
- Explicit coercion only; avoid accepting ambiguous types.
- Map Zod errors to 422 with safe field messages.

## Rails/strong params

- Use `params.require(...).permit(...)` or `params.expect(...)` (Rails 8+).
- Never use `permit!` for user-controlled input.
- Validate types/formats/ranges in models/forms/contracts.
- Avoid mass assignment; whitelist attributes explicitly.

## Files

- Validate size, content type, extension, and magic bytes.
- Generate random storage names; store outside webroot; scan if required.
- Never trust client filename/path.

## Dangerous inputs

- Redirect URLs: allowlist internal paths or trusted domains.
- Outbound URLs/fetches: SSRF allowlist, block link-local/metadata IPs as needed, timeouts.
- SQL: parameterized queries only; no string interpolation.
- HTML: escape by default; sanitize rich text with strict allowlist.
- Deserialization: avoid unsafe deserialization of untrusted data.
