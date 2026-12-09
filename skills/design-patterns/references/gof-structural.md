# Gang of Four: structural patterns

Structural patterns compose objects and classes into larger units while keeping
contracts clear. They answer: **where does adaptation happen, what is shared,
and what is proxy?** Prefer composition over inheritance unless the variation
is genuinely type-level and stable.

Use the [pattern entry template](../SKILL.md#pattern-entry-template) for every
choice.

---

### Adapter

**Intent.** Convert one interface into another so incompatible collaborators
can work together.

**Problem and forces.** A useful component exposes the wrong names, data types,
or error model. Rewriting it is too costly or out of scope. The rest of the
system should depend on its own contract, not the foreign interface.

**Shape.**

```text
interface Clock:
    now() -> Instant

class SystemClockAdapter implements Clock:
    now() -> Instant:
        return platformTime().toInstant()

service(clock: Clock):
    deadline = clock.now().plus(5s)
```

Roles: target interface, adapter, adaptee. The adapter translates calls and
data both ways; it does not add business rules.

**Use when.**

- Integrating a library, legacy component, or external API.
- A boundary must own translation of payloads and error shapes.
- Tests need a small fake target interface.

**Avoid when.**

- Both sides express the same concept: unify the contract instead.
- The adapter grows orchestration, policy, or retries: move those to an
  application service.
- You need several stacked adapters to cross one boundary: redesign the
  contract.

**Consequences.** Callers stay decoupled from the foreign API; translation code
and error-mapping cost remain. Bidirectional adapters can hide semantic loss.

**Boundaries and invariants.** The target interface is owned by the inner
layer. The adapter lives at the outer boundary. Validate and normalize inputs
at translation; never leak raw transport objects inward. Map foreign failures
to domain errors with cause preserved for logs, not for callers.

**Testing and observability.** Contract-test the adapter against the real
dependency in a hermetic fake or recorded fixture. Test error translation and
data loss. Log translation failures with correlation IDs and redacted inputs.

**Comparison.** Bridge separates two independent variation axes; Adapter fixes
an incompatibility. Facade simplifies a subsystem; Proxy controls access to
the same interface.

---

### Bridge

**Intent.** Separate an abstraction from its implementation so each can vary
independently.

**Problem and forces.** Two orthogonal axes change: for example, a document
abstraction and a rendering backend. Inheritance combines them into a class
explosion. Both sides must remain substitutable.

**Shape.**

```text
interface Renderer:
    draw(shape) -> void

class Document:
    constructor(renderer: Renderer)
    render():
        renderer.draw(rootShape)

# abstraction hierarchy: SimpleDocument, RichDocument
# implementation hierarchy: VectorRenderer, RasterRenderer
```

Roles: abstraction, refined abstraction, implementor, concrete implementor.
The abstraction delegates implementation calls to the injected implementor.

**Use when.**

- Two variation axes are independent and both likely to grow.
- Inheritance would multiply classes without adding meaning.
- Runtime selection of implementation is required.

**Avoid when.**

- Only one axis varies: use a Strategy or ordinary injection.
- Abstraction and implementation must co-evolve tightly.
- Team ownership of the two hierarchies is unclear.

**Consequences.** Independent extension and smaller class counts; an
indirection layer and more design-time discipline.

**Boundaries and invariants.** The abstraction owns the domain-facing contract.
The implementor contract is narrow and owned by the abstraction side. The
bridge must not leak backend-specific configuration or error objects. Keep the
implementor stateless where possible or scope its state explicitly.

**Testing and observability.** Test abstraction behavior against every relevant
implementor. Verify that swapping implementors preserves contract outcomes.
Measure backend latency and error rate separately.

**Comparison.** Adapter makes incompatible interfaces compatible; Bridge
separates compatible interfaces that vary independently. Strategy swaps an
algorithm; Bridge often spans a larger structural hierarchy.

---

### Composite

**Intent.** Treat individual objects and compositions of objects through one
interface.

**Problem and forces.** A domain forms a tree: folders and files, UI containers
and widgets, expression nodes. Clients should not care whether a node is a
leaf or a group. Part-whole operations must be consistent.

**Shape.**

```text
interface Node:
    size() -> Bytes
    accept(visitor) -> void

class File implements Node:
    size() -> Bytes: return payloadSize

class Folder implements Node:
    children: list[Node]
    size() -> Bytes: return sum(child.size() for child in children)
```

Roles: component, leaf, composite, client. Composites hold children and
delegate operations; leaves implement the base behavior.

**Use when.**

- A stable part-whole hierarchy benefits from uniform operations.
- Clients need recursive traversal without type checks.
- Tree operations are naturally domain concepts.

**Avoid when.**

- Leaves and composites need different public contracts.
- Cycles are common and ownership is unclear.
- Recursion depth is unbounded or costly; use an explicit iterative traversal.

**Consequences.** Uniform client code and easy extension; cycles, expensive
recursive operations, and over-permissive interfaces (for example, `add()` on
leaves) can cause defects.

**Boundaries and invariants.** The composite owns its children and enforces
cycle prevention and uniqueness. Child lists are not exposed mutable. Traversal
is side-effect-free unless explicitly named as a command. Avoid parent
references unless needed; if present, maintain them consistently.

**Testing and observability.** Test empty composites, deep nesting, duplicate
children, cycle rejection, and operation accumulation. Guard traversal depth
and detect cycles in persisted trees.

**Comparison.** Decorator adds responsibilities to one object; Composite builds
a tree of peers. Flyweight shares leaf state; Composite organizes structure.

---

### Decorator

**Intent.** Add responsibilities to an object by wrapping it with another
object that satisfies the same interface.

**Problem and forces.** Behavior combinations grow faster than subclasses can
cover. Responsibilities such as caching, validation, and instrumentation should
be composable at runtime. Order may matter.

**Shape.**

```text
interface Handler:
    handle(request) -> Result

class RetryingHandler implements Handler:
    constructor(inner: Handler, policy: RetryPolicy)
    handle(request):
        return policy.execute(() -> inner.handle(request))

handler = Logging(Retrying(CoreHandler(), policy))
```

Roles: component, concrete component, decorator, client. Each decorator
delegates to an inner component and adds one concern.

**Use when.**

- Cross-cutting concerns must compose independently.
- Runtime configuration selects behavior.
- The base contract is stable.

**Avoid when.**

- Order determines correctness and is hard to reason about; use an explicit
  pipeline with named stages.
- Callers depend on concrete identity or type checks.
- Decorators hide state changes or swallow failures.

**Consequences.** Flexible composition; debugging stacks get deeper and
identity-based logic breaks. Too many decorators can obscure the primary
behavior.

**Boundaries and invariants.** Decorators add one concern, preserve the
contract, and never weaken security or validation. They are injected at a
composition boundary. Wrapped calls preserve cancellation, deadlines, and
correlation context. Idempotency affects retries and must be visible.

**Testing and observability.** Test each decorator alone and in realistic
orderings. Assert contract equivalence except for the documented concern.
Trace decorator chains at startup and include relevant metrics per layer.

**Comparison.** Adapter changes an interface; Decorator preserves it. Proxy
controls access and may be transparent; Decorator adds behavior. Composite
builds a tree; Decorator wraps a chain.

---

### Facade

**Intent.** Provide one simple entry point to a complex subsystem.

**Problem and forces.** Clients must coordinate many components to perform a
common task. Subsystem details leak into callers, increasing coupling and
duplicated orchestration.

**Shape.**

```text
interface Checkout:
    place(order) -> Receipt

class CheckoutFacade implements Checkout:
    place(order):
        validate(order)
        reserveInventory(order)
        charge(order)
        emitReceipt(order)
```

Roles: facade, subsystem components, client. The facade orchestrates; it does
not reimplement subsystem rules.

**Use when.**

- A common task requires a stable sequence of subsystem calls.
- A boundary needs a narrow, intention-revealing API.
- Multiple clients duplicate orchestration.

**Avoid when.**

- The facade hides domain rules that callers must enforce.
- It becomes a catch-all God object.
- It is the only place tests exist for subsystem behavior.

**Consequences.** Simpler call sites and clearer boundaries; risk of hiding
complexity rather than managing it. A broad facade becomes a new coupled API.

**Boundaries and invariants.** The facade belongs to the application layer and
depends inward on domain policy and outward-facing ports. It returns plain
results and documented errors. Transaction boundaries and compensation are
explicit, not accidental side effects of orchestration.

**Testing and observability.** Test orchestration with fakes at subsystem
ports. Keep unit tests for subsystem rules. Measure end-to-end latency and
failure attribution across steps with correlation IDs.

**Comparison.** Adapter changes an interface; Facade simplifies a subsystem.
Mediator coordinates peers; Facade usually presents one-directional
orchestration.

---

### Flyweight

**Intent.** Share immutable state across many fine-grained objects.

**Problem and forces.** A large number of objects duplicate identical data.
Object allocation or memory footprint is significant. Unique per-object state
must stay separate.

**Shape.**

```text
class GlyphStyle:              # intrinsic, immutable, shared
    font, size, color

class Glyph:                   # extrinsic, per occurrence
    constructor(style: GlyphStyle, position, text)

factory.style(font, size, color) -> cached GlyphStyle
```

Roles: flyweight, intrinsic state, extrinsic state, factory/cache, client.
Clients pass extrinsic state on each use.

**Use when.**

- Object count is large and intrinsic state is repeated.
- Shared state is immutable and safe to reuse.
- Cache lookup cost is lower than duplicated allocation.

**Avoid when.**

- Objects need independent mutable state or identity.
- Shared data contains secrets or tenant-specific data.
- The cache becomes unbounded.

**Consequences.** Lower memory and allocation cost; cache management and
extrinsic-state plumbing. Bugs can leak state across unrelated objects.

**Boundaries and invariants.** Intrinsic state is immutable and owned by the
factory. Extrinsic state is owned by the caller or occurrence. Cache size and
eviction are bounded. Never share per-tenant or per-user mutable state.

**Testing and observability.** Assert identity reuse for equal intrinsic keys,
independence of extrinsic state, and bounded cache behavior. Track hit rate,
evictions, and memory use.

**Comparison.** Object Pool reuses whole mutable instances; Flyweight shares
immutable parts. Prototype creates independent copies. Singleton asserts one
instance, not reuse of many values.

---

### Proxy

**Intent.** Provide a surrogate that controls access to another object.

**Problem and forces.** A client needs the same interface but access must be
lazy, protected, logged, throttled, or remote. Direct access would leak
latency, credentials, or lifecycle concerns into callers.

**Shape.**

```text
interface Repository:
    find(id) -> Result<Entity>

class CachingProxy implements Repository:
    find(id):
        if cache.has(id): return cache.get(id)
        result = inner.find(id)
        cache.put(id, result)
        return result
```

Roles: subject interface, real subject, proxy, client. Common forms: lazy,
protection, caching, logging, and remote proxy.

**Use when.**

- Access control, lazy initialization, or instrumentation must be uniform.
- A remote resource should look like a local contract without hiding its
  failure model.
- Cross-cutting access policy is easier to enforce in one place.

**Avoid when.**

- The proxy hides network latency and partial failure as if it were local.
- Security decisions bypass the proxy elsewhere.
- The proxy becomes a second implementation of the real subject.

**Consequences.** Centralized access control and reduced coupling; extra
indirection and possible confusion about identity and failure behavior.

**Boundaries and invariants.** The subject interface is owned by the inner
layer. The proxy does not change the contract. It preserves deadlines,
cancellation, idempotency, and error semantics. Security checks fail closed.
Remote proxies expose timeouts and transient failures honestly.

**Testing and observability.** Test proxy and real subject against the same
contract suite. Verify authorization, cache invalidation, and timeout paths.
Measure proxy-added latency and cache hit rate.

**Comparison.** Adapter changes the interface; Decorator adds behavior;
Proxy controls access. Facade simplifies a larger subsystem rather than
surrounding one object.
