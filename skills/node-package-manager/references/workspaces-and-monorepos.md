# Workspaces and monorepos

## Boundaries

A workspace is a unit of ownership and release, not merely a directory. Define
it by:

- one clear responsibility;
- explicit public entry points and exports;
- explicit internal dependencies;
- independent tests/builds where practical;
- documented release ownership.

Do not flatten all code into the root package or create packages that only exist
to hold shared types without an owner.

## Dependency direction

- Internal dependencies point from higher-level apps/services to lower-level
  libraries.
- No cycles; move shared code down rather than adding cross-imports.
- Use manager-supported workspace protocols where available:
  - pnpm: `workspace:*` family.
  - Yarn: supported workspace/range forms for the installed version.
  - npm: local workspace versions compatible with its resolver.
- Do not import from `../other-package/src/**`; consume the package's declared
  entry point.

## Shared tooling

Place shared build, lint, test, and TypeScript configuration in a dedicated
package with an explicit API.

- Consume shared config as a dependency, not by relative path traversal.
- Keep tool versions consistent with catalogs/constraints/overrides where
  supported.
- Avoid magic root-only configuration that packages silently inherit.

## Task orchestration

- Root scripts orchestrate; package scripts own package behavior.
- Use filtered or per-workspace commands for local iteration.
- Use full checks before merge; targeted checks do not prove repository health.
- Encode dependency order in task configuration or explicit scripts, not in
  developer memory.
- Parallelize only when tasks do not share mutable outputs or ports.

## CI selection

For a change affecting known packages:

1. map changed paths to owning workspaces;
2. run that package's checks plus dependents where required;
3. run the full repository check before integration/merge.

Do not let a filter accidentally reduce validation to an unrelated package.

## Cache and artifacts

- Cache dependency downloads using lockfile-based keys.
- Cache build outputs only when inputs and tool versions are encoded in the key.
- Keep generated directories out of source control unless explicitly required.
- Ensure clean-install verification catches undeclared dependencies.

## Review checklist

- [ ] Workspace declarations match actual ownership.
- [ ] Internal dependencies explicit and acyclic.
- [ ] No cross-package source-path imports.
- [ ] Shared tooling has an owner and API.
- [ ] Filters and recursive commands verified.
- [ ] Full checks still run before merge.
