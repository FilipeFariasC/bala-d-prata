# Wrangler

Wrangler is the compatibility CLI for projects that already define
`wrangler.jsonc`/`wrangler.toml` as their project tool. New Cloudflare projects
must use `cf` and `cloudflare.config.ts`; see `cloudflare-cli.md`. Use `cf` for
account/resource operations even while Wrangler owns the project deploy path.

## When Wrangler remains appropriate

- The project already has a reviewed `wrangler.jsonc`/`wrangler.toml` and its
  pipeline uses `wrangler dev`, `wrangler types`, and `wrangler deploy`.
- A migration to `cf` has not been approved or verified.
- A framework or vendor integration explicitly requires Wrangler for its build.
- Keep ownership clear: Wrangler owns the Worker release path; `cf` owns API and
  resource commands. Do not let both deploy the same Worker.

## New projects

Do not use Wrangler to scaffold new Cloudflare projects. Start with:

```sh
cf init .
```

or `cf init <name>`, then commit `cloudflare.config.ts`, pin `cf` as a
development dependency, and use `cf dev`, `cf build`, and `cf deploy`. If the
user explicitly asks for Wrangler, record the exception and reason.

## Migration to cf

Migrate only with explicit authorization:

```sh
cf migrate --dry-run
cf migrate
```

Review the generated `cloudflare.config.ts`, resolve `TODO(@cloudflare)`
comments, and test the migrated build before changing CI. Keep the Wrangler
configuration until the new deploy path is verified and rollback is proven.
See `cloudflare-cli.md` for migration details and manual follow-up items.

## Configuration

- Prefer `wrangler.jsonc` (comments, trailing commas) or `wrangler.toml`; both are supported. Keep exactly one primary
  config per project/environment.
- Version the config. Dashboard-only settings drift and cannot be reviewed or rolled back safely.
- Pin `name`, `main`, `compatibility_date`, `compatibility_flags`, `routes`, `workers_dev`, and bindings explicitly.
- Use `$schema` for editor validation where supported; validate config in CI.
- Keep environment-specific values in `env.<name>` sections; avoid duplicating the whole file.
- Never put secrets in `vars`, `[vars]`, or committed `.dev.vars`.

## Minimal module config

```jsonc
{
  "$schema": "node_modules/wrangler/config-schema.json",
  "name": "orders-api",
  "main": "src/index.ts",
  "compatibility_date": "2025-01-01",
  "observability": { "enabled": true },
  "kv_namespaces": [{ "binding": "CONFIG", "id": "<id>" }],
  "d1_databases": [{ "binding": "DB", "database_name": "orders", "database_id": "<id>" }],
  "vars": { "ENVIRONMENT": "production" }
}
```

Use placeholders/IDs from your account, not real secrets. The date is illustrative; pin your tested date.

## Environments

- `env.staging`/`env.production` (or separate config files/accounts) with distinct bindings, routes, and secrets.
- Deploy with `--env <name>`; verify the resolved config with `--dry-run` before deploying.
- Do not share KV/R2/D1/DO/Queues between preview and production.
- Keep secrets per environment (`wrangler secret put --env ...`), not one global value.
- If using separate accounts, keep account IDs in CI variables, not source.

## Vars and secrets

- `vars` are plaintext configuration and appear in the deployed config. Never put tokens, passwords, private keys, or
  connection strings there.
- Use `wrangler secret put` or Secrets Store for sensitive values; reference them via bindings.
- `.dev.vars` is for local development only; add it to `.gitignore` and never commit it.
- Secret rotation: add new secret, deploy code that accepts both, switch, remove old. Do not break running versions.
- Do not print secret values in CI, logs, or error messages; mask CI variables.

## Bindings

- Declare bindings in config and generate types with `wrangler types`.
- Use least privilege: separate namespaces/buckets/databases per environment and purpose.
- Durable Objects require `migrations`; D1 requires migrations via Wrangler; Queues need a consumer/DLQ configuration.
- Service bindings reference Worker names/services; review cycles and deployment order.
- Static assets: configure the assets directory and routing; review `_headers`/`_redirects`.
- After changing bindings, run `wrangler types` and re-test; stale types hide runtime errors.

## Local development

- `wrangler dev` runs locally in `workerd` with local bindings by default. Use it for fast feedback and integration tests.
- `wrangler dev --remote` runs on Cloudflare resources; never use it with production data or secrets.
- Local KV/R2/D1/DO/Queues emulate behavior but not global replication, cache hierarchy, WAF, Access, or plan limits.
- Seed local data with fixtures; reset state between tests; do not depend on leftover `.wrangler` state.
- Use `vitest-pool-workers` for runtime-accurate tests; Miniflare for wiring/integration.

## Commands

| Task | Command (verify current CLI) |
|---|---|
| Local dev | `wrangler dev` |
| Generate types | `wrangler types` |
| Dry run | `wrangler deploy --dry-run` |
| Deploy | `wrangler deploy` |
| Upload version | `wrangler versions upload` |
| List deployments | `wrangler deployments list` |
| Rollback | `wrangler rollback [version-id]` |
| Logs | `wrangler tail` |
| Secret | `wrangler secret put NAME` |
| D1 migrations | `wrangler d1 migrations apply <db>` |
| Pages deploy | `wrangler pages deploy <dir>` |

Commands and flags change; check `wrangler <command> --help` and current docs.

## CI/CD

- Use a scoped `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` from a secret manager; no interactive `wrangler login`.
- Pin the Wrangler version in the lockfile and CI image.
- Pipeline: install (lockfile) -> lint/typecheck -> unit/integration -> build -> `--dry-run` -> deploy to staging ->
  smoke test -> approval -> production.
- Protect production with environment approvals and least-privilege tokens. Separate preview/staging/production tokens.
- Store deploy artifacts and the resolved config for audit; never store secrets in artifacts.
- Rollback on failed smoke tests; verify routes, bindings, migrations, and cache behavior.

## Versions and rollback

- Prefer versioned uploads plus gradual deployments where available; observe errors/latency before 100%.
- Keep the previous version deployable and know its bindings/config.
- Roll back code and config together; a code rollback with a newer binding/migration can fail.
- D1/DO migrations must be backward-compatible for the rollback window.
- After rollback, verify health, logs, cache, and data integrity; record the reason and version IDs.

## Review checklist

- [ ] One versioned config; no dashboard-only drift.
- [ ] Name/main/compatibility date/flags/routes explicit.
- [ ] Environments isolated; bindings and secrets per environment.
- [ ] No secrets in `vars`/`.dev.vars`/source.
- [ ] Bindings least privilege; DO/D1/Queue migrations configured.
- [ ] `wrangler types` current; local tests use workerd.
- [ ] CI uses scoped tokens, pinned Wrangler, dry-run, approvals.
- [ ] Version/rollback path tested; migrations compatible.
- [ ] Local emulation limits documented.

## Anti-patterns

- Editing production in the dashboard and not updating Wrangler.
- Secrets in `[vars]`, `.dev.vars` committed, or CI logs.
- `wrangler dev --remote` against production.
- Deploying without a dry-run/config diff.
- Changing compatibility date and bindings in one risky release.
- No version/rollback plan; destructive migration in the same deploy.
- Using an account-wide token for every environment.
