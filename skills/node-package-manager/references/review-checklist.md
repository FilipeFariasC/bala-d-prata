# Node package-manager review checklist

Use during implementation and PR review. Apply relevant items only.

## Selection and detection

- [ ] Existing manager detected from `packageManager`, lockfile, and config.
- [ ] npm appears only in an existing npm workspace or by explicit request.
- [ ] New small project uses pnpm by default.
- [ ] New larger/multi-package project uses Yarn by default.
- [ ] Mixed lockfiles are resolved explicitly, not guessed.
- [ ] Manager version pinned and reproducible.

## Manifests and lockfiles

- [ ] Exactly one committed lockfile.
- [ ] Manifest and lockfile changed together.
- [ ] Direct dependencies declared in the owning package.
- [ ] No `latest`, unbounded `*`, or unpinned git dependencies.
- [ ] Overrides/resolutions/patches narrow, justified, and owned.
- [ ] Lockfile diff reviewed for integrity, URLs, and new transitive packages.

## Workspaces

- [ ] Workspace globs and ownership explicit.
- [ ] Internal dependency direction clear and acyclic.
- [ ] No sibling source-path imports.
- [ ] Filters/recursive commands target intended packages.
- [ ] Shared tooling has an owner and public API.
- [ ] Full checks still run before merge.

## Security

- [ ] HTTPS and appropriately scoped registries.
- [ ] No credentials or secrets in committed config/scripts/lockfiles.
- [ ] Lifecycle scripts audited, including transitive packages.
- [ ] Audit/SCA findings addressed or accepted with owner/expiry.
- [ ] Trusted sources and pinned versions for build-critical tools.

## CI and reproducibility

- [ ] Correct immutable install command.
- [ ] Node and manager versions pinned.
- [ ] Cache key includes lockfile and tool versions.
- [ ] Cold-cache install verified.
- [ ] Local and CI commands match.
- [ ] Full verification run and evidence reported.

## Scripts and operations

- [ ] Scripts named by intent and owned by the correct package.
- [ ] Generated files deterministic and documented.
- [ ] Native toolchain/platform requirements explicit.
- [ ] No hidden network access or secrets in install hooks.
- [ ] Rollback path documented for dependency/manager changes.
