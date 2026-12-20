---
name: rpc
description: "Design, review, and optimize production RPC and gRPC services, Protocol Buffers contracts, streaming pipelines, deadline propagation, resilience policies, and observability standards. Use when working on gRPC/protobuf APIs, RPC contracts, streaming services, deadlines/timeouts, retries, or RPC observability/security."
---

# RPC / gRPC

Senior guidance for designing, reviewing, and optimizing RPC services. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`. Security controls belong to `security`; this skill owns transport resilience and deadline semantics.

## Operating contract

1. **Detect protocol and stack.** gRPC/HTTP2, Connect, gRPC-Web, JSON-RPC, or internal RPC; identify language, framework, proto toolchain (`buf`/`protoc`), gateway, and deployment. `scripts/detect-rpc-stack.sh` can help.
2. **Contract first.** `.proto`/schema is the public contract. Review compatibility before implementation.
3. **Deadlines are mandatory.** Every RPC has a bounded deadline; propagate and enforce end-to-end. No unbounded calls.
4. **Cancellation propagates.** Client cancel stops server work where safe; do not leak resources.
5. **Typed errors.** Use canonical gRPC status codes and safe error details. Never leak stack traces, SQL, secrets, or internal topology.
6. **Streaming is flow-controlled.** Bound message size, buffers, in-flight work, and heartbeats; handle backpressure and disconnects.
7. **Resilience is bounded.** Retry only safe/idempotent operations with backoff+jitter and deadline budget; no retry storms.
8. **Secure by default.** TLS/mTLS, authenticated identity, method-level authorization, validated metadata/input, rate limits.
9. **Observable by default.** Per-method metrics, tracing, structured logs, correlation IDs, low-cardinality labels.
10. **Review is read-only by default.** Implementation changes require explicit scope, compatibility checks, tests, and rollback.

## Workflow

1. Inventory services, protos, clients, gateways, auth, deadlines, retries, and SLOs.
2. Classify change: additive compatible, breaking, performance, reliability, security.
3. Design/review contract, deadlines, streaming, resilience, security, observability.
4. Validate compatibility and tests; measure before optimizing.
5. Roll out canary; monitor errors/latency/saturation; keep rollback path.

## Protocol choice

| Use | Prefer |
|---|---|
| Internal service-to-service, typed contracts, streaming | gRPC |
| Browser clients | gRPC-Web or Connect (with gateway as needed) |
| Simple public resource API | HTTP/JSON (see `web-backend`) |
| Mixed clients | gRPC + JSON transcoding/gateway |

## Protobuf contracts

- `proto3`; package names versioned when needed (`acme.billing.v1`).
- Field numbers are permanent; never reuse. Reserve removed fields/names.
- Use `UNKNOWN`/`UNSPECIFIED = 0` for enums.
- Prefer explicit messages over primitives for extensibility.
- Use `oneof` for mutually exclusive fields.
- Use well-known types: `Timestamp`, `Duration`, `FieldMask`, `Empty`, wrappers when presence matters.
- Avoid `required` semantics hacks; validate in code.
- Keep messages focused; avoid giant shared "god" messages.
- Details: `references/protobuf-contracts.md`, `references/compatibility-versioning.md`.

## API design

- Service names: `BillingService`; methods: verb + noun (`GetInvoice`, `ListInvoices`).
- Use standard methods where natural: Get/List/Create/Update/Delete.
- Pagination: `page_size`, `page_token`, `next_page_token`; cap max size.
- Idempotency: idempotency key for create/payment/retryable mutations.
- Long-running operations: operation resource + status polling; do not hold unary call open forever.
- Errors: canonical status code + safe message + structured details.
- Health: gRPC health service; reflection disabled in production unless required.
- Details: `references/grpc-api-design.md`.

## Status codes (use precisely)

| Code | Use | Retry? |
|---|---|---|
| `OK` | success | no |
| `INVALID_ARGUMENT` | bad input | no |
| `FAILED_PRECONDITION` | state conflict/precondition | no (fix state) |
| `OUT_OF_RANGE` | range/pagination issue | no |
| `UNAUTHENTICATED` | missing/invalid identity | no |
| `PERMISSION_DENIED` | authenticated but not allowed | no |
| `NOT_FOUND` | missing resource | no |
| `ALREADY_EXISTS` | duplicate/create conflict | maybe idempotent |
| `ABORTED` | concurrency conflict | maybe |
| `DEADLINE_EXCEEDED` | timeout budget exhausted | maybe if safe |
| `UNAVAILABLE` | transient infra | safe/idempotent only |
| `RESOURCE_EXHAUSTED` | quota/rate limit | after backoff |
| `INTERNAL` | server bug | no |
| `UNIMPLEMENTED` | method not supported | no |

## Streaming

| Type | Use | Watch for |
|---|---|---|
| Unary | normal request/response | deadline, payload size |
| Server streaming | large result sets, updates | backpressure, cancel, heartbeats |
| Client streaming | upload/aggregate | limits, final response, cancel |
| Bidi streaming | chat/session/interactive | flow control, ordering, lifecycle |

Rules:
- Bound message count/size and in-flight work.
- Send heartbeats/keepalive where idle streams may be cut.
- Handle half-close, reset, and cancellation.
- Do not assume message ordering across independent streams.
- Details: `references/streaming.md`.

## Deadlines and cancellation

- Set deadline at entry point; propagate downstream with reduced budget.
- Reserve budget for serialization/retries/cleanup.
- Never retry past remaining deadline.
- Server checks cancellation (`Context`/call context) before expensive work.
- Client cancels when result no longer needed (e.g., `switchMap` equivalent).
- Details: `references/deadlines-cancellation.md`.

## Resilience

- Retries only for idempotent/safe operations (`UNAVAILABLE`, transient `DEADLINE_EXCEEDED`/`RESOURCE_EXHAUSTED` as policy allows).
- Exponential backoff + jitter; max attempts; retry budget.
- Hedging only for safe reads with strict budget (avoid amplification).
- Circuit breakers, bulkheads, outlier detection, load shedding.
- Connection pooling/reuse; DNS/LB policy understood.
- Details: `references/resilience.md`.

## Security

- TLS everywhere; mTLS for service-to-service where appropriate.
- Authenticate caller (JWT/mTLS/workload identity); authorize per method/resource.
- Validate all fields and metadata; enforce max message size.
- Rate limit/quotas; protect expensive/streaming endpoints.
- Disable reflection in prod unless controlled.
- No secrets in protos, metadata logs, or error details.
- Details: `references/security.md`.

## Observability

- Metrics: request count, latency histogram, error status, in-flight, stream messages, message size.
- Tracing: propagate trace context metadata; span per RPC and key downstream calls.
- Logs: structured, method/status/deadline/correlation ID; no PII/secrets/payload dumps by default.
- SLOs: availability, latency percentiles, error budget.
- Details: `references/observability.md`.

## Performance

- Measure first (profiles/benchmarks/load tests).
- Keep payloads small; avoid chatty N+1 RPCs.
- Reuse channels/connections; tune keepalive.
- Use streaming for large datasets; paginate when appropriate.
- Compress large payloads selectively.
- Avoid excessive allocations/copies in hot paths.
- Details: `references/performance.md`.

## Testing

- Contract/compatibility checks for protos (breaking field reuse/renames/removals).
- Unit tests for service logic.
- Integration tests with real gRPC server/client.
- Fault injection: deadlines, cancellation, unavailable, slow stream, large payload.
- Load tests for latency/saturation/backpressure.
- Use Microcks/testcontainers as appropriate; keep local-first.

## Anti-patterns

- No deadline / infinite timeout.
- Retrying non-idempotent mutations.
- Reusing/changing proto field numbers.
- Returning `UNKNOWN`/`INTERNAL` for normal validation/auth cases.
- Unbounded streaming without flow control.
- Reflection/admin exposed publicly.
- Blocking event loop in async server.
- Huge payloads instead of pagination/streaming.
- Logging full sensitive payloads/metadata.

## References

- `references/protobuf-contracts.md`
- `references/grpc-api-design.md`
- `references/streaming.md`
- `references/deadlines-cancellation.md`
- `references/resilience.md`
- `references/security.md`
- `references/observability.md`
- `references/compatibility-versioning.md`
- `references/performance.md`
- `references/audit-checklist.md`
- `scripts/detect-rpc-stack.sh`
