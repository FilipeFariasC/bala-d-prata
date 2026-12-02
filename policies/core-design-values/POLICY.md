# Core design values

These are the grounding concepts for development in every project that uses
this setup. They guide new and changed code; they are not a license to rewrite
code that already works.

## Scope

- Apply them to new code, changed code, and clear missed opportunities for DRY
  in code you are already touching.
- Do not refactor existing code only because it violates these values.
- Extend or clean up adjacent code only when necessary for the change to meet
  these expectations. Explain why when you do.

## Grounding

- Follow the project's existing structure and patterns before introducing a new
  one.
- Prefer simplicity over complexity.
- When a project convention conflicts with a good practice, explain the
  tradeoff explicitly: what is gained, what is lost, and why you chose one.
  Never deviate silently.
- When two practices here conflict, name the tradeoff and favor readability and
  the project's conventions.

## Practices

### Clean code

- Use meaningful names; do not abbreviate.
- Use comments to explain why it was done that way.
- Do not leave dead code dangling; do not leave empty catches with no comment.
- Explain the values of constants.
- Only use complex code when it has advantages over a simpler version.
- Always use the project's linter/formatter for formatting the code; if none is
  configured, use the default for the project's language.
- Treat readability as measurable: functions and methods around 20 lines (30 at
  most), nesting of 2 levels or fewer, cyclomatic/cognitive complexity of 5-10
  or less per unit, and lines of 100-120 columns.
- Use the project's configured linter/analyzer when available and report the
  measurements for changed code; configured project thresholds win over these
  defaults.

### Clean architecture

- **The Dependency Rule.**
  - Keep pure domain logic and policies in the inner rings; push delivery
    mechanisms, storage engines, and external I/O to the outer rings.
  - Treat inner rings as highly stable and slow to change; treat outer rings as
    unstable and expected to change.
  - Do not let source-code dependencies point from an inner ring to an outer
    ring.
- **Separation of Policy from Mechanism.**
  - Separate what the system does (business rules) from how it communicates
    with the outside world (implementation details).
  - When modelling entities, define core domain models and fundamental rules
    that hold regardless of the application.
  - When modelling use cases, orchestrate entities to fulfill one
    application-specific task.
  - When translating data, use adapters: convert external inputs into formats
    the inner layers understand, and convert inner outputs into formats external
    consumers expect.
  - When adding concrete tools, libraries, protocols, or I/O devices, push them
    to the outermost boundary.
- **Dependency Inversion at Boundaries.**
  - Invert dependencies at boundaries: the inner layer owns the contract, the
    outer layer provides the implementation.
  - When an inner layer needs an operation performed by an outer layer (such as
    persistence, networking, or hardware access), define an abstract contract in
    the inner layer that specifies what it needs.
  - Do not call the outer implementation directly from the inner layer.
  - When implementing that contract, provide the concrete implementation in the
    outer layer.
  - Keep compile-time dependencies pointing inward toward the abstraction; let
    runtime execution flow outward.
- **Mechanism & Delivery Independence.**
  - Keep core logic unaware of outer layers so the system stays decoupled from
    its environment.
  - When changing delivery (graphical interface, network request, message queue,
    or command-line script), keep the business logic identical.
  - When changing storage (memory, local files, or network persistence), keep
    the domain rules unchanged.
  - When adding third-party packages, wrap them at the outer edges; do not weave
    them into core domain classes.
  - When testing core rules, use fast unit tests with simple in-memory fakes;
    do not initialize external infrastructure.
- **Boundary Data Isolation.**
  - Package data crossing layer boundaries in plain, self-contained data
    structures (such as simple structs, records, or primitives) owned by the
    inner layer.
  - Never pass raw external payloads, serialization models, or platform-specific
    objects into core layers; doing so leaks outer-layer dependencies inward.

### SOLID

- **Single Responsibility.** Every class, module, function, enum, and structure
  should have a unique and clear reason to change.
- **Open/Closed Principle (OCP).** Introduce new behaviour using abstraction
  instead of rewriting core logic by adding `if`/`else` or `switch` blocks and
  creating new branches of execution. Add new implementations instead.
- **Liskov Substitution Principle (LSP).** Abstractions should be honored by any
  concrete implementation, including behaviour expectations, not only
  signatures.
- **Interface Segregation Principle (ISP).** Keep interfaces simple and split
  broad contracts into smaller ones. Write cohesive, role-specific interfaces
  so the consumer depends only on the operations it needs; do not write code
  that needs more than it should need.
- **Dependency Inversion Principle (DIP).** Define interfaces in the high-level
  policy layer and inject concrete low-level implementations from the outside at
  runtime.

### DRY

- **Single source of knowledge.** Every piece of knowledge has one authoritative
  representation in the system.
- **Duplication varies together.** Extract only code that changes for the same
  reason; coincidental similarity is not duplication.
- **Rule of three.** Wait for the third occurrence before creating an
  abstraction, unless the duplication is already causing harm.
- **Prefer composition.** Reuse by delegation/composition before inheritance.
- **Tests are allowed to repeat.** Keep test duplication when it makes the test
  easier to read; do not over-abstract fixtures.
