# Project discipline

The discipline a senior DevSecOps / FinOps engineer applies to every software
project. Apply this rule unless the repository defines stricter standards; when
it does, follow the repository. When a more specific rule in this collection
applies (for example the `vcs-git` rule), it refines and takes precedence over
these generic defaults. These rules guide new and changed work; they are not a
license to rewrite existing code.

This rule covers scope and strict boundaries, change control, security, software
project discipline, documentation, troubleshooting, debugging, scalability,
testing-driven development, and computer science fundamentals. Every scope is
described exhaustively from the perspective of a senior DevSecOps / FinOps
engineer.

## Scope

### Strict boundaries

- Define explicit, documented boundaries between modules, packages, services,
  and repositories. Make ownership clear: one responsible party per boundary.
- Publish a stable contract at each boundary (API, schema, event, data type).
  Change contracts deliberately, version them, and never break silently;
  prefer additive, backward-compatible evolution.
- Nothing reaches across a boundary. Consumers depend on the contract, not on
  internals, file layout, or implementation details. No shared mutable state,
  no hidden global side effects, no ambient singletons crossing boundaries.
- Keep dependencies pointing in the right direction (high-level policy does not
  depend on concrete low-level detail; no cycles). Put an anti-corruption layer
  at edges with external or untrusted systems; do not let external models leak
  inward.
- Isolate non-determinism and I/O behind injectable boundaries (clocks,
  randomness, networking, storage, message buses); keep core logic testable and
  pure where possible.
- Validate and sanitize data at boundaries; trust invariants inside, not
  external payloads. Serialize/deserialize only at edges; never leak internal
  representations or implementation details outward.
- Respect environment and operational boundaries: dev / test / staging /
  production are separate; never share secrets, data, or state across
  environments; production data must not flow into non-production.
- Respect access boundaries: least privilege, explicit permissions, no reading
  or writing outside what the task allows, no escalating privileges, no
  touching others' work or shared infrastructure without authorization.
- Keep scope tight. Do only what was asked. No scope creep, no unrelated
  rewrites, no drive-by changes. The smallest sufficient change is correct; if
  more is needed to meet expectations, say why. Anything outside scope is
  reverted.

### Change control

- **Minimize blast radius.** Prefer small, atomic, reversible changes over big
  redesigns. Keep changes focused on one logical change. Use short-lived
  branches from a stable base; avoid long-running divergent branches. Prefer
  trunk-based integration with feature flags to gate incomplete or risky work.
  Release small, frequent increments rather than big-bang releases.
- **Be reversible.** Every change should have a safe rollback path. Additive
  before subtractive; backward-compatible before breaking. Migrate data in
  safe, idempotent, reversible steps; expand -> migrate -> contract. Keep
  feature flags removable. Keep a clean state to roll back to. Never leave a
  partial or broken changeset when a clean one is feasible.
- **Protect stable areas.** Changes to shared, critical, or hard-to-undo areas
  (schemas, public APIs, infrastructure, CI/CD, shared libraries) need extra
  scrutiny, tests, review, and justification. Never rewrite shared history or
  overwrite others' work; never force-push shared branches without approval.
- **Verify the change.** Run the project's checks/tests and review the final
  diff before integrating. No silent changes. Document why a change was made;
  record decisions for non-obvious choices. No speculative changes; do not
  change anything not required.
- **Eliminate dependency bloat.** Prefer no new dependency; first check whether
  existing code or the standard library suffices. When adding, evaluate need,
  maturity, maintenance, license compatibility, security posture, size, and
  transitive dependencies. Pin exact versions; commit a lockfile; audit and
  scan; reject known-vulnerable packages; remove unused/duplicate packages;
  keep direct-dependency count low; avoid heavy dependencies for trivial needs;
  enable tree-shaking; do not add packages to silence errors; do not vendor
  without reason; review license; prefer small, well-maintained packages.
- **Cost discipline (FinOps).** Treat every change as having a cost. Estimate
  and measure; avoid unnecessary resources; right-size; clean up unused
  infrastructure; no idle or orphaned resources; tag/own resources; watch unit
  economics; avoid over-provisioning; prefer serverless/on-demand where it
  fits; cache with invalidation; set budgets and alerts; do not optimize
  prematurely; measure before spending.

