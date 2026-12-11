# Gang of Four: creational patterns

Creation patterns decide **who constructs what, when, and with which
invariants**. They are useful when direct construction leaks choices to callers,
when construction is complex, or when lifecycle must be controlled. They are
not a substitute for a constructor or a plain data literal.

Use the [pattern entry template](../SKILL.md#pattern-entry-template) for every
choice. Prefer injectable factories and explicit lifetimes over static access.

---

### Abstract Factory

**Intent.** Provide an interface for creating families of related objects without
naming their concrete classes.

**Problem and forces.** A product set must vary together (for example, a UI
theme, a database dialect, or a message envelope format). Callers must not mix
products from different families. Adding a new *family* is easy; adding a new
*product kind* is hard.

**Shape.**

```text
interface WidgetFactory:
    makeButton() -> Button
    makeField()  -> Field

class DarkFactory implements WidgetFactory: ...
class LightFactory implements WidgetFactory: ...

service render(factory: WidgetFactory):
    button = factory.makeButton()
    field  = factory.makeField()
    # both belong to the same family
```

Roles: abstract factory, concrete factory, abstract products, concrete
products, client. The client receives one factory and uses only product
interfaces. Concrete factories enforce family coherence and product invariants.

**Use when.**

- Products must be used together and incompatibility is a real defect.
- The family choice is made once at a composition boundary.
- Tests need a deterministic fake family.

**Avoid when.**

- Only one product type varies: use Factory Method or injection.
- The family is chosen per call without consistency constraints: use a
  parameter object or registry.
- Adding new product kinds is frequent: the factory interface changes every
  time and violates Open/Closed for that axis.

**Consequences.** Family consistency and substitutability improve; the number
of factories and products grows multiplicatively. Changes to the abstract
factory ripple to every concrete factory.

**Boundaries and invariants.** The factory interface lives with its products
in the inner contract layer. Concrete factories live at the outer boundary.
Products are fully initialized before return; no partially configured object
escapes. Factory instances are injected, not globally reachable.

**Testing and observability.** Test each family against the same product
contract suite. Assert that mixed families are rejected by construction.
Record which family was selected in startup logs without logging secrets.

**Comparison.** Factory Method creates one product via subclass choice;
Abstract Factory groups several related creations. Builder constructs one
complex object step by step. Dependency Injection supplies collaborators
instead of asking a factory for them.

---

### Builder

**Intent.** Construct a complex object step by step while keeping the result
immutable and valid.

**Problem and forces.** A constructor has many optional fields, validation
dependencies, or ordering constraints. Telescoping constructors and setters
allow invalid intermediate states. Callers need readable intent at the call
site.

**Shape.**

```text
class RequestBuilder:
    withTimeout(duration) -> self   # validates duration
    withHeader(name, value) -> self # validates name/value
    build() -> Request              # final validation; immutable result

request = RequestBuilder()
    .withTimeout(seconds(5))
    .withHeader("Accept", "application/json")
    .build()
```

Roles: builder, optional director, product. The builder accumulates state and
validates; the product exposes no mutators required by its invariant.

**Use when.**

- Construction has several optional or ordered steps.
- Different representations are built from the same steps.
- The final object benefits from immutability.

**Avoid when.**

- A short named constructor or plain literal is clearer.
- Callers routinely build invalid objects and rely on later mutation.
- The builder becomes a second mutable model with divergent validation.

**Consequences.** Readable call sites and centralized validation; extra type
and possible fluent-chain complexity. Fluent builders can hide errors if
`build()` is skipped.

**Boundaries and invariants.** Builders may live near the product, but must not
perform external I/O unless explicitly named as a loader. `build()` is the
single validation gate and returns a value that satisfies all invariants.
Reuse of a builder must not leak prior state; reset or create a fresh builder.

**Testing and observability.** Cover each field, default, invalid value, and
ordering constraint through `build()`. Assert the product is immutable where
promised. Do not expose the builder as a long-lived shared global.

**Comparison.** Factory Method hides which concrete type is created; Builder
hides how a complex value is assembled. Prototype copies a preconfigured
object. Abstract Factory coordinates a family of builders or products.

---

### Factory Method

**Intent.** Let a subclass decide which concrete product to create while the
base operation controls the surrounding algorithm.

**Problem and forces.** A higher-level operation knows *when* to create a
product but not *which* concrete type fits. Direct construction in the base
class couples policy to implementation.

**Shape.**

```text
abstract class Importer:
    run(source):
        parser = makeParser()
        return parser.parse(source)

    abstract makeParser() -> Parser

class JsonImporter extends Importer:
    makeParser() -> Parser:
        return JsonParser()
```

Roles: creator, concrete creator, product interface, concrete product. The
creator calls the factory method at the correct point in its algorithm.

**Use when.**

- Subclasses naturally vary one product type.
- Framework-style extension points are required.
- Tests can override creation with a fake product.

**Avoid when.**

- No polymorphic choice exists; construct directly or inject.
- The product is chosen by configuration data at runtime: use a registry or
  injected factory.
- The creator needs several unrelated products: consider Abstract Factory.

**Consequences.** Inversion of creation and easier extension; more subclasses
and an implicit coupling between creator and product hierarchy.

**Boundaries and invariants.** The product contract belongs to the inner
layer. Concrete creators at the outer boundary choose implementations. The
factory method returns a fully valid product or fails clearly; it never returns
a partially initialized object or `null` as a normal path.

**Testing and observability.** Test the base algorithm once with a fake
product; test each concrete creator's product contract. Avoid asserting the
concrete class unless family identity is part of the requirement.

**Comparison.** Abstract Factory creates a family; Factory Method creates one
product. Template Method fixes an algorithm with overridable steps; Factory
Method is the special case where the step creates an object. Builder handles
complex assembly.

---

### Prototype

**Intent.** Create new objects by copying a configured prototype instead of
constructing and configuring them from scratch.

**Problem and forces.** Many objects share defaults but differ in a few fields.
Construction is expensive or classes are chosen dynamically. Copy semantics
are subtle for mutable nested state and identity.

**Shape.**

```text
interface Prototype:
    copy() -> Prototype

class CampaignTemplate implements Prototype:
    copy() -> Prototype:
        # copy owns its mutable collections; share only immutable values
        return CampaignTemplate(cloneRules(), immutableBrandId)
```

Roles: prototype, client, optional registry of named prototypes. `copy()`
defines the contract; callers do not assume shallow or deep semantics.

**Use when.**

- Defaults are expensive or cumbersome to recreate.
- Runtime configuration selects among configured templates.
- Copies are independent and identity is not meaningful.

**Avoid when.**

- Objects hold unique identity, open handles, or transactions.
- Deep-copy cost or correctness is unclear.
- Each object needs a different construction algorithm: use Builder.

**Consequences.** Fast creation from known-good state; cloning bugs can share
mutable state accidentally. Prototype registries can become hidden global
configuration.

**Boundaries and invariants.** Copy semantics must be documented and tested:
which state is shared, which is cloned, and which is regenerated. Resources
such as file handles, locks, and network clients must never be copied by value.
Prototypes are immutable or treated as read-only templates.

**Testing and observability.** Mutate a copy and assert the original is
unchanged. Verify nested collection independence. Test registry key parsing and
missing-template errors. Do not log whole copies if they contain personal data.

**Comparison.** Builder creates from explicit steps; Prototype clones a known
configuration. Flyweight shares immutable intrinsic state; Prototype produces
independent objects.

---

### Singleton

**Intent.** Ensure one instance controls a unique resource and provide a single
well-defined access point.

**Problem and forces.** A coordinator, registry, or hardware handle should not
be duplicated. Global mutable state and hidden lifetimes harm testing and
concurrency. Many frameworks already manage singleton lifetime.

**Shape.**

```text
class MetricsRegistry:
    # one instance created by the composition root
    ...

compositionRoot:
    metrics = MetricsRegistry()
    service = Service(metrics=metrics)
```

Roles: singleton class, optional managed lifetime, clients receiving the
instance. Prefer construction in a composition root over a static global.

**Use when.**

- Exactly one instance is a domain or infrastructure invariant.
- Lifetime is owned explicitly and shutdown is defined.
- The instance is stateless or its state is intentionally coordinated.

**Avoid when.**

- It is used as a bag of configuration or a service locator.
- Tests need parallel isolated instances.
- The instance holds request, tenant, or user state.

**Consequences.** Controlled uniqueness; high coupling and test interference if
used as ambient authority. Initialization order and shutdown become lifecycle
concerns.

**Boundaries and invariants.** Instance creation belongs to a composition root
or container with a documented lifetime. Access is injected. Thread-safe
initialization is required if eagerly or lazily shared. Never store secrets,
request data, or tenant data in the singleton.

**Testing and observability.** Test with a fresh instance per test where
possible. Assert no cross-test leakage. Expose lifecycle metrics and define
shutdown behavior. If a second instance would be a defect, fail fast.

**Comparison.** Dependency Injection manages lifetime without ambient access;
Service Locator is an anti-pattern when it hides dependencies. Flyweight
shares immutable state across many objects but does not assert uniqueness.
