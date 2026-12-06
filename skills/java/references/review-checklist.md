# Java review checklist

Use during implementation and PR review. Apply only relevant items.

## Compatibility

- [ ] Java target respected; no APIs newer than configured version.
- [ ] Preview features not used without explicit approval.
- [ ] JDK 8/11 code avoids records/text blocks/`var` on 8/pattern matching/virtual threads.
- [ ] Strong encapsulation/reflection issues checked for 17+.

## Design and correctness

- [ ] Invariants explicit; invalid states unrepresentable where practical.
- [ ] Immutability preferred; mutable state owned and protected.
- [ ] Boundaries validated; errors actionable; causes preserved.
- [ ] No static mutable state or hidden global state.
- [ ] Resources closed via try-with-resources; no leaks.

## Idioms and quality

- [ ] `Optional` used for returns only; no unsafe `get()`.
- [ ] Empty collections instead of `null`.
- [ ] `BigDecimal` for money; `java.time` for time; UTF-8 explicit.
- [ ] Streams side-effect-free; no `parallelStream` over I/O.
- [ ] Parameterized logging; no secrets/PII.

## Concurrency

- [ ] Bounded pools/queues; explicit shutdown; named threads.
- [ ] Timeouts and cancellation present.
- [ ] No check-then-act races; atomics/locks where needed.
- [ ] Virtual threads not pooled; limits explicit; pinning checked on 21.

## Testing and evidence

- [ ] Changed behavior covered: happy, edges, failures, regressions.
- [ ] Deterministic; no sleeps; isolated data/clock/randomness.
- [ ] Real boundaries tested with fakes/containers where parity matters.
- [ ] Build/tests/static analysis run and reported.

## Operations

- [ ] No secrets in code/config/logs.
- [ ] JVM diagnostics considered for runtime symptoms.
- [ ] Decisions, risks, and untested areas documented.
