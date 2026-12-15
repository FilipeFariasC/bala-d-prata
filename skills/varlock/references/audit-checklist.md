# Varlock Audit Checklist

Use this checklist before merging environment/schema changes or releasing an
application that resolves configuration through Varlock. The review is
read-only by default; implementation requires separate scope and rollback.

## Severity

| Severity | Use when | Examples |
|---|---|---|
| `[Blocking]` | Secret exposure, invalid required config, broken CI/runtime, supply-chain compromise | Plaintext secret committed, `varlock load` failing, unpinned third-party plugin |
| `[Warning]` | Material drift or weak guardrail that should be fixed before broad release | Missing docs, short sensitive value, scan not covering build output |
| `[Suggestion]` | Maintainability or clarity improvement | Tag cleanup, generated file formatting, example wording |

Never claim conformance from the checklist alone. Record commands, exit codes,
and what was not verified.

## Scope

- [ ] Installation mode, Varlock version, package manager, and lockfile identified.
- [ ] `.env.schema`, all `.env*` files, imports, generated modules, and codegen config located.
- [ ] Application loaders, CLI invocations, CI jobs, containers, and hook managers mapped.
- [ ] Environment flag and allowed environments documented.
- [ ] Secret providers, plugins, local encryption, and secret-zero flow identified.

## Schema and validation

- [ ] `.env.schema` is committed and free of real secret values.
- [ ] Every consumed key has a schema item.
- [ ] `@required`/`@optional` and `@defaultRequired` correct in every environment.
- [ ] `@type` explicit where inference is ambiguous.
- [ ] `@sensitive`/`@public`/`@internal` reflect data classification.
- [ ] `@currentEnv` is a simple `$KEY` reference and matches environment files.
- [ ] `@example` and `@docs` used instead of fake values or inline secrets.
- [ ] Imports use portable paths and `pick`/`omit` least privilege.
- [ ] `varlock load --agent` exits 0 with no unresolved validation errors.

## Secrets and plugins

- [ ] No plaintext secrets in committed files, generated types, or artifacts.
- [ ] Local encrypted values are gitignored and device-specific.
- [ ] Sensitive values are not booleans, numbers, `@currentEnv`, or unusably short.
- [ ] Provider plugins pinned/installed from lockfile or exact standalone versions.
- [ ] Plugin auth values passed via `$ITEM` references, not inline literals.
- [ ] `exec()` only used where no plugin exists; scripts reviewed and least privilege.
- [ ] `@setValuesBulk()` uses `pick`/`omit`; `createMissing=true` avoided.
- [ ] Redaction and leak prevention enabled; opt-outs justified per item.
- [ ] Untrusted processes use `@proxy` placeholders rather than real secrets.
- [ ] `varlock scan` passes for source and build output.

## Runtime and code quality

- [ ] Correct integration: auto-load, framework integration, generated module, or `varlock run`.
- [ ] `varlock run` injection mode appropriate; `--inject vars` for untrusted/long-lived processes.
- [ ] Shell expansion done inside `sh -c` or via `printenv` when needed.
- [ ] `--agent`/JSON used for agents and CI; raw formats never logged.
- [ ] Generated types current, reproducible, committed where required, and secret-free.
- [ ] No `NodeJS.ProcessEnv` augmentation conflict with Wrangler/framework types.
- [ ] Static/dynamic classification safe for client bundles and build-time replacement.

## CI/CD and deployment

- [ ] CI validates with `varlock load --agent` and scans with `varlock scan`.
- [ ] Tests and builds run through `varlock run` where injection is needed.
- [ ] CI credentials scoped, short-lived, and only available to required steps.
- [ ] Fork PR jobs avoid secrets where possible.
- [ ] Varlock and plugins pinned; standalone downloads verified.
- [ ] Frozen env/key handling documented; plaintext freeze justified if used.
- [ ] Container entrypoint handles signals; flattened/vendored plugins documented.
- [ ] Rollback path uses previous loader, types, and frozen artifact.
- [ ] No raw values in logs, artifacts, screenshots, or cache entries.

## Migration and compatibility

- [ ] Legacy dotenv/dotenvx usage mapped and removed only after verification.
- [ ] Undefined-vs-empty semantics checked against application expectations.
- [ ] Deprecated keys carry messages and owners.
- [ ] Monorepo overrides/resolutions applied at the correct root.
- [ ] Environment flag available through strict task runners such as Turborepo.

## Evidence

Record:

- commands and exit codes (`varlock load --agent`, `varlock scan`, tests, build);
- schema path/version and generated file status;
- environments and clients tested;
- plugin names/versions and auth model;
- redacted excerpts only;
- explicit list of what could not be verified offline or without credentials.

Do not include secret values, tokens, customer data, or private URLs in the audit
record.

## Report format

```markdown
### [Blocking] Title

- Location: `path/to/.env.schema:line`, CI job, or runtime command
- Evidence: redacted observation and reproduction command
- Impact: exposure, config failure, supply-chain, or delivery risk
- Fix: required change and owner
- Verification: command that proves the fix
```

Include scope/evidence, severity-ordered findings, a migration/compatibility
summary, and residual risks with owners.

## Release gate

Ship only when:

- no unresolved `[Blocking]` findings remain;
- `[Warning]` findings have owners and fixes or accepted residual risk;
- `varlock load --agent`, `varlock scan`, tests, and build pass;
- generated types and artifacts are current and secret-free;
- no secrets, personal data, or raw env output entered logs or reports;
- rollback to the previous configuration path is proven.
