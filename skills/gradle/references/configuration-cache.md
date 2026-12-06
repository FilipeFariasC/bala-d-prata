# Configuration Cache

Configuration Cache stores the result of the configuration phase (task graph and
configured task state) and reuses it when configuration inputs are unchanged. It
is distinct from the Build Cache, which stores task outputs.

## What affects validity

- Gradle environment, daemon JVM, init scripts, settings/build scripts.
- `buildSrc`/included build logic contents and outputs.
- Version Catalogs, dependency verification/lock files, `gradle.properties`.
- Files read and file-system state checked during configuration.
- Environment variables and system properties read during configuration.

## Common violations

- Referencing `Project` or `Gradle` from task actions.
- Using `taskGraph.whenReady`, `beforeProject`, `afterProject`, or build listeners
  for execution-time behavior.
- Capturing live mutable objects in task fields.
- Reading files/env eagerly at configuration time.
- Resolving a `Configuration` directly in task action rather than passing a
  `FileCollection`.

## Adoption

1. Run targeted builds with `--configuration-cache` and fail on problems.
2. Fix build logic and plugins; prefer Providers, lazy wiring, Build Services.
3. Enable in `gradle.properties` for the team when green.
4. Verify IDE task execution and CI behavior separately; IDE sync does not use it.
5. Track cache hits/misses and configuration time.

## Behavioral differences

- Dependency resolution is eager when storing an entry; latent dependency errors
  surface earlier.
- Configuration-time problems become hard failures.
- Task state is isolated through serialization; shared mutable state must use
  Build Services.
- On CI, Build Cache and stored local cache entries are distinct; ephemeral
  runners start without prior Configuration Cache entries unless restored.

## Secrets

- Sensitive values reachable from task fields are serialized into cache entries.
- Gradle encrypts entries, but restrict access to `.gradle/configuration-cache`
  and the encryption key, especially in shared environments.
- Keep credentials in `GRADLE_USER_HOME/gradle.properties` or credentials API;
  use lazy providers so values are obtained at execution time where possible.
- Never commit cache entries or secrets.

## Review checklist

- [ ] Build passes repeatedly with `--configuration-cache`.
- [ ] No unsupported listener/project-state patterns.
- [ ] Shared mutable state uses Build Services.
- [ ] Credentials are not in task fields or build scripts.
