# gRPC and ConnectRPC

## Protocol boundary

- gRPC is HTTP/2-centric, typically Protobuf, with strong typed service
  contracts and streaming.
- ConnectRPC exposes gRPC-style semantics over conventional HTTP, supports
  Protobuf/JSON, and supports unary/streaming depending on implementation.

Compose the `rpc` skill for gRPC mechanics, deadlines, retries, status codes,
resilience, and observability. This reference covers contract boundaries and
bridging only.

## Service contracts

- Protobuf package and service names are public (`acme.billing.v1.BillingService`).
- Field numbers are permanent. Reserve removed fields/names; do not reuse.
- Prefer explicit messages over primitive unions.
- Use `oneof` for mutually exclusive values.
- Validate domain constraints in application code; do not misuse proto `required`.
- Keep result descriptions meaningful; avoid returning `google.protobuf.Empty`
  when an operation has semantic results.

## Methods

- Use standard `Get/List/Create/Update/Delete` verbs where natural.
- Paginate lists with `page_size`, `page_token`, `next_page_token`; cap page size.
- Use idempotency keys for dangerous mutations.
- Long-running work uses operation resources/status polling, not an unbounded
  call.
- Health checks use the gRPC health service when applicable.
- Disable reflection in production unless explicitly controlled.

## Streaming

- Bound message size, count, and in-flight work.
- Handle backpressure, disconnect, cancellation, and half-close.
- Do not assume ordering across independent streams.
- Use keepalives only when they solve a measured idle/infrastructure issue.
- Server/client/bidi streaming each has separate lifecycle expectations.

## ConnectRPC

- Unary requests use `application/proto` or `application/json`.
- Streaming requests use `application/connect+proto` or
  `application/connect+json` and require protocol framing.
- HTTP status and Connect error codes are protocol-defined.
- Unary GET is only for RPCs explicitly marked side-effect-free/no-side-effects;
  it is not a generic cache optimization.
- Respect Connect protocol-version headers and timeout metadata.
- Use explicit codecs/compression policy; reject unsupported encodings cleanly.

## Bridging

Do not map transports 1:1 automatically. Define a semantic adapter:

| RPC concept | Considerations |
|---|---|
| Method | public stable name, ownership, auth boundary |
| Request/result | validated DTOs, not raw transport metadata |
| Error | intentional code/category mapping, safe message/details |
| Deadline | explicit budget and propagation |
| Streaming | bounded framing/backpressure/ordering |
| Retry/idempotency | independent of wire format |

Do not expose transport internals in domain logic.
