---
name: reactive
description: "Senior reactive programming guidance for architecting, reviewing, and refactoring asynchronous event-driven systems with RxJS and Spring WebFlux/Project Reactor: reactive streams, backpressure, concurrency operators, schedulers, resource safety, testing, and observability. Use when working with observables, reactive streams, WebFlux, Reactor, RxJS, or reactive refactoring."
---

# Reactive Programming

Senior guidance for designing, reviewing, and refactoring reactive systems. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Justify reactive.** Use reactive for streaming, backpressure, high fan-out, event composition, or end-to-end non-blocking I/O. Prefer simpler imperative/virtual-thread code for straightforward blocking CRUD.
2. **Detect stack and versions.** Identify RxJS major, Angular/NestJS usage, Reactor/Spring Boot/WebFlux, R2DBC/WebClient, and test libs. `scripts/detect-reactive-stack.sh` can help.
3. **Model the lifecycle.** Define source (cold/hot), subscription ownership, terminal signals, cancellation, timeout, and retry policy.
4. **Choose operators by semantics.** Mapping choice is behavior: cancel, queue, run concurrently, or ignore while busy.
5. **Never block the event loop.** No JDBC/blocking I/O on Netty/event-loop threads. Isolate unavoidable blocking with bounded adapters (`boundedElastic`/worker) and measure.
6. **Make backpressure explicit.** Bounded buffers, prefetch, concurrency limits, overflow strategy, sampling/windowing, or load shedding. RxJS has no Reactive Streams demand; control rate deliberately.
7. **Protect resources.** Dispose subscriptions, close streams/connections/buffers, use `takeUntil`/`using`/`usingWhen`/`doFinally`/`finalize`, and handle graceful shutdown.
8. **Errors are stream values.** Map at boundaries, preserve cause, retry only idempotent operations with backoff+jitter, and never swallow terminal errors.
9. **Test with virtual time.** RxJS `TestScheduler`/marbles; Reactor `StepVerifier`/`TestPublisher`/virtual time. No sleeps.
10. **Review is read-only by default.** Refactors require explicit scope, behavior-preserving tests, measurement, and rollback.

## Mode

| Mode | Goal | Default |
|---|---|---|
| Architect | Define boundaries, contracts, delivery semantics, resilience | no code mutation |
| Review | Audit correctness, backpressure, blocking, leaks, tests | read-only |
| Refactor | Migrate incrementally to safer reactive composition | explicit scope + tests |

## Reactive model

- **Reactive Streams:** `Publisher` -> `Subscriber` with `Subscription.request(n)` and `cancel()`. Demand drives backpressure.
- **Signals:** `onNext* (onError | onComplete)?`; terminal signals are exclusive.
- **Cold vs hot:** cold starts per subscriber; hot shares a live source and may drop late subscribers.
- **Unicast vs multicast:** `Flux`/Observable can model either; be explicit with `share`/`shareReplay`/`Sinks`.
- Details: `references/reactive-model.md`.

## Operator semantics

| Need | RxJS | Reactor | Caveat |
|---|---|---|---|
| Cancel previous | `switchMap` | `flatMap` + cancel pattern / `switchMap` equivalent design | good for latest-only queries |
| Preserve order, one at a time | `concatMap` | `concatMap` | backpressure-friendly queue |
| Concurrent, no order guarantee | `mergeMap` | `flatMap` | bound concurrency |
| Concurrent, preserve order | `concatMap`+map patterns | `flatMapSequential` | buffer/ordering cost |
| Ignore while busy | `exhaustMap` | gate with state/operator | good for submit buttons |
| Side effect per item | `tap`/`doOnNext` | `doOnNext` | no blocking side effects |

Rules:
- Never nest `subscribe()` inside `subscribe()`.
- Keep pipelines pure; isolate side effects in `tap`/`doOn*`.
- Bound concurrency (`mergeMap(fn, n)`, `flatMap(fn, n)`).

## Backpressure

- Prefer pull/request-based flow end to end.
- Bound buffers; choose overflow policy: error, drop, latest, or controlled buffer.
- Use `limitRate`, `prefetch`, `buffer`/`window`, `sample`/`throttle`, and batch size.
- For RxJS consumers, use `switchMap`, `exhaustMap`, `throttleTime`, `auditTime`, `bufferTime`, or queueing with explicit limits.
- Load-shed at the edge (429/503/timeout) instead of unbounded memory growth.
- Details: `references/backpressure.md`.