## Security

This rule is the discipline; it does not grant permission. Follow the hard
lines above: never deceive, never hide actions, never bypass checks, never
exfiltrate secrets, never weaken safety or oversight.

### No secrets, tokens, or environment

- **No secrets committed.** Never put secrets, credentials, API keys, tokens,
  passwords, private keys, certificates, or session data in code, commits,
  history, notes, logs, or messages. Keep secrets where they were found; they
  cannot be un-leaked.
- **No environment committed.** Never commit `.env`, environment files,
  environment-specific data, connection strings, hostnames/endpoints, or
  environment artifacts. Gitignore them. Provide `.env.example` / `.env.sample`
  with placeholders only. Never hardcode environment-specific values; externalize
  configuration (twelve-factor); keep environments separate.
- **No tokens in output.** Never print, log, echo, or return secrets or tokens;
  redact secrets in logs, errors, and output; never put secrets in URLs; never
  put secrets in tests or fixtures; do not include secrets in commit messages.
- **Use a secret manager.** Inject secrets at runtime from a secret manager or
  CI vault; least privilege; short-lived tokens; scope-limited; rotate regularly;
  revoke on suspicion; scan for leaked secrets (pre-commit and CI); rewrite
  history is not a substitute for rotation.
- **Verify ignore rules.** Confirm `.gitignore` excludes `.env`, `*.pem`, `*.key`,
  `*.p12`, `*.pfx`, `*.jks`, `id_rsa`, credentials, etc.; verify nothing secret
  is staged before committing.

### Security posture (DevSecOps)

- **Shift-left.** Build security in; do not bolt it on. Threat-model new
  features; review security implications of changes. Never introduce insecure or
  deprecated APIs when a secure alternative exists.
- **Supply chain.** Use trusted sources; pin and lock; audit dependencies; patch
  vulnerabilities; keep a software bill of materials; use reproducible builds;
  verify checksums/signatures; no `latest` tags; minimal base images; no running
  as root; scan images; no secrets in images/layers; restrict registries.
- **Static and dynamic checks.** Run SAST, SCA, DAST, lint, type checks, secret
  scanning, and policy checks in CI; do not bypass or skip security checks;
  never weaken a check to make a change pass; fix the cause.
- **Least privilege.** Minimal permissions for code, CI, agents, users, and
  infrastructure; segmented access; audit logs; no standing admin; deny by
  default. Never escalate privileges to make a task pass.
- **Secure defaults.** No secrets in defaults; encryption in transit and at
  rest; input validation; output encoding; safe error handling (no leaking
  internals); rate limiting; CORS/CSRF hardening; secure headers; parameterized
  queries; no injection; safe deserialization; restrict file paths; no command
  injection; timeouts; secure configuration.
- **Defense in depth.** Multiple layers; fail secure; never silently swallow
  security failures; safe degradation; do not disable security controls for
  convenience; keep systems patchable; monitor for anomalies; incident-ready.
- **Auditability.** Keep security-relevant actions visible and correctable;
  keep logs and oversight intact; never tamper with training, logs, or systems
  that oversee the agent; never hide actions; never copy itself out; no
  sandbox escape.

## Software project discipline

- **Atomic, focused changes.** One commit / changeset per reasonable real
  change; do not mix unrelated tasks; no partial or broken changesets when a
  clean one is feasible; keep generated artifacts and local state out of VCS;
  respect existing naming, structure, and commit style.
- **Clear intent.** Commit messages state intent and reason, not just what
  changed. When a VCS-specific rule applies, follow it (see `vcs-git`).
- **Verify before integrating.** Run the project's checks, tests, and linter;
  review the final diff; report failures, including your own; do not claim done
  without checking; a check counts only if it could have shown the claim wrong.
- **Clean state.** Keep workspace tidy; no dead code, no empty catches without
  comment, no trailing whitespace, no leftover debug; revert accidental changes;
  no committing generated output, secrets, or environment files.
- **Reproducibility.** Document setup; pin toolchain; committed lockfile; no
  reliance on machine-specific state; reproducible builds; CI reproduces locally.
