# OpenRPC review checklist

Use during implementation and PR review. Apply relevant items only.

## Contract structure

- [ ] `openrpc`, `info.title`, `info.version`, `methods` present.
- [ ] OpenRPC version is intentional 1.x.
- [ ] No duplicate JSON object keys.
- [ ] Method names unique.
- [ ] Parameter names unique.
- [ ] Required parameters precede optional parameters.
- [ ] Content descriptors have `name` and `schema`.
- [ ] Result/notification semantics intentional.
- [ ] Error codes integers and unique; messages present.
- [ ] Local references resolve.
- [ ] Unknown fields reviewed or strict mode applied.

## Boundaries and semantics

- [ ] Public method names stable.
- [ ] Method ownership clear.
- [ ] No ORM/framework/internal types exposed.
- [ ] Request/result schemas explicit.
- [ ] Required/optional behavior compatible.
- [ ] Notification/request distinction intentional.
- [ ] Capabilities/bindings are permission boundaries.

## Compatibility

- [ ] Additive vs breaking changes classified.
- [ ] No newly required fields for existing callers.
- [ ] No removed/renamed methods/params without migration.
- [ ] Retired identifiers reserved.
- [ ] Error category/code semantics stable.
- [ ] Version policy documented.
- [ ] Consumer migration plan and owner/date recorded.

## Protocol choice

- [ ] Protocol matches required transport/language/streaming/capability needs.
- [ ] No silent protocol substitution.
- [ ] Explicit adapter for bridging.
- [ ] gRPC/ConnectRPC error codes mapped deliberately.
- [ ] tRPC type changes treated as compatibility changes.
- [ ] Cap'n Proto ordinals stable.
- [ ] Workers RPC platform constraints considered.

## Errors and resilience

- [ ] Deadline set and propagated.
- [ ] Cancellation handled.
- [ ] Retries only safe/idempotent.
- [ ] Retry/backoff/max attempts bounded.
- [ ] Rate limits/in-flight/payload bounds explicit.
- [ ] Error messages contract-safe.
- [ ] No stack traces, SQL, secrets, PII, or internal topology.

## Generated code

- [ ] Contract source authoritative.
- [ ] Tool versions pinned.
- [ ] Codegen deterministic.
- [ ] Generated diffs reviewed.
- [ ] Generated files not hand-edited.
- [ ] CI regeneration check present or justified.

## Tests and operations

- [ ] Contract fixtures cover happy/negative/error cases.
- [ ] Compatibility tests run.
- [ ] Integration tests local/offline.
- [ ] Metrics/traces/logs per method.
- [ ] No secrets/PII in telemetry.
- [ ] Rollback/monitoring documented.
