# Compatibility and Versioning

## Backward/forward compatibility

- Producers and consumers deploy at different times.
- New fields must have safe defaults.
- Old clients must ignore unknown fields.

## Breaking changes

- Reusing field number/tag.
- Changing field type incompatibly.
- Renaming field with JSON name dependency.
- Changing method/service semantics.
- Removing field without reserving.
- Changing enum number meaning.

## Safe changes

- Add new field with new number.
- Add new RPC method.
- Add new enum value (handle unknown).
- Add new service.

## Versioning

- Package version: `v1`, `v2` for major contract breaks.
- Prefer additive evolution before v2.
- Deprecate old fields/methods; reserve; remove only after migration window.

## Process

- Run proto lint/breaking checks in CI (`buf` or equivalent).
- Golden contract tests for critical APIs.
- Rollout canary; monitor error rates.
