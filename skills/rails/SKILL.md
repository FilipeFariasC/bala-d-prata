---
name: rails
description: "Senior Ruby on Rails guidance for MVC, routing, Active Record and migrations, Active Job, Action Mailer, Action Cable, Hotwire boundaries, caching, authentication hooks, security, i18n integration, testing, and deployment checks. Use when building, reviewing, or upgrading Rails applications."
---

# Ruby on Rails

Framework-specific guidance for Rails. Ruby language rules belong to `ruby`;
general backend policy to `web-backend`; HTTP to `http`; REST design to `rest`;
frontend behavior to `web-frontend`; localization to `i18n`; database review to
`dba`; test strategy to `testing`.

## Scope and boundaries

- **Owns:** Rails project structure, version-specific conventions, routing,
  controllers, Active Record usage and migrations, jobs, mailers, Cable,
  caching, assets, Rails security, Rails testing, and upgrades.
- **Does not own:** Ruby idioms, general auth/session policy, HTTP theory,
  CSS/HTML fundamentals, or i18n theory.
- **Detect first.** Read `Gemfile.lock`, `.ruby-version`, `config/application.rb`,
  `config/environments/*`, database adapter, test framework, and Rails version.
  Support the project's Rails/Ruby combination; verify APIs before advising.

## Operating contract

1. **Version gate.** Rails 7/8 and Ruby 3.2+ patterns differ from older apps.
2. **Convention over configuration.** Follow Rails structure unless there is a
   documented reason.
3. **Skinny controllers, rich domain.** Controllers bind and delegate; business
   rules live in models, service objects, or form objects.
4. **Strong parameters.** Never `permit!`; validate at the boundary.
5. **Authorization is not authentication.** Use policies/scopes; test
   cross-tenant and cross-user denial.
6. **Active Record discipline.** Bound queries, avoid N+1, explicit
   transactions, safe migrations.
7. **Jobs are idempotent.** Retries with backoff, dead jobs, and observability.
8. **Mailers and views are user-facing.** Localize, escape, and test them.
9. **Security by default.** CSRF, CSP, secure cookies, Brakeman, Bundler Audit.
10. **Test behavior.** Request/system/model/job/mailer tests with isolated data.
11. **Measure performance.** Query counts, response times, cache hits, job lag.
12. **Record evidence.** Commands, migration status, test/scan results, and what
    was not verified.

## MVC and routing

- Resourceful routes; avoid custom actions when a new resource is clearer.
- Constraints for locale, subdomain, or format; keep routes intentional.
- Controllers: one action, one use case; use `before_action` sparingly and
  explicitly.
- Views: partials for reuse, presenters/helpers for formatting, no queries.
- API mode: consistent error envelope, versioning, and pagination limits.

## Active Record

- Scope every tenant/user query; test isolation.
- Use `includes`/`preload`/`eager_load` to fix N+1; verify with query counts.
- Prefer `find_each` for large sets; avoid unbounded `all`.
- Transactions for invariants; `lock!`/optimistic locking where needed.
- Avoid callbacks with external side effects; move to service objects/jobs.
- Use database constraints as well as model validations.
- Parameterized queries only; never interpolate user input into SQL.

## Migrations

- Reversible, expand → migrate → contract for production.
- Avoid long locks and table rewrites; use safe migration patterns, background
  migrations, or the strong_migrations gem where available.
- Backfill in batches outside a request transaction.
- Test rollback (`db:rollback`) in development and document data-loss risk.
- Keep schema.rb/structure.sql consistent with migrations.

## Jobs, mailers, Cable

- Active Job with the configured adapter (Solid Queue/Sidekiq); idempotent jobs,
  bounded retries, dead-job handling, and metrics.
- Mailers: localize subject/body, provide text part, test delivery and links.
- Action Cable/Turbo Streams: authorize subscriptions, bound broadcasts, and
  test reconnect behavior.
- Avoid enqueueing inside long transactions unless using an outbox.

## Hotwire boundary

- Turbo Drive/Frames/Streams and Stimulus are frontend concerns. Load
  `web-frontend` and `html`/`css`/`javascript` for detailed behavior.
- This skill covers Rails-side rendering, stream responses, authorization, and
  tests for those endpoints.

## Caching and assets

- Fragment/action/Russian-doll caching with explicit keys and invalidation.
- HTTP caching headers and CDN behavior.
- Asset pipeline/Propshaft/Sprockets per version; fingerprint and precompile.
- Purge by tag/key where supported; test stale content.

## Security

- CSRF tokens on state-changing requests; protect API auth appropriately.
- CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`.
- Secure cookies (`HttpOnly`, `Secure`, `SameSite`, `__Host-` where possible).
- Escape output; audit `raw`, `html_safe`, `sanitize`, and `link_to` with
  untrusted URLs.
- Avoid mass assignment and unsafe deserialization.
- Brakeman and Bundler Audit in CI; keep Rails patched.
- Never log secrets or PII; filter parameters.

## i18n integration

- Use `I18n.t`, `config/locales`, `available_locales`, `default_locale`, and
  fallbacks.
- Localize mailers, errors, dates, times, and currency.
- Test missing translations in CI.
- Load the `i18n` skill for the shared rules.

## Testing and CI

- Request/integration tests for authz, validation, and errors.
- Model tests for invariants; job/mailer tests for async paths.
- System tests with Capybara/Playwright for critical journeys.
- Transactional fixtures or an explicit cleaning strategy; deterministic factories.
- CI: `bundle install --deployment` → RuboCop → Brakeman → Bundler Audit →
  tests → assets build → migration checks → deploy.

## Upgrades

- Follow the Rails upgrade guide; one minor at a time where practical.
- Update Ruby with Rails compatibility in mind; run the test suite and
  `rails app:update` review carefully.
- Keep a rollback branch and re-test jobs, Cable, and assets.

## Review checklist

- [ ] Rails/Ruby versions detected; APIs fit.
- [ ] Controllers thin; strong parameters; authorization scoped.
- [ ] Queries bounded/indexed; no N+1 or tenant leakage.
- [ ] Migrations reversible and production-safe.
- [ ] Jobs idempotent with retries and dead-job handling.
- [ ] Mailers/views localized and escaped.
- [ ] CSRF/CSP/cookies/secrets secure; scans pass.
- [ ] Hotwire endpoints authorized and tested.
- [ ] Test suite, Brakeman, Bundler Audit, and assets build recorded.
- [ ] Rollback plan documented.

## Anti-patterns

- `params.permit!` or trusting hidden fields.
- Business logic in controllers or callbacks.
- Unscoped queries in multi-tenant apps.
- Destructive migrations without a plan.
- Non-idempotent jobs.
- `html_safe`/`raw` on untrusted data.
- Skipping Brakeman because tests pass.
- Mixing Rails conventions with generic Ruby advice.

## References

- `references/rails.md` - detailed Rails notes: models, controllers, views,
  jobs, caching, testing, security, and deployment.
- `ruby` for language rules.
- `web-backend` for server application policy.
- `i18n` for localization.
- `dba` for database review.
- `testing` for test strategy.
