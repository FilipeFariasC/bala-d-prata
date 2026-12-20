---
name: realtime-streams
description: "Implements and reviews production WebSocket, Server-Sent Events (SSE), and streaming HTTP endpoints: handshake and upgrade authentication, frame handling, heartbeats, backpressure and slow-consumer policies, SSE Last-Event-ID reconnection, client reconnect/resume patterns, and pub/sub scaling with bounded fanout. Use when designing, implementing, auditing, or troubleshooting realtime streams and event delivery."
---

# Realtime Streams

Senior guidance for implementing and reviewing WebSocket, Server-Sent Events
(SSE), and streaming HTTP endpoints. A stream is a long-lived resource with
lifecycle, authorization, flow control, and failure semantics—not a faster
request/response call.

## Scope decision

This is intentionally **one skill** with protocol references, not four skills
for WebSocket, SSE, streaming HTTP, and pub/sub.

- Shared concerns dominate: connection authentication, heartbeats, timeouts,
  backpressure, slow consumers, reconnect/resume, observability, and audit
  criteria apply to every transport. Security controls belong to `security`;
  personal data on streams (payloads, replay captures) belongs to `privacy`.
- Splitting would duplicate those rules across four skills and make agent
  routing ambiguous for requests that simply say “realtime” or “push updates”.
- Protocol-specific mechanics are isolated in `references/` so the top level
  stays comparable and scannable.
- Tradeoff: less detail per protocol in the main file. This is mitigated by
  focused references and cross-links.
- If one transport becomes the dominant surface with a distinct operational
  model, extract it later based on evidence, not anticipation.

## Operating contract

1. **Choose the transport deliberately.** Match directionality, browser
   constraints, proxy behavior, and delivery guarantees to the use case.
2. **Authorize the connection and each subscription.** Authentication at
   handshake is necessary but not sufficient for channel/event access.
3. **Bound every stream.** Limit frames, messages, queues, subscriptions,
   connection counts, and lifetime.
4. **Make liveness explicit.** Use protocol-appropriate heartbeats and missed
   heartbeat thresholds; account for proxy idle timeouts.
5. **Handle slow consumers.** Choose a drop/buffer/close policy per event class;
   never let one client grow memory without limit.
6. **Design reconnection and resume.** Clients reconnect; servers must make
   replay, gaps, and deduplication explicit.
7. **Scale fanout through pub/sub.** Keep connection state thin and use a broker
   or shard-local hub for distribution.
8. **Preserve ordering where required.** Partition by a stable key; do not
   assume global ordering across topics or regions.
9. **Observe the stream lifecycle.** Track connections, queue depth, drops,
   reconnect rates, resume gaps, and broker lag.
10. **Audit with evidence.** Findings cite `file:line`, risk, minimal fix, and
    verification.

## Protocol selection

| Need | Preferred | Notes |
|---|---|---|
| Browser-only server-to-client updates | **SSE** | `EventSource` auto-reconnect, text only, GET-oriented |
| Bidirectional low-latency messaging | **WebSocket** | Upgrade handshake, frames, client messages |
| Large payloads or API response streaming | **Streaming HTTP** | Chunked/NDJSON/multipart; request/response lifecycle |
| Unidirectional server fanout inside services | **SSE or streaming HTTP** | Simpler proxies and load balancers than WS |
| Many publishers/consumers across instances | **Pub/sub + transport** | Broker handles fanout; transport handles delivery |

Prefer the simplest transport that satisfies the requirement. Do not use
WebSockets for one-way notifications unless bidirectional semantics are needed.

## Standards and versions

- WebSocket: RFC 6455 handshake, framing, control frames, status codes.
- HTTP semantics/message framing: RFC 9110/9112; chunked transfer and trailers.
- SSE: WHATWG HTML Living Standard `text/event-stream` and `EventSource`.
- Pub/sub: broker-specific contracts (Redis, NATS, Kafka, etc.) with documented
  delivery and ordering guarantees.
- Verify client and framework APIs against installed versions rather than
  copying examples from memory.

## Handshake and upgrade authentication

Applies to WebSocket upgrades and SSE/streaming requests alike.

- Authenticate before establishing the long-lived stream; re-check expiry and
  authorization on reconnect and subscription changes.
- Validate `Origin` for WebSocket upgrades to prevent cross-site WebSocket
  hijacking; same-origin policy does not protect WS handshakes.
- Prefer cookies with `Secure`, `HttpOnly`, `SameSite` or short-lived tokens in
  the handshake. Browser `EventSource`/WebSocket cannot set arbitrary headers.
- Avoid long-lived secrets in query strings; if a ticket is unavoidable, make
  it short-lived, single-use where possible, and redact it from logs.
- Negotiate subprotocols explicitly; reject unknown required subprotocols.
- Apply CORS deliberately for SSE/fetch streams; do not use wildcard origins
  with credentials.
- Bind the connection to a principal, tenant, and set of allowed topics; store
  them in the connection context.

