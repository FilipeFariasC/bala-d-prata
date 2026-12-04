# Streaming

## Choosing stream type

- Server streaming: list/export/feed/progress.
- Client streaming: upload/chunks/aggregate.
- Bidi: interactive session, duplex workflow.
- Unary: default when not needed.

## Flow control

- gRPC uses HTTP/2 flow control; still bound app-level buffers.
- Do not call blocking writes without observing backpressure.
- Limit in-flight messages and per-message size.

## Lifecycle

- Handle client cancel, server cancel, half-close.
- Clean up resources on completion/error/cancel.
- For long streams, send keepalive/heartbeats as needed.

## Reliability

- Define ordering and duplicate semantics.
- For resumable streams: cursor/offset/token.
- Reconnect with backoff+jitter; do not stampede.

## Payloads

- Bound max message size.
- Chunk large data; checksum when integrity matters.
- Avoid per-message expensive setup.
