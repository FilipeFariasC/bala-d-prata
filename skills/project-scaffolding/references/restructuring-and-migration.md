# Restructuring and migration

## Restructuring is not default scaffolding

Creating a new scaffold and restructuring an existing repository are different
operations. Do not silently move, rename, delete, or regenerate existing files
during a scaffold request.

A restructuring request requires:

- explicit intent;
- current layout inventory;
- target layout;
- ownership map;
- per-file migration plan;
- compatibility window;
- verification plan;
- rollback path.

## New scaffold versus adoption

For a new project, apply the selected stack template.

For an existing project:

1. Detect current stack and tooling.
2. Preserve authoritative files and conventions.
3. Add only missing non-conflicting starter files when explicitly requested.
4. Record conflicting files as blockers.
5. Never overwrite user work.
6. Do not migrate package managers implicitly.

## Migration boundaries

The scaffold skill may plan:

- adding missing documentation;
- adding ignore/config files with distinct names;
- proposing a target layout;
- detecting duplicate/missing lockfiles.

It must not perform:

- source moves;
- package-manager conversion;
- lockfile rewriting;
- framework upgrades;
- CI/CD replacement;
- deletion of legacy files;
- VCS history changes.

Those belong to explicit implementation tasks.

## File moves

When a later implementation task performs moves:

- prefer VCS-aware moves where available;
- preserve history;
- update imports/references deliberately;
- verify after each bounded move;
- keep compatibility shims only with an owner/expiry;
- avoid broad reformatting during moves.

## Rollback

Document rollback before restructuring:

- restore from the recorded base revision;
- restore only files changed by the migration;
- preserve pre-existing user work;
- reinstall dependencies using the original workflow if needed;
- verify build/test/CI parity.

Roll back when:

- migration breaks imports/builds;
- lockfile/toolchain changes cannot be reproduced;
- security posture worsens;
- generated artifacts or user files are affected unexpectedly.

## Checklist

- [ ] Existing layout inventoried.
- [ ] Ownership and target layout explicit.
- [ ] No silent moves/deletes.
- [ ] No implicit manager migration.
- [ ] Compatibility window defined.
- [ ] Verification and rollback documented.
