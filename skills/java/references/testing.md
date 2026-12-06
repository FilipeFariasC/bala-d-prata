# Pure Java testing

Use the project's test stack; no framework context unless testing framework code.

## Test levels

| Level | Purpose | Notes |
|---|---|---|
| Unit | Pure logic, value objects, algorithms | Fast, deterministic, no I/O |
| Integration | Real JDK/external boundaries | File system, network fakes, embedded services |
| Concurrency | Coordination and races | Deterministic signals, timeouts, repeated runs |
| Regression | Fixed bugs | Minimal reproducer that fails before the fix |

## Determinism

- Inject `Clock`; seed randomness; avoid `Instant.now()`/`Math.random()` in assertions.
- No `Thread.sleep` for synchronization; use `CountDownLatch`, `CompletableFuture`, Awaitility, or polling with timeout.
- Isolate files/temp dirs; clean up; no shared external state.
- Fixed time zones/locales where output depends on them.

## Tools

- JUnit 5: parameterized/nested tests, tags for slow/concurrency tests.
- AssertJ for readable assertions; Mockito for collaborators when justified.
- Testcontainers only for real external dependencies; H2 only where parity differences are documented.
- WireMock/MockWebServer for HTTP boundaries; no live third-party calls in default run.

## Coverage and quality

- Cover changed behavior: happy path, boundaries, failures, regressions.
- Test error handling and resource closure, not only success paths.
- Concurrency tests: assert invariants, use bounded timeouts, avoid flaky timing assumptions.
- Tests must be able to fail; never weaken or skip to pass.
