---
name: varlock
description: "Set up, configure, and manage environment variables and secrets using Varlock (@env-spec schemas, varlock run, leak detection, and secret plugin integration). Use when adding environment variables, migrating from raw dotenv, validating .env files, or wiring secrets into apps and CI/CD pipelines."
---

# Varlock

Senior guidance for environment configuration and secret handling with Varlock.
This skill owns schema design, validation, secret resolution, runtime injection,
leak prevention, and CI/CD wiring for Varlock. It does not replace application
security, cloud secret management, package-manager, or deployment skills.

Apply repository rules plus `core-design-values`, `engineering-practices`,
`project-discipline`, `quality-assurance`, `local-first`, `docs`, `devsecops`,
`node-package-manager`, and `ci-cd-security` where those concerns dominate.

## Scope and boundaries

- **Owns:** `.env.schema` and `@env-spec` authoring, data types, decorators,
  environment files, `varlock` CLI workflows, plugin integration, local
  encryption, leak detection, generated types, and migration from dotenv.
- **Does not own:** application authorization, cloud IAM, provider-specific
  secret-store policy, or infrastructure deployment. Route those to
  `devsecops`, `cloud-security`, `identity-auth-architect`, or `ci-cd-security`.
- **Schema is the contract.** A committed `.env.schema` declares names, types,
  validation, sensitivity, docs, and examples. Plaintext values are not the
  source of truth.
- **No plaintext secrets.** Keep real values in encrypted local files, secret
  providers, or process/CI injection. Never commit secrets or share
  device-encrypted payloads.
- **Validate before running.** A failed `varlock load` must block the command.
  Do not bypass validation to make a build pass.
- **Prefer safe output.** Use `--agent`, `--format json`, and exit codes for
  agents and CI. Raw formats (`env`, `shell`, `json-full` without `--agent`)
  expose values and must not enter logs or transcripts.
- **Preserve existing setup.** Detect current dotenv/Varlock usage before
  changing imports, scripts, CI, or `.env*` files. Do not silently migrate.

## Operating contract

1. **Detect first.** Find `.env.schema`, `.env*`, `varlock`/`dotenv` dependencies,
   imports, CI invocations, plugin declarations, and generated files.
   `scripts/detect-varlock-stack.sh` inventories signals read-only.
2. **Pin the toolchain.** Use the project's package manager and a locked
   Varlock version; standalone installs must verify checksums/signatures.
3. **Declare before use.** Every consumed variable has a schema item with a
   type, required/optional state, sensitivity, and documentation where useful.
4. **Mark sensitivity explicitly.** Use `@sensitive`, `@public`, and `@internal`
   deliberately. Server-only values stay sensitive even when they are not
   secrets.
5. **Resolve from safe sources.** Prefer provider plugins, then local device
   encryption, then process/CI injection. `exec()` is a last resort with a
   reviewed script.
6. **Use the right entry point.** JS/TS apps may use `varlock/auto-load` or a
   framework integration; other languages and CI use `varlock run -- <command>`.
7. **Keep secrets out of outputs.** Enable redaction and leak prevention; use
   `varlock scan` as a pre-commit and CI gate; never log resolved values.
8. **Model environments declaratively.** Use `@currentEnv`, environment files,
   `forEnv()`, and precedence rules instead of ad-hoc shell branching.
9. **Generate and commit types.** Keep generated env modules reproducible,
   current, and free of secrets. Regenerate after schema changes.
10. **Verify with evidence.** Record commands, exit codes, scan results, and
    what was not tested. Never weaken validation to hide a failure.

## Installation and detection

- JS/TS projects install Varlock via the project's package manager, for example
  `npx varlock init`, `pnpm dlx varlock init`, `bunx varlock init`,
  `vlx varlock init`, or `yarn dlx varlock init`. The npm package requires Node
  22 or newer.
- Agents should use `varlock init --agent`, which skips prompts and uses
  deterministic defaults. Review the generated schema before accepting it.
- Standalone installs use Homebrew or the official install script. Pin a
  version and verify the release checksums/cosign bundle for automation.
- Keep `.env.schema` allowed in gitignore rules so AI tools can read the schema;
  keep actual `.env.local` and encrypted payloads ignored.

## Schema and validation

Use a committed `.env.schema` with a header of root decorators, optional
`# ---` divider, and item decorator blocks immediately above each key:

```env-spec
# @defaultRequired=infer @defaultSensitive=false @defaultDynamic=inferFromSensitive
# @currentEnv=$APP_ENV
# @generateTsTypes(path=./env.d.ts)
# ---
# @type=enum(development, preview, production, test)
APP_ENV=development

# @required @sensitive @type=url(allowedProtocols=[postgres, postgresql])
# @docs(https://example.com/docs/database)
DATABASE_URL=

# @public @type=string(startsWith=sk-)
PUBLIC_API_KEY=
```

- Prefer explicit `@type` for anything not obviously inferred.
- Use `@required`/`@optional` and `forEnv()` for environment-specific
  requirements.
- Use `@example` instead of a fake value; empty values resolve to `undefined`.
- Use `@tag()` for filtering, `@deprecated` for migrations, and `@internal` for
  secret-zero credentials that the app must never receive.
- Validate with `varlock load` and `varlock load --agent` before tests, builds,
  and deploys.

## Secrets, plugins, and leak detection

- Prefer official provider plugins (1Password, AWS, Azure, Bitwarden, Google,
  HashiCorp Vault, Infisical) over copying values into `.env` files.
- In JS projects, install plugins as dependencies and declare `@plugin()` without
  a version, or with a semver range to validate the installed version.
  Standalone installs require an exact fixed version; use
  `varlock install-plugin <name@version>` in CI.
