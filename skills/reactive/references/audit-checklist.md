# Reactive Audit Checklist

## Report template

```markdown
## Scope
- Stack (RxJS/Reactor/WebFlux versions):
- Flows reviewed:

## Findings
- [severity] file:line — issue — impact — recommendation

## Strengths
- ...

## Gaps / not verified
- ...
```

## Checklist

### Lifecycle
- [ ] Subscription ownership clear; no leaks.
- [ ] Cancellation propagated; timeouts present.
- [ ] Terminal behavior defined (complete/error).

### Operators
- [ ] `switchMap/concatMap/mergeMap/exhaustMap` choice matches semantics.
- [ ] No nested subscribes.
- [ ] Concurrency bounded.

### Backpressure
- [ ] Buffers bounded; overflow policy explicit.
- [ ] Slow consumer handling defined.
- [ ] `collectList`/unbounded aggregation avoided on large/infinite streams.

### Blocking/resource safety
- [ ] No `block()` on event loop.
- [ ] Blocking I/O isolated to `boundedElastic`/adapter.
- [ ] Resources closed with `usingWhen`/`doFinally`/`finalize`/disposal.

### Errors
- [ ] Errors mapped/preserved; no silent swallow.
- [ ] Retries bounded, backoff+jitter, idempotent only.

### Testing/observability
- [ ] Virtual-time tests for async behavior.
- [ ] Cancellation/backpressure/cleanup tested.
- [ ] Metrics/traces/logs present, bounded cardinality, no secrets/PII.
