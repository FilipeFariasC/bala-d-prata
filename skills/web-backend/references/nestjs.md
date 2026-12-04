# NestJS

## Version-aware

Detect NestJS major (`@nestjs/core`). Verify current major before suggesting APIs. Check Express vs Fastify adapter.

## Architecture

- Modules by domain/feature; clear boundaries.
- Controllers thin; services/use-cases hold logic; repositories/data access isolated.
- DTOs for input/output; do not expose persistence entities directly.

## Validation

- Use `ValidationPipe` with `whitelist: true`, `forbidNonWhitelisted: true`, `transform: true` for class-validator DTOs.
- Alternatively Zod via custom pipe/schema; be consistent across project.
- Validate params/query/body; return 422/400 consistently.

## Security

- `helmet`, CORS allowlist, rate limiting (`@nestjs/throttler`).
- Guards for authn/authz; role/policy guards explicit.
- CSRF for cookie-based browser sessions.
- Interceptors for logging/timeout/mapping; exception filters for safe errors.
- Secrets via `@nestjs/config` and env/secret manager; never hardcode.

## Async and RxJS

- Use RxJS where NestJS naturally uses it (interceptors, SSE, microservices); avoid unnecessary RxJS in simple request handlers.
- Handle errors, timeouts, cancellation; avoid unhandled observable leaks.

## OpenAPI

- `@nestjs/swagger` decorators; keep contract in sync; validate responses in tests.

## Testing

- Unit: Jest/Vitest with mocks/fakes.
- E2E/request: `@nestjs/testing`, supertest; real DB in integration tests where needed.
- Test guards, pipes, interceptors, exception filters, and authz cases.
