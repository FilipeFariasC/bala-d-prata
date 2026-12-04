# RSpec

## When to use

- Ruby/Rails unit, request, model, job, mailer, and system tests.

## Patterns

- Structure with `describe`/`context`/`it`; behavior-focused names.
- Use factories (FactoryBot) or fixtures deliberately; keep data minimal.
- Request specs for API/controller behavior, authz, status, error envelope.
- System specs with Capybara for critical end-to-end browser flows.
- Model specs for validations/invariants; avoid over-testing Rails internals.

## Isolation

- Use transactional fixtures or DatabaseCleaner strategy appropriate to suite.
- Unique data; no order dependence.
- Mock external HTTP with WebMock/VCR as project allows; no live third-party calls.

## Local commands

```sh
bundle exec rspec
bundle exec rspec spec/requests/orders_spec.rb
bundle exec rspec --tag focus
bin/rails test # if Minitest project
```

## Cross-reference

For Rails-specific guidance, see `web-backend/references/rails.md` and `web-backend/references/testing.md`. Keep Capybara selectors user-facing and avoid sleeps.