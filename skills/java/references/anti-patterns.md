# Java anti-patterns

| Anti-pattern | Why it hurts | Prefer |
|---|---|---|
| Broad `catch (Exception)` | Hides bugs, poor handling | Specific exceptions; preserve cause |
| `Optional.get()` without guard | Runtime failure | `orElseThrow`, `map`, `ifPresentOrElse` |
| Returning `null` collections | NPEs, defensive clutter | Empty collection / `Optional` at boundaries |
| `double` for money | Rounding errors | `BigDecimal` with explicit scale/rounding |
| `Date`/`Calendar` | Mutable, timezone bugs | `java.time` in UTC with explicit zones |
| `System.out`/concatenated logs | No structure, poor performance | Parameterized logging |
| Secrets/PII in logs | Security/compliance incident | Redaction; structured safe fields |
| Unbounded pools/queues | OOM, latency collapse | Bounded queues, timeouts, rejection policy |
| `Thread.sleep` in tests | Flaky, slow | Deterministic signals, injected `Clock`, Awaitility |
| New thread per task | Resource exhaustion | Bounded executor/service |
| `parallelStream` over I/O | Thread starvation, nondeterminism | Sequential streams or bounded executor |
| Static mutable state | Hidden coupling, races | Inject dependencies; encapsulate state |
| Unsafe JDK internals | Breaks on upgrades | Public APIs; `--add-opens` only temporary |
| Version-gated API misuse | Compile/runtime failure | Apply `java-version-matrix.md` |
| Preview features by habit | Instability across releases | Explicit approval and verified JEP status |
| Heap dumps pasted into tickets | PII/secret leakage | Redact; store securely; share summaries |
