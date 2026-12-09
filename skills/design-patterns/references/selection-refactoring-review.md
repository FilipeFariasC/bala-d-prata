# Selection, refactoring, and review

This reference turns the catalog into a decision process. The goal is the
smallest structure that solves the observed problem, not the richest pattern
vocabulary.

## Decision method

1. **Write the symptom.** "Changing the storage engine touches 40 files" is
   actionable; "we need a clean architecture" is not.
2. **Name the forces.** Change axes, consistency, latency, concurrency, failure,
   ownership, compliance, and team boundaries.
3. **Draw the current dependency direction.** Mark where source imports point
   and where data crosses boundaries.
4. **List at least three options.** Include "no pattern", a local refactor, and
   one structural option.
5. **Apply the entry template** to the top candidates. Reject any pattern whose
   cost is not justified by a named force.
6. **Define the contract before code.** Interfaces, data, errors, invariants,
   lifetimes, and rollback.
7. **Choose the reversible slice.** Prefer an additive change behind a contract
   over a rewrite.
8. **Set revisit triggers.** For example: second adapter, measured contention,
   new tenant isolation requirement, or repeated production failure.

### Decision heuristics

- If only one thing varies, use a small contract or configuration, not a
  framework.
- If two axes vary independently, consider Bridge or Ports and Adapters.
- If order matters, make it visible; do not rely on registration order.
- If work crosses a process boundary, design for duplicate delivery and partial
  failure first.
- If a pattern introduces indirection, require a measurement or explicit
  force that the indirection resolves.
- If the team cannot operate the pattern's failure modes, do not adopt it yet.
- If a platform or standard library solves it, use that before inventing an
  abstraction.

## Common pattern combinations

| Combination | Why it works | Main risk |
|---|---|---|
| Repository + Specification + Unit of Work | Domain-shaped querying with one transaction boundary | Generic repository that leaks query builders |
| Domain Event + Transactional Outbox + Idempotent Consumer | Atomic state change, reliable publication, duplicate safety | Event/gateway lag and version drift |
| Saga + Command + Compensation | Long-running cross-service work with explicit rollback | Hidden steps and failed compensation |
| CQRS + Event Bus + Projection | Independent read and write models | Stale reads and unowned projectors |
| Ports and Adapters + Dependency Injection + Facade | Stable core and replaceable edges | Too many interfaces for trivial calls |
| Chain of Responsibility + Command | Ordered policies around executable requests | Silent drops or duplicate side effects |
| ECS + Object Pool + Data Locality | Data-oriented runtime with bounded allocation | Premature optimization and hidden state |
| Circuit Breaker + Timeout + Retry with Backoff | Bounded, resilient remote calls | Retry storms and misclassified failures |
| State + Memento | Lifecycle behavior plus restore points | Stale snapshots and unbounded history |
| Strategy + Builder + Result/Either | Configurable construction with explicit outcomes | Strategy explosion and ceremony |

## Overengineering signals

- A pattern name appears in a class name before a problem statement exists.
- An interface has exactly one implementation and no test, substitution, or
  boundary reason.
- Three or more factories exist to create one simple value.
- A service locator resolves dependencies at runtime instead of construction.
- A facade exposes most methods of the subsystem it wraps.
- A mediator knows every peer's internal state.
- An observer chain performs domain validation in subscribers.
- A generic repository returns query builders or ORM entities.
- A singleton holds request, tenant, or user data.
- A message bus is used for synchronous calls with implicit ordering.
- An event is named as a command and expects a specific reply.
- A pool, cache, or spatial index exists without measurements.
- Abstractions are added "for future flexibility" with no named future change.
- The pattern makes tests slower or harder to read.

When these signals appear: stop, name the actual force, and propose a smaller
design. Keep existing behavior stable while reducing structure.

## Refactoring path toward a pattern

Do not refactor straight into a pattern in one large commit. Move in small,
reversible steps with tests at each step.

1. **Characterize behavior.** Add tests for current externally visible behavior,
   including edge cases and known bugs.
2. **Name the concepts.** Rename variables, functions, and modules to match the
   domain or protocol vocabulary. Do not change structure yet.
