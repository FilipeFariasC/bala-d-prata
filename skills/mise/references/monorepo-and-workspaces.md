# Monorepo and workspaces

## Explicit roots

In a monorepo, declare the root and project config roots explicitly:

```toml
monorepo_root = true

[monorepo]
config_roots = ["packages/api", "packages/web"]
lockfile = true
```

Rules:

- Avoid recursive filesystem discovery.
- Every `config_roots` path must own a `mise.toml` or task directory.
- Do not use absolute paths, `**`, or `..` in roots.
- Use single-level globs only when intentional and documented.

## Project config

Each project can have its own `mise.toml`. Configuration merges from ancestors
toward the project:

- root tools/env are inherited;
- nearest project config overrides matching entries;
- task-local tools/env override inherited values.

Keep shared platform tool versions at the root and project-specific versions in
the project.

## Path-based tasks

Use `//` path tasks across the repository:

```sh
mise run //packages/api:test
```

Inside a project, use `:task` for project-relative naming. Do not rely on bare
task names for cross-project clarity.

## Dependency graph

Use path-based tasks in `depends`:

```toml
[tasks.build]
depends = ["//libs/shared:build", ":lint"]
run = "make build"
```

Rules:

- Do not duplicate an existing package-manager/workspace/build-system graph in
  mise; wrap the authoritative command/task instead.
- Keep cross-project dependencies intentional.
- Avoid broad wildcard task dependencies unless the desired scope is explicit.
- Prefer project-local setup/teardown for services/data instead of shared global
  state.

## Root lockfiles

For reproducible toolchains, prefer root lockfiles when supported:

```toml
[monorepo]
lockfile = true
```

Facts:

- tools from subprojects resolve into root lockfiles;
- root entries win conflicts;
- per-project lockfiles are deprecated in this layout;
- environment/local variants follow the same root pattern.

If supporting older mise versions is required, document the compatible layout
and pin `min_version` explicitly.

## Trust model

Trusting a monorepo root can trust subproject configs. Treat the entire
repository as the trust boundary. Rules:

- Review root and all subproject configs together.
- Avoid untrusted PR branches in jobs with secrets.
- Use `MISE_SAFE=1` for metadata resolution on untrusted branches.
- Do not trust subproject configs separately unless explicitly required.

## Install and CI

Use explicit monorepo-aware commands where appropriate:

```sh
mise install --monorepo
mise ls --monorepo
```

CI selection:

1. Determine affected projects.
2. Run targeted project tasks.
3. Run full repository checks before merge.

Do not let targeted CI silently skip full checks for architecture-wide changes.

## Project boundaries

A monorepo project should have:

- one clear responsibility;
- explicit public API/exports;
- explicit dependencies;
- independent tests/build where practical;
- no cross-project source-path imports.

Do not create packages that exist only to hide shared code without ownership.

## Checklist

- [ ] `monorepo_root = true` intentional.
- [ ] Explicit `config_roots` complete.
- [ ] Root lockfiles enabled where supported.
- [ ] Path-based tasks used for cross-project work.
- [ ] Dependency graph explicit and acyclic.
- [ ] Trust boundary reviewed.
- [ ] Targeted CI still accompanied by full checks before merge.
