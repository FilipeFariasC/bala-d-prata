# Frontend Tooling and CI/CD

## Local tooling

- **TypeScript:** `strict: true`; `tsc --noEmit` in CI; avoid `any`.
- **ESLint:** flat config; typescript-eslint; framework plugin; `eslint-plugin-jsx-a11y`/framework a11y rules; import/promise rules.
- **Prettier:** consistent formatting; run in CI check mode.
- **Stylelint:** CSS/SCSS/Tailwind conventions as needed.
- **Framework checks:** `ng build`/Angular strict templates, `vue-tsc`, `svelte-check`.

## Package hygiene

- Commit lockfile; use `npm ci`/`pnpm install --frozen-lockfile`/`yarn --immutable`.
- Audit dependencies; avoid unnecessary packages; review third-party scripts.

## CI pipeline (typical)

1. Install dependencies from lockfile (cached).
2. Lint/format check.
3. Typecheck/framework check.
4. Unit/component tests.
5. Build (production).
6. Playwright E2E (+ a11y).
7. Lighthouse/bundle budget.
8. Security scan (dependency/secret) per `ci-cd-security`.

## Budgets and reports

- Bundle size budgets; fail on regressions.
- Lighthouse CI for performance/a11y/SEO/best practices on key pages.
- Publish test reports, traces, coverage as artifacts.

## Deployment

- Preview environments for MRs/PRs.
- Immutable build artifacts; environment config injected at deploy/runtime appropriately.
- Feature flags for risky UI changes; rollback path.
- Route deep pipeline hardening to `ci-cd-security`.
