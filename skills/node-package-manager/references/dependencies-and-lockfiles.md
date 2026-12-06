# Dependencies and lockfiles

## Declaration rules

- Declare every direct import in the owning package's manifest.
- Do not rely on hoisting or transitive dependencies.
- Use the narrowest correct scope: `dependencies`, `devDependencies`,
  `optionalDependencies`, or peer dependencies.
- Peer dependencies express compatibility for libraries; applications usually
  supply concrete implementations.
- Keep engine and platform constraints explicit when native addons or OS-specific
  packages are involved.

## Versions

- Applications: prefer exact versions or tightly controlled ranges.
- Libraries: use ranges deliberately and test the supported compatibility band.
- Avoid `latest`, unbounded `*`, changing git refs, and unpinned tags.
- Review major/minor/patch intent; do not bundle unrelated upgrades into one
  dependency change.
- Verify current package docs when behavior is version-gated.

## Lockfiles

- Exactly one committed lockfile per workspace.
- Regenerate with the workspace's manager, not manually.
- Commit manifest and lockfile changes together.
- Review lockfile diffs for:
  - new packages and transitive dependencies;
  - integrity hashes and resolved URLs;
  - changed peer resolution;
  - platform-specific optional packages;
  - manager-version format changes.
- Never delete a lockfile to resolve a conflict; diagnose and fix the cause.

## Overrides, resolutions, and patches

- Prefer correct dependency ranges and platform constraints first.
- Use pnpm overrides, Yarn resolutions/constraints, or npm overrides only with a
  documented reason, owner, and removal condition.
- Scope overrides as narrowly as possible.
- Patches must include source/version, rationale, tests, and update plan.
- Avoid broad forced versions that hide incompatible APIs.

## Deduplication

- Deduplicate by measuring actual duplication and compatibility, not by habit.
- Forcing one version of a package can break peer contracts; verify behavior.
- Manager output (`pnpm why`, `yarn why`, `npm ls`) is evidence.

## Dependency updates

1. Inspect current constraints and update policy.
2. Update a bounded set of dependencies.
3. Run install, tests, type checks, and build.
4. Review lockfile and license/security changes.
5. Document intentional API/migration changes.
6. Revert cleanly if verification fails; do not weaken checks.

## Review checklist

- [ ] Direct imports declared in the owning package.
- [ ] No dynamic/unpinned versions.
- [ ] Manifest and lockfile changed together.
- [ ] One committed lockfile.
- [ ] Overrides/patches justified and narrow.
- [ ] Dependency evidence captured with manager-specific commands.
