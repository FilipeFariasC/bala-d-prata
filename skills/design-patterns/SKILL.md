---
name: design-patterns
description: "Selects, structures, and audits Gang of Four and non-GoF software design patterns decoupled from framework or language implementation details. Use when designing system architecture, refactoring coupled modules, choosing between patterns (Pipes and Filters, CQRS, Repository, Unit of Work, Specification, Circuit Breaker, Transactional Outbox, Saga, Actor Model, ECS, Object Pool, Data Locality, Result/Either, Dependency Injection), or reviewing over-engineered abstractions."
---

# Design Patterns (language- and framework-independent)

Senior guidance for selecting, structuring, and reviewing software design
patterns. A pattern is a named solution to recurring forces, not a template to
apply by name. Start with the problem, name the forces, compare the smallest
viable alternatives, and record why the chosen structure earns its complexity.

Apply repository rules plus `core-design-values`, `engineering-practices`,
`project-discipline`, `quality-assurance`, `documentation`, and `testing`. Use
`devsecops`, `multitenant`, `reactive`, `rpc`, `dba`, or language/framework
skills when those concerns dominate. This skill does not replace platform
idioms, standard-library solutions, or product-specific architecture rules.

## Operating contract

1. **Problem before pattern.** State the concrete symptom, forces, and
   constraints before naming a pattern. "Use X" is not a requirement.
2. **Simplicity wins ties.** If a function, data structure, or standard-library
   primitive solves the problem, prefer it. A pattern must pay for itself.
3. **Name boundaries and dependencies.** Define what the inner layer owns, what
   crosses the boundary, and which direction source dependencies point.
4. **Compose before inheriting.** Prefer injected collaborators, delegation, and
   small interfaces over deep hierarchies or framework base classes.
5. **Keep contracts honest.** Expose purpose, not implementation. Data crossing
   a boundary is a plain structure owned by the contract, not a persistence
   entity, transport payload, or platform object.
6. **Make state and time explicit.** Model lifecycle, transitions, ordering,
   retries, idempotency, and consistency instead of hiding them in callbacks.
7. **Put I/O at the edges.** Parsing, networking, storage, clocks, randomness,
   and queues are injectable boundaries. Core policy remains deterministic.
8. **Specify failure semantics.** Every abstraction documents invalid inputs,
   partial failure, timeout, retry, cancellation, and observability signals.
9. **Test behavior, not shape.** Add tests for changed behavior through real
   contracts; use fakes at boundaries. Never assert that a class "is a
   Strategy" as the primary guarantee.
10. **Observe production.** New indirection needs health signals: latency,
    queue depth, failure rate, retry counts, and state-transition anomalies.
    Never log secrets or personal data.
11. **Security and privacy by default.** Validate at boundaries, enforce least
    privilege, avoid ambient authority, minimize retained data, and keep
    tenant isolation explicit.
12. **Document the decision.** Record alternatives, tradeoffs, residual risk,
    rollback, and review date. Revisit when forces change.

## Pattern selection quick map

