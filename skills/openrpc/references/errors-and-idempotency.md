# Errors, retries, idempotency, and deadlines

## Error taxonomy

Keep categories explicit:

| Category | Typical meaning |
|---|---|
| Input/validation | caller error independent of server state |
| Authentication | identity missing/invalid |
| Authorization | identity known but not allowed |
| Not found | requested resource/class unavailable to caller |
| Conflict/state | concurrency/precondition/already exists |
| Availability | transient infra/service failure |
| Rate/quota | bounded resource exhausted |
| Deadline | caller/server budget exhausted |
| Internal/data loss | server invariant broken |

Map error categories separately per protocol. Do not assume JSON-RPC application
codes equal gRPC status codes or ConnectRPC codes.

## Safe messages

- concise and actionable to the authorized caller;
- no stack traces;
- no SQL, internal file paths, dependency versions, host topology, or secrets;
- no personal/special-category data or unvalidated request payload dumps;
- structured `data` only when it is part of the contract.

## JSON-RPC

Use application codes outside the reserved JSON-RPC error range unless the error
is actually a protocol-level error. Document each code and retry behavior.

## gRPC / ConnectRPC

Use canonical codes. Do not use `INTERNAL` for normal validation/auth conflicts.

Retry only idempotent/safe operations, with:

- explicit retry policy;
- exponential backoff + jitter;
- maximum attempts and retry budget;
- deadline remaining check;
- no storm amplification.

## Idempotency

- Reads and explicit no-side-effect methods may be retried.
- Mutations are idempotent only if documented and implemented safely.
- Use idempotency keys/request IDs for create/payment/retryable mutation methods.
- Verify exactly-once semantics at the application level where needed.
- Document duplicate handling and result stability.

## Deadlines and cancellation

- Every call has a bounded deadline.
- Propagate remaining budget downstream; reserve time for cleanup.
- Do not retry after budget exhaustion.
- Check cancellation before expensive work; release resources.
- Do not hold request-scoped locks/resources beyond the request.
