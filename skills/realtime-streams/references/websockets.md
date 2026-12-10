# WebSockets in production

WebSocket (RFC 6455) provides a full-duplex channel over a single HTTP upgrade.
It is stateful, long-lived, and easy to misuse as “TCP in the browser”.

## Handshake and upgrade

- Client sends `Upgrade: websocket`, `Connection: Upgrade`,
  `Sec-WebSocket-Version: 13`, `Sec-WebSocket-Key`, and optional
  `Sec-WebSocket-Protocol`.
- Server validates the upgrade, authenticates, authorizes the connection, and
  responds `101 Switching Protocols` with `Sec-WebSocket-Accept`.
- Reject with normal HTTP statuses before upgrade: `401`, `403`, `404`, `426`,
  `429`. Do not accept then close for auth failures.
- Validate `Origin` against an allowlist. Same-origin policy does not protect
  WebSocket handshakes; without this check, cross-site pages can open sockets
  using ambient cookies (CSWSH).
- Prefer `Secure`/`HttpOnly`/`SameSite` session cookies or short-lived tickets.
  Browser WebSocket APIs cannot set arbitrary headers. Avoid long-lived tokens
  in query strings; if a ticket is required, make it short-lived, single-use if
  possible, and redact the URL from logs.
- Negotiate subprotocols explicitly (`orders.v2`). Fail closed on unknown
  required versions instead of silently using an old format.
- Bind the connection to principal, tenant, roles, and allowed topics in the
  connection context. Re-check authorization on subscription changes and token
  expiry.

```http
GET /stream HTTP/1.1
Host: api.example.com
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==
Sec-WebSocket-Version: 13
Sec-WebSocket-Protocol: orders.v2
Origin: https://app.example.com
Cookie: session=...
```

## Framing and message handling

- Frames have `FIN`, opcode, mask bit, payload length, and masked payload from
  client to server. Control frames must be small, unfragmented, and handled
  promptly.
- Enforce maximum frame size, maximum assembled message size, maximum fragments,
  and maximum message rate per connection.
- Validate every application message against a versioned schema before business
  processing. Unknown types fail with a documented code.
- Do not block the event loop with per-message synchronous I/O. Hand work to a
  bounded service/worker layer and preserve ordering where required.
- `permessage-deflate` reduces bandwidth but increases CPU and is vulnerable to
  amplification; enable only with explicit limits and measurement.
- Treat payloads as untrusted: no eval, no SQL interpolation, no internal object
  paths, no raw broker topic names from clients.
- Send safe close reasons; never include secrets, stack traces, or internal
  hostnames.

## Liveness

- Use protocol-level `ping`/`pong` (or framework equivalent), not application
  messages, for liveness.
- Server sends ping on an interval shorter than proxy/load-balancer idle timeouts.
  Track missing pongs and close after a bounded threshold.
- Align heartbeat interval, read timeout, and shutdown grace period. Example:
  ping every 25s, close after 2 missed pongs, proxy idle timeout 60s.
- On graceful shutdown, send `close` with `1001` or `1013` and allow reconnect.
- Do not rely on TCP keepalive alone through proxies and NATs.

## Close codes

| Code | Meaning | Use |
|---|---|---|
| `1000` | Normal closure | Client/logout/shutdown |
| `1001` | Going away | Deployment, navigation |
| `1008` | Policy violation | Authz/protocol violation |
| `1009` | Message too big | Size limit exceeded |
| `1011` | Internal error | Server fault, safe reason |
| `1013` | Try again later | Overload/backpressure |
| `4000-4999` | Application | Documented custom codes |

Log close reasons with correlation ids; do not expose internals to clients.

## Reconnect and resume

- Clients reconnect with exponential backoff and jitter; cap attempts and
  respect server-provided hints.
- For streams requiring continuity, issue an opaque resume token or cursor.
  Store a bounded event log keyed by channel/tenant.
- If the cursor is missing/expired, send a snapshot and a new cursor. Make
  event handlers idempotent by event id.
- Re-authenticate on reconnect and re-authorize all subscriptions.
- Avoid thundering herds after an outage: server restart should stagger
  clients via retry hints or jittered client policy.

## Scaling and fanout

- Keep WebSocket nodes stateless where possible: connection registry + pub/sub
  bridge to a broker.
- Use sticky sessions only when unavoidable local state exists; document the
  consequence for failover.
- Partition topics by tenant/user/entity; do not broadcast global events to all
  connections.
- Apply per-connection and per-tenant queue limits; see
  `backpressure-and-scaling.md`.
- Store presence in shared state if it must survive node failover.
- Use `wss://` and configure proxy timeouts for upgrades (`Upgrade`/`Connection`
  headers must be forwarded).

## Security checklist

- [ ] `Origin` allowlist enforced on upgrade.
- [ ] Authentication before `101`; authorization per subscription/message.
- [ ] No long-lived secrets in URLs; handshake URLs redacted.
- [ ] Subprotocol/version negotiated and enforced.
- [ ] Frame/message/rate/connection limits enforced.
- [ ] Ping/pong and proxy timeouts aligned.
- [ ] Close codes and reasons documented and safe.
- [ ] Reconnect/resume re-authenticates and deduplicates.
- [ ] Broker topics and credentials least privilege.
