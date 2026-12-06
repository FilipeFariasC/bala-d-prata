# Multi-project builds

## Structure

- `settings.gradle.kts` defines included projects/builds and root naming.
- Prefer feature/domain module boundaries with clear dependency direction.
- Aggregation is not inheritance: settings include modules; convention plugins
  share configuration.
- Use included builds for independently versioned or reusable build logic.

```kotlin
rootProject.name = "my-app"
include(":core", ":api", ":worker")
```

## Boundaries

- Keep cross-project dependencies explicit: `implementation(project(":core"))`.
- Avoid cycles; refactor shared code into a lower-level module.
- Avoid `allprojects {}` and broad `subprojects {}` configuration; use convention
  plugins applied explicitly per module.
- Do not reach into another project's tasks/outputs without declared dependencies.

## Composite builds

- Use `includeBuild("../shared-lib")` for standalone builds consumed as
  dependencies.
- Composite builds replace module dependencies with included builds; document
  substitution rules.
- Keep build-logic as an included build for convention plugins.

## Performance and CI

- Use `:module:task` for targeted work; pair with `-am` when dependencies must build.
- Use `--parallel` where projects are independent and tests are isolated.
- Avoid shared mutable state between projects; use Build Services for coordination.
- Verify the full build after targeted work.

## Review checklist

- [ ] Module boundaries match ownership and deployment reality.
- [ ] No circular project dependencies.
- [ ] Shared conventions come from plugins, not root script leakage.
- [ ] CI uses targeted tasks where beneficial and full checks before merge.
