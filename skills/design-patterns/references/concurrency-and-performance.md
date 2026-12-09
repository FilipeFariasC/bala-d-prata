# Concurrency and performance patterns

These patterns manage **state under concurrency, runtime structure, and cost**.
They should follow measurement: choose them after identifying a real contention,
allocation, locality, or error-modeling bottleneck.

Use the [pattern entry template](../SKILL.md#pattern-entry-template) for every
choice. Prefer language/runtime primitives when they already provide the needed
guarantee safely.

---

### Actor Model

**Intent.** Model concurrent workers as isolated actors that communicate only by
messages.

**Problem and forces.** Shared mutable state causes races and lock contention.
Work is naturally concurrent and stateful. Backpressure, failure, and location
need explicit handling.

**Shape.**

```text
actor A { mailbox, state, behavior }
send(A, message) -> mailbox -> A processes one message at a time
actor can send to B, create children, or change behavior
```

Roles: actor, mailbox, message, supervisor. Actors own their state; no direct
shared access.

**Use when.**

- Many independent stateful workers exist.
- Message-driven concurrency fits the domain.
- Isolation and supervision are available in the runtime.

**Avoid when.**

- A lock-free data structure or queue is enough.
- Strict synchronous request/response dominates.
- The team cannot reason about async message ordering and failure.

**Consequences.** Isolation and scalable concurrency; message latency, mailbox
growth, and debugging complexity.

**Boundaries and invariants.** Messages are immutable. Actors process one message
at a time and do not expose mutable state. Mailboxes are bounded or backpressure
is explicit. Supervisors define restart and failure policy. Never block an actor
on slow I/O; use async boundaries.

**Testing and observability.** Test message ordering per sender, mailbox overflow,
restart behavior, and idempotent handling. Track mailbox depth, processing time,
restarts, and dead letters.

**Comparison.** Object Pool reuses objects; Actor Model isolates concurrent
state. Event Queue moves work to a queue without requiring actor semantics.
Competing Consumers scales processing across workers.

---

### ECS

**Intent.** Represent entities as identities with components, and behavior as
systems operating over component sets.

**Problem and forces.** Deep inheritance trees combine unrelated traits. Many
objects share subsets of behavior and data. Data-oriented iteration dominates
runtime cost.

**Shape.**

```text
entity: id
components: Position, Velocity, Renderable, Health
systems: Movement uses Position + Velocity; Rendering uses Position + Renderable
```

Roles: entity identity, component data, system behavior, optional archetypes.
Data and behavior are separated.

**Use when.**

- Runtime objects need many orthogonal capabilities.
- Behavior is data-driven and frequently combined.
- Iteration over large homogeneous component sets is a hot path.

**Avoid when.**

- Domain objects are few and behavior is cohesive.
- The system becomes a generic data store with business rules scattered in
  systems.
- Framework cost exceeds the measured benefit.

**Consequences.** Flexible composition and cache-friendly iteration; indirection,
identity complexity, and harder encapsulation.

**Boundaries and invariants.** Components are plain data with no hidden I/O.
Systems are deterministic where possible and own one concern. Entity IDs are
stable and never reused while referenced. Component schemas are versioned.
Do not leak ECS internals into public contracts.

**Testing and observability.** Test systems with small component sets, including
missing and duplicate components. Track system time, component counts, and
archetype churn in measured workloads.

**Comparison.** Component is the unit; ECS is the architecture. Object Pool
may manage component storage. Data Locality is the performance reason ECS often
wins. Flyweight shares immutable data, not runtime state.

---

### Object Pool

**Intent.** Reuse a bounded set of initialized objects instead of allocating and
discarding them repeatedly.

**Problem and forces.** Allocation and initialization are expensive. Garbage or
cleanup pressure is measurable. Borrowed objects must be returned correctly.

**Shape.**

```text
pool.acquire() -> object
use(object)
pool.release(object)   # reset state before reuse
```

Roles: pool, pooled object, factory/reset policy, client. The pool owns lifetime;
clients borrow temporarily.

**Use when.**

- Object creation is measured as a bottleneck.
- Objects are expensive or scarce (connections, buffers, threads).
- Reset semantics are well defined.

**Avoid when.**

- Objects are cheap or short-lived without pressure.
- Borrowed objects hold tenant/user state.
- The pool hides leaks or unbounded growth.

**Consequences.** Lower allocation cost and predictable resource use; stale-state
bugs, contention, and complex lifecycle.

**Boundaries and invariants.** Pools are bounded and observable. `release()`
fully resets state. Borrow timeouts are explicit. Objects are never shared
across tenants with residual state. Close or destroy on shutdown.

**Testing and observability.** Test exhaustion, timeout, double release, stale
state, and concurrent borrow. Track pool size, wait time, borrow duration, and
leak indicators.

**Comparison.** Flyweight shares immutable intrinsic state; Object Pool reuses
mutable whole objects. Singleton controls one instance, not many.

---

### Data Locality

**Intent.** Arrange data so frequently accessed values are close together in
memory or storage.

**Problem and forces.** Cache misses or I/O dominate cost. Object graphs scatter
related data. Changes must preserve correctness and measured improvement.

**Shape.**

```text
array of positions, array of velocities, array of health
system iterates arrays contiguously instead of chasing pointers
```

Roles: data layout, access pattern, systems/consumers. Layout follows measured
access, not conceptual hierarchy.

**Use when.**

- Profiling shows cache, memory bandwidth, or I/O dominance.
- Large homogeneous collections are iterated repeatedly.
- The runtime exposes predictable layout choices.

**Avoid when.**

- No measurement exists.
- Data access is random or small.
- Readability and correctness would degrade for negligible gain.

**Consequences.** Significant speedups on hot paths; code complexity and coupling
to layout.

**Boundaries and invariants.** Preserve semantic ownership and tenant isolation.
Do not co-locate sensitive data with broadly accessible data. Keep mapping
between logical objects and storage explicit. Validate with repeated benchmarks.

**Testing and observability.** Keep behavior tests independent of layout. Record
baseline and after measurements with the same environment. Watch memory use and
regressions.

**Comparison.** ECS is a structural pattern that often enables locality; Data
Locality is the optimization principle. Object Pool controls object lifetime,
not layout.

---

### Result/Either

**Intent.** Represent success or failure as an explicit value with typed outcomes.

**Problem and forces.** Failures are part of normal business flow. Exceptions hide
control flow or cross boundaries with implementation details. Callers need
actionable error information.

**Shape.**

```text
Result<Order, Error> = Ok(order) | Err(error)
match result:
  Ok(order) -> continue(order)
  Err(NotFound) -> return notFound()
  Err(Conflict) -> retryOrReconcile()
```

Roles: result type, success value, error value, caller. Error types are part of
the contract.

**Use when.**

- Failure is expected and handled locally.
- A boundary must return a stable error shape.
- Composition of fallible steps needs clarity.

**Avoid when.**

- The language's exception model is idiomatic and failures are exceptional.
- Every function is wrapped in ceremony without handled cases.
- Error values contain stack traces or internal details exposed externally.

**Consequences.** Explicit behavior and compiler/runtime assistance; verbosity
and possible error-type proliferation.

**Boundaries and invariants.** Errors are safe, actionable, and categorized by
cause (validation, not found, conflict, unauthorized, transient, internal).
Never leak secrets, personal data, or internals. Preserve cause for internal
logs. On success, the value satisfies its contract.

**Testing and observability.** Test every error branch and composition of
fallible steps. Log classified failures with correlation IDs. Track error rate
by category.

**Comparison.** Circuit Breaker manages repeated dependency failure; Result/Either
models one outcome. Command carries results through queues. Guard clauses are a
simpler local alternative for one failure path.

---

### Update Method

**Intent.** Give each active object a single step of behavior advanced by a
runtime loop.

**Problem and forces.** Many objects act over time. Timers and callbacks scatter
behavior. Deterministic stepping is needed for testing and simulation.

**Shape.**

```text
loop:
  for entity in activeEntities:
    entity.update(deltaTime, context)
```

Roles: updatable interface, entities, loop, context. Each update is one bounded
step.

**Use when.**

- A simulation or interactive runtime advances in ticks.
- Behavioral state is local to each entity.
- Deterministic stepping is valuable.

**Avoid when.**

- A plain event handler or queue is sufficient.
- Updates perform blocking I/O.
- Global ordering is hidden or unstable.

**Consequences.** Uniform lifecycle and deterministic tests; update-order bugs
and frame-time coupling.

**Boundaries and invariants.** Updates are bounded, idempotent under replay where
needed, and use injected time. No blocking I/O inside update. Order is explicit
or irrelevant. Context is read-only unless mutation is intended.

**Testing and observability.** Step with fixed deltas and assert state. Test
missing/duplicate entities. Track update duration per entity type and frame
budget.

**Comparison.** Game Loop drives updates; State changes behavior by lifecycle;
ECS organizes component-based updates.

---

### Game Loop

**Intent.** Separate simulation advancement from rendering or delivery while
keeping a bounded frame budget.

**Problem and forces.** State must advance independently of display or I/O.
Variable timing causes nondeterminism. Work must fit a budget.

**Shape.**

```text
while running:
  input = collect()
  state = update(state, input, fixedDelta)
  render(state, interpolation)
```

Roles: loop, input, update, render/delivery, clock. Update cadence is explicit.

**Use when.**

- Interactive, simulation, or realtime systems exist.
- Deterministic advancement is required.
- Rendering or delivery is decoupled from state change.

**Avoid when.**

- A request/response service has no continuous state.
- Events already provide sufficient cadence.
- The team cannot enforce frame-budget discipline.

**Consequences.** Deterministic simulation and smooth delivery; complexity in
timing, interpolation, and budget control.

**Boundaries and invariants.** Use fixed logical steps with bounded catch-up.
Cap work per frame and shed or defer overflow. Clock and randomness are
injectable. Render/delivery does not mutate simulation state.

**Testing and observability.** Test fixed-step determinism, overflow, and
pause/resume. Track frame time, update time, dropped steps, and latency.

**Comparison.** Update Method is per-entity behavior; Game Loop is the driver.
Pipes and Filters processes streams, not fixed simulation steps.

---

### Component

**Intent.** Split an object into cohesive, reusable capabilities attached to a
host.

**Problem and forces.** A base class accumulates features for many variants.
Inheritance mixes unrelated concerns. Capabilities are composed dynamically.

**Shape.**

```text
class Enemy:
  components: Health, Movement, Sprite, AI
```

Roles: host/entity, component interface, concrete components. Components may be
shared or owned.

**Use when.**

- Capabilities are optional and combinable.
- Behavior should be data-driven or runtime-configurable.
- Inheritance would produce a diamond or explosion.

**Avoid when.**

- A single cohesive class is clearer.
- Components need tight bidirectional knowledge of each other.
- The host becomes a container with no responsibility.

**Consequences.** Flexible composition and reuse; lookup indirection and harder
invariants across components.

**Boundaries and invariants.** Components are cohesive and own their state.
Communication uses explicit events or host contracts. No hidden global state.
Lifecycle (attach/detach) is defined.

**Testing and observability.** Test each component and host combinations.
Track component counts and lifecycle failures.

**Comparison.** Decorator wraps one interface; Component composes capabilities
inside a host. ECS is a large-scale component architecture.

---

### Event Queue

**Intent.** Buffer events so producers and consumers can operate asynchronously.

**Problem and forces.** Producers must not block on consumers. Bursts need
smoothing. Ordering, durability, and backpressure must be explicit.

**Shape.**

```text
producer -> bounded queue -> consumer(s)
```

Roles: producer, queue, consumer, acknowledgement. Queue policy defines capacity
and overflow.

**Use when.**

- Work is asynchronous and independently processed.
- Bursts need smoothing.
- Consumers scale separately.

**Avoid when.**

- A direct call satisfies the requirement.
- The queue hides unbounded latency.
- Consumers require immediate consistency.

**Consequences.** Decoupling and burst absorption; eventual consistency and
queue-management complexity.

**Boundaries and invariants.** Queues are bounded where possible. Produce with
backpressure or explicit rejection. Events are immutable and versioned.
Consumers are idempotent. Deadlines propagate.

**Testing and observability.** Test full queue, overflow, retry, duplicate, and
ordering semantics. Track depth, age, throughput, and rejection rate.

**Comparison.** Observer is synchronous in-process notification; Event Queue
adds buffering. Message Channel adds distribution semantics.

---

### Double Buffer

**Intent.** Write to one buffer while readers use another, then swap atomically.

**Problem and forces.** Readers need a consistent snapshot while writers update
state. Locks would block or cause tearing. Swap must be atomic.

**Shape.**

```text
front = current readable state
back  = mutable working copy
swap(front, back) atomically when complete
```

Roles: front buffer, back buffer, writer, readers, swap mechanism.

**Use when.**

- A snapshot is built incrementally and published atomically.
- Readers outnumber writers.
- Copy cost is acceptable.

**Avoid when.**

- The state is tiny or updates are rare.
- Readers need to see partial updates.
- Copying large state is measured as worse than locking.

**Consequences.** Consistent reads and short write pauses; memory duplication and
swap coordination.

**Boundaries and invariants.** Readers never mutate front. Writers never mutate
front while published. Swap is atomic. Old buffers are reclaimed only after
readers finish. No sensitive data in abandoned buffers.

**Testing and observability.** Test concurrent read/write, swap under load,
stale-reader lifetime, and failure during build. Track swap time, buffer age,
and memory use.

**Comparison.** Memento snapshots for restore; Double Buffer publishes a new
snapshot. Copy-on-write is a related strategy.

---

### Thread Pool

**Intent.** Reuse a bounded set of worker threads to execute queued tasks.

**Problem and forces.** Creating a thread per task is expensive and unbounded.
Too many threads cause contention and exhaustion. Queued work needs fairness,
deadlines, and shutdown behavior.

**Shape.**

```text
pool(size=N) -> task queue -> worker 1..N
submit(task, deadline) -> Future
shutdown(drain=true|false)
```

Roles: pool, task queue, workers, submitter, future/result. The pool owns
threads; tasks own their work and completion semantics.

**Use when.**

- Many short, independent tasks arrive.
- Thread creation or teardown is measurable.
- Concurrency must be bounded and observable.

**Avoid when.**

- Tasks are long-lived or block indefinitely.
- Async I/O primitives already handle the workload.
- Ordering or thread-affinity requirements make pooling unsafe.

**Consequences.** Lower creation cost and bounded concurrency; queueing delay,
context switching, and false sharing if tasks share state.

**Boundaries and invariants.** Pool size and queue capacity are explicit. Tasks
are idempotent or cancellation-safe. Deadlines and correlation context propagate
into workers. Never submit tenant state that can leak to another task. Shutdown
is bounded and documented.

**Testing and observability.** Test saturation, rejection, cancellation,
exceptions, and graceful shutdown. Track queue depth, wait time, utilization,
and task failure rate.

**Comparison.** Object Pool reuses general objects; Thread Pool reuses workers.
Event Queue moves events; Competing Consumers scales consumers. Bulkhead limits
how much of one resource each workload may use.

---

### Spatial Partition

**Intent.** Divide space into regions so queries and collision checks examine
fewer candidates.

**Problem and forces.** Many entities interact by position. Naive pairwise checks
are quadratic. Spatial queries are repeated.

**Shape.**

```text
grid / quadtree / BVH
insert(entity, bounds)
query(area) -> candidates
```

Roles: partition structure, entities, bounds, query client.

**Use when.**

- Spatial queries or proximity checks are frequent.
- Entity count is large enough to measure.
- Bounds are stable or updateable.

**Avoid when.**

- Entity count is small.
- Movement invalidates partitions faster than queries benefit.
- The domain is not spatial.

**Consequences.** Reduced candidate sets; update cost, imbalance, and edge cases
at boundaries.

**Boundaries and invariants.** Entities are inserted into all overlapping cells
or uniquely assigned by documented rule. Stale entries are removed on movement
or destruction. Query results are deduplicated. Capacity limits are explicit.

**Testing and observability.** Test boundary cases, overlapping bounds, movement,
removal, and empty regions. Compare candidate counts and query latency against
baseline.

**Comparison.** Data Locality is about memory layout; Spatial Partition is about
indexing space. ECS may store the positions queried here.
