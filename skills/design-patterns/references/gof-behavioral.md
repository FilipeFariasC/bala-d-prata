# Gang of Four: behavioral patterns

Behavioral patterns define **who owns a behavior, how requests flow, and how
state changes propagate**. They are most valuable when control flow is tangled
with business rules or when variation changes frequently.

Use the [pattern entry template](../SKILL.md#pattern-entry-template) for every
choice. Make ordering, failure, and lifecycle explicit—these are where
behavioral patterns most often fail in production.

---

### Chain of Responsibility

**Intent.** Pass a request along an ordered chain of handlers until one handles
it or the chain ends.

**Problem and forces.** Several handlers have conditional claims on a request.
Callers should not know all handlers. Order, fallback, and failure handling
must be deterministic.

**Shape.**

```text
interface Handler:
    handle(request, next) -> Outcome

class RateLimitHandler implements Handler:
    handle(request, next):
        if exceeded(request): return Outcome.rejected()
        return next.handle(request)

chain = [validate, authorize, rateLimit, execute]
outcome = run(chain, fallback=unhandled)
```

Roles: handler interface, concrete handlers, client, optional fallback. Each
handler either handles, declines, or delegates. The runner enforces order and
termination.

**Use when.**

- Requests pass through filters, policies, or middleware.
- Handlers can be composed without changing callers.
- A documented fallback exists for unhandled requests.

**Avoid when.**

- Order is hidden or business-critical and cannot be inspected.
- Multiple handlers may perform non-idempotent side effects before one decides.
- A simple conditional expresses the same rule more clearly.

**Consequences.** Decoupled handlers and flexible composition; hidden control
flow, silent drops, and difficult end-to-end reasoning.

**Boundaries and invariants.** The chain is assembled at a composition boundary
and is finite. Handlers are pure or their side effects are idempotent.
Unhandled requests fail explicitly. Context such as deadline, correlation ID,
and principal is passed, not recreated.

**Testing and observability.** Test each handler, order permutations, fallback,
and timeout propagation. Emit trace spans per handler and count declines,
rejections, and unhandled outcomes.

**Comparison.** Decorator adds behavior to one component; Chain selects among
handlers. Mediator centralizes peer coordination; State selects behavior from
state.

---

### Command

**Intent.** Encapsulate a request as an object so it can be queued, retried,
logged, undone, or scheduled.

**Problem and forces.** Invocation time and execution time differ. A request
must survive process boundaries or be recorded. Receiver details should not be
coupled to the invoker.

**Shape.**

```text
interface Command:
    execute(context) -> Result
    compensation() -> Command | none

class SendInvoice implements Command:
    constructor(invoiceId, idempotencyKey)
    execute(context): ...

queue.publish(SendInvoice(id, key))
```

Roles: command, concrete command, invoker, receiver, optional handler. Commands
are plain data plus intent; handlers contain behavior.

**Use when.**

- Work is queued, scheduled, audited, or replayed.
- Retry and compensation are part of the contract.
- UI or API actions need parameterization and history.

**Avoid when.**

- A direct function call is sufficient and never crosses a boundary.
- Commands become mutable bags of arbitrary state.
- Undo semantics are promised but impossible.

**Consequences.** Decoupling and operational control; more types, serialization
concerns, versioning, and possible stale commands.

**Boundaries and invariants.** Commands are immutable, versioned, validated
values owned by the contract layer. Each command has an idempotency key and a
defined retry/compensation policy. Handlers validate authorization again;
receiving a command is not proof of permission. Never serialize secrets or
sensitive payload fields.

**Testing and observability.** Test command validation, idempotent replay,
ordering, retry, compensation, and poison-message handling. Track queue depth,
age, success rate, retry count, and dead-letter reasons.

**Comparison.** Strategy encapsulates an algorithm chosen by policy; Command
encapsulates a request with lifecycle. Chain routes a request; Command can be
routed through a chain. Transactional Outbox reliably publishes commands with
state changes.

---

### Interpreter

**Intent.** Represent a narrow language as objects that evaluate a grammar.

**Problem and forces.** Rules are user-defined or frequently changed. The
grammar is small and well understood. Safety and performance limits must be
enforced.

**Shape.**

```text
interface Expression:
    evaluate(context) -> Value

class And implements Expression:
    constructor(left, right)
    evaluate(context):
        return left.evaluate(context) && right.evaluate(context)

ast = parse("status = open AND age >= 18")
result = ast.evaluate(context)
```

Roles: abstract expression, terminal and non-terminal expressions, context,
optional parser. Parsing is separate from evaluation.

**Use when.**

- A constrained DSL is a real product requirement.
- Rules must be inspected, validated, or composed.
- Input is untrusted but the grammar can be made safe by construction.

**Avoid when.**

- The language is broad or evolving quickly.
- A standard expression/query engine already fits.
- Evaluation can perform arbitrary I/O or code execution.

**Consequences.** Clear rule semantics and extensibility; parser and evaluator
cost, slow interpretation, and grammar-maintenance burden.

**Boundaries and invariants.** Parse once, validate, then evaluate. Evaluation
is pure or side effects are injected and explicitly allowed. Bound depth,
length, and operation count. Deny unknown identifiers. Never eval raw source
in the host language.

**Testing and observability.** Test grammar boundaries, invalid syntax, depth
limits, evaluation precedence, and safe rejection. Log parse failures without
logging sensitive rule inputs. Measure evaluation latency and complexity.

**Comparison.** Specification composes domain predicates without a full
language. Strategy swaps algorithms. Visitor traverses structures; Interpreter
evaluates a grammar.

---

### Iterator

**Intent.** Traverse elements without exposing the underlying representation.

**Problem and forces.** Collections change representation. Clients need
uniform traversal. Concurrent modification, laziness, and invalidation must be
defined.

**Shape.**

```text
interface Iterator:
    hasNext() -> Boolean
    next() -> Element

for item in Iterable(...):
    consume(item)
```

Roles: iterable, iterator, client. An iterator owns cursor state; the iterable
owns structure. Internal iterators accept a function; external iterators expose
cursor operations.

**Use when.**

- Traversal should not depend on list, tree, stream, or index details.
- Lazy or streaming access is needed.
- Multiple traversals overlap.

**Avoid when.**

- The traversal itself is a domain operation that deserves a named method.
- Callers mutate the collection during traversal without a defined policy.
- Iterator overhead dominates a measured hot path.

**Consequences.** Representation independence and uniform loops; concurrency
and invalidation complexity. External iterators can expose mutable cursors.

**Boundaries and invariants.** Define fail-fast, weakly consistent, or snapshot
semantics explicitly. Do not hold resources longer than the loop. Iteration
must not leak credentials or raw storage cursors. Cancellation stops iteration
promptly.

**Testing and observability.** Test empty, single, many, nested, and mutated
collections. Verify resource cleanup on early exit. For streams, test backpressure
and cancellation.

**Comparison.** Visitor adds operations over a structure; Iterator only
traverses. Composite defines the structure; Iterator walks it. Pipes and
Filters streams transformations rather than merely traversing.

---

### Mediator

**Intent.** Replace many peer-to-peer references with one coordinator object.

**Problem and forces.** Components know too much about each other. Changes to
one peer ripple through others. Coordination rules are repeated in several
places.

**Shape.**

```text
interface DialogMediator:
    changed(component, event) -> void

class FormMediator implements DialogMediator:
    changed(component, event):
        if component == username: enable(submit, valid(form))
        if component == password: clearErrorWhenMatching()
```

Roles: mediator interface, concrete mediator, colleagues. Colleagues notify the
mediator and react to commands; they do not reference each other.

**Use when.**

- Coordination is localized and genuinely cross-cutting.
- Peer interactions are numerous but stable in direction.
- A clear owner can maintain the coordination rules.

**Avoid when.**

- The mediator becomes a God object that owns all behavior.
- Events cross bounded contexts without translation.
- Simple direct collaboration is clearer.

**Consequences.** Lower peer coupling and centralized rules; a bottleneck and
single point of failure. Hidden dependencies make testing harder.

**Boundaries and invariants.** The mediator contract lives with the participating
components. It coordinates, not implements domain rules. Notifications and
commands use plain data owned by the contract. Failure in one handler must not
silently cancel unrelated work.

**Testing and observability.** Test scenarios across peers through the mediator,
not isolated type stubs. Track event volume, handling latency, and failed
notifications. Avoid logging payloads with personal data.

**Comparison.** Observer broadcasts changes to subscribers; Mediator coordinates
known peers with explicit rules. Chain routes one request through handlers.
Facade offers one API to clients rather than coordinating peers.

---

### Memento

**Intent.** Capture an object's internal state so it can be restored without
exposing its representation.

**Problem and forces.** Undo, checkpoints, or snapshots are needed. Exposing
internal fields would break encapsulation. Snapshots can be large, sensitive,
or versioned.

**Shape.**

```text
class Editor:
    snapshot() -> Memento
    restore(memento) -> void

class History:
    push(memento)
    undo(): editor.restore(pop())
```

Roles: originator, memento, caretaker. The memento is opaque to the caretaker;
only the originator interprets it.

**Use when.**

- Undo/redo or rollback is a domain requirement.
- Encapsulation must survive persistence or transfer.
- Snapshot size and retention are bounded.

**Avoid when.**

- Snapshots contain secrets, tokens, or personal data without controls.
- A database transaction or event log already provides rollback.
- Snapshots are unbounded or retain every intermediate state.

**Consequences.** Encapsulated restore points; memory/storage cost and version
migration burden. Restoring stale state can overwrite newer work.

**Boundaries and invariants.** Memento contents are immutable and owned by the
originator. Caretakers store and hand back opaque tokens. Define versioning,
retention, encryption, and deletion. Never put credentials or secrets in a
memento.

**Testing and observability.** Test snapshot/restore round trips, invalid or
stale tokens, version migration, and retention limits. Track snapshot size and
age. Verify secure deletion where required.

**Comparison.** Command records an action and can compensate; Memento records
state. State defines behavior by lifecycle state. Prototype copies an object,
usually without undo history.

---

### Observer

**Intent.** Notify dependents when a subject changes without coupling the
subject to them.

**Problem and forces.** One change affects several consumers. Consumers join and
leave dynamically. Delivery order, failures, and backpressure matter.

**Shape.**

```text
subject.subscribe(handler)
subject.publish(event)

handler(event):
    # idempotent, bounded work
```

Roles: subject, observer, concrete observers, event. Push sends data; pull
sends a minimal notification. In-process observers are synchronous unless a
queue is explicit.

**Use when.**

- Reactions are optional or independently owned.
- Subscribers are discovered at runtime.
- Events are facts about the past, not commands.

**Avoid when.**

- The subject depends on a subscriber's result to complete its own invariant.
- Order, durability, or replay is required; use an event bus or log.
- Subscribers perform unbounded synchronous work.

**Consequences.** Loose coupling and extension; hidden chains, ordering bugs,
and cascading failures.

**Boundaries and invariants.** Events are immutable facts owned by the publisher's
contract. Subscriptions have explicit lifecycle and cleanup. Handlers are
idempotent and isolated: one failure does not stop unrelated handlers. Define
ordering and backpressure. Do not pass mutable domain objects by reference.

**Testing and observability.** Test subscribe/unsubscribe, duplicate delivery,
ordering where promised, and failure isolation. Trace event ID and correlation
ID; measure handler latency and lag.

**Comparison.** Mediator coordinates known peers; Observer supports unknown
subscribers. Chain routes one request; Observer broadcasts one event. Event Bus
adds durability and transport semantics.

---

### State

**Intent.** Change an object's behavior when its internal state changes.

**Problem and forces.** Conditionals for lifecycle states are scattered. Invalid
transitions happen by accident. State-specific rules grow independently.

**Shape.**

```text
interface OrderState:
    approve(order) -> OrderState
    cancel(order) -> OrderState

class Draft implements OrderState:
    approve(order):
        order.recordApproval()
        return Approved()

class Approved implements OrderState:
    cancel(order):
        return Cancelled()  # or fail if not allowed
```

Roles: context, state interface, concrete states, optional transition table.
The context delegates state-specific behavior; states decide transitions.

**Use when.**

- Behavior differs materially by lifecycle stage.
- Transition rules are part of the domain.
- Invalid transitions must be impossible in normal flow.

**Avoid when.**

- A boolean or enum with one conditional is sufficient.
- State is mostly persistence metadata with no behavior.
- Concurrency makes transitions racy without versioning.

**Consequences.** Explicit lifecycle and localized rules; more types and
transition plumbing. State objects must avoid becoming static singletons with
hidden data.

**Boundaries and invariants.** The transition table is the source of truth.
Transitions are atomic and version-checked under concurrency. States contain
behavior, not per-entity mutable data. Invalid transitions fail clearly with
an actionable error.

**Testing and observability.** Test every allowed transition, every rejected
transition, and concurrent attempts. Record state transitions with actor,
time, correlation ID, and previous/new state. Never log payload secrets.

**Comparison.** Strategy swaps algorithms chosen by policy; State swaps
behavior chosen by lifecycle. Memento snapshots state. Chain handles requests
by order rather than lifecycle.

---

### Strategy

**Intent.** Define a family of algorithms and make them interchangeable behind
one contract.

**Problem and forces.** An operation has several valid algorithms with different
costs or policies. Callers should not depend on implementation details. New
variants should not modify the consumer.

**Shape.**

```text
interface PricingPolicy:
    price(order, context) -> Money

class StandardPricing implements PricingPolicy: ...
class MemberPricing implements PricingPolicy: ...

service.order(order, policy: PricingPolicy):
    total = policy.price(order, context)
```

Roles: strategy interface, concrete strategies, context, client. The context
uses only the interface.

**Use when.**

- Algorithms are genuinely interchangeable.
- Selection depends on configuration, tenant, or request policy.
- Each algorithm needs isolated tests.

**Avoid when.**

- Variants differ only by constant data: use configuration.
- The strategy interface exposes implementation details.
- Null or no-op strategies hide missing configuration.

**Consequences.** Open/Closed extension and testability; more types and possible
strategy explosion. Runtime selection needs validation.

**Boundaries and invariants.** The strategy contract belongs to the inner
layer; implementations are injected from the composition root. Strategies are
stateless or their state is scoped per call. Missing or unsupported strategy
fails fast. Security-sensitive policy is not chosen from untrusted input.

**Testing and observability.** Test each strategy against the shared contract
suite and test selection logic separately. Track which strategy was chosen and
its latency/error rate.

**Comparison.** Template Method fixes structure with inheritance; Strategy
delegates the whole algorithm. State changes strategy from lifecycle. Factory
Method creates objects; Strategy chooses behavior.

---

### Template Method

**Intent.** Define an algorithm skeleton and let subclasses supply selected
steps.

**Problem and forces.** Many implementations share the same step order but
differ in a few operations. Duplicating the skeleton risks drift. Callers should
see one stable operation.

**Shape.**

```text
abstract class Importer:
    run(source):
        text = read(source)
        parsed = parse(text)
        validate(parsed)
        return save(parsed)

    abstract parse(text) -> Model
    validate(model): defaultValidation(model)
    save(model): defaultSave(model)
```

Roles: abstract class, template method, primitive operations, hooks, concrete
subclasses. Hooks have safe defaults; required steps are abstract.

**Use when.**

- Step order is a stable invariant.
- A small number of steps vary.
- Inheritance is acceptable in the target language.

**Avoid when.**

- Many hooks are empty or overridden by every subclass.
- Variation crosses several axes: use composition and injected strategies.
- Subclasses cannot honor the base contract (LSP violation).

**Consequences.** Reused structure and control; tight inheritance coupling and
fragile base-class changes.

**Boundaries and invariants.** The template method is not overridden. Hooks
are minimal and documented. Base class validates preconditions and postconditions.
Subclasses do not call back into the template recursively. I/O steps are injected
when tests must be hermetic.

**Testing and observability.** Test the skeleton once and each concrete step
separately. Verify subclasses satisfy the base contract. Measure per-step
latency where the template runs in a hot path.

**Comparison.** Strategy composes algorithms rather than inheriting them.
Factory Method is a template step that creates an object. Decorator adds steps
around a call without subclassing.

---

### Visitor

**Intent.** Add operations to a stable object structure without changing the
element classes.

**Problem and forces.** Many distinct operations must run over the same element
types. Adding operations to elements would scatter concerns and change stable
classes. Element types change rarely.

**Shape.**

```text
interface Expr:
    accept(visitor) -> void

interface ExprVisitor:
    visitLiteral(node) -> void
    visitBinary(node) -> void

class TypeCheck implements ExprVisitor: ...
class PrettyPrint implements ExprVisitor: ...
```

Roles: element, element structure, visitor, concrete visitor. Double dispatch
selects the correct operation for each element type.

**Use when.**

- Element hierarchy is stable and operations change often.
- Operations need type-specific logic.
- Traversal order is controlled and testable.

**Avoid when.**

- New element types are frequent: every visitor must change.
- Visitors mutate elements unpredictably.
- A simple polymorphic method on the element expresses the operation.

**Consequences.** Centralized related operations and easy addition of new
operations; strong coupling to element types and poor extensibility for new
elements.

**Boundaries and invariants.** Visitors are pure or their effects are explicit
and idempotent. Traversal owns cycle handling and depth limits. Visitor contracts
cover every element type; unknown types fail fast. Keep data crossing the
boundary plain and owned by the contract.

**Testing and observability.** Test each visitor over the full element set,
including nested structures and unknown types. Verify no mutation unless the
visitor is explicitly a command. Measure traversal depth and node count.

**Comparison.** Iterator traverses without type-specific operations.
Strategy replaces one algorithm; Visitor applies many operations across a
structure. Interpreter evaluates a grammar; Visitor may traverse its AST.
