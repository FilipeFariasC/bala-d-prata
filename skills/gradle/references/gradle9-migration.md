# Gradle 8 -> 9 migration

Upgrade incrementally: green build on latest 8.x, then 9.x, then optional Kotlin
DSL/Configuration Cache cleanup. Record compatibility constraints and rollback.

## Pre-upgrade

- Commit wrapper and build scripts; ensure full `./gradlew check` passes.
- Upgrade plugins to versions supporting target Gradle.
- Run with `--warning-mode=all`; resolve deprecations that affect 9.x.
- Check IDE and CI compatibility.

## Kotlin DSL

- Prefer `plugins {}` and type-safe accessors.
- Replace deprecated configurations (`compile`, `runtime`).
- Replace eager `allprojects`/`subprojects` logic with convention plugins.
- Use `providers`/properties for values read from environment/files.

## Configuration Cache

- Test with `--configuration-cache --configuration-cache-problems=fail`.
- Fix unsupported task/listener patterns.
- Adopt after green; note that IDE sync does not use Configuration Cache.
- Verify CI behavior and cache invalidation.

## Migration checklist

- [ ] Wrapper distribution updated and verified.
- [ ] Plugins/dependencies compatible with 9.x.
- [ ] Deprecations resolved or explicitly deferred with owner/date.
- [ ] Build scripts use supported configurations/APIs.
- [ ] `./gradlew check` passes on 8.x and 9.x.
- [ ] Configuration Cache problems resolved where targeted.
- [ ] CI caches invalidated/rebuilt.
- [ ] Rollback plan documented.

## Groovy -> Kotlin DSL

- Migrate one script at a time; keep behavior stable.
- Use type-safe accessors and lazy APIs rather than transliterating Groovy.
- Move shared logic into convention plugins during migration.
