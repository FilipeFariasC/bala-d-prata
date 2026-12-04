# Express.js

## Version-aware

Detect Express 4 vs 5. Express 5 has improved async error handling and routing/path behavior; verify project version before advising.

## Baseline

- Use `helmet()` for security headers (configure CSP deliberately).
- Body parsers with size limits: `express.json({ limit: '100kb' })`.
- Disable `x-powered-by`.
- `trust proxy` configured correctly when behind proxy/load balancer.

## Validation

- Validate body/query/params/headers with Zod at route boundary.
- Centralize validation middleware; return 422 with safe errors.
- Use `.strict()` schemas; reject unknown keys for sensitive endpoints.

## Auth/session/CSRF

- Session cookies: `httpOnly`, `secure`, `sameSite`, proper `maxAge`.
- CSRF protection for cookie-based browser flows.
- Rate limit auth and expensive endpoints (`express-rate-limit` or gateway).
- CORS allowlist; no wildcard with credentials.

## Errors

- Central error-handling middleware with 4 args; do not leak internals.
- Express 5 forwards rejected async handlers; Express 4 needs wrapper/next(err).
- Log correlation/request ID; no secrets/PII.

## Async and shutdown

- Avoid blocking event loop; offload CPU-heavy work.
- Graceful shutdown: stop accepting connections, drain requests, close DB/queues.
- Timeouts on outbound HTTP/DB calls.

## Testing

- Supertest/Vitest/Jest for request tests.
- Test authz, validation, CSRF/CORS, error handling, rate limits.
- Mock external HTTP boundaries.
