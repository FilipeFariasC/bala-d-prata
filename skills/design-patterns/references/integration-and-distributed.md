# Integration and distributed patterns

These patterns manage **message shape, routing, delivery, and failure across
process boundaries**. They are where most distributed-system defects live:
duplicate delivery, lost messages, partial failure, stale state, and hidden
latency.

Use the [pattern entry template](../SKILL.md#pattern-entry-template) for every
choice. Assume networks fail, messages duplicate, and clocks drift. Make
idempotency, deadlines, ordering, and observability explicit.

---

### Pipes and Filters

**Intent.** Compose independent processing stages that transform a stream one
step at a time.

**Problem and forces.** A pipeline has several transformations. Stages should be
reusable, testable, and independently replaceable. Buffering, backpressure, and
failure must be defined.

**Shape.**

```text
source -> validate -> normalize -> enrich -> sink
          |          |           |
        filter     filter      filter
```

Roles: source, sink, filters, pipes/channels, optional buffer. Each filter reads
input, transforms, and writes output without knowing neighbors.

**Use when.**

- Transformations are independent and composable.
- Streaming or batching reduces memory.
- Stages need separate scaling or testing.

**Avoid when.**

- A single cohesive transformation is clearer.
- Stage order is unstable and hidden.
- A filter needs the whole input before producing anything.

**Consequences.** Reuse and independent scaling; buffering cost, backpressure
complexity, and harder end-to-end debugging.

**Boundaries and invariants.** Filters are pure or their side effects are
idempotent. Messages have a schema version and correlation ID. Pipes are bounded
and define full-buffer behavior. Failure policy (skip, retry, quarantine) is
explicit per stage.

**Testing and observability.** Test each filter and the composed pipeline with
representative and poison inputs. Track queue depth, throughput, lag, and
filtered/failed counts per stage.

**Comparison.** Chain of Responsibility selects one handler; Pipes and Filters
runs every stage. Decorator wraps one object; a pipeline transforms streams.

---

### Circuit Breaker

**Intent.** Stop calling a failing dependency for a bounded period and fail fast
or use a fallback.

**Problem and forces.** A slow or broken dependency exhausts threads and
cascades failure. Retrying blindly amplifies the outage. Recovery must be probed
safely.

**Shape.**

```text
closed: call normally, record outcomes
open: fail fast, no call to dependency
half-open: allow limited probes; close on success, reopen on failure
```

Roles: breaker, failure classifier, timer, fallback, caller. State transitions
are explicit and observable.

**Use when.**

- A remote call has meaningful failure and latency signals.
- A fallback or clear degraded response exists.
- The dependency can recover independently.

**Avoid when.**

- No reliable success/failure signal exists.
- The call is the only way to satisfy a hard invariant.
- The breaker hides a bug rather than an operational failure.

**Consequences.** Cascading-failure protection and faster feedback; stale open
state, wrong classification, and fallback drift.

**Boundaries and invariants.** Classify only genuine dependency failures as
breaker failures, not validation errors. Use bounded probe counts. Preserve
deadlines and cancellation. Fallback never weakens authorization or silently
publishes false success.

**Testing and observability.** Test thresholds, cooldown, half-open probes,
concurrent callers, and fallback behavior. Track state, failure rate, latency,
probe results, and fallback usage.

**Comparison.** Retry with Backoff repeats calls; Circuit Breaker suppresses
them. Timeout bounds one call; Bulkhead limits concurrency.

---

### Transactional Outbox

**Intent.** Persist state and the intent to publish a message in one local
transaction, then publish asynchronously.

**Problem and forces.** Updating a database and calling a broker cannot share
one ACID transaction. Direct publish loses messages on crash; publish-before-
commit creates false facts. Duplicate delivery is unavoidable.

**Shape.**

```text
begin transaction
  write business state
  write outbox row (type, payload, key, correlation id)
commit
relay polls/tails outbox -> publish -> mark published
```

Roles: outbox store, relay/publisher, broker, consumer. The relay is idempotent
and restartable.

**Use when.**

- State change and event publication must be atomic.
- The broker is unavailable independently of the database.
- Consumers can handle at-least-once delivery.

**Avoid when.**

- No durable local store exists.
- A single local transaction already covers all work.
- Eventual publication is unacceptable.

**Consequences.** Reliable publication and crash safety; relay lag, duplicate
delivery, and cleanup burden.

**Boundaries and invariants.** Outbox rows are immutable and ordered by commit
sequence. Publish is at-least-once and consumers are idempotent. Payload schema
is versioned. Retention and archival are bounded. Never include secrets in
payloads.

**Testing and observability.** Test crash after commit before publish, duplicate
publish, ordering, and relay restart. Track oldest unpublished age, publish
lag, duplicate rate, and dead letters.

**Comparison.** Saga coordinates a long transaction; Outbox makes one publish
atomic with a local commit. Domain Event is the fact; Outbox is the delivery
mechanism.

---

### Saga

**Intent.** Manage a long-running transaction across services as a sequence of
local transactions with compensations.

**Problem and forces.** A business transaction spans services and cannot use one
distributed lock. Partial completion is inevitable. Failures must leave the
system in an accepted state.

**Shape.**

```text
orchestrator: reserve -> charge -> ship
                  \ fail: cancelReservation, refund

choreography: each service reacts to events and emits next fact
```

Roles: saga coordinator or orchestrator, participants, local transactions,
compensations. Each step is idempotent and independently commitable.

**Use when.**

- Work spans multiple services or bounded contexts.
- Compensation is semantically valid.
- Users can tolerate intermediate states.

**Avoid when.**

- A local transaction is sufficient.
- Compensation cannot restore an accepted state.
- The team cannot operate monitoring and recovery tooling.

**Consequences.** No distributed lock and independent service autonomy; complex
failure paths, compensations, and debugging.

**Boundaries and invariants.** Every step has a unique ID, idempotency key, and
timeout. Compensations are explicit and tested. Final states are named and
observable. Never promise ACID semantics across services.

**Testing and observability.** Test each failure point, retry, duplicate step,
compensation, and timeout. Trace saga ID across services. Track step state,
age, compensation success, and stuck sagas.

**Comparison.** Transactional Outbox solves local publish atomicity; Saga
coordinates cross-service work. Unit of Work is local to one transaction.

---

### Message Channel

**Intent.** Provide a named conduit through which producers and consumers
exchange messages.

**Problem and forces.** Producers and consumers should not know each other's
addresses. Delivery semantics, buffering, and ordering need one boundary.

**Shape.**

```text
producer -> channel(queue/topic/stream) -> consumer
```

Roles: producer, channel, consumer. Channel configuration owns durability,
ordering, retention, and access policy.

**Use when.**

- Decoupling senders from receivers.
- Buffering bursts or surviving consumer downtime.
- You need explicit delivery semantics.

**Avoid when.**

- A direct in-process call is sufficient.
- Channel ownership and schema ownership are unclear.
- The channel becomes a shared dump for unrelated message types.

**Consequences.** Decoupling and buffering; operational surface, duplicates, and
stale messages.

**Boundaries and invariants.** One logical message type or contract per channel.
Producers validate against the schema. Consumers are idempotent. Retention,
max size, and access control are configured.

**Testing and observability.** Contract-test producers and consumers. Track depth,
age, throughput, and dropped/expired messages.

**Comparison.** Message Bus routes among channels; Point-to-Point and
Publish-Subscribe are channel delivery variants.

---

### Point-to-Point Channel

**Intent.** Deliver each message to exactly one consumer among competing
receivers.

**Problem and forces.** Work must be distributed, not broadcast. Consumers share
a queue and scale horizontally. Duplicate processing must be avoided.

**Shape.**

```text
producer -> work queue -> consumer A/B/C (one takes each message)
```

Roles: producer, queue, competing consumers. Acknowledgement controls redelivery.

**Use when.**

- Tasks are interchangeable units of work.
- Horizontal scaling is needed.
- At-least-once delivery with idempotent handlers is acceptable.

**Avoid when.**

- Every consumer must see every event: use Publish-Subscribe.
- Strict global order is required with multiple consumers.
- Consumers need different filters: use a router.

**Consequences.** Load balancing and scale; ordering loss and duplicate work if
handlers are not idempotent.

**Boundaries and invariants.** Acknowledge only after successful processing.
Validate idempotency keys. Use visibility timeouts and dead-lettering. Do not
hold long transactions while consuming.

**Testing and observability.** Test concurrent consumers, redelivery, poison
messages, and ordering assumptions. Track queue depth, consumer lag, ack latency,
and duplicates.

**Comparison.** Publish-Subscribe broadcasts; Point-to-Point competes. Message
Router chooses channels by rule.

---

### Publish-Subscribe Channel

**Intent.** Deliver each event to all interested subscribers.

**Problem and forces.** Many independent consumers need the same fact.
Subscribers join and leave without producer changes. Delivery is eventual.

**Shape.**

```text
publisher -> topic -> subscriber A, B, C
```

Roles: publisher, topic, subscribers. Subscriptions are durable or ephemeral by
contract.

**Use when.**

- Facts have multiple independent consumers.
- Consumers own their own projections or side effects.
- Replay is useful.

**Avoid when.**

- Only one worker should process a task: use Point-to-Point.
- Consumers must influence the publisher's transaction.
- Fan-out cost is unbounded.

**Consequences.** Loose coupling and extensibility; duplicate infrastructure
cost, eventual delivery, and subscriber lag.

**Boundaries and invariants.** Events are immutable facts with versioned schemas.
Subscribers are idempotent and own offsets. Producers do not depend on subscriber
availability. Minimize sensitive data in events.

**Testing and observability.** Test late subscribers, replay, schema versions,
and failing subscribers. Track subscriber lag and fan-out count.

**Comparison.** Observer is in-process; Publish-Subscribe crosses process and
durability boundaries. Event Bus adds routing and delivery policy.

---

### Message Router

**Intent.** Route a message to a channel based on content, headers, or rules.

**Problem and forces.** Producers should not know every destination. Routing rules
change independently of producers. Unknown messages need a safe path.

**Shape.**

```text
inbound -> evaluate rules -> channel A / channel B / dead letter
```

Roles: router, rules, inbound and outbound channels. Rules are explicit and
versioned.

**Use when.**

- Destinations depend on message type, tenant, or priority.
- Routing policy changes more often than producers.
- Invalid routes need auditing.

**Avoid when.**

- Routing rules are trivial and fixed in one producer.
- The router becomes a business-rules engine.
- Rules depend on hidden external state.

**Consequences.** Centralized routing; single point of failure and rule complexity.

**Boundaries and invariants.** Routing decisions are pure and deterministic for
a given message and rule version. Unknown destinations are quarantined, not
dropped. Rules preserve tenant isolation and authorization.

**Testing and observability.** Test every rule branch, default path, and rule
version. Track route counts and unknown-route rates.

**Comparison.** Chain of Responsibility routes through handlers in one process;
Message Router selects channels across a system. Message Translator changes
shape, not destination.

---

### Message Translator

**Intent.** Convert a message from one schema or protocol to another.

**Problem and forces.** Producers and consumers use different names, units, or
versions. Translation must be explicit, testable, and safe.

**Shape.**

```text
foreign payload -> validate -> map -> local event -> validate
```

Roles: translator, source and target schemas. Translation is one responsibility
at the boundary.

**Use when.**

- Integrating different systems or schema versions.
- Normalizing units, identifiers, and error shapes.
- Replacing one producer should be local.

**Avoid when.**

- Both sides already share a published language.
- The translator starts adding business rules.
- Mapping silently discards unknown fields.

**Consequences.** Interoperability and local model protection; mapping drift and
lossy conversions.

**Boundaries and invariants.** Validate before and after mapping. Preserve
correlation IDs and versions. Unknown required fields fail; optional unknown
fields are explicitly ignored. Never log sensitive fields.

**Testing and observability.** Recorded-fixture tests for each source version.
Track validation failures and unknown-field rates.

**Comparison.** Adapter translates an interface; Message Translator translates
data. Anti-Corruption Layer may contain several translators.

---

### Envelope Wrapper

**Intent.** Put message metadata in a stable envelope around a changing payload.

**Problem and forces.** Infrastructure needs routing, correlation, version, and
retry metadata without polluting business payloads. Consumers need a uniform
way to inspect messages.

**Shape.**

```text
Envelope {
  id, type, version, correlationId, tenantId?, timestamp,
  retryCount, payload
}
```

Roles: envelope, payload, producer, consumer, infrastructure. Envelope fields
are owned by the messaging contract.

**Use when.**

- Several message types share operational metadata.
- Tracing, deduplication, and versioning need uniform fields.
- Payloads evolve independently.

**Avoid when.**

- A single message type with no operational needs.
- The envelope grows arbitrary business fields.
- Envelope data leaks into domain entities.

**Consequences.** Uniform operations and tracing; extra bytes and schema
governance.

**Boundaries and invariants.** Envelope fields are validated by infrastructure,
payload by its contract. Never put secrets in headers. Tenant identifiers must
be authorized and isolated. Preserve envelope fields across translations.

**Testing and observability.** Test missing/invalid envelope fields, version
mismatch, and correlation propagation. Track malformed-envelope rates.

**Comparison.** Message Translator changes payload; Envelope Wrapper standardizes
metadata. Correlation Identifier is an envelope field.

---

### Correlation Identifier

**Intent.** Attach a shared identifier that ties related messages and traces
together.

**Problem and forces.** Async flows scatter one request across many messages.
Debugging and deduplication need a stable thread. Ordering may be inferred from
sequence numbers.

**Shape.**

```text
requestId -> command -> events -> replies all carry correlationId
```

Roles: originator, correlation ID, participants, tracer. IDs are propagated,
not regenerated.

**Use when.**

- A flow spans several channels or services.
- Retries, replies, and compensations must be associated.
- Observability needs end-to-end tracing.

**Avoid when.**

- A single synchronous call carries the full context.
- IDs contain personal data or secrets.
- The ID is mutable or reused incorrectly.

**Consequences.** Traceability and deduplication; ID propagation bugs and
cardinality costs in telemetry.

**Boundaries and invariants.** IDs are opaque, immutable, and generated at the
origin. Preserve them through translation and retries. Do not use them for
authorization. Bound telemetry cardinality.

**Testing and observability.** Assert propagation across every hop. Track missing
or mismatched correlation IDs.

**Comparison.** Envelope Wrapper carries the ID; Idempotent Consumer may use it
for deduplication.

---

### Idempotent Consumer

**Intent.** Make message handling safe under duplicate delivery.

**Problem and forces.** At-least-once delivery repeats messages. Retries and
replays are normal. Side effects must happen once.

**Shape.**

```text
handle(message):
  if seen(message.id): return previousResult
  begin transaction
    insert seen(id)
    apply effect
  commit
```

Roles: consumer, deduplication store, message ID, effect. The check and record
are atomic with the effect.

**Use when.**

- Brokers can redeliver.
- Producers retry without a stable exactly-once guarantee.
- Effects are not naturally idempotent.

**Avoid when.**

- The effect is already idempotent by key.
- A message has no stable identity.
- Deduplication state grows unbounded.

**Consequences.** Duplicate safety; storage and retention cost, and possible
dedupe-window mistakes.

**Boundaries and invariants.** Deduplication keys are derived from immutable
message IDs, not payload hashes that change with schema. Record and effect share
one transaction where possible. Bound retention and document replay semantics.

**Testing and observability.** Test duplicate, out-of-order, and concurrent
delivery. Track duplicate rate and dedupe-store growth.

**Comparison.** Transactional Outbox causes duplicates; Idempotent Consumer
handles them. Circuit Breaker controls retries.

---

### Dead Letter Channel

**Intent.** Move messages that cannot be processed to a quarantined channel for
inspection.

**Problem and forces.** Poison messages block queues. Silent drops hide defects.
Operators need evidence and replay options.

**Shape.**

```text
consumer fails after policy -> dead letter channel
{original message, error, attempts, timestamps, correlationId}
```

Roles: consumer, retry policy, dead letter channel, operator/replayer.

**Use when.**

- Messages can fail permanently.
- Teams can inspect and replay quarantined messages.
- Loss is unacceptable.

**Avoid when.**

- No one owns the dead letter queue.
- The channel becomes a dumping ground for normal failures.
- Sensitive payloads cannot be safely stored.

**Consequences.** Visibility and recovery; storage, privacy, and operational
burden.

**Boundaries and invariants.** Classify transient vs permanent failures before
dead-lettering. Redact secrets and personal data. Define retention and replay
authorization. Alert on rate and age.

**Testing and observability.** Test malformed messages, exhausted retries, and
replay. Track dead-letter rate, age, and reasons.

**Comparison.** Retry with Backoff handles transient failure; Dead Letter
Channel handles terminal failure.

---

### Retry with Backoff

**Intent.** Retry transient failures with increasing delay and bounded attempts.

**Problem and forces.** Temporary faults recover. Immediate retries amplify load.
Some failures are permanent and must not be retried.

**Shape.**

```text
attempt -> failure -> wait(backoff + jitter) -> attempt
stop after max attempts or deadline
```

Roles: caller, retry policy, classifier, deadline. Jitter prevents synchronized
retry storms.

**Use when.**

- Failures are demonstrably transient.
- The operation is idempotent or safely keyed.
- Deadline and attempt limits are enforced.

**Avoid when.**

- The failure is deterministic (bad input, authorization).
- The operation has non-idempotent side effects without a key.
- Retries hide a broken dependency indefinitely.

**Consequences.** Improved resilience; added latency, load amplification, and
duplicate side effects if misused.

**Boundaries and invariants.** Retry only classified transient failures. Cap
attempts and total time. Propagate cancellation. Use jitter. Pair with Circuit
Breaker and idempotency keys.

**Testing and observability.** Test transient-then-success, permanent failure,
deadline, and duplicate effects. Track retry counts, success-after-retry, and
retry storms.

**Comparison.** Circuit Breaker stops calls; Retry repeats them. Timeout bounds
each attempt.

---

### Competing Consumers

**Intent.** Run multiple consumers against one channel to scale processing.

**Problem and forces.** Work arrives faster than one consumer can handle.
Consumers need horizontal scaling without partitioning by hand.

**Shape.**

```text
queue -> consumer 1
      -> consumer 2
      -> consumer N
```

Roles: queue, consumer group, acknowledgement, partition/key strategy.

**Use when.**

- Tasks are independent and order is not globally required.
- Throughput must scale horizontally.
- Consumers are idempotent.

**Avoid when.**

- Strict ordering per stream matters and keys are not stable.
- Consumers share non-thread-safe local state.
- Work requires exclusive access to a scarce resource.

**Consequences.** Throughput and fault tolerance; ordering, concurrency, and
duplicate-processing risks.

**Boundaries and invariants.** Use stable keys for per-key ordering. Validate
concurrency limits. Acknowledge after success. Never assume shared memory across
consumers.

**Testing and observability.** Test concurrent processing, redelivery, and
per-key ordering. Track consumer count, lag, ack latency, and duplicates.

**Comparison.** Point-to-Point Channel is the delivery model; Competing
Consumers is the scaling strategy. Bulkhead limits concurrency.

---

### Message Bus

**Intent.** Provide a shared infrastructure component that routes messages among
participants.

**Problem and forces.** Many producers and consumers need mediated routing,
translation, and delivery. Direct connections create a mesh.

**Shape.**

```text
participants -> bus -> channels/routers/translators -> participants
```

Roles: bus, channels, routers, adapters, participants.

**Use when.**

- Many systems integrate with different protocols.
- Routing and translation are shared concerns.
- Governance is centralized.

**Avoid when.**

- The bus becomes a central bottleneck or single point of failure.
- Simple direct channels suffice.
- Bus logic hides business ownership.

**Consequences.** Centralized integration; operational criticality and potential
coupling to bus capabilities.

**Boundaries and invariants.** Contracts are versioned. Tenant isolation and
authorization are enforced at the bus edge. Participants remain replaceable.
Bus rules are infrastructure, not domain policy.

**Testing and observability.** Contract tests per participant. Track routing
failures, latency, channel depth, and bus availability.

**Comparison.** Message Channel is one conduit; Message Bus is the routing
fabric. Event Bus is a bus specialized for facts.

---

### Event Bus

**Intent.** Distribute immutable facts to subscribers through a shared event
infrastructure.

**Problem and forces.** Producers should announce facts without knowing
consumers. Consumers need replay, fan-out, and loose coupling.

**Shape.**

```text
producer -> event bus/topic -> subscribers with offsets
```

Roles: publisher, event bus, subscribers, offsets/subscriptions.

**Use when.**

- Multiple consumers react to the same facts.
- Replay and projection rebuild are required.
- Domain events already exist.

**Avoid when.**

- The event bus is used for synchronous request/reply.
- Consumers require strong consistency with the publisher.
- Event schema ownership is unclear.

**Consequences.** Decoupling and replay; eventual consistency, duplicate
delivery, and schema governance.

**Boundaries and invariants.** Events are facts, not commands. Schemas are
versioned and additive-first. Subscribers are idempotent and own offsets.
Publish through an outbox when atomicity with state matters.

**Testing and observability.** Test replay, duplicate events, out-of-order
delivery, and schema compatibility. Track lag and dead-letter rate.

**Comparison.** Observer is in-process; Event Bus is durable and cross-service.
Publish-Subscribe Channel is the channel form; Event Bus adds routing and
subscription management.

---

### API Gateway

**Intent.** Provide one external entry point that routes, authenticates, and
controls access to backend services.

**Problem and forces.** Clients should not know internal service topology.
Cross-cutting concerns (TLS, rate limit, auth, CORS) are duplicated otherwise.
Backend APIs evolve independently.

**Shape.**

```text
client -> gateway -> service A/B/C
          | auth, limits, routing, telemetry
```

Roles: gateway, backend services, policies. The gateway owns edge concerns, not
business rules.

**Use when.**

- Multiple services are exposed to external clients.
- Edge policies must be consistent.
- Protocol translation is required.

**Avoid when.**

- A single service with no edge concerns.
- The gateway becomes a business orchestration layer.
- It is the only enforcement point for authorization that also belongs inside.

**Consequences.** Unified edge and reduced client coupling; critical
infrastructure and possible bypass risks.

**Boundaries and invariants.** Enforce TLS, authentication, rate limits, and
request validation at the edge. Authorize again at service boundaries where
data sensitivity requires it. Do not log secrets or tokens. Preserve correlation
IDs. Avoid long-lived retry loops.

**Testing and observability.** Test routing, auth failures, rate limits, and
backend failures. Track status codes, latency, limit rejections, and bypass
attempts.

**Comparison.** Facade simplifies a subsystem for callers; API Gateway is an
operational edge. Message Router routes messages, not external HTTP traffic.

---

### Bulkhead

**Intent.** Isolate resources so one failing workload cannot consume all
capacity.

**Problem and forces.** Shared pools allow one slow dependency to starve all
work. Failure should be contained. Capacity is finite.

**Shape.**

```text
pool A -> dependency A
pool B -> dependency B
separate queues and concurrency limits
```

Roles: resource pools, workloads, limits, rejection policy.

**Use when.**

- Dependencies have different reliability or latency profiles.
- Tenant or workload isolation is required.
- Failure containment is more valuable than maximum utilization.

**Avoid when.**

- Workloads are identical and utilization dominates.
- Limits are set without load measurements.
- Isolation creates too many idle pools.

**Consequences.** Failure containment and predictable capacity; lower utilization
and more configuration.

**Boundaries and invariants.** Limits are explicit and measured. Rejection and
shedding behavior is defined. Do not bypass a bulkhead through shared globals.
Tenant isolation must not be defeated by a shared pool.

**Testing and observability.** Test saturation, rejection, and recovery of one
pool while others continue. Track pool utilization, queue depth, and rejections.

**Comparison.** Circuit Breaker stops failing calls; Bulkhead limits resource
sharing. Timeout bounds individual calls.

---

### Timeout

**Intent.** Bound how long an operation may wait before failing explicitly.

**Problem and forces.** A hung dependency holds threads and user requests.
Retry and circuit logic need a deadline. Timeouts must propagate across hops.

**Shape.**

```text
deadline = now + 2s
call(dependency, deadline)
remaining = deadline - now
nextCall(remaining)
```

Roles: caller, deadline, dependency, cancellation. Deadline is absolute, not
per-hop.

**Use when.**

- Any network or external I/O call exists.
- Work has a user-visible latency budget.
- Retries and fallbacks need a hard stop.

**Avoid when.**

- Local pure computation has no wait state.
- The timeout is longer than the caller can wait.
- Timeout value is copied per retry and extends total latency.

**Consequences.** Predictable latency and resource release; spurious failures if
too tight, and wasted work if too loose.

**Boundaries and invariants.** Use absolute deadlines and propagate remaining
time. Cancel downstream work when the deadline expires. Treat timeout as a
classified failure for retry/circuit decisions. Do not log secrets in timeout
errors.

**Testing and observability.** Test boundary values, cancellation, retry budget,
and downstream deadline propagation. Track timeout rate by operation and
dependency.

**Comparison.** Circuit Breaker suppresses calls; Retry repeats calls; Timeout
bounds each attempt and the whole operation.

---

### Scatter-Gather

**Intent.** Send a request to multiple recipients and combine their responses.

**Problem and forces.** A result requires parallel queries or bids. Recipients
fail independently. Deadlines and partial results need a policy.

**Shape.**

```text
request -> fan-out to A/B/C -> gather -> combine -> response
```

Roles: initiator, recipients, gatherer, combination policy.

**Use when.**

- Independent responses can be computed in parallel.
- Partial results have defined semantics.
- Latency budget is bounded.

**Avoid when.**

- A single authoritative source exists.
- Combining results is business logic without a clear contract.
- Fan-out creates excessive load.

**Consequences.** Lower latency and broader coverage; complexity in combining,
failure, and cancellation.

**Boundaries and invariants.** Each recipient has a deadline and auth scope.
Combination is deterministic or documents tie-breaking. Partial results are
explicit, never presented as complete. Cancel outstanding calls on settle.

**Testing and observability.** Test all-success, partial, timeout, duplicate,
and conflicting responses. Track fan-out count, gather latency, and partial
result rate.

**Comparison.** Aggregator combines related messages over time; Scatter-Gather
combines responses to one request. Pipes and Filters transforms a stream.

---

### Aggregator

**Intent.** Combine related messages into one result based on correlation and
completion rules.

**Problem and forces.** A logical result arrives as several messages. Messages
may be duplicated, late, or out of order. Completion must be detectable.

**Shape.**

```text
correlated messages -> buffer by group -> release when complete
```

Roles: aggregator, correlation key, buffer, release condition, optional timeout.

**Use when.**

- Results are naturally split across messages.
- You need batching, joining, or event compaction.
- Late and duplicate messages are expected.

**Avoid when.**

- One message already carries the complete result.
- Completion is subjective or unbounded.
- Buffer size cannot be bounded.

**Consequences.** Complete combined results; buffering cost, late data, and
memory risks.

**Boundaries and invariants.** Buffer size and age are bounded. Duplicate
messages are deduplicated. Release policy is explicit (count, timeout, marker).
Late messages have a documented path.

**Testing and observability.** Test duplicates, out-of-order, partial groups,
timeouts, and overflow. Track group count, age, and released/late messages.

**Comparison.** Scatter-Gather gathers one request's responses; Aggregator
combines arbitrary correlated messages. Resequencer restores order rather than
combining.

---

### Resequencer

**Intent.** Reorder messages that arrived out of sequence.

**Problem and forces.** Parallel transport or retries reorder messages. A
consumer requires ordered application. Gaps must be handled without blocking
forever.

**Shape.**

```text
sequence 1,3,2 -> buffer 3 -> release 1,2,3 when gap filled
```

Roles: resequencer, sequence number, buffer, gap policy.

**Use when.**

- Order is semantically required.
- Sequence numbers are stable and monotonic per stream.
- Late messages are bounded.

**Avoid when.**

- Order is not required; use idempotent consumers.
- Sequence numbers restart unexpectedly.
- Waiting for a missing message would block critical work.

**Consequences.** Ordered delivery; buffering and head-of-line blocking.

**Boundaries and invariants.** Scope sequences per key/stream, not globally.
Set max buffer size and gap timeout. Define behavior on timeout: skip, fail, or
quarantine. Preserve correlation IDs.

**Testing and observability.** Test duplicates, gaps, late arrivals, timeout,
and overflow. Track buffer size, gap age, and skipped sequences.

**Comparison.** Aggregator combines messages; Resequencer only orders them.
Competing Consumers can cause reordering that this pattern repairs.

---

### Claim Check

**Intent.** Replace a large message payload with a reference to external storage.

**Problem and forces.** Brokers and channels have size limits. Large payloads
increase cost and replay weight. Consumers need the full data.

**Shape.**

```text
message { claimId, metadata } -> consumer -> fetch payload from store
```

Roles: producer, claim store, message, consumer. The claim is an immutable,
authorized reference.

**Use when.**

- Payloads are large relative to channel limits.
- Several consumers need the same payload.
- Storage access can be authorized and audited.

**Avoid when.**

- Payloads are small.
- The store becomes unavailable or slower than the broker.
- The claim cannot be isolated per tenant.

**Consequences.** Smaller messages and cheaper fan-out; extra fetch, authorization,
and retention coupling.

**Boundaries and invariants.** Claims are opaque, versioned, and expire by
policy. Access is authorized per tenant and consumer. Never place secrets in
claims. Define cleanup with consumer completion.

**Testing and observability.** Test missing/expired claims, unauthorized access,
and cleanup. Track claim fetch latency and failure rate.

**Comparison.** Envelope Wrapper carries metadata; Claim Check moves payload
out of band. Message Translator may convert payloads before checkout.
