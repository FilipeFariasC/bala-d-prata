---
name: rest
description: "Designs and audits production-grade RESTful HTTP APIs: resource modeling, URI hierarchy, HATEOAS/hypermedia links, pagination, filtering/sorting, content negotiation, RFC 9457 problem details, backward-compatible versioning, and contract validation. Use when designing, reviewing, refactoring, or auditing REST APIs and API contracts."
---

# REST API Design and Audit

Senior guidance for designing and auditing RESTful APIs. It defines resource,
representation, and compatibility policy, not transport mechanics.

## Scope and boundaries

- Complements HTTP standards guidance (the `http` skill when available) and
  `web-backend` implementation guidance. Load those for headers, caching,
  cookies, TLS, timeouts, retries, connection reuse, compression, and SSRF.
- Applies repository rules: `core-design-values`, `engineering-practices`,
  `project-discipline`, `quality-assurance`, `docs`, `versioning`, `testing`,
  `security`, `privacy`.
- This skill does not specify framework code, database schema, or auth
  infrastructure. It defines the public API contract and audit criteria.
- Treat the API as a product: stable contract, named owner, testable behavior,
  documented evolution, and a rollback/deprecation path.

## Operating contract

1. **Model domains first.** Resources represent business concepts, not tables,
   commands, or internal objects.
2. **Contract before code.** URI, method, representation, errors, and evolution
   rules are public decisions.
3. **Prefer additive evolution.** Breaking changes require versioning,
   deprecation, migration, and overlap.
4. **Use HTTP honestly.** Method semantics and status codes must match the
   operation and outcome.
5. **Keep representations self-describing.** Media type, profile, language, and
   links must be discoverable without out-of-band knowledge.
6. **Bound every list.** Pagination, filtering, sorting, and field selection
   have explicit limits and deterministic ordering.
7. **Validate at the boundary.** Query, path, body, and headers are untrusted;
   schema violations map to safe, structured errors.
8. **Never leak internals.** No secrets or PII in URIs, query strings, logs, or
   errors; no raw exceptions, SQL, stack traces, or hostnames in responses.
9. **Test the contract.** Unit, integration, contract, compatibility, and
   negative tests prove the documented behavior.
10. **Audit with evidence.** Findings cite `file:line`, risk, minimal fix, and
    verification; no pass/fail verdict without proof.

## Resource modeling

- Identify resources by business noun and identity: `order`, `invoice`,
  `customer`, `payment`.
- Prefer plural collection names and opaque, stable identifiers.
- Represent state transitions as resources or explicit actions, not RPC verbs
  in the URI: `POST /orders/{id}/cancellations`, not `/cancelOrder`.
- Keep aggregates coherent: a response should not require clients to stitch
  unrelated domain objects unless that is the explicit use case.
- Do not expose persistence models, internal IDs, or framework types.
- Model commands with their own resource when they have state, history, or
  authorization semantics.
- Use subresources only for genuine containment or relationship.

```http
GET /v1/orders/ord_123
GET /v1/orders/ord_123/items/item_456
POST /v1/orders/ord_123/cancellations
```

## URI hierarchy

- Use a stable entry point and predictable, plural noun paths.
- Keep nesting shallow, typically one or two levels; use identifiers and links
  for deeper relationships.
- Use opaque IDs (`ord_123`) or documented composite keys; never sequential or
  guessable identifiers for sensitive resources.
- Be consistent about case, separators, trailing slash, and canonical host.
- Encode dynamic segments; never concatenate raw user input into a path.
- Do not put secrets, tokens, emails, or full PII in query strings.
- Treat URI shape as a contract; changing it is a compatibility decision.

## Methods and status semantics

| Method | Meaning | Idempotent | Common success |
|---|---|---|---|
| `GET` | Read representation | yes | `200`, `304` |
| `HEAD` | Headers only | yes | `200`, `304` |
| `POST` | Create or submit a command | no, unless keyed | `201` + `Location`, `202`, `200` |
| `PUT` | Replace a known resource | yes | `200`, `204` |
| `PATCH` | Partial change with defined semantics | depends | `200`, `204` |
| `DELETE` | Remove or mark removed | yes | `204`, `202` |
| `OPTIONS` | Discover allowed methods | yes | `200` |

Rules:

- `POST` responses that create a resource include `Location`.
- `GET` and `HEAD` must not mutate state.
- `PUT` requires the full replaceable representation or a documented profile.
- `PATCH` must declare the patch format; avoid implicit merge semantics.
- `DELETE` may be logical deletion; repeated calls should not fail differently.
- Use `409` for state conflicts, `412` for failed preconditions, and `422` for
  semantically invalid but syntactically valid payloads.

## Representations and content negotiation

- Define media types explicitly, for example `application/json` or
  `application/vnd.example.order+json`.
- Honor `Accept`, `Content-Type`, `Accept-Language`, and `Accept-Encoding`
  where supported; declare variation with `Vary`.
