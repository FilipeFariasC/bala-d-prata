---
name: java
description: "Applies senior-level vanilla Java (Java 8 through 25 LTS) engineering standards, version-gated language idioms, core JDK design patterns, concurrency primitives, and JVM diagnostics using only standard Java and built-in APIs. Use when writing, refactoring, or reviewing pure Java codebases across Java 8, 11, 17, 21, or 25, or troubleshooting JVM memory, GC, and threading behavior."
---

# Java (vanilla)

Senior guidance for pure Java: language, JDK, JVM, concurrency, and diagnostics.
This skill is framework-agnostic; for Spring Framework/Boot work load the
`spring` skill, which composes this one for Java-version and JVM guidance.
Complements repository rules; does not replace them.

## Operating contract

1. **Detect the Java target before advising.** Read `pom.xml`, `build.gradle(.kts)`, `gradle.properties`, `.java-version`, `.sdkmanrc`, wrappers, toolchains, and CI. Identify compiler release/source compatibility. `scripts/detect-java-stack.sh` can help.
2. **Version-gate every API.** Never suggest language/API features newer than the configured target. Java 8/11/17/21/25 have different idioms; preview features require explicit approval and verified JEP status.
3. **Use standard Java and built-in APIs first.** Prefer the JDK over third-party utilities when it is clear, safe, and supported by the target version.
4. **Project conventions win.** Follow existing packages, naming, build, and test style. If absent, recommend with tradeoffs.
5. **Design for correctness.** Immutability, explicit invariants, fail-fast validation, meaningful exceptions, bounded resources.
6. **Concurrency is explicit.** Bounded executors, timeouts, no shared mutable state without synchronization, no unchecked thread leaks.
7. **Diagnose with evidence.** JVM issues require thread dumps, GC logs, JFR, metrics, and reproduction — not guesses.
8. **Verify with the project's commands.** Run `./mvnw verify` / `./gradlew check` or targeted tests; report actual results.
9. **Record decisions.** Version targets, migration steps, risks, rollback paths, and what was not tested.
10. **Review is read-only by default.** Implementation needs explicit scope and a reversible change.

## Workflow

1. **Inventory.** Build files, target Java version, modules, test stack, JVM flags, runtime topology.
2. **Classify.** New code, refactor, review, upgrade, or JVM incident.
3. **Apply version gate.** Use `references/java-version-matrix.md`.
4. **Design/check.** Language idioms, JDK patterns, concurrency, error handling, resources.
5. **Validate.** Build/test/static analysis; JVM diagnostics for runtime symptoms.
6. **Document.** Decisions, evidence, risks, and follow-ups.

## Version model

- **Java 8/11:** classes/POJOs; no records, text blocks, `var` on 8, pattern matching, or virtual threads.
- **Java 17:** records, sealed classes, text blocks, pattern `instanceof`, switch expressions; check strong encapsulation.
- **Java 21:** virtual threads, pattern matching for switch, record patterns, sequenced collections; pinning caveat on 21.
- **Java 25:** scoped values, structured concurrency, module imports, compact source files; verify final JEP status.
- **26+:** project-specific; verify release notes and avoid previews unless approved.
- Details: `references/java-version-matrix.md`.

## Language and code quality

- Prefer immutable value types; records (17+) for data carriers, sealed types for closed hierarchies.
- `Optional` for return types, not fields/parameters; no unsafe `Optional.get()`.
- Return empty collections rather than `null`; fail fast on invalid inputs.
- Streams for side-effect-free transformations; avoid `parallelStream` over I/O.
- `BigDecimal` for money; `java.time` in UTC with explicit zones; UTF-8 explicitly.
- Domain-specific exceptions; preserve causes; no exceptions for control flow; no broad catches masking bugs.
- Parameterized logging (SLF4J where present), no `System.out`, no secrets/PII.
- No static mutable state; composition over inheritance; small cohesive types.
- Details: `references/language-idioms.md`.

## Core JDK patterns

