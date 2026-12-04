# Reactive Refactoring

## Before refactoring

- Prove need: blocking bottleneck, stream composition, backpressure, or cancellation requirement.
- Capture baseline behavior and metrics.
- Add characterization tests.

## Common refactors

| Smell | Refactor |
|---|---|
| nested subscribe | compose with `flatMap/concatMap/switchMap` |
| manual mutable callback state | stream composition + scan/state operator |
| blocking call in reactive chain | `boundedElastic` adapter or migrate to reactive client |
| unbounded parallel calls | `flatMap(fn, concurrency)` / `mergeMap(fn, n)` |
| missing cancel on UI navigation | `switchMap` / `takeUntilDestroyed` |
| missing timeout/retry | `timeout` + bounded `retryWhen` for idempotent ops |
| side effects in map | move to `tap`/`doOnNext` with error handling |

## Migration strategy

- Strangler: keep imperative boundary, migrate one flow at a time.
- Adapters at edges: reactive outside, blocking isolated inside.
- Keep public contract stable.
- Feature flag/canary for risky paths.

## Verification

- same outputs for same inputs
- no new blocking on event loop
- cancellation works
- resource cleanup on success/error/cancel
- latency/throughput/memory not regressed
