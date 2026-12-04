# API Versioning

## Default stance

Prefer backward-compatible evolution. Add fields/endpoints; avoid changing meaning. Version when breaking change is unavoidable or contract isolation is needed.

## Strategies

| Strategy | Example | Pros | Cons | Use when |
|---|---|---|---|---|
| URL path | `/v1/orders` | explicit, easy routing/cache | URL churn, duplicates | public APIs, major breaks |
| Header/media type | `Accept: application/vnd.app.v2+json` | clean URLs | harder testing/caching/debug | mature API platforms |
| Query param | `?version=2` | simple | cache/routing ambiguity, easy to miss | avoid for long-term public APIs |
| Package/module version | `pkg/v2` | clear for libraries | import churn | Go modules, libraries |
| No version + evolution | additive changes only | simplest | needs discipline | internal/controlled consumers |

## Backward-compatible changes

Usually safe:

- Add endpoint.
- Add optional request field with default.
- Add response field (if consumers ignore unknowns).
- Add optional query param.
- Add new enum value only if consumers handle unknown values defensively.

## Breaking changes

- Remove/rename endpoint, field, or enum value.
- Change type, format, meaning, or default.
- Make optional field required.
- Tighten validation incompatibly.
- Change auth, error model, pagination, or idempotency semantics incompatibly.
- Change status code meaning in breaking way.

## Lifecycle

1. Design additive alternative.
2. Announce deprecation with date and migration guide.
3. Add telemetry/logs for deprecated usage.
4. Support overlap period.
5. Remove after migration evidence.

## Checklist

- [ ] OpenAPI/contract updated.
- [ ] Breaking change classified and documented.
- [ ] Migration guide provided.
- [ ] Contract tests cover old/new behavior as needed.
- [ ] Deprecation signals and timeline defined.