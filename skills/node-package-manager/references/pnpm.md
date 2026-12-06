# pnpm

## When to use

Default for small new projects: one application, library, CLI, or tool with a
single `package.json`. Also valid for larger workspaces when already adopted or
when its strict dependency isolation is desired.

## Core practices

- Commit `pnpm-lock.yaml`.
- Pin the version with `packageManager`, for example `pnpm@10.x.x`, and use
  Corepack where available.
- Use `pnpm install --frozen-lockfile` in CI.
- Use `pnpm add`, `pnpm remove`, and `pnpm update` so manifests and lockfile stay
  synchronized; do not hand-edit only one side.
- Use `pnpm exec` for local binaries and `pnpm dlx` only for deliberate one-off
  commands; never hide project-critical tools behind `dlx`.
- Run scripts with `pnpm <script>` or `pnpm run <script>` consistently.

## Workspaces

Define `pnpm-workspace.yaml` explicitly. Keep workspace globs deliberate rather
than `**` over generated directories.

Use the workspace protocol for internal dependencies where supported:

```json
{
  "dependencies": {
    "@example/core": "workspace:*"
  }
}
```

- Use `pnpm --filter <pkg> ...` for scoped work.
- Use `-r` / recursive commands deliberately; validate the affected package set.
- Keep shared tooling in a dedicated workspace package, not in the root's
  ambient dependency list that every package implicitly borrows.

## Catalogs and dependency policy

Catalogs centralize versions across workspaces where the installed pnpm version
supports them. Use catalogs for coordinates and versions; use package manifests
to declare which workspace actually depends on each package.

- Prefer exact versions for applications; use ranges deliberately for libraries.
- Avoid `latest`, `*`, and unpinned git dependencies.
- Review lockfile diffs for integrity and peer-resolution changes.
- Use overrides/patches only with a documented reason and owner.

## Linker and hoisting

pnpm's isolated store avoids accidental dependency on transitive packages. Do
not add hoisting configuration merely to silence an import error; declare the
missing dependency instead.

If native modules, Electron, or tooling require hoisting:

- change the narrowest setting that solves the measured problem;
- document why;
- verify clean install from scratch, not only an existing `node_modules`;
- test CI and local parity.

## Scripts and lifecycle

- Audit lifecycle scripts before approving builds in newer pnpm versions.
- Keep `prepare`/`postinstall` deterministic and offline where possible.
- Do not fetch binaries from arbitrary URLs during install.
- Generate committed artifacts in explicit build tasks, not hidden install hooks.

## Deployment

- Copy or install with the committed lockfile and frozen mode.
- Avoid production installs that depend on the developer store state.
- Prune dev dependencies only through the manager's supported command.
- Verify the deployed Node version matches the declared baseline.

## Review checklist

- [ ] One committed `pnpm-lock.yaml`.
- [ ] `packageManager` pinned and CI uses frozen installs.
- [ ] Internal dependencies use workspace protocol where applicable.
- [ ] No import relies on hoisting.
- [ ] Filters target the intended package set.
- [ ] Overrides/patches have reason and owner.
- [ ] Lifecycle scripts reviewed and deterministic.
