# Migration and adoption

## Core rule

mise adoption is a migration decision, not a side effect. Never silently replace
existing working tooling.

Preserve existing project setup unless the user explicitly approves a migration.
This applies to:

- `.tool-versions`
- `.nvmrc`
- `.node-version`
- `.python-version`
- package-manager config
- existing CI tool setup
- existing task wrappers/scripts

## New project adoption

For a confirmed new project, mise is the default project tooling manager.

1. Confirm target stack and versions.
2. Write `mise.toml` with only applicable sections.
3. Define `setup`, `lint`, `test`, `build`, and `ci` tasks where meaningful.
4. Generate `mise.lock` with `mise lock` when requested/approved.
5. Commit `mise.toml`, `mise.lock`, and required `.mise/locks/`.
6. Ignore local variants and machine-local state.
7. Document the local run command (`mise run ci`) and locked install command.
8. Do not run `mise install` automatically.

## Adoption into existing project

1. Inventory current version files, tools, environments, scripts, and CI.
2. Map tools/commands into `mise.toml` without changing behavior.
3. Keep existing version files in place until migration is accepted.
4. Define tasks that call the existing build/test commands.
5. Generate/refresh `mise.lock`.
6. Update CI gradually: install tools from mise, then run mise tasks, then
   remove legacy wrappers.
7. Run full verification on clean environments.
8. Remove only superseded files after acceptance and review.

Never leave mixed active manager configs when the migration is complete; that
creates ambiguity.

## Migrating from `.tool-versions`

- Move entries into `[tools]` in `mise.toml`.
- Generate/refresh `mise.lock`.
- Do not hand-convert lock entries.
- Verify task execution and CI command behavior.
- Remove `.tool-versions` only after acceptance.

## Migrating idiomatic version files

Projects using `.nvmrc`, `.node-version`, or `.python-version` can either keep
the existing files with mise's idiomatic-version-file support or migrate to
`mise.toml`.

Rules:

- Do not enable idiomatic version-file support silently.
- Do not maintain two source-of-truth version files indefinitely.
- If migrating, update CI images/documentation in the same change.
- Verify tool resolution explicitly.

## Manager/tool coexistence

mise manages tools and environments; package managers manage application
dependencies. Keep responsibilities separate:

- `mise.lock` for tool versions.
- `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`, `uv.lock`, etc. for
  application dependencies.
- Do not use mise tasks as a replacement for package-manager lockfiles.
- Do not use mise to bypass peer/dependency resolution.

## Rollback

Document rollback before migration:

- Restore previous config/version files from the base revision.
- Remove only files created by the migration.
- Reinstall the old toolchain using its original workflow.
- Verify CI/development parity.
- Do not delete pre-existing files silently.

Roll back when:

- clean installs diverge from the old toolchain;
- CI tasks cannot reproduce the previous build/test behavior;
- security review finds unacceptable backend/plugin changes;
- deployment or container behavior changes unexpectedly;
- local developer workflows cannot be restored reliably.

## Rollout

1. Introduce mise config and tasks.
2. Verify local clean install and checks.
3. Add CI job using mise without removing legacy path.
4. Compare outputs/artifacts.
5. Switch primary workflow after acceptance.
6. Remove legacy setup in a separate reviewed change.

## Checklist

- [ ] Existing setup inventoried.
- [ ] No silent replacement.
- [ ] `mise.toml`/`mise.lock` reviewed.
- [ ] CI updated in explicit step.
- [ ] Full verification run evidence captured.
- [ ] Rollback path documented.
- [ ] Superseded files removed only after acceptance.
