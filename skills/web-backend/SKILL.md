---
name: web-backend
description: "Senior backend policy for web applications: HTTP API behavior, input validation with Zod or strong parameters, auth/session/CSRF, security headers/CORS, SSR/templates, data-access boundaries, performance, async/realtime guarantees, testing, linting/type-checking, and CI/CD. Routes protocol/API design to http/rest, frameworks to NestJS/Rails/Express, localization to i18n, and database work to dba. Use when building or reviewing server-rendered applications and APIs."
---

# Web Backend

Senior guidance for backend web development and review. This skill complements
repository rules; it does not replace them. Apply `core-design-values`,
`engineering-practices`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the stack before advising.** Read `package.json`/`Gemfile`,
   lockfiles, framework config, DB/ORM, API style, test/lint/CI config.
   `scripts/detect-backend-stack.sh` can help.
2. **Apply the version gate.** Do not suggest APIs newer than the target.
   Detect Express/NestJS/Rails/Ruby/Node majors and adjust.
3. **Validate every trust boundary.** Server validation is mandatory; never
   trust client input, hidden fields, or tokens as authorization.
4. **Secure by default.** Auth/session, CSRF, CORS, headers, secrets, rate
   limits, least privilege, and safe errors.
5. **Measure before optimizing.** Track p95/p99 latency, error rate, query
   counts, queue lag, and saturation.
6. **Test behavior and contracts.** Request/integration/system tests, contract
   tests, DB isolation, and regression coverage.
7. **Route deep policy.** Use `devsecops`/`ci-cd-security` for supply-chain and
   pipeline hardening; `web-frontend` for browser/UI behavior.
8. **Record evidence.** Commands, results, migrations, risks, rollback, and
   what was not tested.

## HTTP/API design

- Resource-oriented endpoints; correct HTTP methods and status codes.
- Consistent error envelope (RFC 9457 Problem Details or project convention);
  no stack traces/internals to clients.
- Pagination, filtering, sorting with limits; avoid unbounded queries.
- Idempotency keys for unsafe retries; ETags/conditional requests where useful.
- Versioning strategy explicit; backward-compatible changes preferred.
- OpenAPI/contract tests for public/internal APIs. Details: `references/http-api-design.md`.

## Input validation and hygiene

- Validate body, query, params, headers, cookies, files, and webhooks at the edge.
- **Node:** Zod schemas, `.strict()`, size limits, content-type checks, type coercion only when explicit.
- **Rails:** strong parameters (`permit`, `params.expect`), never `permit!`; model validations; type checks.
- Map validation errors to safe 4xx responses; log details internally without secrets.
- File uploads: type/size/name checks, random storage names, malware scan, store outside webroot.
- Redirects: allowlist destinations. Outbound requests: SSRF allowlists, timeouts.
- Prevent mass assignment, prototype pollution, unsafe deserialization.
  Details: `references/input-validation.md`.

## Security

- **Auth/session:** short-lived sessions, rotation, logout invalidation, MFA as
  needed; secure password hashing (bcrypt/argon2).
- **CSRF:** tokens for cookie-based sessions; `SameSite` cookies; Origin/Referer
  checks; protect all state-changing routes.
