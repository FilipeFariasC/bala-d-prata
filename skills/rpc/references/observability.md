# Observability

## Metrics

- Request count by service/method/status.
- Latency histogram by method.
- In-flight requests/streams.
- Message size/count for streams.
- Retry/timeout/cancellation counts.

## Tracing

- Propagate trace context metadata.
- Span per RPC; include peer/service/method/status.
- Record deadline, retry attempts, stream events at useful granularity.

## Logging

- Structured logs with correlation/trace IDs.
- Log method, status, duration, caller identity (safe), tenant (if applicable).
- No payload/metadata secrets by default.

## SLOs

- Availability and p95/p99 latency per critical method.
- Error budget alerts.
- Low-cardinality labels only.
