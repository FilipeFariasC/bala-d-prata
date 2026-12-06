# Core design values

Grounding concepts for development in projects using this setup. They guide new
and changed code; they are not a license to rewrite code that already works.

## Scope

- Apply to new/changed code and clear DRY opportunities in code you are touching.
- Do not refactor existing code only because it violates these values.
- Extend/clean adjacent code only when necessary for the change to meet these
  expectations. Explain why when you do.

## Grounding

- Follow existing project structure and patterns before introducing new ones.
- Prefer simplicity over complexity.
- When project convention conflicts with good practice, state the tradeoff
  (gained, lost, why chosen). Never deviate silently.
- When practices conflict, name the tradeoff and favor readability and project
  conventions.

## Practices

### Clean code

- Meaningful names; no abbreviations.
- Comments explain why, not what.
- No dead code; no empty catches without a comment.
- Explain constant values.
- Use complex code only when it has a clear advantage over simpler code.
- Use the project's formatter/linter; if none, use the language default.
- Readability targets: functions ~20 lines (30 max), nesting <=2, cyclomatic/cognitive
  complexity ~5-10 or less, lines 100-120 columns.
- Use project linter/analyzer when available and report measurements for changed
  code; configured project thresholds win.

### Clean architecture

- **The Dependency Rule.** Keep pure domain logic/policies in inner rings;
  delivery, storage, and external I/O in outer rings. Inner rings are stable;
  outer rings change. Source dependencies point inward only.
- **Separation of Policy from Mechanism.** Separate what the system does from how
  it communicates externally. Entities hold core domain rules; use cases
  orchestrate one application task. Adapters convert external inputs to inner
  formats and inner outputs to external formats. Concrete tools/libs/protocols/I/O
  stay at the outermost boundary.
- **Dependency Inversion at Boundaries.** Inner layer defines the contract it
  needs; outer layer implements it. No direct outer calls from inner code.
  Compile-time deps point inward; runtime flows outward.
- **Mechanism & Delivery Independence.** Changing delivery, storage, or third-party
  packages must not change core domain rules. Wrap third-party packages at outer
  edges. Test core rules with fast unit tests and in-memory fakes, no external infra.
- **Boundary Data Isolation.** Data crossing boundaries uses plain, self-contained
  structures owned by the inner layer. Never pass raw external payloads,
  serialization models, or platform-specific objects into core layers.

### Separation of concerns

Enforces clean architectural boundaries, single-responsibility module design,
dependency inversion, and decoupling between domain logic, I/O adapters,
persistence, and presentation. Use when designing new features, decomposing
monolithic classes/functions, reviewing pull requests for layer leakage, or
structuring modules and packages.

- **Relationship to Single Responsibility.** No conflict: SRP is the local rule
  for what belongs in one class/module/function; separation of concerns is the
  system-level application of the same idea across layers and concerns. Use SRP
  to decide whether a unit has one reason to change; use separation of concerns
  to decide which layer or module owns a concern. If both seem to point in
  different directions, keep the boundary contract and state the tradeoff.
- Keep domain logic/policy free of delivery, persistence, and framework details.
- Put I/O at the outer edges; adapters translate external inputs/outputs into
  inner formats and back.
- Prevent layer leakage: no persistence entities in domain or API contracts,
  no HTTP/Web payloads in domain rules, no business rules hidden in controllers,
  repositories, or infra adapters.
- Use cases orchestrate one application task; split by reason to change, not
  only by technology tier.
- Co-locate behavior with the concern/data that owns it; avoid scattering one
  concern across layers.
- Cross boundaries through contracts/events owned by the inner layer; do not
  traverse object graphs or reach into another layer's implementation.
- Apply to new/changed code; do not rewrite untouched code solely for
  theoretical purity.

### SOLID

- **Single Responsibility.** Each class/module/function/enum/structure has one
  clear reason to change.
- **Open/Closed Principle (OCP).** Add behavior via abstraction/new
  implementations; avoid growing core logic with `if`/`else` or `switch` branches.
- **Liskov Substitution Principle (LSP).** Implementations honor abstraction
  contracts, including behavior expectations, not only signatures.
- **Interface Segregation Principle (ISP).** Small, cohesive, role-specific
  interfaces; consumers depend only on operations they need.
- **Dependency Inversion Principle (DIP).** High-level policy defines interfaces;
  low-level implementations are injected from outside at runtime.

### DRY

