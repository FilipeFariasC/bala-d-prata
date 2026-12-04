# HTTP API Design

## Resources and methods

- Use resource-oriented URLs; nouns for resources, HTTP methods for actions.
- GET safe/idempotent; PUT idempotent replace; PATCH partial; POST create/action; DELETE idempotent.
- Do not use GET for state changes.

## Status codes

- 200/201/204 success; 400 malformed; 401 unauthenticated; 403 unauthorized; 404 not found; 409 conflict; 422 validation; 429 rate limit; 5xx server errors.
- Be consistent; do not hide errors as 200 with error bodies.

## Errors

- Use consistent error envelope (RFC 9457 Problem Details recommended).
- Include stable error code, safe message, request/correlation ID.
- Do not leak stack traces, SQL, secrets, or internal paths.

## Pagination/filtering

- Always limit list endpoints; default and max page size.
- Cursor pagination for large/changing datasets; offset only when acceptable.
- Validate sort/filter fields against allowlist.

## Idempotency and concurrency

- Idempotency keys for payment/create endpoints where retries possible.
- Use ETags/If-Match for optimistic concurrency where appropriate.

## Contracts

- OpenAPI/JSON Schema for public/internal APIs; keep in sync with tests.
- Versioning strategy explicit (URL/header/media type) per project convention.
- Backward-compatible changes preferred; deprecate before removal.
