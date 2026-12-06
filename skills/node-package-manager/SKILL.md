---
name: node-package-manager
description: "Senior Node.js package-manager guidance for pnpm, Yarn, and npm in production workspaces. Detects the existing manager from packageManager, lockfiles, and config; keeps npm only when the workspace already uses it; recommends pnpm for small projects and Yarn for larger monorepos; covers reproducible installs, dependency governance, workspaces, security, CI, scripts, migration, and troubleshooting. Use when creating, refactoring, reviewing, or troubleshooting package.json, lockfiles, workspace config, dependency resolution, or CI installs."
---

# Node Package Manager

Senior guidance for production-grade pnpm, Yarn, and npm usage. This skill owns
package-manager mechanics and dependency workflow; load `web-frontend`,
`web-backend`, `testing`, `ci-cd-security`, `devsecops`, or `versioning` when the
task crosses into those concerns. Complements repository rules; does not replace
them.

## Selection policy

1. **Existing workspace wins.** Honor `packageManager`, committed lockfiles, and
   existing configuration. Never switch managers implicitly.
2. **npm only when already used.** Do not introduce npm for new work. A
   `package-lock.json` or explicit npm workflow means npm is the workspace's
   manager until an explicit migration is requested.
3. **Small new projects use pnpm.** Single package or small app/library with no
   advanced monorepo requirement: recommend pnpm.
4. **Larger new projects use Yarn.** Multiple independently owned packages,
   constraints, complex workspace policy, or a large dependency graph: recommend
   Yarn with Berry unless an existing Yarn Classic workspace dictates 1.x.
5. **Size is not the only signal.** Team conventions, platform support,
   deployment model, and existing tooling can override the default; state the
   tradeoff explicitly.

Details: `references/selection-and-detection.md`.

## Operating contract

1. **Detect before advising.** Read `packageManager`, lockfiles, workspace
   declarations, registry/config files, Node/Corepack declarations, and CI.
   `scripts/detect-node-package-manager.sh` can inventory signals read-only.
2. **Respect one authoritative lockfile.** Commit exactly one lockfile per
   workspace; do not delete or regenerate it merely to resolve a conflict.
3. **Pin the manager.** Use `packageManager` and, where available, Corepack so
   local and CI installs use the same version.
4. **Use immutable CI installs.** pnpm `--frozen-lockfile`, Yarn Berry
   `--immutable`, Yarn Classic `--frozen-lockfile`, npm `npm ci`.
5. **Prefer explicit dependencies.** Declare what the package imports; avoid
   relying on hoisting, transitive packages, or ambient global installs.
6. **Treat dependency changes as supply-chain changes.** Review versions,
   integrity metadata, scripts, registries, patches, overrides, and resolutions.
7. **Keep workspaces modular.** Make internal dependency direction explicit; do
   not reach into sibling packages by relative path.
8. **Control lifecycle scripts.** Audit `preinstall`/`install`/`postinstall`/
   `prepare` behavior; avoid hidden network access and unexpected CI execution.
9. **Optimize with evidence.** Measure install time, cache hits, disk usage, and
   CI time before changing linker, cache, or hoisting settings.
10. **Verify and report.** Run the workspace's own commands, report actual
    results, document residual risks, and never weaken checks to make installs pass.

## Workflow

1. **Inventory.** Manager, versions, lockfiles, configs, workspaces, Node target,
   registries, scripts, and CI commands.
2. **Classify.** New setup, review, dependency update, conflict, monorepo change,
   CI failure, security incident, or explicit migration.
3. **Gate.** Apply the selection policy; stop on mixed lockfiles or contradictory
   `packageManager` metadata and ask for a decision.
4. **Design/check.** Dependency boundaries, scopes, protocols, overrides,
   lifecycle scripts, reproducibility, and cache strategy.
5. **Validate.** Lockfile-aware install, targeted checks/tests/builds, dependency
   insight, and CI reproduction with the same commands.
6. **Document.** Decisions, compatibility constraints, evidence, risks, rollback,
   and untested areas.

## Version model

- **pnpm:** prefer current supported 9.x/10.x lines; verify catalog, workspace,
  and lifecycle-script behavior against the installed version.
