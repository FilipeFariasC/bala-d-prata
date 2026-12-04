# Ruby on Rails

## Version-aware

Detect Rails and Ruby versions from `Gemfile.lock`/`.ruby-version`. Support Rails 7/8 and Ruby 3.2+ patterns; verify APIs for the project version.

## Architecture

- MVC with clear boundaries; extract service/form/query objects when controllers/models get heavy.
- Keep controllers thin; strong params + authorization + response.
- Use concerns sparingly; prefer explicit composition.

## Input hygiene and validation

- Strong params: `params.require(...).permit(...)` or `params.expect(...)` (Rails 8+). Never `permit!`.
- Model validations for invariants; form objects for complex input.
- Validate content types, file size/type, and external URLs/redirects.

## Security

- `protect_from_forgery` enabled for browser sessions; CSRF tokens in forms/meta.
- Escape by default in ERB; audit `raw`, `html_safe`, `sanitize`, `link_to` with untrusted URLs.
- CSP via `config/initializers/content_security_policy.rb`; avoid unsafe-inline where possible.
- `force_ssl` in production; secure cookies; host authorization.
- Credentials/secrets via Rails credentials or env/secret manager; never commit secrets.
- Brakeman for static security analysis; Bundler Audit for dependency vulns.
- Rate limit/abuse protection with `rack-attack` or equivalent.

## ActiveRecord and data

- Migrations safe and reversible; expand/migrate/contract.
- Avoid N+1: `includes`/`preload`/`eager_load`; use `bullet` in dev/test.
- Transactions for invariants; `with_lock`/optimistic locking as needed.
- Parameterized queries; avoid string interpolation in SQL.
- Index hot query paths; inspect `EXPLAIN`.

## Auth and authorization

- Devise/Rodauth/has_secure_password as project uses; session rotation on login.
- Object-level authorization (Pundit/CanCanCan/policies); test IDOR cases.
- MFA for sensitive flows where applicable.

## SSR, Hotwire, and frontend

- ERB views: semantic HTML, labels, errors, CSRF meta tags.
- Turbo Frames/Streams for progressive enhancement; see `web-frontend/references/hotwire-turbo-stimulus.md`.
- For full-stack Rails tasks, also load `web-frontend`.

## i18n

- Rails I18n: `config/locales`, `t()`, pluralization, lazy lookup.
- Set `available_locales`, `default_locale`, fallback; test missing translations.
- Localize mailers, errors, and date/time/currency.

## Background jobs

- Active Job with Solid Queue/Sidekiq as configured.
- Jobs idempotent; retries/backoff; handle dead jobs.
- Avoid long transactions around job enqueue unless outbox pattern used.

## Testing and CI

- Minitest or RSpec; request/system/model/job/mailer tests.
- Capybara/Playwright for system flows; transactional fixtures or DatabaseCleaner strategy.
- CI: bundle install (frozen) → RuboCop → Brakeman → Bundler Audit → tests → assets build → deploy.
- `rails db:prepare`/migration checks in CI; rollback plan for deploys.
