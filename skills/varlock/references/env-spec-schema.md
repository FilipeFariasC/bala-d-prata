# @env-spec Schema

A `.env.schema` is the authoritative, shareable description of configuration.
It uses normal `.env` syntax plus JSDoc-like `@decorator` comments and function
calls. It should describe what a variable means, not contain its real value.

## File structure

```env-spec
# Header: root decorators apply to the whole file
# @defaultRequired=infer
# @defaultSensitive=false
# @defaultDynamic=inferFromSensitive
# @currentEnv=$APP_ENV
# @generateTsTypes(path=./env.d.ts)
# ---

# Decorator block directly above an item
# @required @sensitive @type=url(allowedProtocols=[postgres, postgresql])
# @docs(https://example.com/docs/database)
DATABASE_URL=

# @public @type=string(startsWith=sk-)
PUBLIC_API_KEY=
```

A comment block attaches to the immediately following item. An empty line or
`# ---` divider ends the header/block. Multiple decorators may share one line.

## Root decorators

Use root decorators only in `.env.schema` unless deliberately overriding in a
specific environment file.

| Decorator | Purpose |
|---|---|
| `@currentEnv=$KEY` | Selects the environment flag item; overrides `--env`. |
| `@defaultRequired=infer\|true\|false` | Default required state for items defined in this file. `infer` makes valued items required and empty items optional. |
| `@defaultSensitive=false\|true\|inferFromPrefix(PREFIX)` | Default sensitivity. Explicit item decorators win. |
| `@defaultDynamic=inferFromSensitive\|true\|false` | Default runtime-vs-build-time behavior. |
| `@import()` | Import files/directories with `enabled`, `allowMissing`, `pick`, `omit`. |
| `@plugin()` | Load Varlock plugins; see `secrets-and-plugins.md`. |
| `@setValuesBulk()` | Inject many values from a provider resolver with `pick`/`omit`. |
| `@generateTsTypes()`, `@generatePythonEnv()`, etc. | Generate typed env modules. |
| `@redact`, `@preventLeaks` | Control log redaction and response leak scanning. |
| `@cache` | Global cache mode for `cache()` and plugin caches. |
| `@proxyConfig` | Proxy-wide egress/reload policy. |
| `@disable` | Disable the entire file, optionally via `forEnv()`. |
| `@injectUndefinedAsEmpty` | Compatibility switch for dotenv-style empty strings. |
| `@disableProcessEnvInjection` | Keep resolved values out of `process.env`; use typed `ENV`. |
| `@encryptInjectedEnv` | Encrypt injected env blob in server output. |
| `@auditIgnorePaths()`, `@auditIgnoreKeys()`, `@auditExtraPatterns()` | Tune `varlock audit`. |

Prefer explicit values over implicit defaults. Note that Varlock's built-in
defaults are `@defaultRequired=true` and `@defaultSensitive=true`, while
`varlock init` typically writes `@defaultRequired=infer` and
`@defaultSensitive=false`. Check the actual header rather than assuming.

## Item decorators

| Decorator | Purpose |
|---|---|
| `@required`, `@optional` | Validation requirement; supports `forEnv()` and boolean expressions. |
| `@sensitive`, `@public`, `@sensitive=false` | Whether a value may leave the trust boundary. |
| `@internal` | Used only by Varlock (for example secret-zero); not injected into the app. |
| `@dynamic`, `@static`, `@dynamic=boot` | Runtime vs build-time resolution; `boot` is for per-instance values under freeze. |
| `@type` | Data type with validation options. |
| `@example` | Documentation-only example; avoids fake placeholder values. |
| `@docs(url)` or `@docs("label", url)` | Documentation links for generated types. |
| `@tag(name)` | Filtering tag for CLI, imports, and codegen. |
| `@deprecated["message"]` | Migration marker for generated types and CLI output. |
| `@placeholder` | Value shown to untrusted processes under the credential proxy. |
| `@proxy(...)` | Route secret through the credential proxy. |
| `@auditIgnore` | Suppress "unused in schema" audit warnings. |

Keep sensitive server-only values marked sensitive even if they are not secret.
Mark values public only when they are intentionally safe to expose to clients.
Use `@internal` for credentials that only bootstrap other secrets.

## Minimal schema example

```env-spec
# @defaultRequired=infer
# @defaultSensitive=false
# @defaultDynamic=inferFromSensitive
# @currentEnv=$APP_ENV
# @generateTsTypes(path=./env.d.ts)
# ---

# @type=enum(development, preview, production, test)
APP_ENV=development

# @required @sensitive @type=string(startsWith=sk_)
# @docs(https://example.com/docs/api-keys)
API_KEY=

# @public @type=url
PUBLIC_API_URL=https://api.example.com

# @required=forEnv(production) @sensitive @type=url
PROD_DATABASE_URL=

# @internal @sensitive
SECRET_ZERO=
```

## Environment files and precedence

Precedence increases in this order:

1. `.env.schema` defaults.
2. `.env` (loaded but discouraged for committed values).
3. `.env.local` (local overrides, gitignored).
4. `.env.[currentEnv]`.
5. `.env.[currentEnv].local` (local, gitignored).
6. Process environment / explicit overrides.

Environment files are selected by `@currentEnv`. The flag key must be a simple
reference such as `$APP_ENV`, defined in the same file or imported. Do not use
`NODE_ENV` as the environment flag. `@currentEnv` overrides the CLI `--env`
flag.

To skip `.env.local` in tests, add `@disable=forEnv(test)` to that file.

## Imports and monorepos

- `@import(./file)` imports one file; `@import(./dir/)` imports the whole
  environment cascade for that directory.
- Use `pick=[...]` as an allowlist and `omit=[...]` as a denylist; do not combine
  them. Selectors support names, globs, `#tag`, and `!` exclusions.
- Use `allowMissing=true` for optional imports and `enabled=...` for conditional
  imports.
- Nested import filters intersect; an item must pass every filter in the chain.
- Prefer project-relative paths in committed schemas; avoid machine-specific
  absolute or home paths.
- Use `varlock flatten` when only part of a monorepo exists at runtime.

## Review checklist

- [ ] Header defaults are intentional and documented.
- [ ] Every consumed variable has a schema item.
- [ ] Sensitivity, requiredness, types, and environments are explicit.
- [ ] No real secret values appear in committed schema files.
- [ ] Generated types are configured and current.
- [ ] Imports are filtered with least privilege and portable paths.
- [ ] `@currentEnv` and environment file names agree.
