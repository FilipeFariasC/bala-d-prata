---
name: graphql
description: "Designs, implements, and audits production-grade GraphQL APIs: schema-first SDL design, resolver architecture, DataLoader batching and N+1 prevention, query depth/complexity/cost limits, Relay cursor connections, persisted queries, partial error handling, and Apollo/Relay client patterns. Use when authoring or reviewing GraphQL schemas, resolvers, clients, gateways, or operational controls."
---

# GraphQL API Design and Audit

Senior guidance for production GraphQL schemas, resolvers, clients, and
operations. GraphQL is a contract and query-execution layer, not a database
interface or a replacement for authorization.

## Scope and boundaries

- Complements `web-backend`, `http`/HTTP standards guidance when available,
  `versioning`, `testing`, `security`, `privacy`, and `devsecops`.
- Transport concerns (TLS, caching headers, cookies, CORS, compression, timeouts,
  retries) belong to HTTP standards guidance; this skill defines GraphQL
  semantics, execution controls, and client contract behavior.
- Apply repository rules: `core-design-values`, `engineering-practices`,
  `project-discipline`, `quality-assurance`, `docs`, `local-first`.
- Treat the schema as the public contract. Changes must be reviewed, tested, and
  registered like other API contracts.

## Operating contract

1. **Schema first.** Design the domain contract before resolvers or clients.
2. **Evolve additively.** Prefer new fields/types over breaking changes; use
   deprecation and registry checks.
3. **Authorize at the field.** Never rely on hiding fields in the UI or on
   introspection settings for security.
4. **Bound every query.** Enforce depth, complexity/cost, aliases, root fields,
   payload size, and time limits before execution.
5. **Batch data access.** Use per-request DataLoader instances; treat N+1 as a
   defect, not a tuning detail.
6. **Paginate with cursors.** Use opaque cursors and stable ordering for
   collections that can grow or change.
7. **Publish trusted documents in production.** Persisted queries reduce
   arbitrary query risk and improve cacheability.
8. **Handle partial failure explicitly.** Nullability, error paths, codes, and
   client behavior are part of the contract.
9. **Observe execution.** Trace resolvers, batch sizes, complexity scores,
   rejected queries, and error categories.
10. **Audit with evidence.** Findings cite `file:line`, risk, minimal fix, and
    verification.

## Standards references

- GraphQL specification: language, type system, execution, errors, validation.
- GraphQL over HTTP specification: transport mapping, status codes, batching.
- Relay Cursor Connections specification: `edges`, `node`, `cursor`, `pageInfo`.
- Client documentation from the installed Apollo/Relay version; verify current
  APIs rather than copying examples from memory.

## Schema design

- Model business concepts and capabilities, not database tables or CRUD verbs.
- Use descriptive names, field descriptions, and explicit nullability.
- Prefer nullable fields for optional or partially available data; use
  non-null only when the domain guarantees a value.
- Use enums for closed sets; document whether unknown values may be added.
- Use interfaces/unions for genuine polymorphism; avoid them for mere UI
  variants.
- Inputs are dedicated types; do not reuse output objects as inputs.
- Mutation payloads include the changed entity and a documented error/result
  union or error list; avoid ambiguous "success boolean plus nullable data".
- Deprecate with `@deprecated(reason: "...")`; never silently change meaning.
- Register the schema and run compatibility checks in CI.

```graphql
"""A customer order placed in the system."""
type Order {
  id: ID!
  status: OrderStatus!
  placedAt: DateTime!
  items(first: Int = 20, after: String): OrderItemConnection!
}

enum OrderStatus { PENDING PAID CANCELLED }

input CreateOrderInput {
  customerId: ID!
  itemIds: [ID!]!
  idempotencyKey: String
}

type CreateOrderPayload {
  order: Order
  errors: [MutationError!]!
}
```

## Resolver architecture

- Resolvers are thin adapters: parse/validate input, call a service, return a
  representation. Business rules stay in the domain layer.
