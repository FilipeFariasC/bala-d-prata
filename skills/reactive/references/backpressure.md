# Backpressure

## Problem

Fast producer + slow consumer => memory growth, latency collapse, or dropped data.

## Reactor strategies

- `request(n)`: natural demand.
- `onBackpressureBuffer(max, onOverflow, strategy)`: bounded; define overflow.
- `onBackpressureDrop(consumer)`: drop newest/excess with metric.
- `onBackpressureLatest()`: keep latest.
- `onBackpressureError()`: fail fast.
- `limitRate(prefetch, lowTide)`: tune request batches.
- `flatMap(fn, concurrency, prefetch)`: bound in-flight work.

## RxJS strategies

RxJS lacks demand protocol. Use:
- `concatMap` (natural queue, one at a time)
- `exhaustMap` (ignore while busy)
- `throttleTime`/`auditTime`/`sampleTime` (rate control)
- `bufferTime`/`bufferCount`/`window*` (batching)
- bounded queue in application code (explicit drop policy)

## Design choices

| Strategy | When | Risk |
|---|---|---|
| Buffer | temporary bursts, bounded | OOM if unbounded |
| Drop | lossy telemetry/UI updates | data loss |
| Latest | only newest matters | intermediate loss |
| Conflate/sample | UI/metrics | reduced fidelity |
| Fail/429/503 | protect system | client retries needed |

## Checklist

- [ ] buffer sizes bounded
- [ ] concurrency bounded
- [ ] overflow policy explicit
- [ ] dropped/overflow events metered
- [ ] timeouts and cancellation present
- [ ] consumer slowness visible in metrics
