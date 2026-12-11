# Backpressure and scaling realtime streams

Realtime systems fail when producers outrun consumers or when fanout multiplies
a single event into thousands of slow writes. Design for bounded memory and
explicit policy.

## Sources of pressure

- Burst traffic, retries, or replay storms.
- Large messages/frames or expensive per-event work.
- Slow clients behind congested networks.
- Blocking downstream calls inside the stream pipeline.
- Fanout across many subscriptions/tenants/instances.

## Demand and flow control

- Prefer demand-driven/reactive pipelines where the runtime supports them:
  `Subscription.request(n)` in Reactive Streams, writable drain in Node streams.
- Bound queues with high/low water marks; pause the source above the high mark
  and resume below the low mark.
- Bound concurrency for per-event work; never spawn unbounded tasks.
- Use timeouts and deadlines for downstream calls.
- Load-shed at the edge (reject/429/503 or close) rather than growing memory
  without limit.

## Per-connection queue policy

| Policy | Semantics | Use |
|---|---|---|
| Error/close | Reject the connection when full | Strict correctness streams |
| Drop oldest | Keep newest items | Telemetry, presence |
| Drop latest | Keep queue head | Queued work with fairness |
| Coalesce/replace | Keep one latest value per key | Tickers, status updates |
| Snapshot + delta | Send current state, then changes | UI state recovery |
| Bounded replay | Keep last N with TTL | Resume after short gaps |

Implementation rules:

- One owner writes to the connection queue; avoid concurrent unsynchronized
  writes to the socket.
- Track queue depth, oldest event age, enqueue latency, and drops.
- Define policy per event class; do not treat all events equally.
- Close with an explicit backpressure code/reason when the consumer cannot keep
  up, and let the client reconnect with a snapshot.
- Isolate per-tenant queues so one tenant cannot starve others.

## Pub/sub choices

| Broker pattern | Strength | Watch |
|---|---|---|
| Redis Pub/Sub | Simple low-latency fanout | No replay; subscribers must be online |
| Redis Streams | Consumer groups, retention, replay | Operational capacity, trimming |
| NATS | Lightweight subjects, queue groups | Persistence depends on mode |
| Kafka | Durable log, partitions, replay | Higher latency/operational cost |
| Managed service | Less operations | Cost, quotas, regional limits |

Selection rules:

- Need replay? Use a log/stream with retention, not ephemeral pub/sub.
- Need ordering? Partition by a stable key; do not promise global order.
- Need fanout to many edge nodes? Broker topic per channel/tenant, not per user
  when avoidable.
- Need multi-region? Define replication, conflict, and presence semantics
  explicitly.

## Delivery semantics

- **At-most-once:** drop acceptable (telemetry, ephemeral presence).
- **At-least-once:** duplicate possible; consumers must be idempotent by event id.
- **Effectively-once:** idempotent consumer + transactional outbox/inbox; still
  verify, do not assume middleware magic.
- Document semantics per event class and encode them in tests and SLAs.

## Scaling topology

- Stateless edge nodes hold connections; broker handles cross-node fanout.
- Keep presence/subscription metadata in shared state if it must survive
  failover.
- Use sticky sessions only for unavoidable local state; document failover cost.
- Shard high-volume topics by tenant/entity key.
- Apply publisher-side rate limits and quotas before fanout.
- Isolate tenants with topic naming, credentials, and per-tenant limits.
- Handle broker outage with bounded local buffering, backpressure to producers,
  and explicit client reconnect signals.
- Multi-region: define regional ownership, replication lag, and reconnect/state
  resync policy.

## Observability

Metrics:

- active connections and subscriptions;
- queue depth and high-water events per connection/tenant;
- dropped, coalesced, and replayed events;
- publish latency and broker lag/consumer group lag;
- reconnect rate, resume success/gap rate;
- authz denials and validation failures;
- close reasons and backpressure-induced closures.

Alerts: growing queue depth, sustained drops, broker lag, reconnect storms,
rising authz denials, heartbeat miss rate. Use correlation ids; no secrets/PII.

## Testing

- Slow consumer: verify bounded memory and deterministic policy.
- Burst: many publishers/subscribers with per-tenant fairness.
- Gap/replay: expired cursor, duplicate event, out-of-order delivery.
- Broker failure: reconnect, backpressure upstream, no data loss beyond stated
  semantics.
- Failover: connection drain, sticky/no-sticky behavior, state resync.
- Load test with realistic message sizes and fanout ratios.

## Checklist

- [ ] Demand/backpressure model documented per transport.
- [ ] Per-connection and per-tenant queues bounded with water marks.
- [ ] Drop/coalesce/buffer/close policy explicit per event class.
- [ ] Broker, retention, replay, and ordering guarantees documented.
- [ ] Consumers idempotent where replay/at-least-once is possible.
- [ ] Fanout sharded; no unbounded global broadcast.
- [ ] Broker outage and reconnect behavior tested.
- [ ] Metrics/alerts cover queues, drops, lag, and reconnects.