- Build a request context with authenticated principal, loaders, request id,
  tracing, and cancellation/deadline information.
- Validate arguments and variables at the boundary; map failures to safe
  GraphQL errors.
- Enforce field-level authorization; never assume the client will only request
  allowed fields.
- Avoid direct database/HTTP calls per field; use service/repository boundaries
  and batching loaders.
- Keep resolver side effects in mutations only. `Query` resolvers must be safe.
- Use idempotency keys for retried mutations where the client may retry.

```graphql
type Mutation {
  createOrder(input: CreateOrderInput!): CreateOrderPayload!
}
```

## Query depth, complexity, and cost limits

GraphQL clients can construct expensive queries that are valid but abusive.
Apply limits before execution.

Controls:

- **Depth limit:** reject documents deeper than the configured maximum.
- **Complexity/cost score:** weight fields, list multipliers, aliases, and
  fragments; reject above a budget.
- **Root field and alias limits:** bound breadth and duplicated selections.
- **Payload limits:** cap query bytes, variables size, and response size where
  supported.
- **Timeout/deadline:** abort execution at the server and downstream calls.
- **Rate limit:** per principal/IP/token, using cost rather than request count.
- **Introspection policy:** allow for tooling or restrict by environment; never
  treat disabling introspection as authorization.

Example policy shape:

```yaml
limits:
  maxDepth: 8
  maxComplexity: 1000
  maxAliases: 30
  maxRootFields: 10
  maxQueryBytes: 32768
  timeoutMs: 5000
```

Cost directives are implementation-specific; keep the policy explicit and
reviewable:

```graphql
type Query {
  orders(first: Int = 20, after: String): OrderConnection! @cost(multiplier: "first")
}
```

Count fragments and aliases once per effective execution path; do not let
clients bypass budgets by renaming selections.

## N+1 prevention with DataLoader

N+1 appears when a list resolver fetches one item, then each child field fetches
its own relation. Use batching loaders.

Rules:

- Create loaders **per request**; never share a loader across requests.
- Cache by identity within the request; invalidate or prime on writes.
- Batch keys into one query/API call with bounded batch size.
- Return one result per key in the same order; return an error value for a
  single failed key when appropriate.
- Keep loader caches small and bounded; avoid caching sensitive data globally.
- Instrument batch size, hit rate, and time spent per loader.
- Verify with query traces and slow-query logs, not guesswork.

```js
function createLoaders(services) {
  return {
    userById: new DataLoader(async (ids) => {
      const users = await services.users.findMany({ idIn: [...ids] });
      const byId = new Map(users.map((user) => [user.id, user]));
      return ids.map((id) => byId.get(id) ?? new Error("User not found"));
    }),
  };
}
```

Use the loader in the field resolver:

```js
const resolvers = {
  Order: {
    customer: (order, _args, { loaders }) =>
      loaders.userById.load(order.customerId),
  },
};
```

Anti-patterns: loader created at module scope, unbounded `IN` queries, caching
by user-controlled strings without normalization, hiding errors by returning
`null` for every failed key.

## Cursor-based connections

Use Relay-style connections for stable, paginated collections.

```graphql
type PageInfo {
  hasNextPage: Boolean!
  hasPreviousPage: Boolean!
  startCursor: String
  endCursor: String
}

type OrderEdge {
  cursor: String!
  node: Order!
}

type OrderConnection {
  edges: [OrderEdge!]!
  pageInfo: PageInfo!
}

type Query {
  orders(first: Int = 20, after: String, last: Int, before: String): OrderConnection!
}
```

Rules:

- Cursors are opaque encoded values; clients must not parse or synthesize them.
- Order by a deterministic key plus unique tiebreaker, for example
  `(created_at, id)`.
- Encode the sort criteria and boundary in the cursor or bind the cursor to the
  requested query shape; reject mismatched cursors.
