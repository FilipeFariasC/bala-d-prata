# Core JDK design patterns

Use standard JDK types and idioms before inventing abstractions.

## Value object / record

- Represent immutable data explicitly; validate in constructor/factory.
- **17+:** records for transparent carriers; add compact constructors for invariants.
- **8/11:** final fields, private constructor or static factory, `equals`/`hashCode`/`toString`.
- Keep behavior on the type when it belongs there; avoid anemic utility classes.

## Builder and factory

- Static factory methods for named construction and validation; prefer them to many constructors.
- Builder for many optional parameters; validate at `build()`, not later.
- No partially constructed/invalid objects; make invalid states unrepresentable.

## Strategy via lambdas

- Behavior parameterization with `Predicate`, `Function`, `Consumer`, `Supplier`, `Comparator`.
- Keep strategy contracts small and named at the call site.
- Avoid lambda-heavy code that obscures intent; extract named methods/functions.

## Template method and hooks

- Define algorithm skeleton in one method; delegate variable steps to small overridable methods or injected functions.
- Prefer composition and functions over deep inheritance.
- Keep hooks narrow; no hidden global state.

## Adapter and decorator

- Adapter converts an external interface to an internal contract at the boundary.
- Decorator adds behavior (logging, retry, metrics) without changing the contract.
- Use wrapping/composition before inheritance; keep one responsibility per decorator.

## Observer / events

- In-process listeners with `Consumer<T>` or small event interfaces for local decoupling.
- Bounded dispatch and explicit error handling; no unbounded listener growth.
- For durability/asynchrony, use queues/outbox patterns rather than in-memory events.

## Composite and state machines

- Composite trees for hierarchical structures; keep traversal iterative where depth is untrusted.
- State machines from enums/sealed types (17+) with explicit transitions; invalid transitions fail fast.

## Standard API first

- `java.util` collections, `java.time`, `java.io`/`java.nio`, `java.net.http` (11+), `java.util.concurrent`, `java.util.stream`, `java.util.Optional`.
- Check target version before using newer factory methods or immutable collections.
- Do not reimplement hashing, comparison, string splitting, or file walking unless the JDK semantic differs from the requirement.