| Problem or force | Start with | Reject or refine when |
|---|---|---|
| Several related objects must vary together | Abstract Factory | Only one product varies; use Factory Method or injection |
| Complex object has many optional steps | Builder | Two or three fields; use a named constructor or struct literal |
| Creation policy belongs to a subtype | Factory Method | No polymorphic choice; direct construction is clearer |
| Preconfigured instances must be copied cheaply | Prototype | Mutable shared state, identity, or deep-copy cost dominates |
| Exactly one coordinator is unavoidable | Singleton with managed lifetime | Used as a global config or service locator; inject it |
| Incompatible interfaces must cooperate | Adapter | Both sides belong to one domain contract; unify the contract |
| Two independent variation axes exist | Bridge | Only one axis varies; inheritance or injection suffices |
| Part-whole hierarchy needs uniform operations | Composite | Children need different contracts or cycles are common |
| Responsibilities vary independently at runtime | Decorator | Order is business-critical; use an explicit pipeline |
| Callers need one simplified entry point | Facade | It hides rules or becomes a God object |
| Many objects share immutable state | Flyweight | Objects carry unique mutable state or identity |
| Access must be controlled, lazy, or remote | Proxy | It silently hides latency or failure semantics |
| Requests pass through ordered handlers | Chain of Responsibility | Order is hidden or failures are silently swallowed |
| Requests need queueing, undo, or logging | Command | Commands are thin wrappers around direct calls |
| A narrow grammar must be interpreted | Interpreter | Grammar is broad; use a parser or rule engine |
| Traversal must not expose representation | Iterator | Traversal itself is the domain rule; make it explicit |
| Many peers communicate in tangled ways | Mediator | The mediator becomes a God object; use events or contracts |
| Snapshots and restore are required | Memento | Snapshots contain secrets, PII, or unbounded history |
| Many subscribers react to changes | Observer | Ordering, backpressure, or durability matter; use an event bus |
| Behavior changes with lifecycle state | State | State is incidental; use a flag or Strategy |
| Algorithms are interchangeable policies | Strategy | Variants differ only by data; use configuration |
| Algorithm skeleton is stable, steps vary | Template Method | Many hooks force inheritance; use composition |
| Operations vary while structure is stable | Visitor | Structure changes often; use polymorphism on elements |
| Write and read models have different needs | CQRS | Plain CRUD; staleness cost exceeds read benefit |
| Persistence must look like a collection | Repository | It becomes a generic query dump or leaks ORM types |
| Several changes must commit atomically | Unit of Work | Work spans long-lived state or external I/O |
| Rules must compose and be reused | Specification | Rules need hidden I/O or database-specific leakage |
| Dependencies must be explicit and testable | Dependency Injection | It becomes a service locator or constructor explosion |
| Stages transform streams independently | Pipes and Filters | A single cohesive transformation is clearer |
| A failing dependency must be isolated | Circuit Breaker | No measurable failure signal or fallback path |
| State change and message publish must be atomic | Transactional Outbox | No durable store or no async consumer |
| A long transaction spans services | Saga | A local ACID transaction is sufficient |
| Concurrent workers communicate by messages | Actor Model | Shared-memory primitives or a queue are simpler |
| Entities are data plus behaviors in a game/runtime loop | ECS | Domain objects are few or behavior is not data-driven |
| Object churn is expensive | Object Pool | Objects are cheap or pooling hides leaks |
| Cache locality dominates cost | Data Locality | Access pattern is not measured as a bottleneck |
| Errors must be explicit values | Result/Either | Language exceptions already fit and are handled locally |

## Catalog index

The catalog is framework-neutral. Examples use small pseudocode interfaces and
plain data structures; adapt names to the target idiom.

| Area | Reference | Patterns |
|---|---|---|
| Creational | [Gang of Four: creational](references/gof-creational.md) | Abstract Factory, Builder, Factory Method, Prototype, Singleton |
| Structural | [Gang of Four: structural](references/gof-structural.md) | Adapter, Bridge, Composite, Decorator, Facade, Flyweight, Proxy |
| Behavioral | [Gang of Four: behavioral](references/gof-behavioral.md) | Chain of Responsibility, Command, Interpreter, Iterator, Mediator, Memento, Observer, State, Strategy, Template Method, Visitor |
| Enterprise and domain | [Enterprise and domain patterns](references/enterprise-and-domain.md) | CQRS, Repository, Unit of Work, Specification, Dependency Injection, Active Record, Data Mapper, Identity Map, Lazy Load, Domain Model, Entity, Value Object, Aggregate, Domain Event, Domain Service, Application Service, Bounded Context, Anti-Corruption Layer, Context Map, Published Language, Layered Architecture, Ports and Adapters, Clean Architecture, Onion Architecture |
| Integration and distributed | [Integration and distributed patterns](references/integration-and-distributed.md) | Pipes and Filters, Circuit Breaker, Transactional Outbox, Saga, Message Channel, Point-to-Point Channel, Publish-Subscribe Channel, Message Router, Message Translator, Envelope Wrapper, Correlation Identifier, Idempotent Consumer, Dead Letter Channel, Retry with Backoff, Competing Consumers, Message Bus, Event Bus, API Gateway, Bulkhead, Timeout, Scatter-Gather, Aggregator, Resequencer, Claim Check |
| Concurrency and performance | [Concurrency and performance patterns](references/concurrency-and-performance.md) | Actor Model, ECS, Object Pool, Data Locality, Result/Either, Update Method, Game Loop, Component, Event Queue, Double Buffer, Spatial Partition, Thread Pool |
| Selection and review | [Selection, refactoring, and review](references/selection-refactoring-review.md) | Decision method, pattern combinations, overengineering signals, refactoring path, test and review checklists |

