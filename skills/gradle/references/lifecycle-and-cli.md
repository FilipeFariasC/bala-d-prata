# Gradle lifecycle and CLI

## Three phases

1. **Initialization:** locate `settings.gradle.kts`, create project hierarchy,
   apply settings plugins, include builds.
2. **Configuration:** evaluate build scripts, apply plugins, create/configure
   tasks, build the task graph.
3. **Execution:** run tasks, honoring inputs/outputs, up-to-date checks, caches,
   parallelism, and failure handling.

Keep configuration cheap and side-effect free; expensive work belongs in task
actions or Build Services.

## Tasks and graph

- A task is a unit of work with dependencies, inputs, outputs, and actions.
- Prefer `tasks.register` over `tasks.create` for lazy configuration.
- Wire dependencies through inputs/outputs, not `dependsOn` whenever a file or
  provider relationship expresses the dependency.
- Task order should follow declared constraints; avoid order-dependent tasks.
- Use `--dry-run` to inspect the task graph without executing.

## CLI selection

| Goal | Command pattern |
|---|---|
| Full checks | `./gradlew check` |
| Build artifacts | `./gradlew build` |
| Unit tests | `./gradlew test` |
| Specific task | `./gradlew :module:task` |
| Specific test | `./gradlew test --tests 'com.example.MyTest'` |
| Diagnose deps | `./gradlew dependencyInsight --dependency <module>` |
| Diagnose config cache | `./gradlew ... --configuration-cache --configuration-cache-problems=fail` |

Always use the wrapper; never assume a host Gradle installation matches the
project.

## Phase selection guidance

- Use the narrowest task that answers the question.
- `check` includes verification tasks; `build` includes packaging.
- Integration tests may run under `check` when configured; document the contract.
- In CI, run the same wrapper-based command used for validation in this skill.