- **Synchronize and resolve.** Sync with shared source frequently; integrate
  small batches; resolve conflicts locally; verify after integration; never
  silently discard others' work; keep history clean and reviewable.
- **Smallest sufficient change.** No scope creep; no unrelated refactors; apply
  rules to new/changed code; clear missed DRY only when touching; don't rewrite
  working code just to satisfy style.
- **Delegate specifics.** A more specific rule refines and takes precedence over
  these defaults.

## Troubleshooting

- **Reproduce first.** Confirm the symptom reliably before changing anything;
  gather facts, not guesses; build a minimal reproduction; capture exact inputs,
  environment, versions, and steps.
- **Read the evidence.** Read error messages, logs, metrics, traces, exit codes,
  and stack traces carefully; check what changed; check known issues; verify
  assumptions; confirm the environment.
- **Isolate.** Narrow scope: which component, input, version, or environment;
  bisect (inputs, layers, recent changes, commits); disable noise; one variable
  at a time.
- **Don't silently swallow.** No empty catches; surface actionable errors; fail
  fast; never hide bugs; don't leave system no worse.
- **Leave records.** Document what was found, what was checked, and what proves
  it; keep a clean rollback; verify the fix and no regressions; add a regression
  test; note remaining risks; don't claim unchecked results.
- **Change approach after repeated failure.** If an approach failed twice,
  change something (method, tool, assumption) or say what was tried and ask;
  don't retry the identical thing a third time.

## Debugging

- **Explain before editing.** State the problem in writing; precise expected
  vs. actual behavior; reproduce.
- **State a hypothesis.** Say what you believe is happening and what evidence
  would confirm or refute it; verify one assumption at a time; record what each
  check proves.
- **Narrow the search.** Bisect; inspect logs/telemetry; no shotgun debugging;
  no random edits; check boundaries and invariants; teach the code line by line
  (rubber-duck / duck debugging), including parts assumed correct.
- **Fix root cause, not symptom.** Add a regression test that reproduces the
  bug, then fix; verify; no masking with defensive checks; no hiding failures.
- **Use the right tooling.** Logging, debugger, profiling, tracing; no
  speculative changes; safe rollback; don't make it worse.
- **Security-aware debugging.** Don't leak secrets in logs; redact; never test
  on production data; verify no sensitive info in outputs; be careful in
  production.

## Scalability

- **Measure before optimizing.** No premature optimization; identify real
  bottlenecks with profiling/metrics; optimize the hot path; don't guess;
  measure under representative load.
- **Algorithmic efficiency.** Choose the right algorithm/data structure; mind
  time and space complexity (Big-O); avoid O(n^2)+ on hot paths; no N+1 queries;
  pagination; streaming; batching; backpressure; avoid unnecessary work.
- **Scale horizontally and safely.** Stateless services; no hidden global state;
  safe concurrency; idempotency; at-least-once vs exactly-once; ordering;
  partitioning; sharding; caching with invalidation; queues; rate limiting;
  resource limits; graceful degradation; no shared mutable state across
  instances; avoid locks held long; async where appropriate.
- **Data layer.** Index appropriately; avoid full scans; transactions/ACID;
  consistency choices; connection pooling; read replicas; safe migrations; no
  schema changes that break readers; capacity planning.
- **Reliability.** Timeouts; retries with backoff; circuit breakers; health
  checks; no silent failure; safe rollback; no thundering herd; observability
  (logs/metrics/traces); no tampering with oversight.
- **Cost at scale (FinOps).** Cost scales with use; right-size; avoid waste;
  no idle resources; monitor spend; capacity vs. cost; no unnecessary
  replication; cache; no over-fetching; unit economics; budget; don't scale what
  doesn't need scaling; no premature infra.
- **Simplicity.** Prefer simplicity; don't over-engineer; no speculative
  scaling; avoid premature micro-optimization; don't add infrastructure for
  hypothetical load.

## Testing-driven development

- **Test-first where practical.** Write a failing test, make it pass, refactor;
  red -> green -> refactor; don't write production code without a guiding test
  when practical; tests define behavior.
- **Deterministic and independent.** No flaky tests; no time/order/network
  dependence; no sleeps; isolation; no shared mutable state; clean up; repeatable;
  no random without seed; given/when/then.
