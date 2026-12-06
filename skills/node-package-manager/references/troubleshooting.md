# Troubleshooting

Read-only diagnosis first. Record commands, outputs, manager version, Node
version, and environment. Do not delete lockfiles or `node_modules` as a first
response.

## Detection and mixed managers

- Compare `packageManager`, lockfiles, config files, and CI commands.
- Multiple lockfiles are a blocking inconsistency; ask which manager owns the
  workspace.
- Verify the executable version: `pnpm --version`, `yarn --version`,
  `npm --version`, and Corepack state where applicable.

## Lockfile drift

- Use the manager's check/install dry-run or immutable install to identify the
  difference.
- Review manifest and lockfile diffs together.
- Regenerate with the workspace manager only.
- Do not commit an unrelated manager's lockfile.

## Resolution conflicts

- Use manager evidence:
  - pnpm: `pnpm why <package>`, recursive list/filter commands.
  - Yarn: `yarn why <package>`, constraints explanations where available.
  - npm: `npm ls <package>`, `npm explain <package>`.
- Identify which manifest declares the conflicting range.
- Prefer correct ranges, peer declarations, or targeted overrides/resolutions.
- Do not force broad versions without testing API compatibility.

## Peer dependencies

- Determine whether the package is a library or application.
- Libraries declare peers and supported ranges; applications provide concrete
  dependencies.
- Read the package's compatibility matrix rather than suppressing warnings.
- Verify the resolved tree with manager-specific inspection.

## Hoisting and missing modules

- A missing import that works after hoisting changes is usually an undeclared
  dependency.
- Declare the dependency in the importing package.
- Avoid broad hoisting config changes unless a documented tool requires them.
- Verify with a clean install.

## Cache and offline failures

- Distinguish corrupted cache from missing declarations.
- Compare cold and warm installs.
- Verify registry configuration and credentials without printing secrets.
- Check whether install scripts attempt network access.
- Rebuild CI caches with correct lockfile/tool-version keys.

## Native modules and platform errors

- Record OS, architecture, Node version, compiler/runtime, and package version.
- Check prebuilt binary availability and lockfile optional platform entries.
- Avoid mutable download URLs in install hooks.
- Test on the same CI image rather than only the local host.

## CI versus host divergence

- Wrapper/manager version must match.
- Node version and environment variables must be explicit.
- Install command must use immutable mode.
- Caches must not hide missing repository declarations.
- Reproduce with the same command locally before changing configuration.

## Failure evidence checklist

- [ ] Symptom, scope, and start time recorded.
- [ ] Recent manifest/lockfile/config/CI changes identified.
- [ ] Read-only evidence captured and redacted.
- [ ] Hypothesis verified one assumption at a time.
- [ ] Root cause fixed without weakening checks.
- [ ] Regression verification and rollback documented.
