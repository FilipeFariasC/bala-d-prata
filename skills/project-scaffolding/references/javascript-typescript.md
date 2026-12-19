# JavaScript / TypeScript (ECMAScript, Node.js)

## Purpose

Scaffold production-grade JavaScript/TypeScript (ES6+/ECMAScript) backend,
frontend, and monorepo projects: strict TypeScript, ESM, pnpm, Biome, Vitest,
observability, and security baselines.

Stack id: `typescript`. Variants: `api` (default), `spa`, `monorepo`.

Use this reference when initializing, bootstrapping, or reviewing a Node.js,
API, web app, SPA, or pnpm/Turborepo workspace. Language semantics belong to
`javascript`; package-manager mechanics to `node-package-manager`; browser and
backend policy to `web-frontend`/`web-backend`; HTTP contracts to `http`/`rest`.

## Runtime and package manager

- **Node.js:** use the current Active LTS line. `--version` is the Node major
  (for example `26`); never invent a version. Declared in `mise.toml [tools]`,
  `package.json engines`, and `.node-version`.
- **Module system:** ESM only (`"type": "module"`, `module: NodeNext` for Node
  targets, `Bundler` resolution for Vite apps).
- **Package manager:** pnpm, pinned in `packageManager` (`pnpm@x.y.z`) and in
  `mise.toml`. Never introduce npm for new projects. Existing workspaces keep
  their manager until an explicit migration.
- **Workspaces:** `pnpm-workspace.yaml` plus Turborepo for task orchestration.

## Pins used by the templates

Verified against the npm registry on 2026-12-18. Re-confirm at intake; a pin
change is a normal reviewed change to the templates.

| Tool | Pin | Role |
|---|---|---|
| pnpm | 12.30.1 | Package manager |
| TypeScript | 7.1.2 | Strict type checking |
| Biome | 2.6.11 | Formatting and linting |
| Vitest | 5.1.2 | Test runner |
| Turborepo | 2.11.17 | Monorepo task graph |
| Fastify | 5.12.10 | API HTTP framework |
| pino | 10.4.0 | Structured logging |
| Zod | 4.6.7 | Typed configuration validation |
| Vite | 8.4.4 | SPA build and dev server |
| jsdom | 31.3.0 | Browser test environment |
| @types/node | 26.6.12 | Node type definitions |

TypeScript 7 is the newest line. If a pinned companion tool rejects it, fall
back to the previous stable line, record the incompatibility, and update the
templates deliberately.

## Variants

| Variant | Layout | Purpose |
|---|---|---|
| `api` | `src/`, `test/`, `docs/api.md` | Fastify backend service |
| `spa` | `src/`, `index.html` (baseline) | Vite single-page app |
| `monorepo` | `apps/api`, `apps/web`, `packages/shared` | pnpm workspace + Turborepo |

All variants include `package.json`, `tsconfig.json` (or `tsconfig.base.json`),
`biome.json`, `vitest.config.ts`, `mise.toml`, `.node-version`, `.gitignore`,
`docs/configuration.md`, and the common docs/metadata.

## Configuration only by default

Default output contains no application source. `--baseline` adds the reviewed
baseline modules and their tests, and is the only approved exception to the
"no application source" rule:

- `api`: typed env validation, redacting logger, security headers, `GET /healthz`,
  server entry point, and tests.
- `spa`: `index.html`, `src/main.ts`, typed client config, and a config test.
- `monorepo`: the api baseline in `apps/api` and the spa baseline in `apps/web`.

Baseline code must stay small, typed, and dependency-light. It is reviewed like
any other change and reported as a separate manifest group.

## Tooling matrix

| Stack | Format | Lint | Type check | Test |
|---|---|---|---|---|
| api | `biome format --write` | `biome format` + `biome lint` | `tsc --noEmit` | Vitest |
| spa | `biome format --write` | `biome format` + `biome lint` | `tsc --noEmit` | Vitest (jsdom) |
| monorepo | root Biome | root Biome | `turbo run typecheck` | `turbo run test` |

The local verification graph is `mise run ci`, backed by `mise.toml` tasks
(`fmt`, `lint`, `typecheck`, `test`, `build`, `ci`). Check tasks deny network.

## Secrets and configuration

- `.env` is ignored; only `.env.example` with placeholders is committed.
- Validate configuration once at startup and fail fast (baseline `env.ts`).
- `VITE_` variables are public: never put secrets there.
- Never put secrets in `mise.toml [env]`, task commands, logs, or errors.
- Loggers redact common credential fields, but call sites remain responsible.

## Verification

- `sh -n` on the scaffold tooling; the generated app is validated structurally
  by `validate-scaffold.sh` (pins, ESM, strict tsconfig, node pin, no
  `node_modules/`).
- Dependency installation, task execution, builds, and tests are handoffs: run
  them through the approved developer workflow (`mise install`, `pnpm install`,
  `mise run ci`).
- The scaffold never runs installs, tasks, network calls, VCS, or CI.

## Handoffs

- `dev`: feature implementation, contracts, and behavioral tests.
- `sysadmin`: CI/CD pipelines, containers, infrastructure, deployment.
- `dba`: databases and migrations.
- `web-frontend` / `web-backend` / `http` / `rest`: design policy for the
  application surface.

## Anti-patterns

- CommonJS in a new project, or mixing ESM and CJS entry points.
- npm (or a second lockfile) in a pnpm workspace.
- `any`, unchecked `as`, or disabled `strict`.
- Secrets in `VITE_` variables, committed `.env` files, or logs.
- Running installs or tasks during scaffolding.
- Adding application source without the explicit `--baseline` approval.
- Floating versions (`latest`, `^` at scaffold time) instead of confirmed pins.
