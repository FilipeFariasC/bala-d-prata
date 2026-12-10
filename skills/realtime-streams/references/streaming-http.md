# Streaming HTTP endpoints

Streaming HTTP keeps a normal request/response lifecycle while sending the body
incrementally. Use it for large exports, logs, NDJSON event feeds, AI/LLM token
streams, and multipart progress.

## When to use

- One-way response streaming: SSE, chunked JSON, NDJSON, CSV, or multipart.
- Request streaming: large uploads processed incrementally.
- Full duplex with client messages: prefer WebSocket; do not emulate it with
  two HTTP streams unless constraints require it.

## Wire formats

| Format | Content-Type | Use |
|---|---|---|
| NDJSON | `application/x-ndjson` | One JSON object per line |
| Chunked JSON array | `application/json` | Streamed array with delimiters |
| SSE | `text/event-stream` | Browser auto-reconnect events |
| Multipart | `multipart/x-mixed-replace` or `multipart/mixed` | Mixed or replaceable parts |
| Octet stream | `application/octet-stream` | Files/downloads |

Rules:

- Set content type explicitly; do not rely on sniffing.
- Include charset for text formats where applicable.
- Define framing and a terminal signal (end of body, sentinel event, or trailer).
- Avoid ambiguous partial JSON; prefer line-delimited objects or SSE.
- Avoid `Transfer-Encoding` manipulation by intermediaries; let the framework
  handle chunking.

## Error semantics

- Once headers and body start, the HTTP status cannot change. Decide auth,
  validation, and authorization before streaming.
- For mid-stream failures, use a documented in-band error frame/event, trailers
  where supported, or connection close with a clear client-side signal.
- Do not silently truncate; send an explicit error or completion marker.
- Maintain safe error bodies: no stack traces, SQL, tokens, or internal paths.
- Log with correlation ids and redact sensitive payload data.

## Backpressure and cancellation

- Respect the writable stream's drain/backpressure signal; pause the source
  instead of buffering without limit.
- Use bounded buffers with explicit high-water marks and drop/error policies.
- Propagate client abort/cancellation to the source; release DB cursors, file
  handles, and upstream streams in `finally`/`doFinally` equivalents.
- Set timeouts for slow reads/writes and downstream calls.
- Do not hold a worker/thread per idle stream when an async/event-loop model is
  available.

## Proxies, buffering, and compression

- Verify the whole path (gateway, CDN, reverse proxy) does not buffer the whole
  response before delivery.
- Disable response compression for latency-sensitive streams or verify chunk
  flush behavior; compression can delay small events.
- Align idle timeouts with heartbeat/chunk intervals.
- Use `Cache-Control: no-store` or `private, no-cache` for personalized streams;
  avoid shared caches storing authenticated bodies.
- Some proxies strip trailers; do not rely on them without verification.

## Request streaming

- Validate content type, size, and upload duration before processing.
- Process chunks incrementally with backpressure; never accumulate unbounded
  data in memory.
- Reject early on auth/validation failures before consuming the full body.
- Make processing idempotent where retries are possible.
- Store uploads outside the webroot with generated names and safe permissions.

## Security

- Authenticate and authorize before starting the stream.
- Treat every chunk/line as untrusted input; schema-validate incrementally.
- No secrets or PII in URLs, query strings, logs, or stream metadata.
- Apply rate limits per principal and per stream.
- Use TLS and appropriate CSP `connect-src` for browser clients.
- Bound output size and duration; prevent infinite streams.

## Observability and testing

Track: active streams, bytes/chunks sent, flush latency, backpressure pauses,
aborts, mid-stream errors, payload size, and duration.

Tests should cover:

- auth failures before streaming starts;
- partial response plus in-band error;
- client abort releasing resources;
- slow consumer with bounded memory;
- proxy buffering verification;
- malformed/invalid chunks and size limits.

## Checklist

- [ ] Correct `Content-Type`, framing, and terminal signal.
- [ ] Auth/validation completed before headers are sent.
- [ ] Mid-stream error format documented and safe.
- [ ] Backpressure honored; bounded buffers; cancellation propagated.
- [ ] Timeouts and proxy buffering verified.
- [ ] No secrets/PII in URLs, logs, or errors.
- [ ] Resource cleanup tested on abort/error.
- [ ] Metrics cover latency, drops, aborts, and errors.