- **Single source of knowledge.** One authoritative representation per piece of knowledge.
- **Duplication varies together.** Extract only code that changes for the same reason; coincidental similarity is not duplication.
- **Rule of three.** Wait for the third occurrence before abstracting, unless duplication is already harmful.
- **Prefer composition.** Reuse by delegation/composition before inheritance.
- **Tests are allowed to repeat.** Keep duplication when it improves test readability; do not over-abstract fixtures.
- **Scope stays tight.** Apply to touched code and obvious adjacent missed opportunities.

### API fluency

- **Intent at the call site.** Names/signatures read like a sentence.
- **Consistent vocabulary.** Same terms and argument order across related APIs.
- **Named options over flags.** Prefer option objects/named params over booleans/positional primitives.
- **Small composable units.** Functions chain naturally; avoid one function with many modes.
- **Hide internals.** Callers do not need implementation details.
- **Honest return types.** Prefer explicit empty/optional results over `null` where types allow.

### API and dependency hygiene

- Do not introduce new deprecated or insecure APIs/libraries/frameworks when better alternatives exist.
- Disfavor code smells; introduce only with a stated good reason.
- Expose purpose, not implementation details, at every boundary.

### Decoupling

- **Depend on abstractions.** High-level policy independent of concrete low-level implementations.
- **High cohesion, low coupling.** Related behavior together; minimize cross-module knowledge.
- **No hidden global state.** No globals/ambient singletons; pass dependencies explicitly.
- **Talk to immediate collaborators.** No object-graph traversal; respect Law of Demeter.
- **Isolate non-determinism.** Clocks, randomness, networking, storage, I/O behind injectable boundaries.
- **Invert unavoidable dependencies.** Use contracts/events so dependency direction follows policy.

### Object calisthenics

- **One level of indentation per method.**
- **No `else`.** Guard clauses/early returns.
- **Wrap primitives and strings** when it adds domain meaning.
- **First-class collections.** Objects own behavior over their contents.
- **One dot per line.** No chained object-graph traversal.
- **No abbreviations.**
- **Keep entities small.** Small classes/files with single purpose.
- **No more than two instance variables.** Split responsibilities.
- **No getters/setters.** Tell objects what to do; expose behavior, not raw state.
- **Pragmatic application.** Guiding constraints for new/changed code, not a reason to refactor untouched code.

### Functional programming principles

- Apply alongside other rules; do not override them. On conflict, state tradeoff and follow grounding.
- **Pure functions.** No side effects; result depends only on inputs.
- **Determinism.** Same inputs => same output.
- **Referential transparency.** Expression replaceable by its value without behavior change.
- **Immutability.** Prefer new values over mutation.
- **First-class/higher-order functions.** Pass/return functions when it clarifies behavior.
- **Function composition.** Compose small functions; avoid growing one large function.

### Defensive code and testing

- **Validate at boundaries.** Check inputs, external payloads, deserialized data; trust internal invariants.
- **Fail fast and clearly.** Actionable errors; never silently swallow failures.
- **Make invalid states unrepresentable.** Types/constructors enforce invariants up front.
- **Do not hide bugs.** Avoid defensive checks in domain logic that mask real errors.
- **Test behavior, not implementation.** Deterministic, independent, given/when/then.
- **Cover changed behavior.** Happy paths, edge cases, failure modes for added/modified code.
- **Mock only at boundaries.** Prefer real logic; fakes for external systems.
- **Readable tests.** Same clarity standards as production code.

### Duck debugging

- Apply `engineering-practices` debugging: explain before editing, reproduce,
  state hypothesis, verify one assumption at a time, narrow search, fix root cause.

### Knuth practices

- Choose the right algorithm/data structure; analyze complexity before committing.
- Establish correctness first: invariants, pre/postconditions, termination, edge cases.
- Measure before optimizing: profile real bottleneck, optimize hot path only.
- Write for clarity and rigor: structure/naming communicate intent; document non-obvious reasoning.

## Design patterns

- **Problem first.** Name problem and forces before choosing a pattern.
- **Architectural/infrastructural scope.** Patterns for structural problems, not simple conditionals/local convenience.
- **Measure the simplification.** Adopt only when it reduces complexity vs direct solution.
- **Know the consequences.** Account for indirection, coupling, testability costs.
- **No speculative patterns.** No pattern for hypothetical future requirement.
- **Explain the choice.** Document why the pattern is needed at that boundary.
