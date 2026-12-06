# Gradle testing

## Test task

- Use the plugin-provided `test` task; JUnit Platform via `useJUnitPlatform()`.
- Configure deterministic inputs: fixed JVM args, timezone/locale, seed.
- Isolate test data; no shared external state; clean resources.
- Prefer targeted tests for iteration; full `check` for merge readiness.

```kotlin
tasks.test {
    useJUnitPlatform()
    systemProperty("user.timezone", "UTC")
}
```

## Suites and integration tests

- Register separate tasks/source sets for unit, integration, and e2e tests when
  their lifecycle or dependencies differ.
- Wire integration tasks to explicit inputs/outputs; manage container lifecycle
  so teardown always runs.
- Keep slow tests tagged and report them separately; never silently disable.
- Testcontainers when real dependencies matter; fakes for external APIs.
- Cross-reference `testing/references/junit5-mockito.md` for Java test patterns.

## Failure handling

- No `ignoreFailures = true` to hide failures; fix the cause.
- No `ignoreExitValue = true` unless explicitly handled with checked result.
- Reports should be retained on failure for diagnosis.
- Tests must be able to fail; never weaken or skip to make a build green.

## Configuration Cache

- Test tasks must not capture `Project` or live mutable state.
- Use providers for JVM args/environment values where possible.
- Use Build Services for shared test resources.

## Review checklist

- [ ] Test levels appropriate and reported.
- [ ] Deterministic, isolated, no sleeps.
- [ ] Integration lifecycle has setup/teardown.
- [ ] No hidden skips or ignored failures.
- [ ] Configuration Cache compatible.