- **Yarn:** distinguish Classic 1.x (`yarn.lock`, workspaces in `package.json`,
  `--frozen-lockfile`) from Berry 2+/4+ (`.yarnrc.yml`, Plug'n'Play or
  `nodeLinker`, constraints, `--immutable`).
- **npm:** support only workspaces already using `package-lock.json`; verify
  Node/npm compatibility and workspaces/overrides behavior.
- **Corepack:** use when available to enforce `packageManager`; do not assume it
  is enabled in every environment.

## Core sections

- **Selection and detection:** precedence, mixed-lockfile handling, new-project
  defaults. Details: `references/selection-and-detection.md`.
- **pnpm:** workspace definitions, catalogs, filters, linker behavior, patches,
  and deployment. Details: `references/pnpm.md`.
- **Yarn:** Classic versus Berry, PnP, `nodeLinker`, workspaces, constraints,
  resolutions, and immutable installs. Details: `references/yarn.md`.
- **npm:** existing npm workspaces, `package-lock.json`, `npm ci`, overrides,
  and lifecycle behavior. Details: `references/npm.md`.
- **Workspaces and monorepos:** package boundaries, internal dependency
  protocols, shared tooling, filtering, and task orchestration. Details:
  `references/workspaces-and-monorepos.md`.
- **Dependencies and lockfiles:** ranges, peer dependencies, platforms, patches,
  overrides, resolutions, deduplication, and lockfile review. Details:
  `references/dependencies-and-lockfiles.md`.
- **Security and supply chain:** registries, credentials, provenance, audit,
  lifecycle scripts, and untrusted packages. Details:
  `references/security-and-supply-chain.md`.
- **CI and reproducible installs:** immutable modes, lockfile cache keys, Node
  and manager pinning, offline verification, and concurrency. Details:
  `references/ci-and-reproducible-installs.md`.
- **Scripts and lifecycle:** task definitions, pre/post scripts, native builds,
  generated files, and release workflows. Details: `references/scripts-and-lifecycle.md`.
- **Migration and compatibility:** manager changes, lockfile conversion,
  Node/Corepack upgrades, Yarn Classic to Berry, and rollback. Details:
  `references/migration-and-compatibility.md`.
- **Troubleshooting:** read-only diagnosis of resolution, lockfile, cache, auth,
  peer dependency, linker, and CI divergence failures. Details:
  `references/troubleshooting.md`.
- **Review checklist:** production review items. Details:
  `references/review-checklist.md`.

## Anti-patterns

Switching managers without an explicit migration; adding npm to a new project;
committing multiple lockfiles; deleting a lockfile to fix resolution; running
plain `install` in CI; dynamic versions and unpinned lifecycle tools; hoisting
assumptions; hidden `postinstall` network calls; credentials in `.npmrc` or
`.yarnrc.yml`; unpinned managers; broad `overrides`/`resolutions`; global tool
installation; mixing manager-specific workspace protocols; skipping tests or
audit failures to make installs pass.

## References

| File | Purpose |
|---|---|
| `references/selection-and-detection.md` | Manager selection policy and evidence precedence. |
| `references/pnpm.md` | pnpm workspace, catalog, filter, linker, and patch practices. |
| `references/yarn.md` | Yarn Classic and Berry modes, PnP, constraints, and resolutions. |
| `references/npm.md` | Existing-npm-workspace contracts and safe commands. |
| `references/workspaces-and-monorepos.md` | Workspace boundaries and internal dependencies. |
| `references/dependencies-and-lockfiles.md` | Dependency declarations, peer deps, locks, and overrides. |
| `references/security-and-supply-chain.md` | Registries, credentials, scripts, audit, and provenance. |
| `references/ci-and-reproducible-installs.md` | Deterministic installs, cache keys, and CI parity. |
| `references/scripts-and-lifecycle.md` | Scripts, native builds, and generated files. |
| `references/migration-and-compatibility.md` | Explicit manager/version migrations and rollback. |
| `references/troubleshooting.md` | Read-only failure diagnosis. |
| `references/review-checklist.md` | Production review checklist. |
