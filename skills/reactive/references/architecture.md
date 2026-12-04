# Event-Driven Reactive Architecture

## Contracts

- Define event/command schema, version, owner, compatibility rules.
- Prefer additive evolution; consumers tolerate unknown fields.
- Include correlation/causation IDs.

## Delivery semantics

| Semantic | Meaning | Requires |
|---|---|---|
| at-most-once | may lose | acceptable loss |
| at-least-once | may duplicate | idempotent consumer |
| effectively-once | no duplicate effect | outbox/inbox + idempotency |

## Consistency

- Use transactional outbox for DB + publish.
- Use inbox/dedup for consumer side.
- Handle reordering with sequence/version/partition key.

## Flow control

- Bound consumers and prefetch.
- Apply circuit breakers/timeouts.
- DLQ poison messages with observability and replay procedure.

## Topologies

- HTTP request/response: reactive when end-to-end non-blocking.
- SSE: server push, backpressure/cancel on disconnect.
- WebSocket: bidirectional; authn/authz, heartbeats, message limits.
- Messaging (Kafka/Rabbit/etc.): partitioning, consumer groups, offsets/acks.

## Tradeoffs

- Reactive adds cognitive/debug cost.
- Event-driven adds eventual consistency and operational complexity.
- Use only where concurrency/streaming/backpressure benefits are real.
