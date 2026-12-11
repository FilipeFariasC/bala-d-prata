# Server-Sent Events in production

SSE is a unidirectional, text-only stream over HTTP using
`Content-Type: text/event-stream`. Browsers expose it through `EventSource`,
which reconnects automatically.

## Wire format

Each event is a set of lines terminated by a blank line:

```text
id: 1042
event: order.updated
retry: 5000
data: {"id":"ord_123","status":"PAID"}
data: {"detail":"second line"}

: keep-alive

```

Rules:

- Fields: `id`, `event`, `data`, `retry`; lines starting with `:` are comments.
- Multiple `data:` lines are concatenated with newlines.
- Payload is UTF-8 text. Base64/JSON encode binary data if needed.
- `retry` is a client hint in milliseconds; use jitter client-side to avoid
  synchronized reconnects.
- Comment heartbeats keep idle connections alive and defeat proxy buffering.
- Do not send custom headers on browser `EventSource`; use cookies or a
  short-lived ticket if a header is impossible.

## Authentication and CORS

- Authenticate the initial GET and every reconnect.
- Prefer `HttpOnly`/`Secure`/`SameSite` cookies; if a query ticket is necessary,
  make it short-lived, single-use where possible, and redact it from logs.
- Configure CORS explicitly for cross-origin `EventSource`; avoid wildcard
  origins with credentials.
- Authorize per event stream/topic; do not rely on obscurity of the URL.
- Do not expose SSE endpoints through caches that store authenticated responses.

## Last-Event-ID reconnection

- Every durable event gets an `id:` that is opaque to clients and monotonic per
  stream/channel.
- `EventSource` sends `Last-Event-ID` on reconnect. Fetch-based clients must set
  the header manually.
- Server keeps a bounded replay log/keyed offset per channel and tenant.
- Resume from the requested id; if it is too old or unknown, send a resync
  signal or full snapshot with a new id.
- Make consumers idempotent by event id so replay does not duplicate effects.
- Re-authenticate and re-authorize on resume; do not trust the old connection.
- Bound replay count/duration to protect storage and CPU.

Example fetch-style reconnect:

```js
const response = await fetch("/stream/orders", {
  headers: lastId ? { "Last-Event-ID": lastId } : {},
  signal: controller.signal,
});
```

## Connection behavior

- `EventSource` reconnects automatically unless the server returns `204 No
  Content`; use that intentionally to stop retries.
- Treat non-`200`/`206` responses as failures; send safe problem details for
  auth/validation errors where supported.
- Set `retry:` sparingly; clients should still apply exponential backoff and
  jitter.
- `Cache-Control: no-cache`, `no-transform`, and proxy-specific buffering
  headers such as `X-Accel-Buffering: no` help prevent delayed delivery.
- Flush/commit each event at the application layer; verify through the actual
  proxy chain.

## Backpressure and ordering

- Use a bounded per-connection queue. Choose drop/coalesce/snapshot/close policy
  per event class.
- Preserve event order within a channel; do not assume global order across
  channels.
- Track queue depth, event age, drops, and replay gaps.
- Do not let one slow client block the publisher or other subscribers.

## Client patterns

- Use `EventSource` for simple browser streams; handle `open`, `error`, named
  events, and `message`.
- Parse `id` and `event` fields into domain events; deduplicate by id.
- On `error`, inspect `readyState`; rely on automatic reconnect but add your own
  backoff/jitter when using fetch.
- Cancel/abort streams when components unmount or users navigate away.
- Never place tokens in URLs that will be logged or cached.

## Checklist

- [ ] `Content-Type: text/event-stream`, UTF-8, blank-line delimiters.
- [ ] Auth on connect and reconnect; per-channel authorization.
- [ ] `id:` values and bounded `Last-Event-ID` replay implemented.
- [ ] Gap/resync/snapshot behavior documented and idempotent.
- [ ] `retry`/client backoff with jitter; `204` used deliberately.
- [ ] Heartbeat comments and proxy buffering disabled/verified.
- [ ] Bounded queues and slow-consumer policy in place.
- [ ] CORS/TLS/cookies configured safely; no query-string secrets.
- [ ] Tests cover reconnect, replay, gaps, auth expiry, and slow consumers.
