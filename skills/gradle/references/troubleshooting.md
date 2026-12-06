# Gradle troubleshooting

Read-only diagnosis first. Record commands, outputs, and environment.

## Dependency resolution

- `./gradlew dependencies --configuration runtimeClasspath`
- `./gradlew dependencyInsight --dependency <module> --configuration <config>`
- Look for version conflicts, repository order, dynamic/changing modules,
  `strictly` constraints, platform/BOM effects.
- Verify lockfiles/verification failures before changing versions.

## Task graph and up-to-date checks

- `./gradlew <task> --dry-run` to inspect ordering.
- `./gradlew <task> --info` or build reports for up-to-date/cache reasons.
- Check task inputs/outputs: undeclared inputs cause stale outputs;
  overly broad outputs cause unnecessary reruns.
- Check `onlyIf`, `dependsOn`, and task name collisions.

## Configuration Cache

- Run with `--configuration-cache --configuration-cache-problems=fail`.
- Read the generated problems report; fix unsupported patterns rather than
  disabling the cache permanently.
- Check configuration-time file/env reads, listeners, and task field types.
- Latent dependency errors may surface when resolution becomes eager.

## Daemon and performance

- `./gradlew --status`; stop stale daemons only when justified.
- Check `org.gradle.jvmargs`, CPU/memory pressure, parallel settings.
- Distinguish cold vs warm runs and daemon reuse.
- Compare CI and host JVM/Gradle versions.

## CI vs host divergence

- Wrapper version must match.
- JDK toolchain and runtime must match.
- Environment variables/properties must be explicit and documented.
- Caches must not hide missing repository declarations; avoid `mavenLocal()`.

## Failure evidence

- [ ] Symptom, scope, and start time recorded.
- [ ] Recent build/logic/dependency changes identified.
- [ ] Read-only commands and outputs captured.
- [ ] Root cause hypothesis verified.
- [ ] Fix, verification, and rollback documented.
