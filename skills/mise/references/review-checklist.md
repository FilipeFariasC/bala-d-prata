# Mise review checklist

Use during implementation and PR review. Apply relevant items only.

## Configuration

- [ ] Existing version files/tooling preserved unless migration explicitly approved.
- [ ] `mise.toml` contains project requirements, not local-only choices.
- [ ] File precedence understood before edits.
- [ ] Local variants and lockfiles ignored.
- [ ] No secrets/credentials in shared config or task definitions.
- [ ] `min_version`, when set, verified and justified.
- [ ] Includes/templates/hooks/tool options reviewed as code.

## Toolchain and lockfile

- [ ] Tool versions intentional and documented.
- [ ] Backends/plugins pinned and trusted.
- [ ] `mise.lock` committed with `mise.toml`.
- [ ] Relevant platforms locked.
- [ ] `mise install --locked` is the reproducible install command.
- [ ] `mise.lock` not hand-edited or fabricated.
- [ ] Application dependency lockfiles separate from `mise.lock`.

## Tasks

- [ ] Task names/intents clear.
- [ ] Dependencies acyclic and meaningful.
- [ ] `setup`, `lint`, `test`, `build`, `ci` defined or justified.
- [ ] Existing authoritative build/test commands used, not duplicated.
- [ ] `sources`/`outputs` complete for cacheable work.
- [ ] Task timeouts/failure behavior explicit.
- [ ] `ci` is local verification, not deployment.

## Security and sandboxing

- [ ] Project config reviewed before trust.
- [ ] No automatic trust.
- [ ] Untrusted automation uses safe mode.
- [ ] Download verification not disabled.
- [ ] Checksum/provenance diffs reviewed.
- [ ] Task network/write/env restrictions set narrowly.
- [ ] Platform limitations disclosed.
- [ ] Secret access task-scoped and redacted.

## Environments

- [ ] Shared config contains only non-secret values.
- [ ] `.env` real values ignored.
- [ ] `.env.example` placeholder-only if used.
- [ ] Required variables explicit.
- [ ] Local overrides documented/ignored.
- [ ] No broad secret/environment allowlists.

## Monorepos

- [ ] `monorepo_root = true` intentional.
- [ ] Explicit `config_roots`.
- [ ] No recursive discovery.
- [ ] Root lockfiles enabled where supported.
- [ ] Path-based tasks used for cross-project dependencies.
- [ ] Project boundaries explicit and acyclic.
- [ ] Full repository checks run before merge.

## CI and reproducibility

- [ ] CI installs from `mise.lock`.
- [ ] CI uses canonical mise tasks.
- [ ] No shell activation requirement.
- [ ] mise version/wrapper pinned.
- [ ] Cache keys complete and safe.
- [ ] Cold-cache install verified.
- [ ] CI failures reproduced locally.

## Operations and docs

- [ ] Run commands documented.
- [ ] Rollback path documented.
- [ ] Migration changes explicit and reviewable.
- [ ] No unrelated config rewrites.
- [ ] Evidence and untested risks reported.
