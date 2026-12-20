---
name: openrpc
description: "Architects, specifies, migrates, and validates production-grade RPC contracts and service boundaries across OpenRPC 1.x (JSON-RPC 2.0), gRPC, ConnectRPC, tRPC, and Cap'n Proto (Cloudflare Workers RPC). Use when authoring or reviewing openrpc.json files, designing RPC schemas and error models, choosing or bridging between RPC protocols, enforcing backward compatibility, or generating typed clients and servers."
---

# OpenRPC and RPC Contracts

Senior guidance for production-grade RPC contract design, service boundaries,
protocol selection, migration, and validation. Composes the `rpc` skill for
gRPC/protobuf service mechanics, `security` for transport and API security
controls, and repository rules; does not replace them.

## Operating contract

1. **Detect protocol and consumers first.** Identify OpenRPC/JSON-RPC 2.0,
   gRPC, ConnectRPC, tRPC, Cap'n Proto, Cloudflare Workers RPC, languages,
   transports, ownership, compatibility constraints, and tooling.
   `scripts/detect-openrpc-stack.sh` inventories signals read-only.
2. **Contract before implementation.** Method names, params, results, errors,
   ownership, idempotency, deadlines, and versioning are part of the public
   contract.
3. **Validate OpenRPC structurally.** Use `scripts/validate-openrpc.py` before
   review or implementation. Structural validation does not prove schema
   semantics or runtime behavior.
4. **Keep boundaries explicit.** Each method has one owner and a declared
   dependency direction. Do not expose internal models, storage shapes, or
   framework types.
5. **Design errors deliberately.** Map protocol-native errors with safe
   messages/details; do not leak stack traces, SQL, secrets, PII, or topology.
6. **Separate transport from semantics.** Do not assume protocol-specific codes
   or payloads are equivalent across OpenRPC, gRPC, ConnectRPC, tRPC, or
   Workers RPC. Bridge at explicit boundaries.
7. **Enforce compatibility.** Preserve method names, required/optional semantics,
   result shape, error categories, and retry/idempotency behavior. Distinguish
   additive-compatible changes from breaking changes.
8. **Retire deliberately.** Reserve removed identifiers. Never silently change
   a method from request/response to notification.
9. **Generate deterministically.** Source schemas and contracts are authoritative;
   generated clients/servers are reviewed artifacts, never hand-edited.
10. **Verify locally.** Contract fixtures, negative/error cases, compatibility
    checks, and deterministic generated-code checks are local/offline by default.
11. **Bound execution.** Deadlines, cancellation, payload size, in-flight work,
    and retries are explicit. Do not treat schemas as substitutes for resilience.
12. **Protect security/observability.** Validate input and metadata, authorize per
    method/resource, rate-limit, and emit low-cardinality method metrics/traces.

## Protocol selection

| Contract need | Preferred | Notes |
|---|---|---|
| Machine-readable JSON-RPC 2.0 API | **OpenRPC 1.x** | Not a REST format; use `openrpc.json`. |
| Internal typed service-to-service, strong streaming | **gRPC** | Use Protobuf field-number discipline. |
| Browser/HTTP-compatible protobuf or JSON RPC | **ConnectRPC** | Use protocol-native codes and unary GET only for declared no-side-effects methods. |
| End-to-end TypeScript application API with inference | **tRPC** | No schema/codegen requirement; manage public versioning explicitly. |
| Distributed capabilities/promise pipelining | **Cap'n Proto** | Capability references are permissions. |
| Same-account Worker/Durable Object calls | **Cloudflare Workers RPC** | Bindings, `WorkerEntrypoint`, `RpcTarget`, and stubs are platform-specific. |

Do not flatten one protocol's contract into another. Define semantic equivalence
at explicit adapters.

## OpenRPC structure

Required root fields:

- `openrpc`: semantic OpenRPC 1.x version.
- `info`: object with required non-empty `title` and `version`.
- `methods`: array; may be empty but must be present.

