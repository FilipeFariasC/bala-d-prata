# Dependency governance

## Configurations

- Use plugin-provided configurations: `api`, `implementation`,
  `compileOnly`, `runtimeOnly`, `testImplementation`, `testRuntimeOnly`.
- `api` exposes dependency in the module's API; `implementation` hides it.
- Declare dependencies where they are used; do not dump all dependencies in root.
- Avoid deprecated `compile`/`runtime` configurations.

## Platforms and constraints

- `platform(...)` recommends versions from a BOM; `enforcedPlatform(...)` pins
  all versions strictly and is mainly for applications, not published libraries.
- Use `constraints` for version guidance without adding implementation dependencies.
- Use `strictly` only on specific modules that require it; understand transitive
  consequences.
- Import Spring Boot BOM through the Spring plugin where applicable; cross-reference
  `spring/references/spring-version-matrix.md`.

## Resolution rules

- Prefer catalogs/BOMs/constraints over broad `resolutionStrategy.force`.
- Avoid dynamic versions (`+`, `latest.release`, changing snapshots) in
  reproducible builds.
- Use `dependencyLocking` for applications when reproducibility matters.
- Enable dependency verification for supply-chain integrity where practical.
- Use `dependencyInsight` and `dependencies` to explain resolution; record evidence.

## Repositories and credentials

- Prefer HTTPS repositories; restrict repository order and content.
- Credentials go in Gradle properties/credentials API, never build scripts.
- Avoid `mavenLocal()` in CI; it hides missing repository declarations.
- Avoid private repository URLs/secrets in committed files.

## Review checklist

- [ ] No duplicate or unused dependency declarations.
- [ ] BOM/platform strategy explicit.
- [ ] Lockfiles/verification present where required.
- [ ] Dynamic versions/changing modules justified.
- [ ] Resolution changes verified with dependency reports.
