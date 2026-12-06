---
name: gradle
description: "Applies senior-level Gradle (8.x and 9.x) build engineering standards, Kotlin DSL idioms, Version Catalogs, convention plugins (build-logic), Java toolchains, dependency governance, and Configuration Cache optimization. Use when creating, refactoring, or troubleshooting Gradle builds, multi-project structures, custom tasks, or CI build performance."
---

# Gradle

Senior guidance for production-grade Gradle 8.x/9.x builds. This skill owns
build engineering; load `java` for language/JDK/JVM rules, `spring` for Spring
plugins/dependencies, and `testing` for test strategy. Complements repository
rules; does not replace them.

## Operating contract

1. **Detect the build before advising.** Read wrapper, settings, root/project
   build scripts, `gradle.properties`, Version Catalogs, `build-logic`/`buildSrc`,
   included builds, Java toolchains, and CI. `scripts/detect-gradle-stack.sh` can
   inventory signals.
2. **Apply the compatibility gate.** Distinguish Gradle 8.x and 9.x behavior;
   check deprecations and plugin compatibility before recommending changes.
   Configuration Cache is the preferred mode in 9.x and is planned to be default
   in 10; verify against project Gradle docs.
3. **Prefer Kotlin DSL and lazy configuration.** Use type-safe accessors,
   `Property`/`Provider`, `providers`, and lazy task registration. Avoid eager
   work during configuration.
4. **Centralize build logic.** Put shared conventions in convention plugins
   under `build-logic` or an included build; use `buildSrc` deliberately, not as
   a dumping ground.
5. **Catalogs for coordinates, platforms for resolution.** Version Catalogs
   provide type-safe dependency/plugin coordinates; platforms/BOMs and
   constraints control dependency resolution. Do not conflate them.
6. **Model multi-project boundaries explicitly.** Settings and included builds
   define structure. Avoid `allprojects`/`subprojects` cross-configuration and
   circular project dependencies.
7. **Tasks declare their contracts.** Inputs, outputs, task dependencies,
   caching, up-to-date behavior, and failure handling are explicit; custom tasks
   are Configuration Cache-safe.
8. **Reproducible and secure by default.** Wrapper, lockfiles, dependency
   verification, pinned plugins/dependencies, HTTPS repositories; no secrets in
   scripts or cache entries.
9. **Optimize with evidence.** Profile initialization, configuration, execution,
   cache hits, dependency resolution, tests, and CI cache behavior before tuning.
10. **Verify with the wrapper.** Run `./gradlew check` or targeted tasks, report
    actual results, and document migration/rollback and untested risks.

## Workflow

1. **Inventory.** Wrapper version, settings/build scripts, catalogs, build logic,
   toolchains, plugins, repositories, CI, and owners.
2. **Classify.** New build, refactor, review, dependency conflict, custom task,
   configuration-cache adoption, or performance investigation.
3. **Gate.** Confirm Gradle version compatibility and plugin support.
4. **Design/check.** Build structure, catalogs, conventions, dependency graph,
   task contracts, test tasks, caching, security.
5. **Validate.** `./gradlew check`, targeted tasks, dependency insight, task
   graph, Configuration Cache checks, CI reproduction.
6. **Document.** Decisions, compatibility constraints, evidence, residual risks,
   rollback.

## Version model

- **Gradle 8.x:** Kotlin DSL mature; Version Catalogs standard; Configuration
  Cache opt-in; verify plugin support.
- **Gradle 9.x:** Configuration Cache is preferred; some APIs deprecated; check
  plugin and IDE compatibility before upgrades.
- **Gradle 10+:** project-specific; verify release notes and defaults.
- Details: `references/gradle9-migration.md`.

## Core sections

- **Lifecycle and CLI:** initialization, configuration, execution, task graph,
  phase selection, `check`/`build`/targeted tasks. Details:
  `references/lifecycle-and-cli.md`.
- **Kotlin DSL:** type-safe accessors, lazy properties/providers, plugin blocks,
  readable build logic. Details: `references/kotlin-dsl.md`.
- **Version Catalogs:** aliases, bundles, plugin aliases, type-safe accessors,
  catalog vs platform responsibilities. Details: `references/version-catalogs.md`.
- **Convention plugins / build-logic:** shared Java/Kotlin/Spring conventions,
  precompiled script plugins, binary plugins, included builds, `buildSrc`
  tradeoffs. Details: `references/convention-plugins-build-logic.md`.
- **Java toolchains:** compiler/test toolchains, release targets, vendor and
  language version, CI/runtime alignment. Details: `references/java-toolchains.md`.
- **Dependency governance:** configurations, scopes, platforms/BOMs,
  constraints, resolution rules, lockfiles, verification. Details:
  `references/dependency-governance.md`.
- **Multi-project:** settings, subprojects, included/composite builds,
  cross-project dependencies, boundaries. Details: `references/multi-project.md`.
- **Custom tasks:** inputs/outputs, lazy wiring, caching, Build Services, Worker
  API, configuration-cache safety. Details: `references/custom-tasks.md`.
- **Configuration Cache:** inputs/fingerprint, serialization, unsupported
  patterns, secret handling, adoption. Details:
  `references/configuration-cache.md`.
- **Reproducibility:** wrapper, lockfiles, verification, deterministic output,
  offline verification. Details: `references/reproducible-builds.md`.
- **Performance and CI:** daemon, Build Cache, Configuration Cache, parallelism,
  test tuning, CI caches, profiling. Details: `references/performance-ci.md`.
- **Testing:** `Test` task, JUnit Platform, suites, integration tests,
  Testcontainers, determinism. Details: `references/testing.md`.
- **Troubleshooting:** dependency insight, task graph, cache misses,
  daemon/CI divergence, Configuration Cache errors. Details:
  `references/troubleshooting.md`.

## Anti-patterns

Eager configuration; `allprojects`/`subprojects` leakage; dynamic versions;
`mavenLocal()` in CI; HTTP repositories; secrets in scripts/cache; custom tasks
without declared inputs/outputs; `ignoreFailures`/`ignoreExitValue` to hide
failures; duplicate dependency declarations; mixing catalogs and BOM roles;
broad `resolutionStrategy.force`; skipping tests; untracked wrapper changes.

## References

| File | Purpose |
|---|---|
| `references/lifecycle-and-cli.md` | Lifecycle phases, task graph, CLI task selection. |
| `references/kotlin-dsl.md` | Kotlin DSL idioms, type-safe accessors, lazy APIs. |
| `references/version-catalogs.md` | Version Catalog structure, aliases, bundles, catalog vs platform. |
| `references/convention-plugins-build-logic.md` | Shared convention architecture. |
| `references/java-toolchains.md` | Java/JVM toolchain alignment. |
| `references/dependency-governance.md` | Configurations, BOMs, constraints, locks, verification. |
| `references/multi-project.md` | Settings, subprojects, included builds, boundaries. |
| `references/custom-tasks.md` | Task contracts, caching, Build Services, Worker API. |
| `references/configuration-cache.md` | Configuration Cache rules, adoption, secrets. |
| `references/reproducible-builds.md` | Wrapper, locks, verification, deterministic output. |
| `references/performance-ci.md` | Build/CI performance measurement and tuning. |
| `references/testing.md` | Test tasks, suites, integration tests, determinism. |
| `references/troubleshooting.md` | Read-only diagnosis of common Gradle failures. |
| `references/gradle9-migration.md` | Gradle 8 -> 9 and Kotlin DSL migration notes. |
| `references/review-checklist.md` | Production build review checklist. |
