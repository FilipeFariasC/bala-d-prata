# CI and reproducible installs

## Deterministic install commands

| Manager | CI install | Notes |
|---|---|---|
| pnpm | `pnpm install --frozen-lockfile` | Fails when manifest/lockfile disagree. |
| Yarn Berry | `yarn install --immutable` | Fails when lockfile would change. |
| Yarn Classic | `yarn install --frozen-lockfile` | Classic 1.x only. |
| npm | `npm ci` | Requires a committed `package-lock.json`. |

Never use plain `npm install`, `yarn install`, or `pnpm install` as the default
CI install when determinism is required.

## Pin the runtime

- Node version from `.nvmrc`, `.node-version`, `engines.node`, or CI image.
- Manager version from `packageManager` and Corepack where available.
- Record any native toolchain/system dependencies explicitly.
- Keep local and CI package-manager commands aligned.

## Corepack

When available:

- commit `packageManager`;
- enable Corepack in CI setup if the environment does not already do so;
- verify the resolved manager version in the install log;
- do not assume Corepack behavior in every base image.

If Corepack is unavailable, install or select the pinned manager through the
platform's controlled mechanism; never use an unpinned global tool as an
implicit project dependency.

## Caches

- Key dependency caches by OS, Node version, manager version, and lockfile hash.
- Cache only package-manager download/store/cache directories.
- Do not cache application build outputs unless inputs and tools are in the key.
- Restore caches as optimization, not as a source of undeclared dependencies.
- Periodically verify a cold-cache install.

## Offline and local parity

- Use manager-supported offline/cache commands where available.
- Keep tests hermetic and local per `local-first`; no live third-party calls in
  the default suite.
- Document any task requiring network or credentials as an isolated exception.
- Reproduce CI failures locally with the same Node/manager versions and install
  command before changing configuration.

## CI sequence

1. Checkout.
2. Select Node and manager versions.
3. Immutable dependency install.
4. Format/lint/type check.
5. Unit tests.
6. Integration/contract tests where applicable.
7. Build.
8. Local deploy/smoke check where defined.

Fix failures caused by the change; report unrelated/pre-existing failures.
Never skip or weaken checks to obtain a green build.

## Review checklist

- [ ] Correct immutable install command for detected manager.
- [ ] Node and manager pinned.
- [ ] Lockfile committed and clean.
- [ ] Cache key includes lockfile and tool versions.
- [ ] Cold-cache install verified.
- [ ] Local and CI commands match.
