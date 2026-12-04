# Reactor and Spring WebFlux

## Types

- `Mono<T>`: 0..1.
- `Flux<T>`: 0..N.
- Never return `null` from reactive pipelines; use `Mono.empty()`.

## Core operators

- Transform: `map`, `flatMap`, `flatMapSequential`, `concatMap`, `collectList`, `flatMapIterable`.
- Filter: `filter`, `take`, `takeUntil`, `distinct` (careful memory).
- Combine: `zip`, `merge`, `concat`, `switchIfEmpty`, `defaultIfEmpty`.
- Errors: `onErrorMap`, `onErrorResume`, `onErrorReturn`, `timeout`, `retryWhen`.
- Side effects: `doOnNext`, `doOnError`, `doFinally`, `doOnSubscribe`, `doOnCancel`.
- Context: `contextWrite`, `deferContextual`.

## Blocking

- Never `block()` on Netty/event-loop thread.
- For unavoidable blocking: `Mono.fromCallable(...).subscribeOn(Schedulers.boundedElastic())`.
- Use BlockHound in tests to catch accidental blocking.

## Schedulers

| Scheduler | Use |
|---|---|
| `parallel()` | CPU-bound non-blocking work |
| `boundedElastic()` | legacy blocking I/O, bounded |
| `single()` | single-thread serialized work |
| `immediate()` | current thread |

`publishOn` switches downstream scheduler; `subscribeOn` influences source subscription.

## WebFlux

- Annotated controllers or functional endpoints return `Mono`/`Flux`.
- Use `WebClient` with timeout, response status handling, and bounded retries.
- SSE: `MediaType.TEXT_EVENT_STREAM`; handle cancel/disconnect.
- WebSocket: manage session lifecycle, backpressure, authz.

## Data

- Prefer R2DBC/reactive drivers.
- Avoid mixing JPA/JDBC in reactive request path.
- Release `DataBuffer` when manually handling (`DataBufferUtils.release`).

## Testing

```java
StepVerifier.create(service.call())
  .expectNext(value)
  .verifyComplete();

StepVerifier.withVirtualTime(() -> service.retrying())
  .thenAwait(Duration.ofSeconds(10))
  .expectNext("ok")
  .verifyComplete();
```

Use `TestPublisher` for controlled sources; assert cancel with `thenCancel()`.
