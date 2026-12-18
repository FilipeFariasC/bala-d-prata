---
name: nestjs
description: "Senior NestJS guidance for modules and dependency injection, controllers and providers, DTO validation with pipes, guards and interceptors, exception filters, configuration, OpenAPI, queues, RxJS integration, testing, and version migrations. Use when building, reviewing, or upgrading NestJS services."
---

# NestJS

Framework-specific guidance for NestJS. General backend policy belongs to
`web-backend`; HTTP semantics belong to `http`; REST design belongs to `rest`;
JavaScript rules belong to `javascript`; test strategy belongs to `testing`.

## Scope and boundaries

- **Owns:** Nest module structure, DI, controllers/providers, pipes, guards,
  interceptors, filters, middleware, adapters, configuration, OpenAPI, queue and
  RxJS integration, Nest testing utilities, and upgrades.
- **Does not own:** general auth/session policy, HTTP protocol theory,
  database design, i18n theory, or deployment security.
- **Detect first.** Read `package.json`, `nest-cli.json`, `tsconfig`, adapter
  (Express/Fastify), ORM, queue, test tooling, and the Nest major.

## Operating contract

1. **Version gate.** Detect `@nestjs/core` major and adapter before advising.
2. **Modules define boundaries.** One module per cohesive domain; export only
   what consumers need; avoid circular imports.
3. **Dependency injection, not service location.** Constructor injection;
   interfaces/tokens at boundaries; no hidden globals.
4. **DTOs at the edge.** Validate with `class-validator`/`class-transformer` or a
   Zod pipe; whitelist unknown properties; reject mass assignment.
5. **Guards for authorization.** Authentication and authorization are separate;
   policies belong in services or dedicated policy objects, not controllers.
6. **Interceptors for cross-cutting concerns.** Logging, correlation IDs,
   serialization, and timeouts; avoid business logic there.
7. **Exception filters map errors.** Return a consistent error envelope; never
   leak stack traces or internals.
8. **Async is bounded.** Use `HttpModule` timeouts, queue jobs with retries/DLQ,
   and RxJS cleanup (`takeUntilDestroyed`).
9. **Configuration is typed.** Use `@nestjs/config` with schema validation;
   secrets come from a secret manager, never committed `.env` files.
10. **Test at the right level.** Unit providers, integration modules with
    `supertest`, and e2e with real boundaries where needed.
11. **Record evidence.** Commands, adapter, version, lint/test/build results, and
    what was not verified.

## Modules and DI

- Feature modules own controllers, services, repositories, and DTOs.
- Shared infrastructure modules are global only when truly cross-cutting.
- Use `forRoot`/`forFeature` conventions for dynamic modules.
- Prefer injection tokens and custom providers for external adapters.
- Avoid circular dependencies; if unavoidable, use forward references and
  document why.

## Controllers and validation

- Keep controllers thin: bind inputs, call one use case, return a response.
- Use DTOs per endpoint; do not expose ORM entities directly.
- Enable `ValidationPipe` with `whitelist`, `forbidNonWhitelisted`, and
  `transform` deliberately.
- Validate params, query, headers, and file metadata as well as bodies.
- Use versioning explicitly (`URI`, header, or media type) with a deprecation
  policy.

## Security

- Use `helmet`, CORS allowlists, rate limiting (`@nestjs/throttler`), and
  secure cookies.
- Hash passwords with bcrypt/argon2; rotate sessions; protect CSRF for cookie
  sessions.
- Guards enforce authn/authz on every protected route; public routes are
  explicit.
- Never log secrets or tokens; redact errors.
- Query with bound parameters; avoid raw SQL interpolation.
- Validate redirects and outbound URLs (SSRF).

## Data access

- Keep repositories/ORM access in services or dedicated data layers.
- Transactions around invariants; explicit isolation and locking.
- Migrations are reviewed, reversible, and expand/contract.
- Avoid N+1 queries with joins/relations or batched loaders.
- Scope every tenant query and test cross-tenant denial.

## Async and queues

- BullMQ/other queues: idempotent consumers, bounded retries, backoff, DLQ.
- RxJS streams: explicit error paths, cancellation, and cleanup.
- Scheduled jobs: idempotent, observable, and locked where needed.
- WebSockets: authz on connect and per message, heartbeat, backpressure.

## Configuration

- Validate env at boot with a schema; fail fast on missing values.
- Separate public runtime config from secrets.
- Use `ConfigService` with typed getters; no `process.env` scattered in code.
- Keep `.env.example` placeholder-only.

## OpenAPI

- Use Nest Swagger decorators or a schema-first approach.
- Keep DTO metadata and error schemas accurate.
- Generate the spec in CI and validate it against responses in contract tests.

## Testing and tooling

- Unit: provider tests with mocked boundaries.
- Integration: `@nestjs/testing` module + `supertest` against the adapter.
- E2E: real database in a disposable environment; queues/jobs tested.
- Lint with ESLint/Prettier; `tsc --noEmit`; build with Nest CLI.
- CI: install (lockfile) → lint → typecheck → unit → integration → build →
  e2e → security scans.

## Upgrades

- Read Nest migration guides; upgrade one major at a time.
- Check adapter, ORM, and peer dependencies together.
- Re-run integration tests and OpenAPI checks.

## Review checklist

- [ ] Nest major and adapter detected.
- [ ] Module boundaries clear; no circular imports.
- [ ] DTO validation whitelists inputs; no entity leakage.
- [ ] Authn/authz guards enforced; public routes explicit.
- [ ] Errors mapped consistently; no internals exposed.
- [ ] Queries bounded, parameterized, tenant-scoped.
- [ ] Queues idempotent with retries/DLQ; streams cleaned up.
- [ ] Config validated; secrets external.
- [ ] Unit, integration, and e2e evidence recorded.
- [ ] OpenAPI accurate.

## Anti-patterns

- Business logic in controllers or interceptors.
- `forwardRef` everywhere to hide circular design.
- Trusting DTOs without validation or trusting client authorization.
- Returning ORM entities with secrets.
- `process.env` reads scattered through the codebase.
- Unbounded RxJS subscriptions or queue retries.
- Global modules for everything.
- Mixing Express and Fastify-specific APIs without checking the adapter.

## References

- `references/nestjs.md` - detailed NestJS notes.
- `web-backend` for backend policy.
- `http` and `rest` for protocol and API design.
- `javascript` for language rules.
- `dba` for database changes.
- `testing` for test strategy.
