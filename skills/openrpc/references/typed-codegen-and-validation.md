# Typed codegen and validation

## Source of truth

Public contract source is authoritative:

- `openrpc.json` for OpenRPC/JSON-RPC.
- `.proto`/`buf` files for gRPC/ConnectRPC.
- tRPC routers for TypeScript inference.
- Cap'n Proto schemas.
- Platform bindings/types for Workers RPC.

Generated clients/servers/types are artifacts, not hand-maintained source.

## Codegen policy

- Pin and review codegen tool versions.
- Run generation deterministically.
- Store generated code deliberately or emit ephemeral artifacts consistently;
  do not do both.
- Review generated diffs as public contract changes.
- Never manually edit generated files; update source/tooling instead.
- Keep generated output local/offline in default verification.

## Structural vs behavioral validation

| Level | Proves | Does not prove |
|---|---|---|
| JSON/OpenRPC structure | document syntax/shape | runtime behavior |
| Contract tests | method request/result/error semantics | security by itself |
| Compatibility tests | no public regression | implementation correctness |
| Integration tests | transport/auth/error handling | all consumers |
| Generated-code check | schemas and output synchronized | business semantics |

Use all applicable levels; do not replace behavior tests with schema validation.

## Contract tests

Cover:

- happy path;
- invalid input;
- missing auth;
- permission denied;
- not found;
- conflict/precondition;
- deadline/cancellation;
- retry/idempotency behavior;
- streaming bounded lifecycle where applicable;
- safe error payloads.

Keep fixtures synthetic and local. No production data, secrets, or live external
services.

## Generated-code CI checks

- Generate to a temporary location.
- Compare against committed artifacts or compile/type-check them.
- Fail on undocumented drift.
- Report exact command/tool version.
- Do not install dependencies implicitly.
