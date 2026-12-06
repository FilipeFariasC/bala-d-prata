# Gradle review checklist

Use during implementation and PR review. Apply relevant items only.

## Structure and DSL

- [ ] Wrapper pinned/committed; `./gradlew` used everywhere.
- [ ] Settings/modules reflect real ownership and boundaries.
- [ ] Kotlin DSL used idiomatically; no eager configuration.
- [ ] Shared logic in convention plugins; no `allprojects`/`subprojects` leakage.

## Dependencies

- [ ] Version Catalog owns coordinates; platforms/BOMs own resolution consistency.
- [ ] No dynamic versions/changing snapshots in release path.
- [ ] Configurations scoped (`api` vs `implementation` intentional).
- [ ] Lockfiles/verification present where required.
- [ ] Dependency changes verified with `dependencies`/`dependencyInsight`.

## Tasks and reproducibility

- [ ] Custom tasks declare inputs/outputs and cache behavior.
- [ ] Up-to-date/cache behavior verified.
- [ ] No `ignoreFailures`/`ignoreExitValue` hiding failures.
- [ ] Reproducible output; no host-specific values in artifacts.
- [ ] Configuration Cache compatible where targeted.

## Security

- [ ] HTTPS repositories; no `mavenLocal()` in CI.
- [ ] No secrets in scripts, properties committed, or cache entries.
- [ ] Credentials via Gradle properties/credentials API.
- [ ] Plugins/dependencies trusted and pinned.

## Testing and verification

- [ ] `./gradlew check` run and reported.
- [ ] Tests deterministic, isolated, no skipped/weakened checks.
- [ ] Integration lifecycle manages setup/teardown.
- [ ] CI reproduces host commands and toolchains.

## Performance and docs

- [ ] Measurement evidence before tuning.
- [ ] Cache keys/invalidation documented.
- [ ] Java toolchain/release/runtime aligned.
- [ ] Decisions, risks, rollback, and untested areas documented.
