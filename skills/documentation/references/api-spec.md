# API Spec (OpenAPI/Swagger)

## Purpose

An API spec defines the HTTP contract between producers and consumers. OpenAPI is the preferred machine-readable format when applicable.

## When to use

- Public or internal HTTP APIs
- Contract-first or code-first API documentation
- Client generation, validation, mocking, or contract testing

## Required elements

| Element | Content |
|---|---|
| Metadata | Title, version, description, servers/environments |
| Security | Auth schemes, scopes/roles, requirements |
| Paths/operations | Methods, params, request bodies, responses |
| Schemas | Reusable components, types, required fields, enums |
| Errors | Consistent error model (e.g., Problem Details) |
| Examples | Realistic request/response examples |
| Constraints | Pagination, idempotency, rate limits, deprecation |

## Template outline

```yaml
openapi: 3.1.0
info:
  title: Example API
  version: 1.0.0
  description: ...
servers:
  - url: https://api.example.com
paths:
  /items:
    get:
      summary: List items
      responses:
        '200':
          description: OK
components:
  securitySchemes: {}
  schemas: {}
```

## Guidelines

- **Source of truth:** decide contract-first or code-first; document it. Keep spec and implementation/tests in sync.
- **Versioning:** use explicit API versioning/deprecation policy.
- **Validation:** lint with `spectral`/`redocly`; validate with `swagger-cli` or equivalent.
- **Examples:** include success and error examples; keep them realistic and non-sensitive.
- **Breaking changes:** treat removed fields/endpoints, type changes, and narrowed behavior as breaking; document migration.
- **Security:** document auth, scopes, rate limits, and error behavior without leaking secrets.
- **Testing:** pair with contract/integration tests. See `testing/references/api-contracts.md` and `web-backend`.

## Checklist

- [ ] Spec validates and lints cleanly.
- [ ] Auth and error models documented.
- [ ] Examples cover key success/failure cases.
- [ ] Breaking/deprecated behavior marked.
- [ ] Source of truth and generation flow documented.
- [ ] Matches implementation and tests.

## Anti-patterns

- Spec published but never validated.
- Code and spec drift.
- Missing auth/error schemas.
- Generated spec treated as hand-edited source (or vice versa) without clarity.
