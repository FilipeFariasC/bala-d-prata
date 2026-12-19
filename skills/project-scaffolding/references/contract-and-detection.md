# Contract and detection

## Intake contract

The scaffold design must use confirmed context:

- Project name.
- Target directory.
- Stack and variant.
- Language/runtime version where required.
- Module path or namespace where required.
- Package manager and workspace layout (single package or monorepo) for Node.js projects.
- Architecture shape: single package, application/library split, or monorepo.
- VCS preference.
- Local/cloud constraints relevant to starter configuration.

Do not infer missing technical decisions as facts. Ask blocking questions or
record assumptions explicitly in the plan.

## Eligibility

A target is eligible when:

- it is a new child directory that does not exist, or
- it is the current directory and project-empty.

Project-empty permits only `.git` and `.opencode`. Any other file or directory
means the current target is not empty. Existing recognized metadata is preserved
and never overwritten.

Reject:

- absolute paths;
- `..` traversal;
- external roots;
- symlink escapes;
- existing child targets;
- unrecognized non-empty current directories.

## Stack detection

Read-only signals:

| Stack | Signals |
|---|---|
| Java/Spring | `pom.xml`, `build.gradle*`, `settings.gradle*`, `gradle/`, `src/main/java`, Spring dependencies |
| Go | `go.mod`, `go.work`, `cmd/`, `internal/`, `.go` files |
| Python | `pyproject.toml`, `uv.lock`, `requirements*.txt`, `.python-version`, `.venv/`, `src/*.py` |
| POSIX Shell | `*.sh` with `#!/bin/sh`, `shellcheck`/`shfmt` config, `bin/`, `lib/` |
| Ruby/Rails | `Gemfile`, `Gemfile.lock`, `.ruby-version`, `config/application.rb`, `app/` |
| Godot | `project.godot`, `*.gd`, `*.tscn`, `.godot/` |
| JavaScript/TypeScript | `package.json`, `tsconfig.json`, `tsconfig.base.json`, `pnpm-lock.yaml`, `pnpm-workspace.yaml`, `turbo.json`, `biome.json`, `vite.config.ts`, `vitest.config.ts` |
| Node | `package.json`, lockfiles, `pnpm-workspace.yaml`, `.yarnrc*` |
| mise | `mise.toml`, `.mise.toml`, `mise.lock` |

Signals are evidence, not authority. Conflicting lockfiles or mixed managers are
blocking ambiguities.

## Detection output

The detector reports:

- recognized stack signals;
- file/config inventory;
- lockfile state;
- project-empty eligibility;
- conflicting targets;
- generated artifacts;
- risk signals;
- next action: plan, scaffold, or stop/ask.

It does not mutate files or execute project commands.

## Stop conditions

Stop and ask when:

- the user has not supplied a project goal;
- stack or version is materially ambiguous;
- multiple package managers claim the workspace;
- the target contains user work;
- requested scaffolding includes application source;
- the plan would overwrite or delete existing content.

## Evidence

Record inspected paths and commands. Do not dump secret values or unrelated
personal data from configuration files.