```http
GET /stream/orders HTTP/1.1
Host: api.example.com
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==
Sec-WebSocket-Version: 13
Sec-WebSocket-Protocol: orders.v2
Origin: https://app.example.com
Cookie: session=...
```

## Frame and message handling

- Enforce maximum frame size, maximum message size, maximum assembled message
  size, and maximum number of fragments.
- Validate messages against a schema at the boundary; unknown versions should
  fail with a documented close/error code.
- Never block the event loop with per-message synchronous I/O; hand off to a
  bounded worker or service layer.
- Handle control frames (`ping`, `pong`, `close`) separately from application
  messages.
- Use compressed frames only with explicit size limits; compression can amplify
  small payloads and CPU cost.
- Treat client-to-server frames as untrusted: no eval, no raw SQL, no internal
  object paths, no unvalidated topic names.
- Close with meaningful, documented codes and safe reason text.

## Heartbeats and timeouts

- WebSocket: use protocol ping/pong (or framework equivalent) from the server;
  treat missed pongs as a liveness failure.
- SSE: send periodic comment lines (for example `: keep-alive\n\n`) and set
  `retry:` guidance where appropriate.
- Streaming HTTP: emit heartbeat chunks or comments if proxies might idle-time
  out.
- Configure load balancers and proxies to allow the stream lifetime; align
  idle timeouts with heartbeat intervals.
- Use deadlines for downstream calls made on behalf of a stream event.
- On shutdown, send a close/end signal and allow clients to reconnect elsewhere
  instead of dropping silently.

## Backpressure and slow consumers

Every connection gets a bounded queue. Define policy per event class:

| Policy | Use | Cost |
|---|---|---|
| Drop oldest | Live telemetry where only latest matters | gaps |
| Coalesce latest | Price/ticker updates | loses intermediate values |
| Buffer with cap | Short bursts requiring replay bounded in time | memory/latency |
| Snapshot + delta | Stateful UI streams | complexity |
| Close with backpressure code | Consumer cannot keep up | client reconnect |

- Track queue depth, high-water marks, and enqueue latency.
- Apply per-client and per-tenant limits; one slow tenant must not starve others.
- Propagate pressure upstream where the broker supports it; do not hide lag.
- Never await an unbounded consumer inside a broadcast loop.
- Test with deliberately slow consumers and verify memory stays bounded.

Details: `references/backpressure-and-scaling.md`.

## Reconnection and resume

- Assume clients disconnect. Provide documented reconnect behavior and jitter
  to avoid thundering herds.
- **SSE:** emit `id:` values; clients send `Last-Event-ID` on reconnect and the
  server resumes from a bounded event log/offset.
- **WebSocket:** use explicit resume tokens/cursors for sessions that require
  continuity; otherwise accept snapshot-on-reconnect.
- Detect gaps: if the requested offset is expired or invalid, return a
  resynchronize signal or full snapshot rather than silently continuing.
- Make event handling idempotent by event id so replay does not duplicate side
  effects.
- Re-authorize on resume; do not trust a stale connection identity.
- Bound replay duration and volume to protect storage and CPU.

## Pub/sub and scaling

- Keep connection state thin; use a broker or sharded hub for fanout.
- Choose delivery semantics explicitly: at-most-once, at-least-once, or
  effectively-once with idempotent consumers/outbox.
- Partition by a stable key (tenant/user/entity) when ordering matters.
- Avoid global ordering claims across partitions or regions.
- Use consumer groups/offsets for replay; document retention and lag limits.
- Use sticky routing only when local state requires it; prefer shared state for
  resilience.
- Apply quota and rate limits before publishing into the fanout path.
- Isolate tenants with topic naming, authz, and per-tenant limits.

Details: `references/backpressure-and-scaling.md`.

## Client patterns

- WebSocket clients: reconnect with exponential backoff + jitter, track
  sequence/resume tokens, close cleanly on unload, handle offline/online.
- `EventSource` clients: rely on automatic reconnect, handle `error` and `open`,
  parse named events, and deduplicate by event id.
- Fetch-based SSE: read the stream with `ReadableStream`, handle abort, and
  parse lines manually; set `Last-Event-ID` on reconnect.
- Streaming HTTP clients: cancel/abort when no longer needed; handle partial
  responses and mid-stream errors.
- Normalize incoming events into domain events; do not expose raw frames to UI
  components.
- Avoid reconnect storms: jitter, cap attempts, exponential backoff, and
  server-provided `retry` where supported.

## Security

- TLS everywhere (`wss`, `https`); reject mixed-content browser streams.
- Authorize every subscribe/unsubscribe and every client-to-server message.
- Validate topic/channel names; never derive broker topics from raw user input.
- Prevent cross-site WebSocket hijacking with `Origin` checks and CSRF-aware
  session design.
- Redact tokens from logs, traces, metrics, and error messages.
- Apply CSP `connect-src` for browser clients.
- Enforce message size, rate, and connection concurrency limits per principal.
- Treat event payloads as untrusted output in UIs; encode before rendering.
- Protect broker/admin endpoints; least-privilege credentials; no secrets in
  repositories or client bundles.

