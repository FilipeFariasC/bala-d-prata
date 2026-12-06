# Scripts and lifecycle

## Script design

- Keep scripts short, named by intent, and co-located with the owning package.
- Root scripts orchestrate workspace work; package scripts implement behavior.
- Use manager invocation consistently: `pnpm <script>`, `yarn <script>`,
  `npm run <script>`.
- Avoid duplicating the same command across many packages; share tooling through
  a workspace package or manager catalog/constraint.
- Make scripts composable and idempotent where practical.

## Lifecycle hooks

| Hook | Common use | Risk |
|---|---|---|
| `preinstall` | environment checks | executes before dependency tree is trusted |
| `install` / `postinstall` | native builds, generated files | arbitrary code, network access, hidden CI side effects |
| `prepare` | local package setup/build | runs on install and publish paths depending on manager |
| `prepublishOnly` | release checks | must not mutate source unexpectedly |

Rules:

- Audit hooks introduced by dependencies, not only root scripts.
- Prefer explicit build tasks over install-time generation.
- Keep install hooks deterministic and offline where possible.
- Do not put secrets, tokens, or environment-specific endpoints in scripts.
- Use manager-approved build controls where available instead of blanket script
  disabling or blind approval.

## Generated files

- Generated source/config must have an explicit owner and regeneration command.
- Commit generated files only when required for consumers or deployment.
- Do not generate files into unrelated package directories.
- Verify a clean build from checkout; do not rely on stale generated files.

## Native modules and binaries

- Pin compiler/toolchain versions where native builds matter.
- Record OS/architecture constraints.
- Download binaries from trusted sources with checksum verification where
  supported.
- Avoid `postinstall` scripts that fetch mutable URLs.
- Test clean installs on CI images, not only developer machines.

## Release scripts

- Separate `build`, `test`, `version`, and `publish` responsibilities.
- Require clean working tree and passing checks before publish.
- Never automate credential handling inside committed scripts.
- Use `prepack`/`prepublishOnly` for verification, not opaque mutations.
- Document rollback and version policy; compose `versioning` when relevant.

## Review checklist

- [ ] Scripts have clear owners and names.
- [ ] Lifecycle hooks audited, including transitive packages.
- [ ] No hidden network access or secrets.
- [ ] Generated files deterministic and documented.
- [ ] Native toolchain pinned and clean-install verified.
- [ ] Release steps reversible and gated by checks.