## Concurrency and schedulers

- **RxJS:** `observeOn`/`subscribeOn`/`asyncScheduler`; avoid `zip`/combination pitfalls with same scheduler as needed; keep UI updates on the right context.
- **Reactor:** `subscribeOn` affects subscription chain; `publishOn` affects downstream execution. Use `boundedElastic` only for legacy blocking I/O; never `parallel()` for blocking.
- Do not use `block()` in reactive request paths (`Schedulers.isInNonBlockingThread()` guards).
- Propagate context (`Reactor Context`, MDC/OTel bridge) explicitly.
- Details: `references/concurrency.md`.

## Resource safety

- Every subscription must have an owner and disposal path.
- RxJS: `takeUntilDestroyed()`, `AsyncPipe`, `Subscription.add()`, `finalize`/`takeUntil`.
- Reactor: `usingWhen` for resources, `doFinally` for cleanup, `timeout`, cancel propagation, `DataBufferUtils.release()`.
- Close files, DB cursors/clients, HTTP bodies, WebSocket sessions, and schedulers.
- Retries must not duplicate side effects; use idempotency/outbox.
- Details: `references/resource-safety.md`.

## RxJS

- Prefer `AsyncPipe` in Angular templates; avoid manual `subscribe` when possible.
- Use Subjects intentionally: `Subject` for events, `BehaviorSubject` for current state (with care), `ReplaySubject` bounded.
- Share with `shareReplay({bufferSize:1, refCount:true})` unless deliberate caching.
- Handle errors inside inner streams when outer stream must survive.
- Details: `references/rxjs.md`.

## Spring WebFlux / Reactor

- `Mono` for 0..1, `Flux` for 0..N.
- Controllers return `Mono`/`Flux`; never block.
- `WebClient` for non-blocking HTTP; configure timeouts, retries, and connection pool.
- R2DBC/Reactive repositories for DB; do not mix JDBC blocking drivers on event loop.
- Use `StepVerifier` and BlockHound in tests.
- Details: `references/reactor-webflux.md`.

## Architecture

- Events are facts; commands are requests. Version schemas and keep contracts explicit.
- Define delivery semantics: at-most-once, at-least-once, effectively-once (idempotent consumer/outbox).
- Handle ordering/partitioning; avoid assuming global order.
- Use outbox/inbox for DB+message consistency.
- Apply resilience: timeout, retry, circuit breaker, bulkhead, DLQ.
- Details: `references/architecture.md`.

## Refactoring

1. Characterize current behavior with tests.
2. Pick boundary: API edge, message consumer, or UI stream.
3. Remove nested subscribes/blocking calls.
4. Introduce operators with correct semantics.
5. Add backpressure, timeout, cancellation, and cleanup.
6. Measure latency/allocations/resource usage.
7. Roll out incrementally with feature flag/canary when risky.
- Details: `references/refactoring.md`.

## Testing and observability

- RxJS: marble tests, `TestScheduler`, fake timers, assert subscriptions.
- Reactor: `StepVerifier.create(...).expectNext...verify()`, `withVirtualTime`, `TestPublisher`, `StepVerifier.Assertions`.
- Assert cancellation, backpressure, and cleanup.
- Metrics: queue depth, dropped items, request latency, retries, subscription count, scheduler queue.
- Tracing/logging: correlate IDs; avoid secrets/PII; bound cardinality.
- Details: `references/testing-observability.md`.

## Anti-patterns

- Nested subscribes / callback hell in reactive code.
- `mergeMap` where `switchMap`/`concatMap`/`exhaustMap` is required.
- Unbounded `buffer`/`shareReplay`/queues.
- `block()` on event loop or in WebFlux controllers.
- Blocking JDBC/file calls on Netty scheduler.
- Swallowing errors (`onErrorResume` to empty without signal).
- Retrying non-idempotent side effects.
- Manual subscribe without disposal.
- Hot source shared without understanding replay/refCount.
- Missing timeouts on remote calls/streams.

## References

- `references/reactive-model.md`
- `references/rxjs.md`
- `references/reactor-webflux.md`
- `references/backpressure.md`
- `references/concurrency.md`
- `references/resource-safety.md`
- `references/architecture.md`
- `references/refactoring.md`
- `references/testing-observability.md`
- `references/audit-checklist.md`
- `scripts/detect-reactive-stack.sh`