3. **Extract the responsibility.** Pull the varying behavior into one function
   or module behind a plain contract.
4. **Invert the dependency.** Move the contract to the layer that needs it;
   implement it in the outer layer.
5. **Inject the collaborator.** Replace direct construction or global access
   with constructor/procedure parameters at a composition boundary.
6. **Add the second implementation.** A fake in tests or a real adapter proves
   the contract is usable.
7. **Migrate callers incrementally.** Keep the old path available until the new
   path is verified; remove it deliberately.
8. **Verify and document.** Run tests, lint, type checks, and measurements;
   record the decision and revisit triggers.

If step 5 causes constructor explosion, split responsibilities rather than
introducing a service locator.

## Test strategy

| Pattern area | Primary test level | What must be proven |
|---|---|---|
| Creational | Unit | Valid products, invariants, lifetimes, copy semantics |
| Structural | Unit/contract | Contract equivalence, translation fidelity, access control |
| Behavioral | Unit + scenario | Ordering, state transitions, failure isolation, side effects |
| Domain/application | Unit with fakes | Domain rules and use-case orchestration without infrastructure |
| Persistence | Contract + integration | Repository/UoW semantics with real store |
| Messaging/distributed | Contract + integration + failure injection | Idempotency, ordering, retries, replay, dead letters |
| Concurrency/performance | Deterministic simulation + measurement | Race safety, bounded resources, measured improvement |

Rules:

- Test behavior through contracts, not implementation types.
- Use real logic where possible; fakes only at boundaries.
- Make tests deterministic: injected clocks, IDs, randomness, and queues.
- Do not weaken or disable tests to accommodate a pattern.
- Keep a regression test for every production failure a pattern is meant to
  prevent.

## Observability checklist

For any new indirection or boundary, define:

- success and failure counters by operation and dependency;
- latency and queue/age metrics;
- state-transition or lifecycle events;
- correlation/identifiers propagated across hops;
- saturation signals (pool, buffer, mailbox, bulkhead);
- alert thresholds tied to user or data impact;
- redaction rules so logs, traces, and metrics contain no secrets or personal
  data.

## Security and privacy checklist

- Validate inputs at boundaries; trust internal invariants.
- Enforce authorization at every boundary that can be bypassed.
- Deny by default; least privilege for components and identities.
- Do not put secrets, tokens, credentials, or private keys in messages, mementos,
  events, or logs.
- Minimize event payloads and retained snapshots; define deletion and replay
  limits.
- Keep tenant identifiers in contracts and indexes; verify isolation in tests.
- Make invalid states unrepresentable where the type system allows it.
- Never debuggably expose internals through error values returned to callers.

## Design review checklist

- [ ] Problem, forces, and non-goals are written.
- [ ] At least three options considered, including no pattern.
- [ ] Chosen structure earns its complexity with a named force.
- [ ] Contracts, data shapes, errors, and invariants are explicit.
- [ ] Dependencies point toward stable policy; no outer imports in inner code.
- [ ] State, ordering, lifecycle, and failure semantics are defined.
- [ ] Idempotency, retry, and timeout policies exist where boundaries are async.
- [ ] Observability signals and redaction rules are defined.
- [ ] Tests cover changed behavior and failure paths.
- [ ] Rollback is reversible and compatible with existing callers.
- [ ] Documentation records decision, tradeoffs, residual risk, and revisit
      triggers.

## Review output format

```markdown
## Summary
Scope, problem, and overall design readiness.

## Findings
### [Severity] Title
- Evidence: file, contract, test, trace, or measurement.
- Impact: coupling, correctness, failure, security, operability, or cost.
- Recommendation: concrete change and tradeoff.
- Verification: test, command, or measurement that proves the fix.

## Alternatives considered
Why each option was accepted or rejected.

## Validation performed
Tests, checks, measurements, and evidence collected.

## Residual risk
Accepted risks with owner, review date, and revisit triggers.
```

Severity: **Critical** (active correctness, security, or data-loss exposure),
**High** (likely failure or major coupling), **Medium** (degraded operability or
maintainability), **Low** (hygiene). Never claim a design is correct without
evidence from the concrete system.
