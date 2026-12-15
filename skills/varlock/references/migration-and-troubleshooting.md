# Migration and Troubleshooting

Migrate incrementally. Keep the old loader working until the Varlock path is
validated, then remove it in a separate, reversible change.

## From dotenv npm package

1. Run `varlock init` (or `varlock init --agent`) to install Varlock and generate
   `.env.schema` from existing `.env` files.
2. Review generated types, requiredness, and sensitivity. Do not accept
   `@defaultSensitive=true` blindly.
3. Replace `import 'dotenv/config'` with `import 'varlock/auto-load'`.
4. Remove `dotenv` from dependencies with the project package manager.
5. If a dependency still uses dotenv, add a package-manager override/resolution
   in the monorepo root (pnpm overrides live in `pnpm-workspace.yaml`).
6. Run tests through `varlock run` where CLI injection is needed.
7. Add `varlock scan` to pre-commit and CI.
8. Remove obsolete `.env.example` only after the schema is confirmed as the
   source of truth.

dotenvx CLI migration is direct: `dotenvx run -- node app.js` becomes
`varlock run -- node app.js`, with environment selection driven by `@currentEnv`
instead of `-f .env.staging`.

## From raw .env files

1. Inventory every key actually consumed in code, CI, docs, and scripts.
2. Create `.env.schema` entries with types, requiredness, sensitivity, docs, and
   examples.
3. Move real values out of committed files: provider plugin references,
   encrypted `.env.local`, or process/CI injection.
4. Add `@currentEnv` and environment files only if the project truly has
   multiple environments.
5. Generate typed env modules and update application imports.
6. Validate, scan, test, build, then remove legacy files in a separate change.

Do not keep a competing single source of truth. During migration, document which
loader wins and for how long.

## Common failures

| Symptom | Likely cause | Action |
|---|---|---|
| `varlock load` non-zero, missing required | `@required` item unresolved or empty | Set value via safe source or mark `@optional` if truly optional. |
| Type error on a CI value | coercion failed (number/url/enum/array) | Add explicit `@type`, fix value, or trim whitespace. |
| Resolver/plugin error | plugin not installed/initialized or auth missing | Pin/install plugin, provide secret-zero via reference, inspect `varlock explain`. |
| `@currentEnv` seems to ignore `--env` | decorator overrides the flag by design | Set the flag item value instead of using `--env`. |
| Wrong environment in Turborepo | strict env mode filters the flag | Add flag to `globalEnv` or task `env` in `turbo.json`. |
| `undefined` where code expected `""` | Varlock leaves unset items out of env | Fix code or set `@injectUndefinedAsEmpty`. |
| `varlock run -- echo $KEY` prints empty | shell expands before Varlock injects | Use `varlock run -- sh -c 'echo "$KEY"'` or `varlock printenv KEY`. |
| Sensitive value appears in logs | redaction disabled, raw output format, or split write | Re-enable redaction, use `--agent`, rotate exposed value. |
| Leak prevention error in response | sensitive value intentionally returned | Use per-item `@sensitive={preventLeaks=false}`, not global disable. |
| Sensitive short value warning | under 12 chars, boolean, number, or `@currentEnv` | Reclassify with `@public`/`@sensitive=false` or accept short-value risk explicitly. |
| Plugin works locally, fails in CI | standalone version not pinned or not pre-downloaded | Use exact `@plugin(...)` version and `varlock install-plugin`. |
| Frozen app uses stale values | freeze artifact not regenerated | Refreeze and redeploy; rotation needs a new artifact. |
| Duplicate `NodeJS.ProcessEnv` declarations | Varlock + Wrangler generated types | Inspect generated file; set `processEnv=strict` or `none` deliberately. |

## Debugging order

1. `varlock load --agent --show-all --summary-stderr` for a redacted overview.
2. `varlock explain KEY` for one item's sources and overrides.
3. Check file precedence and `@currentEnv` before editing values.
4. Check plugin auth and cache with `--skip-cache`/`--clear-cache`.
5. Check CI environment filtering and secret availability.
6. Record the command, exit code, and redacted evidence.

Do not paste raw values into issues, tickets, chat, or transcripts.

## Rollback

- Keep the previous loader and CI variables until validation, scan, tests, and
  build pass with Varlock.
- Make schema changes additive first: add new keys, migrate consumers, then
  deprecate old keys with `@deprecated`.
- Keep the previous generated types and frozen artifact so a release can roll
  back to a known-good configuration.
- If migrating a monorepo, revert one package at a time; do not rewrite all
  overrides in a single change.
- Document which environment variables are intentionally unset and which
  defaults changed.

## Review checklist

- [ ] Legacy loader removal happens only after verification.
- [ ] Deprecated keys have messages and migration owners.
- [ ] CI variables and local `.env*` files reconciled.
- [ ] Common failure modes checked against actual symptoms.
- [ ] Rollback path uses previous loader/types/artifact and is tested.
- [ ] No secrets or personal data in diagnostic evidence.