- **Cookies:** `HttpOnly`, `Secure`, `SameSite`, `__Host-` prefix where possible.
- **Headers/CORS:** CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`,
  `Permissions-Policy`; explicit CORS allowlist, no wildcard credentials.
- **XSS in templates:** escape by default; avoid `raw`/`html_safe`/unsafe sinks.
- **Rate limiting:** auth, expensive endpoints, public APIs.
- **Secrets:** env/secret manager; never in code/logs/tests. Route deep controls
  to `devsecops`. Details: `references/security.md`.

## SSR and templates

- Escape output by default; treat all user content as untrusted.
- Include CSRF tokens in forms; set `lang`/`dir`/metadata.
- Return correct status codes and redirects; canonical URLs.
- Keep hydration payloads free of secrets and unnecessary PII.
- Rails: ERB escapes by default; audit `raw`, `html_safe`, `sanitize`.
  Details: `references/ssr-templates.md`.

## i18n

- Load the `i18n` skill for locale negotiation, ICU messages, pluralization,
  CLDR formatting, time zones, RTL, routing, and testing rules.
- This skill owns only the backend integration: negotiated locale per request,
  localized user-facing errors/emails/notifications, and stable unlocalized
  logs and metrics.
- Never branch application logic on translated strings; use stable codes.
- Keep timestamps in UTC and convert explicitly at the boundary.

## Performance

- Budgets: p95/p99 latency, error rate, throughput, query count, queue lag.
- N+1 detection and indexes; pagination; avoid unbounded queries.
- Caching with TTL/invalidation; HTTP caching headers; CDN for static assets.
- Connection pools/timeouts/retries with backoff for idempotent operations.
- Compression, keep-alive, streaming responses where appropriate.
- Background jobs for slow/non-request work. Details: `references/performance.md`.

## Data access

- Migrations: safe, reversible, expand/migrate/contract; no destructive prod changes without plan.
- Transactions for invariants; isolation/locking explicit; optimistic locking where needed.
- Parameterized queries; no SQL string interpolation.
- Indexes based on query plans; avoid full scans on hot paths.
- Multi-tenancy: scope every query; test isolation. Details: `references/data-access.md`.

## Async and realtime

- Jobs idempotent; retries with backoff/jitter; DLQ; poison-message handling.
- WebSockets/SSE: authz, backpressure, heartbeat, reconnect, message limits.
- Keep framework queue/stream mechanics in `nestjs` or `rails`; this skill owns
  the cross-cutting delivery guarantees.
- Details: `references/async-realtime.md`.

## Testing

- Request/integration tests for API behavior, authz, validation, and errors.
- System/E2E tests for critical flows (Capybara/Playwright as stack fits).
- Contract tests for API schemas and external integrations.
- DB isolation: transactions/rollback/truncation strategy; deterministic fixtures/factories.
- Test jobs, mailers, webhooks, retries, and failure modes.
- No sleeps; fixed clocks; mock external HTTP boundaries. Details: `references/testing.md`.

## Tooling and CI/CD

- **Node:** ESLint, Prettier, TypeScript strict, `tsc --noEmit`, tests, build.
- **Ruby/Rails:** load `ruby` and `rails` for RuboCop, Brakeman, Bundler Audit,
  test, asset, and migration commands.
- CI: install(lockfile) → lint → type/static analysis → unit → integration → build → security scans → deploy.
- Protected environments, rollback, migrations before/with compatible code.
- Route deep pipeline hardening to `ci-cd-security`. Details: `references/tooling-ci.md`.

## Skill routing

| Need | Load |
|---|---|
| Express.js | `references/express.md` |
| NestJS | `nestjs` |
| Ruby language | `ruby` |
| Ruby on Rails | `rails` |
| Browser/UI behavior | `web-frontend` |
| PWA delivery, service worker headers, push endpoints, VAPID, offline sync APIs | `pwa` |
| Localization | `i18n` |
| HTTP protocol details | `http` |
| REST API design | `rest` |
| Rails full-stack Hotwire/Turbo/Stimulus | `rails` + `web-frontend` |
| Security controls (authz, injection, headers, secrets) | `security` |
| Personal data in responses, logs, and retention | `privacy` |

This skill owns cross-cutting backend policy. Framework and platform skills
own their mechanics; do not duplicate their rules here.

## Review checklist

- [ ] Inputs validated at boundary; server authoritative; safe error mapping.
- [ ] Auth/session/CSRF/CORS/headers secure; no secrets exposed.
- [ ] Queries bounded/indexed; no N+1; migrations safe and reversible.
- [ ] Jobs idempotent; timeouts/retries/backpressure configured.
- [ ] Tests cover authz, validation, errors, regressions, and contracts.
- [ ] Lint/type/static analysis/tests pass in CI with evidence.
- [ ] Rollback path and operational signals defined.
- [ ] FinOps/cost impact considered for deployed resources.