Structural rules:

- Method names are unique.
- `params` is required; parameter names are unique within the method.
- Optional parameters follow required parameters.
- Content descriptors require `name` and `schema`; schema may be object or boolean.
- `result` is optional; absent result means notification. When present it is a
  valid descriptor/reference.
- Error codes are integers and unique; `message` is required.
- Local `$ref` pointers must resolve.
- `x-` extensions are allowed; unknown fields are warnings unless strict mode.

Use the official OpenRPC meta-schema when full schema validation is required;
the bundled validator performs offline structural checks only.

## Workflow

1. **Inventory.** Protocols, contracts, consumers, methods, errors, deadlines,
   retries, auth, tooling, generated clients, and CI.
2. **Classify.** New contract, review, migration, compatibility audit, validation
   failure, or generated-code change.
3. **Design/check.** Method semantics, schemas, errors, boundaries, versioning,
   transport choice, and bridge/adapters.
4. **Validate.** Structural OpenRPC validation, contract tests, compatibility
   checks, and protocol integration tests.
5. **Document.** Decisions, alternatives, compatibility, security, observability,
   and rollback.

## Cross-protocol notes

- **gRPC:** service/message contracts, status codes, streaming, deadlines, and
  field-number stability. Compose `rpc`.
- **ConnectRPC:** unary/streaming HTTP semantics, content types, protocol-native
  error codes, and no-side-effects GET only when declared.
- **tRPC:** TypeScript inference without schema/codegen; define router API
  ownership, input/output compatibility, and adapter boundaries.
- **Cap'n Proto:** schema IDs, distributed capabilities, promise pipelining,
  disconnect lifecycle, and capability-based security.
- **Cloudflare Workers RPC:** service bindings, Durable Objects,
  `WorkerEntrypoint`, `RpcTarget`, stubs, thenables, streams, ownership
  transfer, and platform-specific payload/execution constraints.

## Anti-patterns

Using OpenRPC for REST APIs; treating generated code as source; hand-editing
generated clients/servers; assuming one error model maps to all protocols;
making required fields newly required; changing method names to introduce
versions; returning internal payloads in errors; retrying non-idempotent calls;
unbounded streaming/queues; relying on schema validation alone for security;
silent transport substitution; using side-effect-free GET incorrectly.

## Scripts

| Script | Purpose |
|---|---|
| `scripts/detect-openrpc-stack.sh [directory]` | Read-only RPC protocol/tooling inventory. |
| `scripts/validate-openrpc.py <document>` | Offline structural OpenRPC validation. |
| `scripts/test-openrpc-scripts.sh` | Offline fixture tests for the scripts. |

### Validator options

```sh
scripts/validate-openrpc.py openrpc.json
scripts/validate-openrpc.py --strict openrpc.json
scripts/validate-openrpc.py --require-discovery openrpc.json
```

## References

| File | Purpose |
|---|---|
| `references/contract-design.md` | Boundaries, method semantics, schemas, and versioning. |
| `references/openrpc-1x.md` | OpenRPC document structure and validator behavior. |
| `references/errors-and-idempotency.md` | Error models, retries, idempotency, deadlines. |
| `references/compatibility-and-versioning.md` | Breaking vs additive changes and rollout. |
| `references/grpc-and-connectrpc.md` | gRPC, ConnectRPC, and protocol bridging. |
| `references/trpc-and-typescript.md` | tRPC routers and TypeScript boundary rules. |
| `references/capnproto-and-workers-rpc.md` | Capabilities, Workers RPC, and lifecycle. |
| `references/migration-and-bridging.md` | Cross-protocol migration and adapters. |
| `references/typed-codegen-and-validation.md` | Deterministic generated clients/servers. |
| `references/security-and-observability.md` | Trust, auth, rate limits, metrics, traces. |
| `references/troubleshooting.md` | Read-only diagnosis and evidence. |
| `references/review-checklist.md` | Production review checklist. |
