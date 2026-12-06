# Build performance and CI

## Measure first

- Separate initialization, configuration, and execution time.
- Track Configuration Cache hits/misses, Build Cache hits/misses, dependency
  resolution time, test time, and daemon startup.
- Use Gradle build reports/scans when available; compare representative workloads.
- Do not tune based on a single warm run.

## Caches and parallelism

- **Build Cache:** caches task outputs; enable and scope carefully.
- **Configuration Cache:** caches task graph/configuration; see its reference.
- `--parallel` across projects; avoid shared mutable state.
- `--configuration-cache` enables task isolation/parallelism even within a project.
- Persistent CI caches must be keyed by build inputs and invalidated correctly.

## Dependency resolution

- Keep repositories ordered and limited; avoid unnecessary repository scans.
- Avoid dynamic versions that force metadata refresh.
- Use platforms/constraints instead of repeated resolution overrides.
- Use dependency locking/verification where reproducibility matters.

## Test tuning

- Use targeted tests during iteration; full `check` before merge.
- Split unit/integration suites; isolate data and ports.
- Avoid eager test container startup for tests that do not need it.
- Bind parallelism to CPU/memory limits; avoid overloading shared CI runners.

## CI patterns

- Use wrapper-based commands identical to documented local commands.
- Use `:module:task` and `-am` when the change is scoped.
- Persist caches only with correct keys and cleanup policies.
- Fail on Configuration Cache problems when adopted.
- Record timing deltas after changes; revert regressions.

## Anti-patterns

- `--no-build-cache` by habit.
- Disabling tests to speed CI.
- Parallel tests with shared external state.
- `mavenLocal()` causing hidden dependency resolution.
- `org.gradle.jvmargs` copied between projects without measurement.