- Use `@setValuesBulk()` with `pick`/`omit` to inject many provider values while
  keeping precedence and least privilege. Declare expected keys explicitly;
  avoid `createMissing=true`.
- For local-only secrets, use `varlock(prompt)`, `varlock encrypt --file`,
  `varlock reveal`, and `varlock lock`. Device-encrypted payloads are tied to a
  machine and must not be committed.
- Keep `@sensitive` values long enough for redaction to work. Short values,
  booleans, numbers, and `@currentEnv` cannot be meaningfully protected.
- Enable redaction and `@preventLeaks`; use scoped item-level opt-outs only when
  a value is intentionally returned or printed. `varlock scan` catches
  plaintext leaks in files and build output.
- For untrusted processes such as AI coding agents, use `@proxy` and the
  credential proxy so the child sees placeholders rather than real secrets.

## Runtime and CLI

- Use `varlock run -- <command>` for injected processes in any language. It
  forwards signals, propagates child exit codes, and redacts piped output.
- Use `varlock load --agent` for redacted JSON in agents and CI; add
  `--summary-stderr` for a human-readable redacted summary.
- Use `varlock printenv <KEY>` or `--template` for a single resolved value;
  never rely on shell expansion like `varlock run -- echo $KEY`.
- Use `varlock explain <KEY>` to debug resolution without dumping all values.
- Use `varlock scan`, `varlock scan --staged`, explicit paths for build output,
  and `--install-hook` for pre-commit protection.

## CI/CD and deployment

- Inject only a secret-zero or short-lived token into CI; resolve the rest via
  plugins or frozen env. Prefer OIDC/workload identity where available.
- Pipeline order: pinned install -> `varlock load --agent` -> `varlock scan` ->
  tests via `varlock run` -> build via `varlock run` -> artifact checks -> deploy.
- Use `varlock freeze` for build artifacts that must boot without resolver
  credentials. Keep the frozen file ignored and regenerate when values change.
- In containers, use `varlock run` as the entrypoint, `varlock flatten` for
  partial build contexts, and `--vendor-plugins` for shell-less/distroless
  images where required.
- Never place raw values in CI logs, artifacts, cache, or diagnostics. Token
  scopes, expiry, rotation, and access review remain the platform owner's job.

## Pre-delivery audit

- [ ] `.env.schema` is committed and complete; no secret values in it.
- [ ] Required/optional, types, sensitivity, and environment rules validated.
- [ ] `varlock load --agent` and relevant `varlock run` commands pass.
- [ ] `varlock scan` passes for source and build output.
- [ ] Plugins pinned or installed from lockfile; no plaintext provider secrets.
- [ ] Local encrypted payloads are gitignored and machine-specific.
- [ ] Redaction/leak prevention enabled or deviations documented per item.
- [ ] Generated types are current, reproducible, and secret-free.
- [ ] CI uses scoped/short-lived credentials and no raw output formats.
- [ ] Migration/rollback path recorded for changed env contracts.

## Anti-patterns

- Committing plaintext secrets or `.env.local` with decrypted values.
- Treating a generated schema as reviewed without checking types and sensitivity.
- Marking booleans, numbers, or `@currentEnv` as `@sensitive`.
- Using `exec()` when a provider plugin exists.
- `--format env`, `--format shell`, or plain `--format json-full` in logs or
  agent transcripts.
- Shell expansion before Varlock injection (`varlock run -- echo $KEY`).
- Disabling redaction/leak prevention globally to silence a legitimate finding.
- `createMissing=true`, unpinned plugins, or unreviewed third-party plugins.
- Deleting dotenv imports or CI variables before the new path is verified.
- Assuming the credential proxy, scan, or redaction is a sandbox.

## Scripts

```sh
sh scripts/detect-varlock-stack.sh .
sh scripts/check-varlock-skill.sh
```

Both scripts are offline and read-only. The checker verifies this contract and
runs detector fixtures.

## References

- `references/installation-and-detection.md` - install modes, detection, integration choice, tooling.
- `references/env-spec-schema.md` - file structure, root/item decorators, precedence, imports.
- `references/data-types-and-validation.md` - types, coercion, dynamic validation, generated types.
- `references/secrets-and-plugins.md` - sensitivity, encryption, plugins, redaction, proxy, AI tools.
- `references/cli-and-runtime.md` - init, load, run, printenv, explain, scan, project commands.
- `references/environments-and-codegen.md` - currentEnv, environment files, dynamic config, generated modules.
- `references/ci-cd-and-security.md` - pipelines, containers, frozen env, supply chain, privacy.
- `references/migration-and-troubleshooting.md` - dotenv migration, common failures, rollback.
- `references/audit-checklist.md` - severity model, pre-delivery checks, evidence, release gate.

## Official references

Verify current syntax and version-specific behavior against:

- [Varlock documentation](https://varlock.dev/)
- [@env-spec overview](https://varlock.dev/env-spec/overview/)
- [CLI reference](https://varlock.dev/reference/cli-commands/)
- [Secrets management](https://varlock.dev/guides/secrets/)
- [Plugins overview](https://varlock.dev/plugins/overview/)
- [AI tools and agent mode](https://varlock.dev/guides/ai-tools/)
- [Machine-readable docs index](https://varlock.dev/llms.txt)

## Related skills

- `devsecops`, `cloud-security`, `identity-auth-architect` for secret-store
  policy, IAM, threat modeling, and least privilege.
- `node-package-manager`, `mise`, `ci-cd-security`, `containers`, and
  `infrastructure-as-code` for toolchain, pipeline, and deployment mechanics.
- `web-frontend`, `web-backend`, `pwa`, and `golang` for application-side config
  access and framework integrations.
