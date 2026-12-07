# Compatibility and versioning

## Compatibility contract

Compatibility is behavioral, not merely schema shape.

Preserve:

- public method names;
- parameter names/positions/meaning;
- required vs optional semantics;
- result category and key fields;
- error categories/codes;
- retry/idempotency behavior;
- auth/authorization meaning;
- latency/streaming guarantees.

## Additive-compatible changes

Usually compatible:

- adding an optional method;
- adding an optional parameter to a documented contract if existing callers are
  unaffected;
- broadening an output schema by adding optional fields;
- adding new error categories/codes;
- adding documentation/examples/metadata;
- changing internal implementation while preserving public contract.

Careful even if "additive":

- newly required behavior, stricter validation, or stricter errors;
- optional parameters that are actually required for a successful call;
- adding fields to representations with unknown-field rejection;
- changing a notification into a request/response or vice versa.

## Breaking changes

Treat as breaking:

- renaming/removing/reusing a method;
- renaming/removing/reordering required parameters;
- making an optional field required or tightening schema constraints;
- changing result type/category or removing important result fields;
- changing error category/code semantics;
- changing retry/idempotency behavior;
- changing auth boundary;
- changing streaming backpressure/ordering/cancellation guarantees.

## Version policy

- Public method names should remain stable across patch/minor changes.
- Version API contract in `info.version`, not just implementation.
- Reserve retired methods/fields.
- Never reuse a retired identifier for a different meaning.
- Prefer adapter/bridge layers over overloading old names.
- For generated clients, regenerate and review diffs together with schema change.

## Rollout

1. Define additive contract.
2. Validate and test compatibility.
3. Ship server support.
4. Migrate consumers.
5. Deprecate old contract with owner/date.
6. Remove only after usage reaches zero and compatibility window closes.
