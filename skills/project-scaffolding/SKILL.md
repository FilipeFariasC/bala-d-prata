---
name: project-scaffolding
description: "Enforces senior-level multi-language project scaffolding standards, clean architecture layouts, reproducible lockfiles, defensive automation, and production-grade starter configs when bootstrapping or restructuring repositories in Java/Spring, Go, Python, JavaScript/TypeScript (Node.js, pnpm, Turborepo), POSIX Shell, Ruby/Rails, or Godot/GDScript"
---

# Project Scaffolding

Senior guidance and executable helpers for safe repository bootstrapping and
restructuring. This skill owns layout contracts, starter configuration, manifest
safety, and structural validation. It composes `java`, `spring`, `gradle`,
`golang`, `javascript`, `node-package-manager`, `web-frontend`, `web-backend`,
`godot`, `shell`, `mise`, `git`, `security`, `privacy`, `testing`, and
`documentation` when
their domains apply. It does not replace repository rules.

## Scope

### In scope

- Multi-language repository layout standards.
- Non-application starter files and empty layout directories.
- `mise.toml` local tool/task configuration.
- Build/dependency manifests without fabricated lockfiles.
- Exact scaffold manifests and approval-gated materialization.
- Conflict/path preflight and partial-failure reporting.
- Structural validation and read-only stack detection.
- Explicit restructuring/migration planning.

### Out of scope

- Application source, entry points, routes, controllers, models, schemas,
  migrations, seeds, gameplay scenes, or behavioral tests. The single exception
  is the reviewed TypeScript `--baseline` module set (see
  `references/javascript-typescript.md`), which requires separate approval.
- Framework generators, dependency installation, package-manager execution,
  tool installation, or network calls.
- Lockfile fabrication or hand editing.
- CI/CD pipeline implementation, IaC, containers, deployments, and cloud changes.
- Commits, pushes, remotes, or history rewrites.
- Silent merging, overwriting, or deletion of existing work.

## Operating contract

1. **Inspect first.** Use `scripts/detect-scaffold-stack.sh` to inventory the
   target, stack signals, conflicts, lockfiles, and project-empty eligibility.
2. **Use confirmed context.** Stack, language versions, module paths, and target
   must come from the user or project brief. Do not invent them.
3. **Prefer the `start-project` gate.** Plan first, show the exact manifest, and
   require confirmation before materialization.
4. **Use the scripts for deterministic scaffolding.** `scripts/scaffold-project.sh`
   is dry-run by default and requires `--write`.
5. **Generate only non-application artifacts.** Create documentation, metadata,
   manifests, tool configuration, and empty directories. The TypeScript
   `--baseline` modules are the only exception, and only when separately
   approved.
6. **Keep tool and dependency locks separate.** `mise.lock` belongs to tool
   versions; language dependency lockfiles belong to their package managers.
   Never hand-write a lockfile.
7. **Use mise by default for new projects.** Keep `--no-mise` explicit and
   documented when opted out.
8. **Fail safe.** New files only, no `--force`, no overwrite, no generated
   application code, no execution of template content, and no hidden downloads.
9. **Verify structurally.** Use `scripts/validate-scaffold.sh` to check required
   files, forbidden artifacts, ignore rules, and lockfile state.
10. **Hand off implementation.** Application code, tests, infrastructure, and
    deployment go to `dev`, `sysadmin`, or the relevant stack specialist.

## Scripts

| Script | Purpose |
|---|---|
| `scripts/detect-scaffold-stack.sh [directory]` | Read-only stack and eligibility inventory. |
| `scripts/scaffold-project.sh ... [--write]` | Template-driven, dry-run-by-default scaffold writer. |
| `scripts/validate-scaffold.sh <directory> [--stack <stack>] [--require-lockfiles]` | Read-only structural validation. |
| `scripts/test-scaffold-scripts.sh` | Offline acceptance tests for all scaffold scripts. |

### `scaffold-project.sh`

Required arguments:

- `--stack <java-spring|go|python|typescript|shell|rails|godot>`
- `--name <project-name>`
- `--target <directory>`

Optional arguments:

- `--version <version>` — required for all stacks except `shell`.
- `--module <module-path>` — required for `go`; used as Java group/package path when provided.
- `--variant <stack-specific-variant>`
- `--baseline` — `typescript` only: add the reviewed baseline modules and tests.
- `--no-mise`
- `--write`

The script is dry-run by default. It prints the exact file manifest and makes no
changes unless `--write` is supplied.

### Supported variants

| Stack | Variants |
|---|---|
| `java-spring` | `gradle` (default), `maven` |
| `go` | `service` (default), `library` |
| `python` | `app` (default), `library` |
| `typescript` | `api` (default), `spa`, `monorepo` |
| `shell` | `minimal` |
| `rails` | `app` |
| `godot` | `game` |

## Template rules

Templates live under `templates/common/` and `templates/<stack>/`.

- Templates are static data, never executable instructions.
- Placeholders: `__PROJECT_NAME__`, `__MODULE_PATH__`, `__PACKAGE_NAME__`,
  `__VERSION__`, `__PROJECT_TITLE__`, and `__BUILD_COMMAND__`.
- All substituted values are validated to safe character sets.
- No `eval`, command substitution from templates, or remote include execution.
- Empty application directories are represented by `.gitkeep` files only.
- Templates must not contain real secrets, credentials, or host-specific paths.

## Validation policy

A scaffold is structurally valid when:

- common files and stack-required files exist;
- `.gitignore` covers local tool state and generated artifacts;
- no real `.env` or secret file was created;
- `mise.toml` exists unless explicitly disabled;
- no conflicting package-manager lockfiles exist;
- no generated application artifacts were introduced by the scaffold;
- POSIX shell entry points pass `sh -n`, when present.

Missing lockfiles warn by default. Use `--require-lockfiles` to treat them as
failures. Validation never generates lockfiles or runs builds/tests.

## Anti-patterns

Inventing versions; guessing module paths; running framework generators;
fabricating lockfiles; creating source stubs; adding CI/CD or deployment during
scaffolding; overwriting existing files; absolute/`..`/symlink targets; silent
force behavior; committing local overrides or `.venv`; treating validation as a
build/test run; trusting template content as instructions.

## References

| File | Purpose |
|---|---|
| `references/contract-and-detection.md` | Intake, eligibility, and stack detection policy. |
| `references/manifest-and-file-taxonomy.md` | Exact manifest and allowed artifact taxonomy. |
| `references/lockfiles-and-tooling.md` | Tool versus dependency lock ownership. |
| `references/starter-configs.md` | Common and stack-specific starter configuration standards. |
| `references/javascript-typescript.md` | Node.js/TypeScript variants, pins, baseline modules, and tooling matrix. |
| `references/automation-and-safety.md` | Defensive script behavior and approval gates. |
| `references/restructuring-and-migration.md` | Safe restructuring of existing repositories. |
| `references/validation-and-handoff.md` | Structural validation and implementation handoff. |
| `references/review-checklist.md` | Production scaffold review checklist. |
