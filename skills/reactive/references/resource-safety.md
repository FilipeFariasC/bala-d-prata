# Resource Safety

## Lifecycle

Every async resource needs: acquire, use, release, timeout, cancel handling.

## RxJS

- Use `AsyncPipe` or `takeUntilDestroyed()`.
- Manual `subscribe()` returns `Subscription`; call `unsubscribe()` on destroy.
- `finalize()` for cleanup side effect.
- For event listeners, prefer `fromEvent` + teardown.

## Reactor

- `using` / `usingWhen` for resource lifecycle.
- `doFinally(signalType -> ...)` for cleanup.
- `doOnCancel`/`doOnTerminate` for specific signals.
- `Mono.usingWhen(connection.open(), use, close, closeOnError, closeOnCancel)`.
- Release `DataBuffer` instances when consumed manually.

## Timeouts and cancellation

- Always timeout remote I/O.
- Propagate cancellation upstream.
- On cancel, stop work and release resources; avoid "fire and forget" unless intentional and audited.

## Retries

- Retry only idempotent operations.
- Use backoff + jitter + max attempts.
- Do not retry on cancellation or non-retryable 4xx.
- Keep side effects outside blind retry loops; use idempotency keys/outbox.

## Leaks to audit

- never-unsubscribed Subjects/Observables
- `shareReplay` without refCount when inappropriate
- unbounded sinks/queues
- WebSocket sessions not closed
- schedulers/executors not disposed
- buffer accumulation in `toList()`/`collectList()` on infinite streams
