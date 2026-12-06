# Java toolchains

## Align three targets

- **Compiler toolchain:** JDK used to compile sources.
- **Release target:** bytecode compatibility (`options.release`/compiler args).
- **Runtime/test toolchain:** JDK used to run tests and application.

Keep these aligned with the project's declared Java support and CI/production
runtime. Load `java/references/java-version-matrix.md` for version gates.

## Kotlin DSL pattern

```kotlin
java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(21)
    }
}

tasks.withType<JavaCompile>().configureEach {
    options.release.set(17)
}
```

- Use toolchain for the compiler JDK; use `options.release` for API/bytecode
  target rather than mixing `sourceCompatibility`/`targetCompatibility`.
- Configure test tasks separately if they need a different runtime.
- Vendor selection only when required and supported by the environment.

## CI and reproducibility

- Wrapper ensures the Gradle runtime; toolchain provisioning ensures the JDK.
- Document required JDKs and auto-provisioning expectations.
- Verify toolchain availability offline where required by `local-first`.
- Avoid machine-specific absolute JDK paths in committed build scripts.

## Review checklist

- [ ] Toolchain and release target intentional and documented.
- [ ] CI/runtime JDK matches the intended support matrix.
- [ ] Tests run on the intended JDK, not whatever is on the host.
- [ ] No version-gated APIs newer than the release target.
