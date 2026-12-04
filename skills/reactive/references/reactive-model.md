# Reactive Model

## Reactive Streams (JVM)

Interfaces: `Publisher<T>`, `Subscriber<T>`, `Subscription`, `Processor<T,R>`.

Rules:
- `Subscriber.onSubscribe(subscription)` before other signals.
- Demand via `Subscription.request(n)`; `n > 0`.
- Publisher may emit up to requested demand (backpressure).
- Signals: `onNext* (onError | onComplete)?` terminal, mutually exclusive.
- `cancel()` stops signals; subscriber must be prepared for in-flight signals.
- No `null` signals.

## RxJS model

- `Observable` is lazy (cold by default): work starts on subscribe.
- `Observer`: `next`, `error`, `complete`.
- `Subscription`: `unsubscribe()`.
- `Subject` is hot/multicast and also an Observer.
- No built-in demand/backpressure protocol; use operator strategies.

## Cold vs hot

| Type | Behavior | Examples |
|---|---|---|
| Cold | new execution per subscriber | HTTP request Observable, `Flux.defer`, `Mono.fromCallable` |
| Hot | shared live source | DOM events, `Sinks.many().multicast()`, `Subject`, Kafka consumer stream |
| Warm/cached | replayed to late subscribers | `shareReplay`, `cache`, `replay().refCount()` |

## Backpressure

- Reactor: demand-driven; respect `request(n)`.
- RxJS: no demand; apply `throttle`, `audit`, `sample`, `buffer`, `window`, `concatMap`, `exhaustMap`, or external queue.
- Dropping is a product decision: log/metric and make visible.

## When to use reactive

Use when:
- many concurrent I/O-bound operations;
- streaming/SSE/WebSocket/event pipelines;
- composition of async events with cancellation;
- backpressure-aware data flow.

Avoid when:
- simple blocking request/response with small scale;
- team cannot operate reactive complexity;
- blocking dependencies dominate and cannot be isolated.

Virtual threads (Java 21+) can simplify blocking I/O without reactive complexity; reactive still wins for stream composition and backpressure.
