# gRPC API Design

## Service/methods

- `service InvoiceService { rpc GetInvoice(GetInvoiceRequest) returns (Invoice); }`
- Standard-ish methods: `Get`, `List`, `Create`, `Update`, `Delete`, custom verbs when needed.
- Request/response messages per method for evolvability.

## Pagination

- Request: `page_size`, `page_token`, filter/order allowlist.
- Response: `items`, `next_page_token`, optional `total_size` only if cheap.
- Cap `page_size`; default sane value.

## Idempotency

- For mutations that may be retried: accept idempotency key.
- Return same result for duplicate key + same payload; conflict for same key + different payload.

## Long-running operations

- Return operation ID/resource.
- Provide `GetOperation`/status; consider cancel/delete.
- Do not block unary call for minutes/hours.

## Errors

- Use canonical code.
- Message is safe, human-debuggable, no secrets.
- Use rich error details (`BadRequest` field violations, `PreconditionFailure`, `RetryInfo`) when useful.
- Map domain errors consistently.

## Health/reflection

- Implement health checking service.
- Reflection: dev/staging convenience; disable or restrict in production.
