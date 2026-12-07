# Migration and bridging

## Never assume wire equivalence

A semantic RPC method is not automatically equivalent to a JSON-RPC, gRPC,
ConnectRPC, tRPC, Cap'n Proto, or Workers RPC method.

Define semantic equivalence per method:

- caller identity/auth;
- operation type and idempotency;
- deadline/retry behavior;
- request/result shape;
- error category mapping;
- streaming/backpressure/ordering;
- cancellation/ownership lifecycle.

## Migration checklist

1. Inventory contracts, consumers, generated clients, auth, and telemetry.
2. Classify methods: safe direct mapping, adapter needed, protocol mismatch,
   breaking change, or not migratable.
3. Define source/target contracts and mapping rules.
4. Generate adapter at a boundary; do not leak either protocol into domain logic.
5. Add compatibility tests for each semantic property.
6. Roll out dual-contract or canary where supported.
7. Migrate consumers with owner/date.
8. Retire old contract after zero usage.
9. Keep rollback path and monitoring.

## Mapping guidance

| Concern | Guidance |
|---|---|
| Method names | stable public contract; adapter may expose legacy alias |
| Requests/results | explicit DTOs; no raw ORM/internal types |
| Required/optional | preserve behavior; don't add new required fields to old callers |
| Errors | explicit category/code mapping; no stack traces/internal topology |
| Deadlines | propagate and trim budgets across adapter |
| Streaming | explicit backpressure/ordering/lifecycle; don't collapse blindly |
| Capabilities | don't serialize as opaque IDs without permission model |
| Transport metadata | only pass validated, owned metadata |

## Adapter rules

- One direction at a time unless explicitly designed for bidirectional proxying.
- Validate input at the adapter.
- Convert errors once, with a small testable mapping table.
- Preserve trace context/correlation IDs.
- Rate limit at the outer protocol boundary.
- Avoid recursive adapter loops and retry amplification.

## Stop conditions

Stop and ask when a method has:

- behavior that cannot be expressed safely in target protocol;
- non-idempotency that target transport may retry;
- capability semantics without equivalent permission model;
- streaming ordering guarantees the target cannot preserve;
- contract changes requiring breaking consumer migration without plan.