- Bound `first`/`last`; reject both unless the contract explicitly defines it.
- Compute `hasNextPage`/`hasPreviousPage` deliberately; avoid over-fetching by
  one extra item when possible.
- Treat `totalCount` as a separate, potentially expensive field; protect it.
- Keep node identity stable across pages.

```json
{
  "data": {
    "orders": {
      "edges": [
        { "cursor": "b3JkXzEyNA", "node": { "id": "ord_124", "status": "PAID" } }
      ],
      "pageInfo": {
        "hasNextPage": true,
        "hasPreviousPage": false,
        "startCursor": "b3JkXzEyNA",
        "endCursor": "b3JkXzEyNA"
      }
    }
  }
}
```

## Persisted queries

Persisted/trusted documents replace arbitrary query text with an allowlisted
identifier or hash in production.

- Build a manifest from client documents during CI:

```json
{
  "8f14e45f": "query Orders($after: String) { orders(first: 20, after: $after) { edges { cursor node { id status } } pageInfo { hasNextPage endCursor } } }"
}
```

- Deploy the manifest with the server; clients send the hash/id plus variables.
- Reject unknown hashes with a clear error; never fall back to arbitrary
  queries in production.
- Keep old hashes until deployed clients stop using them; remove on a documented
  schedule.
- Validate the manifest in CI: unique hashes, parseable documents, schema
  validation, no forbidden fields.
- Persisted queries do not replace authorization or cost checks.
- In development, arbitrary queries may be allowed behind an explicit
  environment flag.

Client configuration is version-specific; verify current Apollo/Relay APIs.
Enable trusted document/persisted query transport for production builds and keep
the manifest generation reproducible.

## Partial error handling

GraphQL commonly returns both `data` and `errors`. Nullability determines how
far failure propagates.

- Every error has a safe `message`, optional `path`, and stable
  `extensions.code`.
- Use categories such as `VALIDATION_FAILED`, `UNAUTHORIZED`, `NOT_FOUND`,
  `CONFLICT`, `RATE_LIMITED`, `INTERNAL`.
- Add structured details under `extensions` only when safe and documented.
- Never expose stack traces, SQL, secrets, internal hostnames, or raw exception
  text.
- Non-null fields that fail null-propagate to the nearest nullable parent;
  design nullability with this behavior in mind.
- Log internally with correlation ids; return a safe reference only if policy
  allows.
- Document HTTP status behavior: validation/authn/transport failures may use
  4xx; partial execution often returns 200 with an `errors` array.

```json
{
  "data": {
    "order": {
      "id": "ord_123",
      "items": [
        null,
        { "id": "item_2", "name": "Keyboard" }
      ]
    }
  },
  "errors": [
    {
      "message": "Item is unavailable",
      "path": ["order", "items", 0],
      "extensions": { "code": "ITEM_UNAVAILABLE" }
    }
  ]
}
```

Clients must handle partial data: do not discard `data` whenever `errors` is
present, but do not assume every non-null position is populated.

## Apollo and Relay clients

- Co-locate fragments with the components that use them; avoid monolithic
  queries that fetch unused fields.
- Prefer fragment masking (Relay) and typed generated operations where
  available.
- Use normalized cache policies deliberately: identify objects with `id`,
  define merge/eviction rules, and avoid stale cache after mutations.
- Use variables for all dynamic values; never interpolate user input into query
  text.
- Set fetch policies explicitly (`cache-first`, `network-only`, etc.) based on
  data freshness needs.
- Handle loading, partial errors, and cache misses separately.
- Update cache after mutations via returned entities or documented refetches;
  avoid blindly clearing the whole cache.
- Send persisted document ids/hashes in production; keep dev tooling explicit.
- Never put tokens or secrets in GraphQL documents, variables, or URLs.

## Security and operations

