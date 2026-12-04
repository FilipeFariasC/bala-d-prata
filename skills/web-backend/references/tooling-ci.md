# Backend Tooling and CI/CD

## Node/TypeScript

- TypeScript strict; `tsc --noEmit`.
- ESLint + Prettier; import/promise/security rules as appropriate.
- Test runner: Vitest/Jest; supertest for HTTP.
- Build: `npm ci`/`pnpm --frozen-lockfile`; reproducible builds.

## Ruby/Rails

- RuboCop for style/lint; Brakeman for static security analysis.
- Bundler Audit for dependency vulnerabilities.
- `rails test` or RSpec; system tests with Capybara.
- `rails db:migrate:status` / migration safety checks in CI.
- Assets build if full-stack Rails.

## CI pipeline (typical)

1. Install deps from lockfile.
2. Lint/format/static analysis.
3. Typecheck (TS) or Brakeman/RuboCop (Rails).
4. Unit/request/integration tests with ephemeral DB.
5. Build/package/container image.
6. Security scans (SCA/secret/IaC/container) per `ci-cd-security`.
7. Deploy with protected env, migration strategy, rollback.

## Operations

- Health/readiness endpoints; structured logs; metrics/traces.
- Migration rollout plan: backward compatible, observe, clean up.
- Feature flags for risky changes.
- Secrets via env/secret manager; never in repo.
