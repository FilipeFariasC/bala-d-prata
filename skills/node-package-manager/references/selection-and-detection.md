# Selection and detection

## Evidence precedence

Use the first applicable source:

1. `packageManager` in `package.json` — authoritative for manager and version.
2. A committed lockfile:
   - `pnpm-lock.yaml` → pnpm
   - `yarn.lock` → Yarn
   - `package-lock.json` → npm
3. Manager-specific configuration:
   - `pnpm-workspace.yaml`, `.pnpmfile.cjs` → pnpm
   - `.yarnrc.yml`, `.yarnrc`, `.yarn/releases/` → Yarn
   - `.npmrc` → ambiguous; inspect lockfile before deciding
4. CI commands and documented developer workflow.
5. For a genuinely new workspace, apply the selection policy below.

More than one lockfile is a blocking inconsistency. Do not guess which manager
owns the workspace. Ask for a decision and preserve all existing files.

## New-project policy

| Context | Recommendation | Rationale |
|---|---|---|
| Single app, library, or small tool, one package.json | **pnpm** | Efficient installs, strict dependency isolation, simple workspace story. |
| Multiple packages, independent ownership/versioning, advanced workspace policy | **Yarn Berry** | Workspaces, constraints, flexible linker, mature monorepo workflows. |
| Existing npm workspace or mandated npm integration | **npm** | Only when already used or explicitly requested. |
| Existing Yarn Classic workspace | **Yarn Classic** | Preserve the installed workflow; plan Berry migration separately. |

"Small" and "large" are defaults, not proof. Consider package count, dependency
graph size, release boundaries, team familiarity, CI platform, and deployment
constraints. State the tradeoff when overriding the default.

## npm restriction

npm is never the default for a new project in this skill. Use it only when:

- `package-lock.json` is the committed lockfile;
- `packageManager` names npm;
- the repo's documented workflow uses `npm ci`;
- or the user explicitly requests npm for a migration/new project.

Do not silently convert pnpm/Yarn metadata into npm metadata.

## Detection checklist

Read only:

- `package.json`: `packageManager`, `engines`, `workspaces`, `scripts`, dependency
  declarations, `resolutions`, `overrides`, and manager-specific config blocks.
- Lockfiles: presence, size, and whether they are committed/clean.
- Config: `.npmrc`, `.yarnrc`, `.yarnrc.yml`, `.pnpmfile.cjs`,
  `pnpm-workspace.yaml`, `.yarn/releases/`.
- Node version declarations: `.nvmrc`, `.node-version`, `engines.node`, CI images.
- CI: install commands, cache paths/keys, immutable flags.
- Installed artifacts: `node_modules` layout and `node_modules/.modules.yaml`
  when present; do not treat generated artifacts as authoritative.

Use `scripts/detect-node-package-manager.sh` for a quick offline inventory. It
does not modify files or install packages.

## Output contract

When reporting detection:

- Manager and version, with the evidence that established them.
- Lockfile and config files.
- Workspace mode: single package, workspaces, or unclear.
- Node/Corepack version constraints.
- Conflicts and blocking ambiguity.
- Recommended action, explicitly labeled as recommendation or fact.