- Authenticate the request; authorize every field and mutation argument.
- Enforce depth/complexity/rate limits at the gateway and server.
- Allowlist outbound URLs for fields that fetch remote data; prevent SSRF.
- Disable or restrict introspection per environment; it is not an auth control.
- Apply subscription-specific authz, message limits, and backpressure.
- Emit metrics: complexity score, depth, rejected queries, resolver duration,
  loader batch sizes, error codes, cache hit rate.
- Trace requests with correlation ids; redact variables containing sensitive
  data.
- Run schema checks, contract tests, and query fixtures in CI.
- Use canary rollout for schema changes and monitor new error codes.

## Patterns

| Pattern | Use | Boundary |
|---|---|---|
| Schema-first contract | Public API definition | SDL/repository |
| Thin resolver | Adapter from GraphQL to services | Resolver layer |
| Per-request DataLoader | Batch and cache relational access | Request context |
| Cursor connection | Stable pagination | Query/connection type |
| Persisted query manifest | Trusted production documents | CI + server allowlist |
| Query cost guard | DoS prevention | Parse/validate phase |
| Field-level authz | Least privilege | Per field/service call |
| Error boundary | Safe partial failure | Error formatter |
| Schema registry check | Compatibility enforcement | CI/deploy gate |
| Normalized client cache | Consistent client state | Apollo/Relay cache |

## Anti-patterns

- Exposing database tables, ORM models, or internal ids as the schema.
- Non-null fields that cannot be guaranteed, causing large null propagation.
- Unbounded list fields without cursors or limits.
- Querying `totalCount` by default on large collections.
- N+1 resolvers, global DataLoader instances, or unbounded batch queries.
- Arbitrary queries in production without persisted documents.
- Depth/complexity limits applied only on the client.
- Treating disabled introspection as security.
- Silent errors, generic `INTERNAL_SERVER_ERROR` for everything, or leaking raw
  exception details.
- Clients discarding all `data` whenever any error is present.
- Secrets in query text, variables logged verbatim, or URLs.

## Audit checklist

- [ ] Schema models domain concepts with documented descriptions/nullability.
- [ ] Inputs are dedicated types; mutation payloads have explicit error shape.
- [ ] Deprecation and additive evolution are used; registry checks pass.
- [ ] Resolvers are thin, authorized per field, and call service boundaries.
- [ ] Query depth, complexity/cost, aliases, root fields, bytes, and timeouts
      are enforced before execution.
- [ ] DataLoaders are per-request, bounded, cached, and instrumented.
- [ ] List fields use cursor connections with stable sort and opaque cursors.
- [ ] Persisted query manifest is generated in CI and enforced in production.
- [ ] Errors use safe messages, paths, and stable codes; nullability is sound.
- [ ] Apollo/Relay clients use fragments, variables, explicit cache policy, and
      partial-error handling.
- [ ] No secrets or PII in documents, variables, URLs, logs, or errors.
- [ ] Metrics, traces, and alerts cover cost, rejections, errors, and N+1.

## Audit output format

Findings must be grouped by **Blocking**, **Warning**, and **Suggestion**.
Each finding cites a file and line, explains risk and evidence, and gives the
smallest practical fix and verification.

```markdown
## Summary
Scope, schema/resolvers/clients reviewed, and overall readiness.

## Findings

### [Blocking] Title
- File: `path/to/file:line`
- Risk: concrete security, correctness, or availability impact.
- Evidence: SDL, resolver, query fixture, trace, or test result.
- Minimal fix: smallest change that resolves the finding.
- Verification: command, test, or trace proving the fix.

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
Commands, schema checks, resolver tests, client tests, and evidence.

## Residual risk
Accepted risk, owner, review date.
```

## Scripts

`scripts/check-graphql-skill.sh` is an offline structural check for this skill.

```sh
sh scripts/check-graphql-skill.sh
```

## References

- `web-backend` — application boundaries, validation, security, testing.
- `http`/HTTP standards guidance — transport behavior when available.
- `versioning` — additive schema evolution and deprecation.
- `testing` — contract and acceptance test patterns.
- `openrpc` — non-GraphQL RPC contract guidance.