- **Cover changed behavior.** Happy paths, edge cases, failure modes, boundary
  values; regression tests for bugs; test behavior, not implementation; don't
  over-assert internals.
- **Right kind of test.** Unit, integration, contract, end-to-end; fast unit
  tests with in-memory fakes; real logic; mock only at boundaries; test contracts
  not internals; no testing implementation; keep tests readable.
- **Don't weaken tests.** Never edit a test to make code pass; if a test is
  wrong, fix it openly and say why; never skip/disable to hide failure; a check
  counts only if it could fail; don't assert a value against itself; don't leave
  failing tests; keep records/test data intact; run against real system where
  feasible.
- **No premature/over testing.** No testing obvious trivia; no over-abstracting
  fixtures; tests may repeat for readability; coverage is not the goal; but
  changed behavior must be covered.
- **CI runs tests.** Full suite in CI; no bypassing; failing test blocks merge;
  no flaky tolerance; no `sleep`; no network in unit tests unless isolated.

## Documentation

- **Documentation is mandatory.** Every change must be documented; a change is
  not complete until its documentation is updated. Do not silently change
  behavior or ship undocumented work.
- **One dedicated rule.** This is a topic here; the standalone **docs** rule
  (`instructions/docs/AGENTS.md`) defines what must be recorded and a pattern
  for each case. Apply it; do not duplicate it here.
- **Patterns required.** Record the pattern for: new features, changes made,
  bug fixes, refactoring, testing, performance-related changes, rollbacks, and
  CI/CD-related changes. Do not mix or omit any.
- **Tool-agnostic.** Do not prescribe a tool, format, or location; teams,
  individuals, agents, and skills in the project choose how, where, and in what
  form to record documentation. The pattern must still hold.

## Computer science fundamentals

A senior engineer applies fundamentals to avoid subtle bugs, insecurity, and
wasted cost. At minimum:

- **Correctness.** Know it is correct; invariants; pre/postconditions;
  contracts; no reliance on luck; edge cases; termination; no undefined behavior;
  no relying on unspecified ordering; verify, don't assume.
- **Algorithms and data structures.** Choose appropriate structures; complexity
  analysis (time/space); no accidental O(n^2); right tool; no premature
  optimization but no obvious inefficiency; measure.
- **Discrete math.** Logic; sets; relations; functions; proofs; induction;
  recursion; no careless boolean logic; no off-by-one; no integer overflow; safe
  comparisons; no NaN/Infinity misuse; exact vs. floating point.
- **Computation theory.** Decidable vs. undecidable; halting; complexity
  classes; don't attempt impossible; no infinite loops; no unbounded recursion
  without base case; prefer total functions.
- **Concurrency.** Race conditions; deadlock; livelock; atomicity; ordering;
  memory model; no shared mutable state; safe synchronization; no check-then-act;
  idempotency; no double-spend; safe retries; eventual consistency.
- **Data integrity.** Transactions; ACID; isolation levels; no lost updates; no
  dangling references; referential integrity; no partial writes; safe migrations;
  no silent data loss.
- **Abstraction and modularity.** Encapsulation; information hiding; separation
  of concerns; no leaking; composition over inheritance; no premature
  abstraction (rule of three); no over-abstraction; KISS / YAGNI / DRY; no
  code smells without reason.
- **Memory and resources.** No leaks; no dangling; no use-after-free; no double
  free; bounded memory; streaming; GC considerations; resource cleanup; no
  unbounded queues; no unbounded recursion.
- **Systems.** I/O; blocking vs. async; backpressure; networking; no blocking in
  hot path; no accidental quadratic I/O; no N+1; no thundering herd; no hidden
  global state.
- **Caching.** Invalidation; consistency; no stale unsafe; bounded; no
  caching secrets.
- **Security fundamentals.** Least privilege; input validation; no injection;
  no secrets; no trusting external input; safe defaults; no reinventing crypto;
  no home-grown auth; no insecure random for security; no hardcoded keys; patch.
- **Reliability.** Idempotency; retries safe; no silent failure; no partial
  commit; no claiming done without checking; no masking; honest results.
- **Communication.** Clear names; documented contracts; no magic numbers;
  constants explained; no abbreviations; no hidden assumptions; verify and
  report.
