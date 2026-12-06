# Reproducible builds

## Wrapper

- Commit `gradlew`, `gradlew.bat`, `gradle/wrapper/gradle-wrapper.properties`,
  and the wrapper JAR from trusted sources.
- Pin the Gradle distribution URL; no `latest` or changing URLs.
- Verify wrapper checksums when supplied by the distribution.
- Use `./gradlew` everywhere: dev, CI, docs, and scripts.

## Pinning

- Pin plugins and dependencies via Version Catalogs and platforms.
- Avoid dynamic versions and changing snapshots in release builds.
- Use dependency locking for applications where exact resolution matters.
- Enable dependency verification for checksum/signature checks where practical.

## Deterministic output

- Avoid embedding timestamps, absolute paths, hostnames, or user data in artifacts.
- Configure archive/reproducible-file-order options where the toolchain supports it.
- Keep resource filtering explicit; avoid substituting machine-specific values.
- Verify by building twice in clean environments and comparing outputs.

## Offline verification

- `./gradlew --offline ...` validates declared dependencies and caches.
- Use fixtures/fakes for external services per `local-first`.
- Document any task that requires network or credentials as an isolated exception.

## Review checklist

- [ ] Wrapper pinned and committed.
- [ ] No dynamic versions/snapshots in release path.
- [ ] Lockfiles/verification present where required.
- [ ] Artifacts deterministic across two clean builds.
- [ ] Offline behavior documented.
