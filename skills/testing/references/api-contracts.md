# API Integration and Contract Tests

## When to use

- HTTP/API behavior across layers: routing, validation, authz, persistence, error envelope.
- Service boundary compatibility: OpenAPI schemas, consumer/provider contracts, message schemas.

## Integration tests

- Exercise real app wiring with local dependencies/containers.
- Assert status, headers, body schema/fields, side effects, idempotency, authz (401/403), validation (400/422).
- Cover negative and boundary cases.
- Keep deterministic: fixed clock, seeded data, isolated DB.

## Contract tests

- **Schema contract:** validate responses/requests against OpenAPI/JSON Schema.
- **Consumer-driven:** Pact or equivalent; verify provider against consumer expectations.
- **Mocked contract:** Microcks/WireMock for local isolation; confirm critical semantics with integration tests.

## Local execution

- Run against local server/test harness; no remote shared environment.
- Use docker compose/Testcontainers for DB/queues/dependencies.
- Record contract version/artifact.

## Evidence

| AC | Endpoint/Contract | Case | Expected | Status |
|---|---|---|---|---|

Include authz negative cases and idempotency where applicable.