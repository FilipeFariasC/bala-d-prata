# Enterprise and domain patterns

These patterns structure **business policy, persistence, and application
boundaries**. Their purpose is to keep domain rules stable while storage,
delivery, and orchestration change. They are not a default architecture for
every CRUD service.

Use the [pattern entry template](../SKILL.md#pattern-entry-template) for every
choice. Inner layers own contracts; outer layers implement them.

---

### CQRS

**Intent.** Separate write models from read models when their needs diverge.

**Problem and forces.** Commands require invariants, authorization, and
transactional consistency. Queries require projections, joins, and different
scaling. One model serves both poorly. Staleness must be acceptable and
visible.

**Shape.**

```text
command -> write model -> event store/database -> projection -> read model
query   -> read model (eventually consistent)

command handler:
    validate, authorize, mutate aggregate, commit, publish facts
```

Roles: command side, event/fact log, projector, read model, query side.

**Use when.**

- Read and write workloads have materially different shapes or scale.
- Domain complexity justifies separate models.
- Users can tolerate and understand eventual consistency.

**Avoid when.**

- The service is mostly CRUD with simple queries.
- Teams cannot operate projections, replay, and staleness monitoring.
- Strong read-after-write is a hard requirement at every boundary.

**Consequences.** Independent scaling and optimized reads; eventual consistency,
eventual replay cost, duplicated models, and operational complexity.

**Boundaries and invariants.** Commands and events are immutable contracts owned
by the domain-facing layer. Projections are disposable and rebuildable. Write
side enforces invariants; read side never decides domain truth. Idempotent
projection and explicit versioning are mandatory.

**Testing and observability.** Test command invariants, projector idempotency,
rebuild, and out-of-order events. Track projection lag, stale reads, replay
duration, and failed projectors.

**Comparison.** Repository abstracts persistence for one model; CQRS splits
models. Event Bus transports facts; CQRS is an architectural split, not a
transport. Transactional Outbox often makes publish atomic with the write.

---

### Repository

**Intent.** Provide a collection-like interface for accessing domain objects
without exposing storage details.

**Problem and forces.** Persistence APIs are ubiquitous and technical. Domain
code should express intent ("find active orders") rather than queries. Storage
technology changes more often than domain policy.

**Shape.**

```text
interface OrderRepository:        # owned by domain/application layer
    findById(id) -> Result<Order>
    findActiveFor(customerId) -> list[Order]
    save(order) -> void

class SqlOrderRepository implements OrderRepository: ...
```

Roles: repository interface, concrete repository, aggregate/domain object,
client. The interface speaks the domain vocabulary.

**Use when.**

- Aggregates need a stable persistence boundary.
- Tests need in-memory fakes without a database.
- Storage technology or schema may change.

**Avoid when.**

- It becomes a generic `get/query/update` facade over a table.
- It exposes query builders, ORM entities, or SQL to callers.
- Simple read-only lookup needs a query service instead.

**Consequences.** Testability and storage independence; mapping cost and risk
of a leaky abstraction for complex queries.

**Boundaries and invariants.** The interface lives with the domain or
application contract; implementation lives at the persistence boundary. Return
domain objects, not persistence entities. Save boundaries align with aggregate
and transaction boundaries. Avoid returning mutable shared instances across
units of work.

**Testing and observability.** Test contract behavior with an in-memory fake
and at least one integration test against the real store. Verify no ORM types
cross the interface. Measure query count to prevent N+1 access.

**Comparison.** Data Mapper maps objects to tables; Repository offers a
collection-like API and may use a mapper. Specification composes query rules.
Unit of Work tracks changes; Repository locates and persists them.

---

### Unit of Work

**Intent.** Track changes during one logical transaction and commit them
atomically.

**Problem and forces.** Several objects change together. Saving each object
independently risks partial writes. Identity, ordering, and concurrency must be
controlled.

**Shape.**

```text
unit = unitOfWork.begin()
order = unit.orders.find(id)
order.markShipped()
unit.commit()   # flush tracked changes; rollback on failure
```

Roles: unit of work, identity map, tracked entities, transaction boundary.

**Use when.**

- Multiple aggregate changes belong to one transaction.
- Identity and change tracking matter.
- The persistence layer provides a transaction abstraction.

**Avoid when.**

- Work spans external I/O or long user think time.
- The context is long-lived and accumulates unbounded changes.
- A single command changes one aggregate atomically.

**Consequences.** Atomicity and coherent identity; hidden flushes, long
transactions, and memory growth if scope is wrong.

**Boundaries and invariants.** Scope is one request, command, or explicit
operation. Commit and rollback are explicit. Track version/expected version for
optimistic concurrency. Never hold a unit of work across network calls or user
interaction. Combine with an outbox for reliable event publication.

**Testing and observability.** Test commit, rollback, concurrent update rejection,
and change-set size. Track transaction duration, retries, deadlocks, and
rolled-back work. Do not log entity contents containing personal data.

**Comparison.** Repository locates and saves aggregates; Unit of Work coordinates
their changes. Identity Map caches loaded objects. Transactional Outbox keeps
message publication atomic with the commit.

---

### Specification

**Intent.** Represent a composable, reusable rule or selection criterion as an
object.

**Problem and forces.** Filtering and validation logic is duplicated. Rules
must combine with AND/OR/NOT and be reused across commands and queries. Storage
translation must stay behind a boundary.

**Shape.**

```text
spec = IsActive AND OwnedBy(tenantId) AND CreatedAfter(date)
orders = repository.find(spec)
valid = spec.isSatisfiedBy(candidate)
```

Roles: specification interface, composite specifications, concrete rules,
consumer. The same rule can be evaluated in memory or translated at the
persistence boundary.

**Use when.**

- Selection rules are reused and composed.
- Validation and query criteria share meaning.
- Tests need named, isolated rules.

**Avoid when.**

- Criteria are one-off and a plain predicate is clearer.
- The abstraction leaks SQL, ORM expressions, or network calls.
- Composition hides an expensive query plan.

**Consequences.** Reuse and named intent; abstraction overhead and possible
poor translation to storage queries.

**Boundaries and invariants.** Specifications are immutable and pure. They
contain no I/O. Persistence translation is an adapter concern and must preserve
semantics (nulls, case, time zones). Parameterize values safely; never build
raw query strings from untrusted input.

**Testing and observability.** Test each rule, composition semantics, and
translation parity. Inspect generated query plans for expensive compositions.
Measure query count and latency.

**Comparison.** Strategy swaps an algorithm; Specification composes predicates.
Repository consumes specifications. Interpreter parses a rule language;
Specification is a typed in-code rule.

---

### Dependency Injection

**Intent.** Supply collaborators from outside a component instead of having it
construct or locate them.

**Problem and forces.** Hidden dependencies make testing and replacement hard.
Lifetime and ownership must be explicit. Service locators create ambient
authority and obscure contracts.

**Shape.**

```text
class ReportService:
    constructor(clock: Clock, repository: ReportRepository, policy: Policy)

compositionRoot:
    clock = SystemClock()
    repository = SqlReportRepository(database)
    service = ReportService(clock, repository, policy)
```

Roles: client, dependencies, injector/composition root, optional container.
Constructor injection is the default; property or method injection only for
optional or genuinely late-bound dependencies.

**Use when.**

- Components need testable, replaceable collaborators.
- Lifetime or implementation varies by environment.
- A composition root can own object graph creation.

**Avoid when.**

- Dependencies are trivial value objects created locally.
- Constructor parameter lists explode; split responsibilities.
- A container is used as a global service locator.

**Consequences.** Explicit contracts and easier testing; more setup at the
composition root and possible lifetime bugs.

**Boundaries and invariants.** High-level policy declares the interfaces it
needs; low-level adapters are injected. Dependencies are validated as present.
Lifetimes (transient, scoped, singleton) are documented and tenant/user state is
never placed in a broader lifetime than its owner. Cycles are a design defect.

**Testing and observability.** Construct real graphs in tests with fakes at
boundaries. Verify scope isolation for request and tenant data. Log composition
failures with dependency names, never resolved secrets.

**Comparison.** Service Locator hides dependencies; DI exposes them. Factory
Method creates one product; DI supplies collaborators. Abstract Factory groups
related creations.

---

### Active Record

**Intent.** Bind domain behavior to a record that knows how to persist itself.

**Problem and forces.** Simple applications want minimal mapping layers. The
object and table often correspond one-to-one. Rapid development favors fewer
abstractions.

**Shape.**

```text
class UserRecord:
    fields...
    save()
    delete()
    static find(id)
```

**Use when.**

- The model is simple and persistence-shaped.
- Application scope is small or short-lived.
- The framework's record abstraction is already the project convention.

**Avoid when.**

- Domain rules span several objects or must survive storage changes.
- Tenant boundaries, auditing, or complex invariants are required.
- Tests must run without a database.

**Consequences.** Fast and familiar; persistence leaks into domain behavior and
complex models become coupled to schema and framework.

**Boundaries and invariants.** Keep validation explicit. Do not call external
services from record methods. Never allow record objects to cross into a public
API contract. Add a repository or application service when the model grows.

**Testing and observability.** Test rules separately from persistence. Track
query counts and unexpected writes from read paths.

**Comparison.** Data Mapper keeps persistence outside domain objects; Repository
offers a collection-like boundary. Active Record is a pragmatic starting point,
not a final domain architecture.

---

### Data Mapper

**Intent.** Move data between domain objects and storage while keeping both
independent.

**Problem and forces.** Domain shape differs from schema. Storage concerns must
not leak into domain rules. Mapping must be testable and versioned.

**Shape.**

```text
class OrderMapper:
    toRow(order) -> Row
    toDomain(row) -> Order

repository uses mapper; domain never sees Row
```

**Use when.**

- Domain model and schema differ.
- Storage may change independently of domain rules.
- Complex mapping, inheritance, or value objects need centralization.

**Avoid when.**

- Schema and model are identical and static.
- Mapping layer adds more code than value.
- mappers become a place for business rules.

**Consequences.** Clean separation; mapping code and maintenance cost.

**Boundaries and invariants.** Mapper lives at the persistence boundary. Rows
and transport structures never enter domain layers. Mapping is deterministic
and versioned with schema changes. Handle missing, null, and unknown fields
explicitly.

**Testing and observability.** Round-trip test all mapped fields and edge
values. Verify no unknown schema fields are silently dropped. Measure mapping
cost in hot paths.

**Comparison.** Active Record couples persistence to objects; Data Mapper
separates them. Repository may use a mapper internally.

---

### Identity Map

**Intent.** Keep one instance per identity within a unit of work.

**Problem and forces.** Loading the same entity twice creates conflicting
copies. Updates can clobber each other. Persistence round-trips are expensive.

**Shape.**

```text
unit.identityMap.get(OrderId(42)) or unit.orders.load(42)
```

**Use when.**

- Several operations touch the same entities in one transaction.
- Object identity and change tracking matter.
- Repeated loads are measurable.

**Avoid when.**

- Work is stateless and per-request loads are few.
- The map outlives its transaction and serves stale objects.
- Entities are immutable values with no identity.

**Consequences.** Consistent identity and fewer loads; cache invalidation and
memory scope risks.

**Boundaries and invariants.** Scope is one unit of work. Enforce tenant and
type in identity keys. Clear on rollback. Never share across requests or tenants.

**Testing and observability.** Test repeated loads, cross-tenant keys, rollback,
and concurrent updates. Track cache hit rate and map size.

**Comparison.** Unit of Work owns the map; Flyweight shares immutable state across
a wider scope. Repository may use an identity map internally.

---

### Lazy Load

**Intent.** Defer loading data until it is actually needed.

**Problem and forces.** Eager loading wastes work; lazy loading can hide I/O
and produce N+1 queries. Callers need predictable boundaries.

**Shape.**

```text
order.lines() -> LazyCollection<Line>   # loads on first iteration
```

**Use when.**

- Optional associations are often unused.
- Load cost is measurable and access is bounded.
- The boundary can expose loading explicitly.

**Avoid when.**

- Lazy proxies leak into domain rules or API serialization.
- The access pattern is a known N+1 hot path.
- Hidden I/O makes latency unpredictable.

**Consequences.** Less unnecessary work; hidden queries, timing surprises, and
serialization pitfalls.

**Boundaries and invariants.** Loading happens at infrastructure boundaries,
not in pure policy. Define tenant, authorization, and deadline propagation on
load. Cap batch size. Do not embed lazy proxies in public contracts or logs.

**Testing and observability.** Measure query count for representative flows.
Test missing/invalid references and canceled loads. Trace lazy load latency.

**Comparison.** Proxy implements lazy access transparently; Lazy Load names the
deferred data policy. Identity Map prevents duplicate loads.

---

### Domain Model

**Intent.** Organize code around domain concepts, rules, and language rather
than database tables or screens.

**Problem and forces.** Business rules scatter across controllers and storage.
The model becomes anemic when behavior lives elsewhere. Delivery changes should
not rewrite rules.

**Shape.**

```text
class Order:
    addItem(item):
        assertOpen()
        assertQuantity(item)
        items.append(item)
```

Roles: entities, value objects, aggregates, domain events, domain services,
application services. Rules live with the data they govern.

**Use when.**

- Domain rules are non-trivial and worth protecting.
- The codebase is expected to evolve with the business.
- Fast unit tests without infrastructure are a goal.

**Avoid when.**

- The application is a simple data-entry form.
- Team conventions and framework already supply a suitable model.
- No one owns or understands the domain rules.

**Consequences.** Stable policy and expressive tests; modeling effort and need
for disciplined boundaries.

**Boundaries and invariants.** Domain code has no imports from delivery or
storage. It uses plain values and contracts it owns. External facts enter via
adapters. Invariants are enforced by constructors and behavior, not setters.

**Testing and observability.** Unit-test rules with in-memory fakes. Use
contract tests at boundaries. Avoid logging whole domain objects containing
personal data.

**Comparison.** Active Record binds model to storage; Domain Model keeps
storage outside. Application Services orchestrate use cases; Domain Services
hold cross-entity pure rules.

---

### Entity

**Intent.** Model a concept with continuous identity and lifecycle.

**Problem and forces.** Two objects may represent the same real-world thing at
different times. Identity must survive field changes. Equality must be explicit.

**Shape.**

```text
class Customer:
    id: CustomerId
    rename(name): ...          # identity unchanged
    equals(other): id == other.id
```

**Use when.**

- The concept has a lifecycle and is referenced over time.
- Equality is identity-based.
- Persistence and events reference stable IDs.

**Avoid when.**

- The concept is fully described by its values: use Value Object.
- Identity is synthetic and never observed: reconsider the model.

**Consequences.** Clear lifecycle and references; mutable state requires
invariant discipline.

**Boundaries and invariants.** Identity is immutable and type-safe. Mutations
are methods that enforce invariants. Do not expose mutable collections.
Entities do not know about database rows or HTTP payloads.

**Testing and observability.** Test identity equality, mutation invariants, and
rejection of invalid transitions. Audit identity changes; never reuse or expose
identifiers incorrectly across tenants.

**Comparison.** Value Object is equality by value; Entity is equality by
identity. Aggregate groups entities and value objects under one invariant.

---

### Value Object

**Intent.** Model a concept fully defined by its values.

**Problem and forces.** Primitive values lose meaning and units. Invalid
combinations spread through the code. Copying and comparison should be safe.

**Shape.**

```text
class Money:
    constructor(amount, currency): validate
    add(other): requireSameCurrency
```

**Use when.**

- The concept has no independent identity.
- Invariants belong to the value itself (range, format, unit).
- Immutable reuse improves clarity.

**Avoid when.**

- The concept changes over time and needs identity: use Entity.
- Wrapping adds no validation or behavior.
- Serialization overhead dominates a measured hot path.

**Consequences.** Expressive contracts and invalid-state prevention; extra
types and conversion at boundaries.

**Boundaries and invariants.** Value objects are immutable and self-validating.
No hidden global state. Equality includes all semantic fields. Convert at
boundaries; do not accept raw strings deep in the model.

**Testing and observability.** Test constructor validation, equality, and
operation invariants. Never log sensitive value objects.

**Comparison.** Entity has identity; Value Object has value equality. Primitive
wrapping is justified when it carries domain meaning.

---

### Aggregate

**Intent.** Group entities and value objects under one invariant and one
consistency boundary.

**Problem and forces.** Several objects must satisfy a rule together. Storage
and concurrency need a clear unit. Large object graphs cause accidental writes.

**Shape.**

```text
class Order (aggregate root):
    addItem(item):
        assertOpen()
        assertTotalLimit()
        items.append(item)

repository saves Order; children are reached through Order
```

**Use when.**

- Invariants span multiple objects.
- Transactions and versioning need a root.
- External references should target the root, not internals.

**Avoid when.**

- The cluster is large and conflicts are frequent.
- Rules are actually independent and can be separate aggregates.
- The root becomes a God object.

**Consequences.** Enforced invariants and clear transaction scope; concurrency
conflicts and oversized graphs if boundaries are wrong.

**Boundaries and invariants.** One root enforces all invariants. External
references use root identity. Children are not mutated directly from outside.
Keep aggregates small and version-check writes.

**Testing and observability.** Test invariants through root behavior. Measure
conflict rate, aggregate size, and transaction duration. Split when conflicts
are frequent and rules permit it.

**Comparison.** Entity has identity; Aggregate owns a consistency boundary.
Unit of Work commits changes; Repository loads and saves aggregates.

---

### Domain Event

**Intent.** Represent a fact that has already happened in the domain.

**Problem and forces.** Other parts of the system need to react without coupling
to the originator. Facts must be durable, ordered where needed, and replayable.

**Shape.**

```text
event OrderApproved { orderId, approvedAt, version }
publish(event) after aggregate commit
```

**Use when.**

- Decoupling side effects from a transaction is valuable.
- Auditing, projections, or integration need facts.
- Consumers can tolerate eventual delivery.

**Avoid when.**

- Events are used as synchronous commands with expected results.
- The domain is simple and events add ceremony.
- Event payloads contain secrets or unnecessary personal data.

**Consequences.** Decoupling and auditability; eventual consistency, versioning,
and replay complexity.

**Boundaries and invariants.** Events are immutable, named in past tense, and
versioned. Publish atomically with state using an outbox when needed. Consumers
are idempotent. Never mutate an event after publication.

**Testing and observability.** Test event emission, schema compatibility,
idempotent consumption, and replay. Track lag, duplicate rate, and dead-letter
reasons.

**Comparison.** Command expresses intent before execution; Event records a fact
after execution. Observer delivers in-process notifications; Event Bus crosses
boundaries. Transactional Outbox publishes reliably.

---

### Domain Service

**Intent.** Hold domain logic that does not naturally belong to one entity or
value object.

**Problem and forces.** A rule spans several domain objects or requires a
policy not owned by any one. Putting it in an entity would distort responsibility.

**Shape.**

```text
class RiskPolicy:
    assess(order, history) -> RiskScore   # pure domain rule
```

**Use when.**

- The operation is a domain concept and is stateless.
- It spans several aggregates without mutating them.
- It must be reusable by multiple application services.

**Avoid when.**

- It performs I/O: move orchestration to an Application Service and I/O to a
  port.
- It is a thin wrapper around a repository.
- It hides rules that belong in one aggregate.

**Consequences.** Localized cross-entity rules; risk of turning into a utility
bag.

**Boundaries and invariants.** Pure and deterministic. Inputs and outputs are
domain values. No infrastructure imports, clocks, randomness, or ambient state.
Name it after the domain concept, not "Manager" or "Helper".

**Testing and observability.** Fast unit tests with real domain values. No
telemetry needed beyond policy version if the rule changes by configuration.

**Comparison.** Application Service orchestrates use cases and I/O; Domain
Service computes pure domain policy. Strategy may implement the policy variant.

---

### Application Service

**Intent.** Orchestrate one application task: validate input, load state, invoke
domain behavior, persist, and publish facts.

**Problem and forces.** Use-case flow must not live in delivery code or domain
entities. Transactions, authorization, and observability need one owner.

**Shape.**

```text
class PlaceOrder:
    run(command, principal):
        authorize(principal, command)
        order = repository.find(command.orderId)
        order.place(policy)
        unit.commit()
        outbox.publish(order.events())
```

**Use when.**

- A use case crosses several objects or boundaries.
- API, CLI, and messaging should share the same flow.
- Transaction and audit ownership is needed.

**Avoid when.**

- It merely forwards a call to a repository.
- It contains domain rules that belong in the model.
- It performs formatting or transport concerns.

**Consequences.** Reusable orchestration and clear boundaries; anemic services
if domain rules leak upward, or God services if they leak downward.

**Boundaries and invariants.** Depends inward on domain contracts and outward
ports; delivery depends on it. Returns plain results and documented errors.
Authorization, transaction scope, and idempotency are explicit.

**Testing and observability.** Test each use case with fakes at ports. Measure
duration, failure rate, transaction outcome, and emitted facts with correlation
IDs. Never log sensitive command fields.

**Comparison.** Domain Service holds pure policy; Application Service orchestrates.
Facade simplifies a subsystem; Application Service represents a use case.

---

### Bounded Context

**Intent.** Define an explicit boundary inside which a model and its language
have one meaning.

**Problem and forces.** The same word means different things to different teams
("account", "order", "user"). A single universal model becomes inconsistent.
Ownership and change cadence differ.

**Shape.**

```text
Sales Context: Order = customer commitment
Shipping Context: Shipment = parcel movement
Billing Context: Invoice = money owed
```

Roles: context, model, owner, boundary, translation. Each context owns its model,
contracts, and persistence.

**Use when.**

- Multiple teams or subsystems use overlapping terms differently.
- Models change at different rates.
- Integration is explicit rather than a shared database.

**Avoid when.**

- A small system has one owner and one meaning.
- Boundaries exist only on paper and code still shares tables.
- Translation cost exceeds the benefit.

**Consequences.** Autonomy and clarity; translation and duplication across
contexts.

**Boundaries and invariants.** Each context owns its data and contracts. No
direct import of another context's internal types. Cross-context data is
translated at the edge. Ownership is documented.

**Testing and observability.** Contract tests at context edges. Monitor translation
failures and stale contracts. Avoid shared logging fields with ambiguous names.

**Comparison.** Context Map describes relationships between contexts;
Anti-Corruption Layer protects one context from another's model. Module
boundaries are the code-level expression.

---

### Anti-Corruption Layer

**Intent.** Translate an external model into the local model so foreign concepts
do not leak inward.

**Problem and forces.** An integration exposes concepts, quality, or change
cadence that differ from the local context. Direct reuse corrupts the local
model and spreads adapters through the code.

**Shape.**

```text
remote.order -> Translator -> local.OrderIntent
adapter maps errors, units, identifiers, and missing fields
```

Roles: facade, translator, adapter. The layer sits at the boundary and is the
only place that knows the foreign model.

**Use when.**

- Integrating legacy systems or multiple providers.
- Foreign contracts are unstable or semantically different.
- Replacing the provider should be local.

**Avoid when.**

- Both sides share an agreed contract and vocabulary.
- Translation adds no value and only renames fields.
- The layer becomes a new business logic home.

**Consequences.** Protected local model and easier provider replacement;
translation code and mapping tests.

**Boundaries and invariants.** Local contracts are owned inward. Foreign types
stop at the adapter. Validation normalizes missing and invalid values. Map all
error cases. Do not pass foreign identifiers as local identity without explicit
mapping.

**Testing and observability.** Recorded-fixture contract tests for translations,
error maps, and version drift. Alert on unknown foreign values. Redact payloads.

**Comparison.** Adapter fixes an interface; Anti-Corruption Layer protects a
whole model. Facade may be part of it. Context Map explains why it exists.

---

### Context Map

**Intent.** Document relationships and ownership between bounded contexts.

**Problem and forces.** Teams need to know which model is upstream, which is
downstream, and what contracts are negotiated. Hidden dependencies cause
breakage when contracts change.

**Shape.**

```text
Sales (upstream) --published language--> Billing (downstream)
Legacy (upstream) <--anti-corruption layer-- Shipping (downstream)
```

Roles: contexts, upstream/downstream, contract, translation mechanism, owners.

**Use when.**

- Several contexts integrate.
- Teams need a shared map of dependencies and change responsibility.
- Contract changes require coordination.

**Avoid when.**

- A single context or small codebase.
- The map is not maintained and becomes misleading.
- It is used to justify coupling instead of reducing it.

**Consequences.** Explicit ownership and change impact; documentation upkeep.

**Boundaries and invariants.** Each relationship names owner, contract,
translation, and fallback. Changes to upstream contracts follow versioning and
deprecation. Downstream teams can reject incompatible changes.

**Testing and observability.** Contract tests enforce documented relationships.
Track version adoption and failing translations.

**Comparison.** Bounded Context defines the boundary; Context Map documents the
relationships. Published Language is the shared contract form.

---

### Published Language

**Intent.** Use an explicit, versioned language for information exchanged
between contexts.

**Problem and forces.** Ad hoc payloads create mistranslation and coupling.
Consumers need stable contracts and safe evolution.

**Shape.**

```text
event OrderPlaced.v2 { orderId, placedAt, lines[], version }
schema published, validated, versioned, deprecated deliberately
```

**Use when.**

- Several consumers read the same facts.
- Integration crosses teams or systems.
- Long-lived events need replay.

**Avoid when.**

- A private two-component contract is enough.
- Schema governance is absent.
- Payload flexibility is more important than stability.

**Consequences.** Stable interoperability and replayability; schema governance
and migration cost.

**Boundaries and invariants.** Contracts are owned, versioned, and validated at
boundaries. Additive changes precede deprecation. Unknown fields are ignored
only when safe; breaking changes are rejected. Minimize sensitive fields.

**Testing and observability.** Compatibility tests across versions. Track
unknown-field rates, validation failures, and consumer adoption.

**Comparison.** Anti-Corruption Layer translates foreign models; Published
Language defines the shared model. Context Map documents usage.

---

### Layered Architecture

**Intent.** organize code into layers with one-way dependencies and defined
responsibilities.

**Problem and forces.** Presentation, application, domain, and infrastructure
concerns mix. Changes in delivery or storage ripple through business rules.

**Shape.**

```text
delivery -> application -> domain
                ^            ^
                |            |
           infrastructure implements ports
```

Roles: delivery, application, domain, infrastructure. Source dependencies point
inward; infrastructure implements contracts declared by inner layers.

**Use when.**

- The system has business rules worth protecting.
- Multiple delivery mechanisms or storage adapters exist.
- Onboarding needs clear placement rules.

**Avoid when.**

- A tiny script or prototype where layers add ceremony.
- Layers become folders without dependency rules.
- Every call passes through pass-through services.

**Consequences.** Separation and testability; indirection and discipline.

**Boundaries and invariants.** Inner layers never import outer layers. Data
crossing boundaries is plain and owned inward. Controllers do not hold domain
rules; repositories do not decide policy.

**Testing and observability.** Unit-test domain, contract-test ports, integration
-test adapters. Measure hot-path overhead after layering.

**Comparison.** Ports and Adapters emphasizes boundary contracts; Layered
Architecture names broad tiers. Onion and Clean variants make dependency
direction explicit.

---

### Ports and Adapters

**Intent.** Surround application core with ports (contracts) and adapters
(implementations) so delivery and infrastructure are replaceable.

**Problem and forces.** External protocols, databases, and frameworks change
more often than use cases. The core should not depend on them.

**Shape.**

```text
HTTP adapter -> inbound port -> application service -> domain
                                   -> outbound port -> SQL adapter
```

Roles: core, inbound ports, outbound ports, driving adapters, driven adapters.

**Use when.**

- Multiple entry points (HTTP, CLI, queue) share use cases.
- Infrastructure needs substitution in tests.
- Dependency direction is a stated architectural rule.

**Avoid when.**

- A port is created for every function call.
- Adapters contain business decisions.
- The core still imports framework types.

**Consequences.** Replaceable edges and stable core; more interfaces and wiring.

**Boundaries and invariants.** Ports are declared by the core. Adapters translate
protocol and data. No framework type crosses inward. Tests use fakes at ports.

**Testing and observability.** Contract tests per port; integration tests per
adapter. Track adapter-specific failures separately from core failures.

**Comparison.** Layered Architecture is broader; Ports and Adapters focuses on
boundaries. Hexagonal Architecture is another name for this shape.

---

### Clean Architecture

**Intent.** Arrange dependencies so policies are inner and mechanisms are outer,
making business rules independent of frameworks and delivery.

**Problem and forces.** Frameworks and databases dominate codebases. Business
rules become untestable without infrastructure. Boundaries decay over time.

**Shape.**

```text
entities -> use cases -> interface adapters -> frameworks/drivers
     dependencies point inward (entities have no outward imports)
```

Roles: entities, use cases, interface adapters, frameworks. The dependency rule
is the essential constraint; the exact ring count is secondary.

**Use when.**

- Long-lived systems need stable policy.
- Multiple adapters or frameworks are expected.
- Team can enforce dependency direction in review and tooling.

**Avoid when.**

- The number of rings exceeds the actual complexity.
- Engineers create empty layers to satisfy the diagram.
- A small service would be clearer with fewer boundaries.

**Consequences.** Framework independence and fast core tests; ceremony and
possible over-abstraction.

**Boundaries and invariants.** Source dependencies point inward. Inner layers
define contracts; outer layers implement them. Data crossing rings is simple
and owned inward. Framework annotations stay at the outer ring.

**Testing and observability.** Fast unit tests for inner rings; adapter tests
outside. Use dependency checks in CI. Measure call-path length.

**Comparison.** Ports and Adapters is a boundary-focused variant; Layered
Architecture is a broader classification. Onion Architecture emphasizes the
same inward dependency direction.

---

### Onion Architecture

**Intent.** Place domain core at the center and wrap it with application and
infrastructure rings that depend inward.

**Problem and forces.** Persistence and UI concerns often leak into the core.
A layered diagram can still permit outward dependencies if not enforced.

**Shape.**

```text
domain core -> application services -> infrastructure/delivery
        dependencies point toward the core
```

Roles: domain core, application ring, infrastructure ring, delivery ring.

**Use when.**

- Dependency direction must be visually and reviewably explicit.
- Repository and port boundaries are already in use.
- Teams prefer an architecture metaphor centered on the domain.

**Avoid when.**

- Rings duplicate layers without different responsibilities.
- The core is anemic and all logic lives outside.
- Small services need less structure.

**Consequences.** Clear dependency rule and protected domain; naming overhead.

**Boundaries and invariants.** Outer rings may depend on inner rings only.
Interfaces consumed by the core are declared in or near the core. No persistence
type enters the center.

**Testing and observability.** Inner-ring tests need no infrastructure. Enforce
dependency direction with lint rules. Track boundary violations in CI.

**Comparison.** Clean Architecture uses a similar dependency rule with different
ring naming; Ports and Adapters focuses on interfaces at the boundary.