## Pattern entry template

Every catalog entry uses the same anatomy so patterns can be compared fairly:

1. **Intent** — one-sentence purpose.
2. **Problem and forces** — what changes, what must stay stable, and what hurts.
3. **Shape** — roles, contracts, and minimal neutral example.
4. **Use when / Avoid when** — explicit applicability boundaries.
5. **Consequences** — benefits, costs, and risks.
6. **Boundaries and invariants** — ownership, data, state, and failure semantics.
7. **Testing and observability** — what to prove and what to measure.
8. **Comparison** — closest alternatives and why they differ.

## Workflow

1. **Frame the problem.** Symptom, scope, constraints, non-goals, and success
   criteria in testable terms.
2. **Name the forces.** Change axes, lifecycle, consistency, latency, failure,
   security, ownership, and team boundaries.
3. **List candidates.** Use the quick map and catalog; include "no pattern".
4. **Compare honestly.** Apply the entry template to the top two or three
   candidates. Prefer the smallest reversible option.
5. **Freeze the contract.** Define interfaces, data shapes, error shapes,
   invariants, and dependency direction before implementation.
6. **Implement a vertical slice.** One behavior through all necessary layers,
   with tests and documentation in the same change.
7. **Verify.** Unit tests for policy, contract tests at boundaries, integration
   tests for I/O, and load/failure tests where timing or concurrency matters.
8. **Review.** Check scope, readability, dependency direction, failure modes,
   and whether the pattern still earns its complexity.
9. **Record the decision.** Write a short decision record and revisit triggers.

## Decision record template

```markdown
## Pattern decision: <name>

- **Problem:** observed symptom and scope.
- **Forces:** change axes, constraints, failure and consistency needs.
- **Candidates:** options considered, including no pattern.
- **Decision:** chosen structure and why it earns its complexity.
- **Contract:** interfaces, data, errors, invariants, dependency direction.
- **Consequences:** benefits, costs, residual risks, rollback.
- **Verification:** commands, tests, measurements, and evidence.
- **Review triggers:** what would invalidate this choice.
```

## Anti-patterns

- Naming a class after a pattern without solving a stated problem.
- Turning a pattern into a framework before the second real use case.
- Service locators, ambient globals, or mutable singletons disguised as DI.
- Hiding a database, network call, or clock inside a supposedly pure domain rule.
- Generic repositories that expose query builders to callers.
- Observer chains with no owner, ordering, backpressure, or failure isolation.
- Long-running transactions spanning message brokers and external services.
- Inheritance-heavy strategies or templates with many empty hooks.
- Pooling or caching without lifetime, eviction, and leak controls.
- Copying a pattern from another codebase without checking the local forces.

## Review output format

```markdown
## Summary
Scope, problem, and overall design readiness.

## Findings
### [Severity] Title
- Evidence: file, contract, test, trace, or measurement.
- Impact: coupling, failure, security, operability, or delivery risk.
- Recommendation: concrete change and tradeoff.
- Verification: test, command, or measurement that proves the fix.

## Alternatives considered
Why each rejected option was rejected.

## Validation performed
Tests, checks, measurements, and evidence collected.

## Residual risk
Accepted risks with owner, review date, and revisit triggers.
```

Severity: **Critical** (active correctness, security, or data-loss exposure),
**High** (likely failure or major coupling), **Medium** (degraded operability or
maintainability), **Low** (hygiene). Never claim a pattern is correct without
evidence from the concrete design.

## Check

`scripts/check-design-patterns.sh` is an offline structural check. It verifies
the exact description, frontmatter name, linked references, coverage of every
cataloged pattern, template consistency, and absence of source names.

```sh
sh skills/design-patterns/scripts/check-design-patterns.sh
```

## References

- [Gang of Four: creational](references/gof-creational.md)
- [Gang of Four: structural](references/gof-structural.md)
- [Gang of Four: behavioral](references/gof-behavioral.md)
- [Enterprise and domain patterns](references/enterprise-and-domain.md)
- [Integration and distributed patterns](references/integration-and-distributed.md)
- [Concurrency and performance patterns](references/concurrency-and-performance.md)
- [Selection, refactoring, and review](references/selection-refactoring-review.md)
