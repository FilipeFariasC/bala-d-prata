# Migration and compatibility

## General rules

A package-manager migration is an explicit, reviewed change. Never perform one
as a side effect of dependency work or scaffolding.

- Record source manager/version, target manager/version, and reason.
- Freeze feature work during migration where practical.
- Preserve existing artifacts until verification succeeds.
- Commit manifest, lockfile, config, CI, and documentation changes together.
- Verify clean install, checks, build, and deployment smoke test.
- Document rollback: restore previous manifest/lockfile/config/CI files and
  reinstall from the known-good lockfile.

## pnpm to Yarn / Yarn to pnpm

- Recreate the dependency graph through the target manager; do not hand-convert
  lockfiles.
- Translate workspace configuration:
  - `pnpm-workspace.yaml` ↔ root `package.json` workspaces.
  - workspace protocols ↔ supported internal version forms.
  - catalogs ↔ constraints or equivalent shared version policy.
- Translate overrides/resolutions with the same scope and rationale.
- Re-audit lifecycle scripts and hoisting assumptions.
- Remove only old manager files after the new install is green and reviewed.

## npm to pnpm or Yarn

- Treat `package-lock.json` as the source of resolved versions during planning.
- Recreate `package.json` dependencies with the target manager's commands.
- Verify peer dependency behavior; npm hoisting can mask undeclared imports.
- Replace `npm ci` with the target immutable install in CI.
- Remove `package-lock.json` only when migration is accepted; never leave mixed
  lockfiles.

## Yarn Classic to Berry

- Upgrade one major step at a time where practical.
- Add `.yarnrc.yml`, pin Berry in `packageManager`, and choose linker explicitly.
- Convert `.yarnrc` settings and scripts deliberately.
- Test PnP compatibility before choosing it; `nodeLinker: node-modules` is a
  compatibility path, not a failure.
- Replace `--frozen-lockfile` with `--immutable`.
- Update editor, IDE, bundler, test, and deployment tooling.

## Node/Corepack upgrades

- Verify Node target and manager compatibility before upgrading either.
- Update `engines`, `.nvmrc`/`.node-version`, CI images, and docs together.
- Check native modules, lifecycle scripts, and lockfile format changes.
- Rebuild caches with new keys.
- Run full checks on clean environments.

## Rollback criteria

Roll back when:

- clean installs are not reproducible;
- critical scripts/builds fail due to linker or resolution differences;
- security review finds unresolved supply-chain regressions;
- CI cannot be restored with a pinned manager;
- deployment behavior diverges from the previous known-good state.

## Review checklist

- [ ] Migration reason and owner recorded.
- [ ] Source/target versions pinned.
- [ ] One lockfile after migration.
- [ ] Workspace/config/translation complete.
- [ ] CI immutable commands updated.
- [ ] Clean install, checks, build, and smoke test passed.
- [ ] Rollback path documented and reversible.
