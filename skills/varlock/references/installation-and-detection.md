# Installation and Detection

Use this reference before changing dependencies, scripts, or `.env*` files. It
covers how Varlock is installed, how to detect an existing setup, and which
integration path fits the project.

## Installation modes

### JavaScript/TypeScript dependency

Requires Node.js 22 or newer. Install through the project's package manager:

```sh
npx varlock init
pnpm dlx varlock init
bunx varlock init
vlx varlock init
yarn dlx varlock init
```

`varlock init` installs `varlock` as a dependency, scans for existing `.env`
files, and creates a `.env.schema` at the project root. Depending on the project,
it may remove `.env.example` and add `@type` decorators to generated items.
Review every generated change before accepting it.

For agents and automation, use non-interactive mode:

```sh
npx varlock init --agent
```

Agent mode skips confirmation prompts, uses deterministic defaults when several
`.env.example` files exist, and prints review guidance. It is not permission to
skip the review.

### Standalone binary

```sh
brew install dmno-dev/tap/varlock
# or
curl -sSfL https://varlock.dev/install.sh | sh -s
```

Run `varlock init` afterward. For provisioning or containers, pin a version
with `--version` and verify the release checksums/cosign bundle from the
Varlock release. Do not pipe an unpinned install script into a shell in
production automation.

### Telemetry

`varlock telemetry disable` writes the preference to
`$XDG_CONFIG_HOME/varlock/config.json`. Temporary opt-out is available via
`VARLOCK_TELEMETRY_DISABLED` or `DO_NOT_TRACK`.

## Detection protocol

Search in this order:

1. `.env.schema` and other `@env-spec` files.
2. `.env`, `.env.local`, `.env.<environment>`, `.env.<environment>.local`.
3. `package.json` dependencies: `varlock`, `dotenv`, `dotenvx`,
   `@varlock/*` plugins, and framework integrations.
4. Lockfiles and package-manager declarations to determine the pinned version.
5. Application imports: `varlock/auto-load`, `dotenv/config`, framework env
   helpers, `import.meta.env`, `process.env.*`, `ENV.*`.
6. CLI invocations in `package.json` scripts, Makefiles, shell scripts, CI
   workflows, Dockerfiles, and process supervisors.
7. Generated files such as `env.d.ts`, `env.ts`, `env.py`, or other `@generate*`
   outputs.
8. Security controls: `varlock scan` hooks, redaction settings, proxy rules,
   and secret-provider references.

A typical first pass:

```sh
rg --hidden -n \
  'varlock|env-spec|dotenv|auto-load|@sensitive|@currentEnv|@plugin' \
  -g '!node_modules' -g '!.git' -g '!dist' -g '!build' .
```

`scripts/detect-varlock-stack.sh` reports files, dependencies, and a suggested
next step without network access or mutation.

## Interpreting signals

| Evidence | Interpretation |
|---|---|
| `.env.schema` and `varlock` dependency | Existing Varlock project; preserve its schema and generated types. |
| `.env.schema` only | Schema may be shared with another package or standalone CLI; inspect imports and consumers. |
| `dotenv` dependency and `.env` files, no schema | Raw dotenv project; migrate deliberately. |
| `varlock` and `dotenv` both installed | Migration in progress or mixed setup; find which one loads first. |
| `@varlock/*` plugin in package.json | Plugin must be pinned by lockfile; CI must have credentials for it. |
| `varlock run` in package scripts/CI | Runtime injection path; check `--inject`, redaction, and filters. |
| `varlock scan` hook present | Leak gate exists; verify it covers build output and staged files. |
| Generated env module present | Schema change requires regeneration and commit of the generated file. |

Do not delete a working loader, CI variable, or `.env.example` merely because a
schema exists. Trace which path actually supplies values at build and boot time.

## Choosing an integration

| Project | Preferred integration |
|---|---|
| Node.js/TypeScript application | `varlock/auto-load` or a framework integration; typed `ENV` from generated module |
| Python, Go, Rust, PHP, Java, C#, PowerShell | Generated env module plus injected vars/blob |
| Any language or non-JS runtime | `varlock run -- <command>` |
| Shell command needing one value | `varlock printenv <KEY>` or `--template` |
| Agent/CI inspection | `varlock load --agent` with redacted JSON |
| Monorepo | Shared or imported schema with explicit `pick`/`omit` and per-package generated types |

Framework integrations usually handle validation, generated types, and build
output scanning. Still verify the schema and CI commands rather than assuming
the integration covers them.

## Editor and shell tooling

- Install the `@env-spec` VS Code extension for syntax highlighting,
  decorator/type IntelliSense, `$KEY` completion, and inline validation.
- Enable completion with `eval "$(varlock complete)"` in the appropriate shell
  profile, following current Varlock docs.
- Allow `.env.schema` in AI tool ignore files (for example `!.env.schema` in
  `.gitignore`) while keeping value files ignored.

## Review checklist

- [ ] Installation mode identified and version pinned.
- [ ] Existing dotenv/Varlock usage mapped before edits.
- [ ] Loader path, CI invocation, and generated files located.
- [ ] Plugin versions and credentials accounted for.
- [ ] No plaintext secret files or generated artifacts staged for commit.
- [ ] AI/editor tooling allowed to read schema but not secret values.
