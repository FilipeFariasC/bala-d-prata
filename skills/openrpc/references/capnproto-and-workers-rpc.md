# Cap'n Proto and Cloudflare Workers RPC

## Cap'n Proto

Cap'n Proto RPC is a distributed-capability protocol:

- interfaces and object references are capabilities;
- capabilities carry permission to call them;
- promise pipelining avoids round-trips without replacing object-oriented APIs;
- disconnects invalidate capabilities and require lifecycle handling.

Design rules:

- Do not build singleton-ish path APIs merely to avoid round-trips; let
  capability references express object identity/permission.
- Reserve schema ordinals; do not reuse them.
- Treat capability transfer as security boundary.
- Handle disconnection, cancellation, and per-client object cleanup.
- Layer TLS when confidentiality is required; Cap'n Proto itself does not
  specify encryption.
- Do not assume object references can be persisted or shared beyond their
  lifecycle unless protocol capabilities support it.

## Cloudflare Workers RPC

Cloudflare Workers RPC is JavaScript-native and platform-specific:

- callers use service bindings to Workers/Durable Objects in the same account;
- exposed methods live on `WorkerEntrypoint` subclasses;
- objects callable over RPC may extend `RpcTarget`;
- returned functions become stubs calling back to the origin;
- streams, `Request`, and `Response` have special platform support;
- calls are asynchronous and return custom thenables that support pipelining.

Rules:

- Keep compatibility dates/flags consistent for all connected Workers.
- Treat binding permissions and `RpcTarget` capabilities as authorization.
- Avoid returning arbitrary application classes; only `RpcTarget` classes are
  callable over RPC.
- Prefer class instances with methods over many returned function stubs.
- Avoid large buffered payloads; stream data when possible and respect platform
  serialization limits.
- Clean up per-client resources with lifecycle management.
- Do not mix Workers RPC semantics with generic Cap'n Proto or JSON-RPC;
  use explicit adapters.
- No secrets in bindings, logs, errors, or telemetry.
