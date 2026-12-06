# Security and supply chain

## Registries and credentials

- Use HTTPS registries.
- Scope private registries to the packages that need them.
- Never commit tokens, passwords, or credential-bearing URLs to `.npmrc`,
  `.yarnrc.yml`, `package.json`, or CI files.
- Use environment-injected credentials or the platform's OIDC/token mechanism.
- Rotate credentials suspected of exposure; rewriting history is not rotation.
- Restrict registry allowlists where the manager/platform supports them.

## Package trust

- Prefer trusted, maintained packages with clear ownership and licenses.
- Check popularity only as a weak signal; inspect maintenance, repository,
  publication history, and transitive footprint.
- Pin exact versions for critical build and runtime dependencies.
- Review new transitive packages introduced by a lockfile change.
- Avoid packages that require arbitrary remote downloads at install time.

## Lifecycle scripts

`preinstall`, `install`, `postinstall`, `prepare`, and `prepublishOnly` execute
code. Treat them as untrusted input from the dependency graph.

- Inventory scripts introduced by new or updated packages.
- Prefer managers' approval/ignore-script controls where available.
- Keep project scripts deterministic, local where possible, and free of secrets.
- Do not hide network access behind install hooks.
- Never disable safety controls merely to make an install pass.

## Verification

- Enable audit/SCA in CI according to project policy.
- Treat findings as triage input: severity, reachability, exploitability, and
  fix availability.
- Use provenance/signature verification where the registry and toolchain support
  it.
- Record accepted risk with owner, rationale, and expiry.
- Generate or maintain an SBOM when required by delivery policy.

## Reproducibility as security

- Pin manager and Node versions.
- Commit lockfiles.
- Use immutable installs in CI.
- Use cache keys tied to lockfiles and tool versions.
- Verify clean environments periodically; stale `node_modules` hides missing
  declarations and malicious drift.

## Anti-patterns

- Changing registries to bypass an install failure.
- Committing registry auth tokens.
- Ignoring audit failures without triage.
- Allowing arbitrary `postinstall` downloads.
- Using `latest` for build tooling.
- Mixing global and project-local dependencies.

## Review checklist

- [ ] No secrets in config or lockfiles.
- [ ] HTTPS/scoped registries.
- [ ] New transitive packages reviewed.
- [ ] Lifecycle scripts audited.
- [ ] Audit/SCA results addressed or accepted with owner.
- [ ] Immutable, pinned, reproducible install path verified.
