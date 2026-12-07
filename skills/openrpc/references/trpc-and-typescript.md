# tRPC and TypeScript boundaries

## Scope

tRPC is TypeScript-first and relies on type inference rather than a separate
schema/codegen step. It is useful when server and consumers are TypeScript and
ownership is within one application/organization boundary.

Do not use tRPC as a universal cross-language contract. Do not claim it as a
machine-readable OpenRPC schema unless the project explicitly generates one.

## Router design

- Routers reflect owned service boundaries, not HTTP/DB shape.
- Avoid nested routers that leak internal implementation/graph.
- Keep input/output validation at boundary.
- Use typed errors; do not leak `Error.stack`, SQL, secrets, PII, or framework
  internals.
- Avoid exporting procedures that return ORM entities or mutable classes.

## Compatibility

Even with inference:

- changing input/output types can break consumers;
- required fields can become breaking;
- removed procedures are breaking;
- error category changes are breaking;
- semver the public API if consumers depend on it.

Define compatibility explicitly; do not rely on "it compiled on my machine."

## Adapters

- Use adapters for framework transports.
- Keep transport-specific request/response objects out of domain logic.
- Do not expose cookies/session internals through procedure inputs.
- Validate metadata and authorization per procedure.
- Keep client/server versions compatible when public.

## Testing

- Unit-test business logic without transport.
- Integration-test procedures with the adapter.
- Test error boundaries and auth failures.
- Keep tests offline/local by default.
- Do not weaken type checks to make consumers compile.
