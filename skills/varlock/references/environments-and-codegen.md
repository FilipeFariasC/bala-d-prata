# Environments and Code Generation

Use declarative environment selection and generated typed accessors instead of
scattered shell conditionals.

## Environment flag

```env-spec
# @currentEnv=$APP_ENV
# ---
# @type=enum(development, preview, production, test)
APP_ENV=development
```

- `@currentEnv` must reference a single item with `$KEY` (or `ref()`), defined
  in the same file or imported.
- It controls environment file loading, `forEnv()`, and conditional imports.
- It overrides the CLI `--env` flag.
- Do not use `NODE_ENV` as the flag; it has unrelated framework semantics and
  may be set outside your control.
- `$VARLOCK_ENV` can auto-detect the environment from CI/deploy platform
  variables when you do not want a custom flag.

Use `forEnv()` for dynamic requirements and disablement:

```env-spec
# @required=forEnv(production) @sensitive
PROD_API_KEY=

# in .env.local
# @disable=forEnv(test)
DEBUG_TOKEN=
```

Use `remap()`, `regex()`, or `fallback()` when the platform only provides a
branch name or provider-specific environment variable.

## File precedence

Increasing precedence:

1. `.env.schema`
2. `.env` (discouraged for real values)
3. `.env.local` (gitignored)
4. `.env.[currentEnv]`
5. `.env.[currentEnv].local` (gitignored)
6. process environment / command-line overrides

Next.js swaps `.env.local` and `.env.[currentEnv]` precedence; verify the
integration's documented order before relying on an override.

## Dynamic config

- Sensitive items are dynamic by default; public items are static by default.
  Override with `@dynamic`, `@static`, or `@defaultDynamic`.
- `@dynamic=boot` marks values bound per instance at process start, mainly for
  `varlock freeze` flows such as platform-provided `PORT`.
- Dynamic items are resolved at runtime; static public values may be inlined
  into client bundles where the integration supports it.
- Never make a secret public just to access it in the browser. Serve data
  through your backend or use an approved public endpoint pattern.

## Code generation

Common generator arguments:

- `path`: output file.
- `auto`: regenerate on every load (default `true`); set `false` for explicit
  `varlock codegen` in CI.
- `executeWhenImported`: run from imported files against the importer's graph.
- `filter`: subset by key, glob, `!` exclusion, `#tag`, `@sensitive`,
  `@required`, or `@dynamic`.

```env-spec
# @generateTsTypes(path=./env.d.ts)
# @generateTsTypes(path=./billing/env.d.ts, filter=#billing)
# @generatePythonEnv(path=./env.py)
# @generateGoEnv(path=./env/env.go)
```

Supported generators include TypeScript, Python, Go, Rust, PHP, Java, C#, and
PowerShell. Generated modules expose typed values, documentation, and
sensitivity metadata; they do not contain secret values.

TypeScript notes:

- `exposeEnv=local` exports a package-local `ENV` instead of augmenting globals.
- `processEnv=strict|loose|none`; `none` is used when
  `@disableProcessEnvInjection` is set.
- `import.meta.env` augmentation works with Vite/Astro style prefixed keys.
- `icons=false` prevents network-dependent Iconify fetches.
- Wrangler's `worker-configuration.d.ts` can conflict with `NodeJS.ProcessEnv`
  augmentation; inspect the generated file and resolve deliberately.

## Monorepos

- Put shared flags and definitions in a root schema; import with
  `@import(../../../.env.schema, pick=[DEPLOY_ENV])`.
- Use `pick`/`omit` to give each package only the keys it needs.
- Generate local typed modules per package when schemas differ.
- Set `executeWhenImported=true` only when an imported schema truly represents
  the same application graph.
- Turborepo strict environment mode filters env vars; add the environment flag
  (and any other injected vars) to `globalEnv` or task `env` in `turbo.json`.
- Use `varlock flatten --vendor-plugins` when a container build context contains
  only one package.

## Review checklist

- [ ] `@currentEnv` references a valid, typed flag item.
- [ ] Environment file names match every allowed flag value.
- [ ] Process overrides are limited to intended values.
- [ ] `forEnv()` requirements correct in every environment.
- [ ] Static/dynamic classification matches bundling and runtime needs.
- [ ] Generated files current, committed where required, and secret-free.
- [ ] Monorepo imports filtered and generated types scoped per package.
- [ ] CI passes the flag through strict task environment filters.