- Value objects, builders/factories, strategy via lambdas, template method, adapter/decorator, observer, and small state machines expressed with JDK types.
- `AutoCloseable` for resource lifecycle; try-with-resources; explicit ownership.
- Collections/Map/Set chosen by access and ordering needs; immutable factories where target supports them.
- Streams and `Collectors` for transformations; `Optional` for absence; `java.time`, `UUID`, `Locale`, `Charset` from the JDK.
- Avoid reinventing JDK utilities; check target-version availability before using newer factories/guaranteed immutable collections.
- Details: `references/jdk-design-patterns.md`.

## Concurrency

- Prefer immutable data, `java.util.concurrent`, bounded queues, timeouts, and clear cancellation.
- Executors: bounded pools, rejection policies, named threads, shutdown lifecycle; do not create unbounded threads.
- `CompletableFuture` for composition with explicit executors and exception handling.
- Virtual threads (21+): do not pool, limit concurrency with semaphores, check pinning on 21; prefer scoped values over `ThreadLocal` where available (25+).
- Structured concurrency (25+) for scoped fan-out with lifecycle semantics; verify final status.
- Understand visibility, happens-before, atomics, and locks; avoid check-then-act races.
- Details: `references/concurrency.md`.

## JVM diagnostics

- Measure before optimizing: JFR, `jcmd`, `jstack`, `jmap`, `jstat`, GC logs, thread dumps, heap dumps.
- Container awareness: `MaxRAMPercentage`, heap vs non-heap, direct buffers, metaspace, cgroup limits.
- High CPU: thread dumps, top CPU threads, JFR execution/profile; distinguish GC, loops, and lock contention.
- Memory: heap histogram, dominator tree, leak suspects, GC roots; reproduce with bounded load.
- Deadlocks/liveness: `jcmd Thread.print`, lock owners, wait chains; apply timeouts and bounded queues.
- Details: `references/jvm-diagnostics.md`.

## Testing

- Pure Java tests: JUnit 5, AssertJ, Mockito where the project uses them; no framework context unless testing framework code.
- Deterministic: injected `Clock`, seeded randomness, isolated data, no sleeps; Awaitility for async assertions.
- Cover changed behavior: happy paths, boundaries, failures, regressions, concurrency races where relevant.
- Never weaken or skip tests to pass.
- Details: `references/testing.md`.

## Build and dependency hygiene

- Wrapper + toolchain; reproducible builds; compiler release flag; `-parameters` and `-Xlint` where compatible.
- Prefer no new dependency; when needed, evaluate maturity, license, maintenance, security, transitive cost.
- Pin versions; commit lockfile/build metadata; scan dependencies and SBOM where available.
- CI: build, tests, static analysis, vulnerability checks.

## Review checklist and anti-patterns

See `references/review-checklist.md` and `references/anti-patterns.md`.

High-signal anti-patterns: broad catches, `Optional.get()`, `null` collections, `double` for money, `Date`/`Calendar`, mutable static state, `System.out` logging, unbounded pools/queues, no timeouts, `Thread.sleep` in tests, unsafe JDK internals, version-gated API misuse.

## References

| File | Purpose |
|---|---|
| `references/java-version-matrix.md` | Java 8-25 feature/status gate and caveats. |
| `references/language-idioms.md` | Version-gated Java language and code-quality idioms. |
| `references/jdk-design-patterns.md` | Core JDK patterns and standard-API design. |
| `references/concurrency.md` | Concurrency primitives, virtual threads, memory model, structured concurrency. |
| `references/jvm-diagnostics.md` | JVM tools, GC/heap/thread diagnostics, container tuning. |
| `references/testing.md` | Pure Java test patterns and determinism. |
| `references/upgrade-playbooks.md` | Java 8 -> 11 -> 17 -> 21 -> 25 migration steps. |
| `references/review-checklist.md` | Java-only review checklist. |
| `references/anti-patterns.md` | Java-only anti-patterns. |