- Reject unsupported media types with `415`; reject malformed bodies with `400`;
  use `422` for schema/semantic validation failures.
- Keep field names stable; do not rename fields in place.
- Treat unknown response fields as ignorable (tolerant reader).
- Document profile, units, timezone, nullability, and enum extensibility.
- Never rely on user-agent sniffing to select a representation.

```http
GET /v1/orders/ord_123
Accept: application/vnd.example.order+json;version=2
Accept-Language: pt-BR

HTTP/1.1 200 OK
Content-Type: application/vnd.example.order+json;version=2
Content-Language: pt-BR
Vary: Accept, Accept-Language
```

## Hypermedia and HATEOAS

- Hypermedia is optional by protocol but valuable for discoverability and
  long-lived clients. Use it consistently when adopted.
- Links use documented link relations (`self`, `next`, `collection`, `item`) or
  registered custom relations.
- Links are affordances, not authorization: the server still enforces access.
- Clients should enter through a documented root and follow links instead of
  constructing every URL from templates.
- Include methods for non-`GET` actions when the representation supports them.
- Do not add links mechanically to every object without meaningful relations.

```json
{
  "id": "ord_123",
  "status": "paid",
  "_links": {
    "self": { "href": "/v1/orders/ord_123" },
    "items": { "href": "/v1/orders/ord_123/items" },
    "cancel": {
      "href": "/v1/orders/ord_123/cancellations",
      "method": "POST"
    }
  }
}
```

## Pagination

- Prefer cursor/keyset pagination for large or mutable datasets.
- Use offset pagination only for small, stable, explicitly bounded datasets.
- Require a maximum `limit`; default to a conservative value.
- Sort by a deterministic unique key; add a tiebreaker such as `id`.
- Return a `next` cursor/link and an explicit `hasMore` flag.
- Avoid expensive total counts unless required and bounded.
- Cursors are opaque; clients must not parse or construct them.

```http
GET /v1/orders?limit=50&after=eyJpZCI6Im9yZF8xMjMifQ
```

```json
{
  "data": [{ "id": "ord_124", "status": "paid" }],
  "page": { "hasMore": true, "nextCursor": "eyJpZCI6Im9yZF8xMjQifQ" },
  "_links": {
    "self": { "href": "/v1/orders?limit=50" },
    "next": { "href": "/v1/orders?limit=50&after=eyJpZCI6Im9yZF8xMjQifQ" }
  }
}
```

## Filtering, sorting, and field selection

- Use explicit allowlists for filter fields, sort fields, and directions.
- Parse and validate types at the boundary; reject unknown parameters or
  document a strict policy for ignoring them.
- Require stable sort order and a unique tiebreaker.
- Bound query complexity: max filters, max sort keys, max page size, max depth.
- Never map raw query values into SQL, search DSLs, or script expressions.
- Field selection (`fields=id,status`) is an allowlist, not arbitrary projection.
- Document default ordering and whether deleted/archived items are included.

```http
GET /v1/orders?status=paid&created_after=2026-01-01T00:00:00Z&sort=-created_at,id&fields=id,status,total
```

## Errors: RFC 9457 problem details

- Use `application/problem+json` for API errors unless the project explicitly
  defines another documented contract.
- Keep `type`, `title`, `status`, and `detail` stable and safe.
- Use a stable URI for `type` with human-readable documentation.
- Add validation details in a documented extension array; do not dump raw
  framework errors.
- Include a correlation/reference id only if it can be safely surfaced.
- Never include secrets, tokens, stack traces, SQL, internal paths, or PII.

```http
HTTP/1.1 422 Unprocessable Content
Content-Type: application/problem+json

{
  "type": "https://errors.example.com/validation-failed",
  "title": "Validation failed",
  "status": 422,
  "detail": "Field 'quantity' must be between 1 and 100.",
  "instance": "/v1/orders/ord_123/items",
  "errors": [{ "name": "quantity", "reason": "out_of_range" }]
}
```

## Backward-compatible versioning

- Prefer additive evolution: new optional fields, new links, new enum values
  only when consumers tolerate unknown values.
- Breaking changes include removing/renaming fields, changing types or meaning,
  tightening validation incompatibly, changing status semantics, or changing
  resource identity.
- Version only when additive evolution cannot preserve the contract.
- Strategies:
  - **Path (`/v1`)**: simple and cache-friendly; duplicates resources and can
    create long-lived parallel branches.
  - **Media type/profile**: resource-oriented and cache-friendly; needs good
    tooling and client discipline.
  - **Header**: invisible to casual clients; requires `Vary` and careful caches.
  - **Query (`?version=`)**: discouraged for long-term public APIs.
- Document a deprecation window, successor version, migration guide, and
  sunset date. Signal with `Deprecation`/`Sunset` and `Link` where supported.
- Keep old and new representations valid during overlap; do not retag or mutate
  published contract versions.

```json
// v1 client ignores fulfillment_status added in v2
{ "id": "ord_123", "status": "paid", "fulfillment_status": "packed" }
```

