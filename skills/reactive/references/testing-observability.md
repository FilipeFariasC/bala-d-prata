# Testing and Observability

## RxJS tests

- Use `TestScheduler` for virtual time.
- Test values, errors, completion, and subscription timing.
- Avoid sleeps; use marbles or fake timers.

```ts
testScheduler.run(({ cold, expectObservable }) => {
  const source = cold('-a-b-|');
  expectObservable(source.pipe(map(x => x.toUpperCase()))).toBe('-A-B-|');
});
```

## Reactor tests

- `StepVerifier` for signals, backpressure, context, and cancellation.
- `StepVerifier.withVirtualTime()` for delays/retries.
- `TestPublisher` for controlled emission/failure.
- Use BlockHound to detect blocking.

## What to test

- happy path and empty
- error mapping and recovery
- timeout/cancellation
- backpressure/overflow behavior
- retries are bounded and idempotent
- resource cleanup on complete/error/cancel
- concurrency limit/order semantics

## Observability

- Metrics: request rate, latency, in-flight, queue depth, dropped items, retries, timeouts.
- Tracing: propagate correlation/trace IDs through reactive context.
- Logging: structured, no secrets/PII, include signal/cause; debug logs sampled.
- Reactor: `checkpoint()` sparingly; avoid production `Hooks.onOperatorDebug()`.

## Production safety

- bounded buffers/queues
- health/readiness for consumers
- graceful shutdown drains/cancels safely
- rate limits and payload limits on ingress streams
