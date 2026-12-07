# Contract design

## Boundary-first method design

A contract describes an owned service, not an accidental database or framework
surface.

Define:

- consumer type and authorization boundary;
- method ownership and dependency direction;
- required semantics (idempotency, deadline, retryability);
- request/result shapes;
- protocol-native errors;
- version/compatibility policy;
- observability and rate limits.

Method names are public and permanent. Use verb+noun (`GetInvoice`,
`CreateInvoice`) where useful, but do not invent fake REST nouns for a JSON-RPC
method.

## Schema design

- Explicitly type every request/result.
- Prefer small focused objects over a god schema.
- Avoid duplicating the same implicit object across methods.
- Use JSON Schema `required`, types, constraints, and validation deliberately.
- Do not encode auth, transport, or business policy into schema fields that are
  not part of the contract.
- Treat a missing result schema as notification semantics, not a documentation
  gap.

## Parameter structure

OpenRPC `paramStructure` controls whether parameters are expected as positional
arrays, named objects, or either. Keep one canonical consumer contract and avoid
"either" when compatibility matters.

Rules:

- Parameter names unique within a method.
- Required parameters before optional parameters.
- Optional does not mean safe to remove without compatibility analysis.
- Do not overload one optional parameter with multiple meanings.

## Service ownership

- One service owns one bounded concern.
- Cross-service workflows use explicit orchestration/saga patterns, not deep
  remote object graphs.
- Keep domain/use-case logic independent of the RPC transport.
- Do not return internal persistence entities, ORM objects, framework types, or
  unvalidated maps.

## Documentation

- Contract documentation should answer: who can call it, when it is safe, what
  the caller must know, and what error categories mean.
- Avoid secret or personal data in examples.
- `rpc.discover` should be documented separately if exposed.