- **Scope stays tight.** Apply only to code you touch and obvious missed
  opportunities adjacent to it.

### API fluency

- **Intent at the call site.** Names and signatures should make the call read
  like a sentence.
- **Consistent vocabulary.** Use the same terms and argument order across
  related APIs.
- **Named options over flags.** Prefer explicit option objects or named
  parameters to boolean flags and positional primitives.
- **Small composable units.** Design functions that chain naturally rather than
  one function with many modes.
- **Hide internals.** Callers should not need to know how the operation is
  implemented.
- **Honest return types.** Prefer explicit empty/optional results over `null`
  where the type system allows it.

### API and dependency hygiene

- Do not introduce new deprecated or insecure APIs, libraries, or frameworks
  when better alternatives exist.
- Disfavor code smells; introduce one only when it is needed and you can state
  a good reason.
- Do not make premature optimizations.
- Expose purpose rather than implementation details at every boundary.

### Decoupling

- **Depend on abstractions.** Keep high-level policy independent of concrete
  low-level implementations.
- **High cohesion, low coupling.** Keep related behavior together and reduce
  what each module needs to know about others.
- **No hidden global state.** Avoid globals and ambient singletons; pass
  dependencies explicitly.
- **Talk to immediate collaborators.** Do not reach through object graphs;
  respect the Law of Demeter.
- **Isolate non-determinism.** Put clocks, randomness, networking, storage, and
  I/O behind injectable boundaries so core logic stays testable.
- **Invert unavoidable dependencies.** Use contracts/events so the direction of
  dependency follows policy, not infrastructure.

### Object calisthenics

- **One level of indentation per method.** Keep methods flat and focused.
- **No `else`.** Use guard clauses and early returns.
- **Wrap primitives and strings.** Give domain concepts their own types when it
  adds meaning.
- **First-class collections.** Wrap collections in objects that own behavior
  over their contents.
- **One dot per line.** Avoid chained traversal of object graphs.
- **No abbreviations.** Names are communication; spell them out.
- **Keep entities small.** Small classes and files with a single purpose.
- **No more than two instance variables.** Split responsibilities instead.
- **No getters/setters.** Tell objects what to do rather than asking for their
  data; expose behavior, not raw state.
- **Pragmatic application.** These are guiding constraints for new/changed code,
  not a reason to refactor untouched code.

### Functional programming principles

- Apply these principles alongside the other rules; they do not override them.
  When one conflicts with another rule, state the tradeoff and follow the
  grounding rule.
- **Pure functions.** Keep functions free of side effects; the result depends
  only on the inputs.
- **Determinism.** Given the same inputs, produce the same output.
- **Referential transparency.** Make an expression replaceable by its value
  without changing behaviour.
- **Immutability.** Prefer immutable data; create new values instead of mutating
  existing ones.
- **First-class and higher-order functions.** Treat functions as values; pass
  and return them when it clarifies behaviour.
- **Function composition.** Build behaviour by composing small functions rather
  than by growing one large function.

### Defensive code and testing

- **Validate at boundaries.** Check inputs, external payloads, and deserialized
  data; trust internal invariants.
- **Fail fast and clearly.** Raise actionable errors; never silently swallow
  failures.
- **Make invalid states unrepresentable.** Use types and constructors to
  enforce invariants up front.
- **Do not hide bugs.** Avoid defensive checks scattered through domain logic
  that mask real errors.
- **Test behavior, not implementation.** Keep tests deterministic, independent,
  and structured as given/when/then.
- **Cover changed behavior.** Include happy paths, edge cases, and failure modes
  for code you add or modify.
- **Mock only at boundaries.** Prefer real logic in unit tests; use fakes for
  external systems.
- **Readable tests.** Apply the same clarity standards to tests as to production
  code.

### Duck debugging

- **Explain before editing.** State the problem out loud or in writing before
  changing code.
- **Be precise.** Describe expected vs. actual behavior and reproduce it.
- **State a hypothesis.** Say what you believe is happening and what evidence
  would confirm or refute it.
- **Narrow the search.** Bisect inputs, layers, and recent changes.
- **Verify one assumption at a time.** Record what each check proves.
- **Teach the code.** Walk through it line by line as if explaining to someone
  else, including the parts you assume are correct.

### Knuth practices

- Choose the right algorithm and data structure for the problem and analyze
  complexity before committing to an implementation.
- Establish correctness first: state invariants and pre/postconditions, and
  reason about termination and edge cases.
- Measure before optimizing: profile to find the real bottleneck, then optimize
  only the hot path.
- Write for clarity and rigor: communicate intent through structure and naming,
  and document non-obvious reasoning.

## Design patterns

- **Problem first.** Name the problem and forces before choosing a pattern.
- **Architectural/infrastructural scope.** Use patterns for structural problems,
  not for simple conditionals or local convenience.
- **Measure the simplification.** Adopt a pattern only when it reduces
  complexity compared with the direct solution.
- **Know the consequences.** Account for indirection, coupling, and testability
  costs before applying one.
- **No speculative patterns.** Do not add a pattern for a hypothetical future
  requirement.
- **Explain the choice.** Document why the pattern is needed at that boundary.