## Observability and testing

Metrics:

- active connections, new/closed rate, close reasons;
- messages in/out, bytes in/out, frame size distribution;
- queue depth, high-water events, dropped/coalesced counts;
- pings missed, reconnect rate, resume success/gap rate;
- broker lag, publish failures, subscription count;
- authz denials and validation failures.

Testing:

- handshake authz: missing/invalid credentials, wrong origin, expired session;
- reconnection: forced disconnect, `Last-Event-ID`, expired cursor, dedupe;
- backpressure: slow consumer with bounded memory and deterministic drops;
- ordering: partition-key ordering and gap detection;
- failure: broker down, proxy timeout, malformed frames, oversized messages;
- load: fanout to many consumers with per-tenant fairness.

Use virtual time/fakes where possible; no production data in local tests.

## Patterns

| Pattern | Use | Boundary |
|---|---|---|
| Connection registry | Track authenticated connections/subscriptions | Edge service |
| Subscription hub | Fanout to local subscribers | Edge ↔ broker |
| Bounded queue | Slow-consumer protection | Per connection |
| Heartbeat monitor | Liveness detection | Transport layer |
| Resume log/event id | Replay after reconnect | Event store/broker |
| Snapshot + delta | Fast resync after gaps | Service/client contract |
| Pub/sub bridge | Scale across instances | Broker adapter |
| Backpressure policy | Drop/coalesce/buffer/close decision | Per event class |
| Per-tenant topic | Isolation and quota | Broker naming/authz |
| Idempotent consumer | Replay-safe processing | Application layer |

## Anti-patterns

- Authenticating once at connect and never re-checking subscriptions.
- Unbounded per-connection queues or global broadcasts to all clients.
- Treating WebSocket/SSE as reliable exactly-once delivery.
- Using query-string secrets or logging handshake URLs with tokens.
- No heartbeat, or heartbeat interval longer than proxy idle timeout.
- Silent reconnect without resume/gap handling or deduplication.
- Assuming global message order from a partitioned broker.
- Sending raw database entities or internal errors over the stream.
- Blocking the event loop with synchronous I/O per message.
- Reconnect storms without jitter and backoff.
- Streaming HTTP without abort handling or trailers/status awareness.

## Audit checklist

- [ ] Transport choice matches directionality and browser/proxy constraints.
- [ ] Handshake/upgrades authenticated; `Origin` and subprotocol checks present.
- [ ] No long-lived secrets in URLs; handshake URLs redacted from logs.
- [ ] Subscriptions and client messages authorized per principal/tenant.
- [ ] Frame/message/queue/connection limits defined and enforced.
- [ ] Heartbeats and timeouts aligned with proxy/load-balancer settings.
- [ ] Slow-consumer policy explicit and bounded; metrics exist.
- [ ] SSE `id`/`Last-Event-ID` or WebSocket resume tokens implemented with gap
      handling and bounded replay.
- [ ] Pub/sub delivery, ordering, partitioning, retention, and lag documented.
- [ ] Clients reconnect with jitter, deduplicate by id, and clean up on unload.
- [ ] TLS, CORS, CSP, and broker credentials secure; no secrets in clients.
- [ ] Tests cover authz, reconnect, resume, backpressure, malformed input, and
      broker failure.
- [ ] Observability covers connections, queues, drops, reconnects, and lag.

## Audit output format

Findings must be grouped by **Blocking**, **Warning**, and **Suggestion**.
Each finding cites a file and line, explains risk and evidence, and gives the
smallest practical fix and verification.

```markdown
## Summary
Scope, transports reviewed, and overall stream readiness.

## Findings

### [Blocking] Title
- File: `path/to/file:line`
- Risk: concrete security, correctness, or availability impact.
- Evidence: handshake,frame,config,trace, or test result.
- Minimal fix: smallest change that resolves the finding.
- Verification: command, test, or trace proving the fix.

### [Warning] Title
- File: `path/to/file:line`
- Risk:
- Evidence:
- Minimal fix:
- Verification:

### [Suggestion] Title
- File: `path/to/file:line`
- Risk:
- Evidence:
- Minimal fix:
- Verification:

## Assumptions and open questions

## Validation performed
Commands, tests, and evidence.

## Residual risk
Accepted risk, owner, review date.
```

## Scripts

`scripts/check-realtime-streams-skill.sh` is an offline structural check.

```sh
sh scripts/check-realtime-streams-skill.sh
```

## References

- `references/websockets.md` — upgrade, frames, close codes, ping/pong, client
  hazards.
- `references/sse.md` — event format, `Last-Event-ID`, `retry`, proxy buffering.
- `references/streaming-http.md` — chunked/NDJSON/multipart, cancellation,
  trailers.
- `references/backpressure-and-scaling.md` — queues, slow consumers, pub/sub,
  ordering, fanout.
- `reactive` — operator semantics and end-to-end demand handling.
- `web-backend` — application boundaries, validation, security, testing.
- `devsecops` / `cloud-security` — broker, network, and credential hardening.
