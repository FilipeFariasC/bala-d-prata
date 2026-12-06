# CI and reproducibility

## CI-parity contract

CI must use the same tool versions, environment, and tasks as local development.

- Run `mise install --locked`.
- Run `mise run ci` (or the project's existing canonical task).
- Do not require shell activation in CI.
- Keep CI pipeline configuration separate from the task graph; the pipeline calls
  tasks, it does not reimplement them.
- Do not use CI config as a deployment script.

## Lockfile in CI

Commit `mise.toml` and `mise.lock`. Add `.mise/locks/` when generated for
dependency graphs.

CI install:

```sh
mise install --locked
```

With a lockfile, mise skips version lookups and uses pinned artifacts/checksums.
Use `mise lock --check` as a pre-install check so drift is caught before install.

## mise itself

Pin the mise version used in CI when reproducibility matters. For wrappers or
generated install scripts, commit the wrapper or record the exact version. Do
not use an unpinned curl-based installer as an implicit dependency.

## GitHub Actions

Use the official mise action pattern:

```yaml
steps:
  - uses: actions/checkout@v7
  - uses: jdx/mise-action@v5
  - run: mise run ci
```

When `mise.lock` is present, the action installs with `--locked` automatically.
Pin the action input as the repository policy requires. Review generated
workflows before committing them.

For high-reliability jobs, prefer locking mise itself and using explicit pinned
actions. Do not use floating action references in a supply-chain-sensitive
pipeline unless the organization explicitly accepts that risk.

## GitLab CI

Use a pinned official image or a committed localized wrapper. Keep mise's cache
and state directories inside the project for runner caches:

```yaml
variables:
  MISE_DATA_DIR: "$CI_PROJECT_DIR/.mise"
  MISE_CACHE_DIR: "$CI_PROJECT_DIR/.mise/cache"
script:
  - mise install --locked
  - mise run ci
```

Review and pin the image version.

## Cache design

Prefer caching downloads, not installed trees, where checksum verification is
important. A restored installed-tools cache is a trusted build input because
mise does not verify installed files against the lockfile.

Cache key should include:

- runner OS/architecture;
- mise version and/or wrapper version;
- `mise.toml`;
- `mise.lock`;
- relevant environment variant.

Do not restore caches as if they prove integrity. Periodically verify a
cold-cache install.

## Untrusted branches

For jobs that resolve metadata from branches not written by the maintainer, use
safe mode:

```sh
MISE_SAFE=1 mise lock --bump --dry-run --json
```

Safe mode prevents untrusted project config from executing code or injecting
environment variables. It is not a sandbox for destructive commands.

## CI sequence

Recommended order:

1. Checkout.
2. Select/pin mise and project config.
3. `mise lock --check` when the lockfile is required.
4. `mise install --locked`.
5. `mise run ci`.
6. Build/deploy steps are separate, explicitly authorized tasks.

## Offline and local parity

Keep default test suites local/offline. Use fixtures/fakes for external
dependencies. Document any task requiring network or credentials as an explicit
exception. Reproduce CI failures locally with the same mise version and task.

## Checklist

- [ ] CI installs from `mise.lock`.
- [ ] CI uses `mise run ci` or the project's canonical task.
- [ ] No shell activation requirement.
- [ ] mise version pinned or wrapper committed.
- [ ] Cache keys complete.
- [ ] Cold-cache install verified.
- [ ] Untrusted metadata jobs use safe mode.
