# Starter configs

## Common files

Apply only when confirmed and allowed by the manifest:

- `README.md` — purpose, prerequisites, setup, validation, and handoff.
- `docs/architecture.md` — boundaries and dependency direction at a high level.
- `docs/testing.md` — test levels and commands.
- `docs/adr/` — decision-record location.
- `.gitignore` — generated artifacts, local state, OS junk, secrets.
- `.gitattributes` — line-ending policy.
- `.editorconfig` — editor baseline.
- `.env.example` — placeholder-only, no real values.
- `mise.toml` — tool and local task definitions.

Starter docs are non-application scaffolding. Do not create business-specific
docs beyond the confirmed brief.

## mise baseline

```toml
[settings]
lockfile = true

[tools]
# Add confirmed tool versions, then run: mise lock

[tasks.setup]
description = "Set up project dependencies"
run = "<stack-specific command>"

[tasks.lint]
description = "Run static checks"
run = "<stack-specific command>"
deny_net = true
allow_write = ["."]

[tasks.test]
description = "Run tests"
run = "<stack-specific command>"
deny_net = true
allow_write = ["."]

[tasks.build]
description = "Build artifacts"
run = "<stack-specific command>"
deny_net = true
allow_write = ["."]

[tasks.ci]
description = "Run local verification"
depends = ["lint", "test", "build"]
```

Omit tasks that do not apply. Do not enable experimental settings by default.
Do not invent versions.

## Stack-specific notes

### Java/Spring

- Choose Maven or Gradle explicitly.
- Maven: `pom.xml` with metadata and dependency management placeholders.
- Gradle: `settings.gradle.kts`, `build.gradle.kts`, and a Version Catalog.
- Keep `src/main/java` and `src/test/java` isolated from framework config.

### Go

- `go.mod` uses the explicit module path.
- Prefer `cmd/` for binaries and `internal/` for private implementation.
- Avoid `pkg/` unless a public API is intentional.

### Python

- `pyproject.toml` declares metadata, `requires-python`, dependencies, and build
  backend.
- Use `src/<package>/` layout.
- Keep test and lint configuration explicit.
- Generate `uv.lock` only through uv.

### POSIX Shell

- Use `#!/bin/sh` and POSIX constructs only.
- Separate entry points, libraries, and tests.
- Validate with `sh -n`; use ShellCheck/shfmt when available.

### Ruby/Rails

- Respect Rails conventions when a Rails app is requested.
- `Gemfile` and `.ruby-version` are starter configs; `Gemfile.lock` is generated.
- Do not generate migrations, models, routes, or controllers.

### Godot

- `project.godot` is project configuration.
- Organize scenes, scripts, assets, addons, and tests.
- Ignore `.godot/` and export output.
- Do not generate scenes or gameplay scripts.

### JavaScript/TypeScript (Node.js)

- ESM only: `"type": "module"`, `module: NodeNext` for Node targets, `Bundler`
  resolution for Vite apps.
- pnpm pinned in `packageManager` and `mise.toml`; `pnpm-workspace.yaml` for
  workspaces; Turborepo for the task graph.
- `tsconfig` keeps `strict`, `noUncheckedIndexedAccess`,
  `exactOptionalPropertyTypes`, `verbatimModuleSyntax`, and `isolatedModules`.
- Biome owns formatting and linting; Vitest owns tests; `tsc --noEmit` owns type
  checking.
- `mise.toml` tasks: `fmt`, `lint`, `typecheck`, `test`, `build`, `ci`.
- Default output has no source. `--baseline` adds the reviewed modules; see
  `javascript-typescript.md`.
- Never commit `.env`, `node_modules/`, `dist/`, or coverage output.

## Secrets

- `.env.example` uses placeholders only.
- Never create `.env`.
- Never include credentials in README, manifest, tasks, templates, or validation
  output.