## Schema and contract validation

- Maintain an OpenAPI/AsyncAPI contract as the source of truth for public APIs.
- Validate requests and responses against schema in tests and CI where
  practical.
- Test happy paths, edges, failure modes, authentication/authorization, and
  content negotiation variants.
- Include compatibility checks that detect breaking schema changes.
- Keep examples, documentation, and implementation synchronized.
- Fuzz or property-test parsers for hostile inputs, oversized payloads, and
  malformed encodings.
- Contract tests must run locally and offline with fakes; no production data.

## Patterns

| Pattern | Use | Boundary |
|---|---|---|
| Resource assembler | Map domain objects to stable representations | Domain → API boundary |
| Representation DTO | Explicit response/request shape | No persistence entity leaks |
| Hypermedia control | Discoverable links/actions | Relations documented |
| Pagination specification | Uniform cursors, limits, sorting | Query object |
| Query criteria object | Typed filter/sort model | No raw query into storage |
| Compatibility facade | Serve old and new contracts during migration | Version boundary |
| Deprecation adapter | Translate legacy requests to current model | Temporary, owned |
| Anti-corruption adapter | Isolate external API models | Domain remains pure |
| Problem details error | Consistent safe error contract | All failures |
| Tolerant reader | Ignore unknown fields | Clients and server evolution |

Gateway, bulkhead, circuit breaker, retry budget, and idempotency key patterns
belong to `http`/`http-standards` and `web-backend` when those apply.

## Anti-patterns

- Verb-style URIs such as `/createOrder` or `/getInvoice`.
- Exposing database tables, ORM entities, or internal identifiers directly.
- Deep, unstable URI nesting and undocumented canonical URLs.
- Unbounded `GET` collections or unconstrained filters/sorts.
- Offset pagination over mutable data without stable cursors.
- `Accept` ignored or wildcard-negotiated without documented behavior.
- Inconsistent error envelopes or raw exception details in responses.
- Secrets, tokens, emails, or PII in query strings or logged URLs.
- Breaking changes hidden in minor/patch releases.
- HATEOAS links added without meaningful relations or enforcement.
- Version numbers with no documented compatibility policy.

## Audit checklist

- [ ] Resources map to domain concepts, not tables or RPC verbs.
- [ ] URI hierarchy is shallow, stable, canonical, and uses safe identifiers.
- [ ] Method and status semantics match the operation and outcome.
- [ ] Representations, media types, profiles, and `Vary` are explicit.
- [ ] Links use documented relations and are not used as authorization.
- [ ] Pagination has bounded limits, stable ordering, opaque cursors, and links.
- [ ] Filtering/sorting use allowlists, typed parsing, and complexity limits.
- [ ] Errors use RFC 9457 problem details or a documented equivalent.
- [ ] No secrets or PII in URIs, query strings, or error details.
- [ ] Versioning strategy and compatibility policy are documented.
- [ ] Breaking changes have deprecation, migration, overlap, and sunset.
- [ ] Contract/schema tests include compatibility and negative cases.
- [ ] Authorization is enforced server-side for every resource and action.
- [ ] Observability uses correlation ids without leaking sensitive data.
- [ ] Documentation, examples, and implementation are synchronized.

## Audit output format

Findings must be grouped by severity: **Blocking**, **Warning**, **Suggestion**.
Every finding cites a file and line, explains risk and evidence, and gives the
smallest practical fix plus verification.

```markdown
## Summary
Scope, API surface reviewed, and overall contract readiness.

## Findings

### [Blocking] Title
- File: `path/to/file:line`
- Risk: concrete failure, security exposure, or client-breaking impact.
- Evidence: request/response, schema, route definition, or test result.
- Minimal fix: smallest change that resolves the finding.
- Verification: command, contract test, or request proving the fix.

### [Warning] Title
- File: `path/to/file:line`
- Risk:
- Evidence:
- Minimal fix:
- Verification:

### [Suggestion] Title
- File: `path/to/file:line`
- Risk:
- Evidence:
- Minimal fix:
- Verification:

## Assumptions and open questions

## Validation performed
Commands, contract tests, and evidence.

## Residual risk
Accepted risk, owner, review date.
```

Severity rules:

- **Blocking:** breaks clients, leaks sensitive data, bypasses authorization,
  or violates a documented contract.
- **Warning:** likely interoperability, operability, or future-compatibility
  problem with a safe mitigation.
- **Suggestion:** consistency, ergonomics, or documentation improvement.

## Scripts

`scripts/check-rest-skill.sh` is an offline structural check for this skill.

```sh
sh scripts/check-rest-skill.sh
```

## References

- `web-backend` — implementation, validation, security, persistence, testing.
- `http`/HTTP standards guidance — transport headers, caching, retries,
  connection reuse, compression, cookies, and SSRF defenses when available.
- `versioning` — compatibility classification and deprecation lifecycle.
- `openrpc` — non-REST RPC contract guidance.
- `testing` — contract and acceptance test patterns.
