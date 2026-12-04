# RxJS

## Core

- Use RxJS 7+ APIs (check project version).
- Compose with pipeable operators; avoid patch-style prototype operators.
- Keep Observables lazy; avoid side effects at creation unless explicit.

## Mapping operators

| Operator | Behavior | Use |
|---|---|---|
| `switchMap` | cancel previous inner | typeahead, latest-only route param/load |
| `concatMap` | queue, preserve order | ordered writes/mutations |
| `mergeMap` | concurrent | independent parallel loads (bound concurrency) |
| `exhaustMap` | ignore while active | login/submit button |

Always consider: cancellation? order? concurrency limit? error propagation?

## Combination

- `combineLatest` emits when all have emitted and any emits.
- `forkJoin` waits for completion (like Promise.all).
- `withLatestFrom` samples secondary source.
- `zip` pairs by index (careful with hot/uneven streams).

## Error handling

- `catchError` inside inner pipeline to keep outer stream alive.
- Return fallback Observable; rethrow with `throwError(() => err)` when fatal.
- `retry({count, delay})` only for idempotent operations; use backoff/jitter.

## Subjects and multicasting

- `Subject`: no replay.
- `BehaviorSubject`: requires initial value; emits current value; beware stale state.
- `ReplaySubject`: bound buffer (`new ReplaySubject(1)`).
- `shareReplay({bufferSize:1, refCount:true})` for shared latest value; understand refCount semantics.

## Cleanup

- Prefer `AsyncPipe` (Angular) / framework lifecycle integration.
- `takeUntilDestroyed()` (Angular 16+) or `takeUntil(destroy$)`.
- Store and unsubscribe manual subscriptions.
- Avoid `subscribe()` in services when return Observable is enough.

## Testing

- `TestScheduler` with marbles for deterministic timing.
- Assert values, completion, error, and subscriptions.
- Avoid real timers/sleeps.
