# Microcks

## When to use

- Contract testing and mocking for REST/OpenAPI, AsyncAPI, gRPC, GraphQL.
- Consumer/provider compatibility and local service virtualization.

## Patterns

- Treat OpenAPI/AsyncAPI/schema as contract source of truth.
- Import artifacts into Microcks; run conformance/contract tests against provider or mock.
- Use mocks to isolate external service dependencies in local integration/E2E tests.
- Version contracts; test backward compatibility on changes.

## Local execution

- Run Microcks locally via Docker/Compose or project dev stack.
- Keep artifacts in repo or artifact store; do not depend on remote shared instance for default tests.
- Record endpoint, artifact version, and test result.

## Commands (examples)

```sh
docker compose up -d microcks
# or project-specific make/npm/mvn task
```

Check project docs for exact commands. If Microcks/containers unavailable, report as not run.

## Caveats

- Contract mock != full provider behavior; add targeted integration tests for critical semantics.
- Keep sample messages/responses realistic and maintained.