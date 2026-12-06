# Custom tasks

## Task contract

- Declare inputs and outputs precisely: source files, generated dirs, properties.
- Use typed properties (`Property`, `ListProperty`, `RegularFileProperty`,
  `DirectoryProperty`) for configurable values.
- Use `@Input`, `@OutputDirectory`, `@InputDirectory`, `@Internal` (or Kotlin DSL
  equivalents) intentionally.
- Declare task dependencies through outputs/providers where possible; use
  `dependsOn` only for ordering without data flow.

## Lazy and cache-friendly

- Register tasks with `tasks.register`.
- Avoid configuring all tasks eagerly; use `configureEach`.
- Make tasks relocatable and cacheable when inputs/outputs are complete.
- Use `@CacheableTask` only when the task is deterministic and isolated.

## Configuration Cache safety

- Do not capture `Project`, `Gradle`, `Settings`, `ClassLoader`, or threads in
  task state.
- Do not perform configuration-time file/env reads in task actions; use providers.
- Build Services hold shared resources and mutable state.
- If a task is incompatible, mark it explicitly as an interim step and plan a fix.

## Worker API and parallelism

- Use the Worker API for CPU-heavy parallel work inside a task.
- Bound concurrency; avoid shared mutable state.
- Respect cancellation and timeouts.

## Failure handling

- Fail fast with actionable messages.
- No `ignoreExitValue` or `ignoreFailures` to hide errors without explicit reason.
- Clean outputs on failure when partial output could be mistaken for success.
- Document task contracts and expected inputs/outputs.

## Review checklist

- [ ] Inputs/outputs complete and correct.
- [ ] Task works with `--configuration-cache`.
- [ ] Up-to-date and cache behavior verified.
- [ ] Errors actionable; no silent swallowing.
