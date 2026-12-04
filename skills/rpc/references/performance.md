# Performance

## Measure

- Benchmark serialization, handler, and end-to-end latency.
- Profile CPU/allocations; inspect payload sizes.

## Common wins

- Reuse channels/connections.
- Avoid per-request client/channel creation.
- Paginate or stream large responses.
- Compress large payloads selectively.
- Keep hot-path protos small.
- Batch where it reduces overhead without harming latency.

## Avoid

- N+1 RPC calls behind one endpoint (use aggregate/batch).
- Large repeated nested objects.
- Synchronous blocking in async server.
- Excessive interceptors/allocations in hot path.

## Limits

- Max message size.
- Concurrency limits.
- Keepalive tuned to infra (not too aggressive).
