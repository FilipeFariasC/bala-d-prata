# Concurrency and Schedulers

## Operator choice (behavioral)

| Need | Operator | Notes |
|---|---|---|
| latest only | `switchMap` / switch-like | cancels previous |
| ordered sequence | `concatMap` | preserves order, no overlap |
| parallel independent | `mergeMap`/`flatMap` | bound concurrency |
| parallel preserve order | `flatMapSequential` | more memory |
| ignore while active | `exhaustMap` | prevents duplicate submits |

## RxJS

- `subscribeOn` controls source subscription scheduler.
- `observeOn` controls downstream notifications.
- `asyncScheduler`/`queueScheduler`/`animationFrameScheduler` by context.
- Avoid accidental synchronous heavy work on UI thread.

## Reactor

- `subscribeOn(scheduler)`: where subscription/source starts (chain effect).
- `publishOn(scheduler)`: switches downstream from that point.
- Do not block `parallel()`/event-loop schedulers.
- `boundedElastic()` for blocking I/O only; cap with `Semaphore`/bulkhead.

## Context propagation

- Reactor `Context` for request-scoped metadata.
- Bridge MDC/trace context at boundaries (`contextWrite`, hooks) carefully.
- Do not store mutable request state in global ThreadLocal without propagation.

## Pitfalls

- `flatMap` default unbounded-ish concurrency can overload downstream.
- `publishOn` after blocking call is too late.
- Retrying on wrong scheduler can amplify load.
- Shared mutable state across concurrent operators causes races.
