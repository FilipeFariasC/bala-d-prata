# Engineering practices

Software development good practices for security, reliability, quality, and
engineering rigor. Apply to new and changed work unless the repository defines
stricter standards. This rule preserves and extends engineering practices; it
does not authorize rewriting unrelated code.

## Security (DevSecOps)

- **No secrets, tokens, or environment.** Never commit secrets, credentials, API
  keys, tokens, passwords, private keys, certificates, session data, `.env`
  files, connection strings, or environment-specific endpoints. Provide
  `.env.example` with placeholders only. Never print/log/return/redact-poorly
  secrets; never put secrets in URLs, tests, fixtures, or commit messages. Use a
  secret manager/CI vault; least privilege; short-lived scoped tokens; rotate;
  revoke on suspicion; scan pre-commit/CI. Rewriting history does not replace
  rotation.
- **Shift-left.** Threat-model new features; review security implications. Never
  introduce insecure or deprecated APIs when a secure alternative exists.
- **Supply chain.** Trusted sources; pin and lock; audit/patch; SBOM; verify
  checksums/signatures; no `latest`; minimal images; no root; scan images; no
  secrets in layers; restrict registries.
- **Checks.** Run SAST, SCA, DAST, lint, type checks, secret scanning, and
  policy checks in CI. Do not bypass/skip/weaken checks; fix the cause.
- **Least privilege.** Minimal permissions for code, CI, agents, users, and
  infra; deny by default; no standing admin; audit logs; never escalate to make
  a task pass.
- **Secure defaults.** Encrypt in transit/at rest; validate input; encode output;
  safe errors (no internals); rate limit; CORS/CSRF hardening; secure headers;
  parameterized queries; no injection; safe deserialization; restrict paths; no
  command injection; timeouts.
- **Defense in depth.** Fail secure; never silently swallow security failures;
  safe degradation; do not disable controls for convenience; patchable; monitor;
  incident-ready; keep logs/oversight intact; never hide actions.

## Privacy by design

- **Embed privacy early.** Identify data subjects, personal and special-category
  data (health, biometric, genetic, children's, financial, precise location,
  racial/ethnic, political, religious), purposes, data flows, sharing, and
  retention before implementation. Apply data protection by design and by default.
- **Purpose limitation and lawful basis.** Collect and process data only for
  explicit, legitimate purposes. Define the lawful basis (or consent where
  required) before collection; do not reuse data incompatibly without a new basis.
- **Data minimization and defaults.** Collect the minimum necessary; avoid
  "just in case" fields, verbose telemetry, and broad permissions. Default to the
  most privacy-protective setting; make invasive options opt-in.
- **Consent and transparency.** When consent is used, it must be freely given,
  specific, informed, unambiguous, and easy to withdraw; no dark patterns.
  Provide clear notices about what is collected, why, who receives it, retention,
  and rights.
- **Retention and deletion.** Define retention periods, deletion/anonymization
  paths, backup handling, and processor deletion obligations. Do not keep personal
  data longer than needed.
- **Data-subject rights.** Design for access, rectification, erasure,
  restriction, portability, objection, and withdrawal of consent where applicable.
  Verify identity and authorization before fulfilling requests.
- **Processors and transfers.** Assess third parties/subprocessors, contracts/DPAs,
  security controls, breach notification, and audit/deletion rights. For
  international transfers, use an appropriate mechanism and document transfer
  impact; respect data localization constraints.
- **Analytics and tracking.** Gate non-essential tracking/analytics behind valid
  consent where required. Minimize identifiers, avoid fingerprinting as a consent
  bypass, honor user choices, and document tags/pixels/SDKs.
- **Sensitive handling and environments.** Apply stricter controls for
  special-category and children's data. Never use production personal data in
  dev/test; use synthetic or properly anonymized data. Never log/emit PII or
  secrets in logs, traces, metrics, analytics, or errors.
- **Verify privacy controls.** Test consent gating, retention/deletion jobs, data
  subject request flows, tenant isolation, log redaction, and third-party data
  sharing as applicable. For high-risk processing, require privacy review/DPIA
  and record residual risk and owner.

## Troubleshooting

- **Reproduce first.** Confirm symptom; gather facts; minimal reproduction;
  capture inputs, environment, versions, steps.
- **Read evidence.** Errors, logs, metrics, traces, exit codes, stack traces;
  check what changed; verify assumptions and environment.
- **Isolate.** Narrow component/input/version/environment; bisect; one variable
  at a time.
- **No silent swallow.** No empty catches; actionable errors; fail fast; do not
  hide bugs.
- **Leave records.** Document findings/checks/proof; rollback path; verify fix and
  no regressions; add regression test; note risks; do not claim unchecked results.
- **Change approach.** After two failed attempts, change method/tool/assumption or
  report and ask; do not retry identically a third time.

## Debugging

- **Hypothesis-driven.** Follow troubleshooting evidence first; state hypothesis
  and confirming/refuting evidence; verify one assumption at a time.
- **Narrow search.** Bisect; inspect logs/telemetry; no shotgun debugging/random
  edits; check boundaries/invariants.
- **Fix root cause.** Add failing regression test, then fix; verify; no masking;
  safe rollback.
- **Right tooling.** Debugger/profiling/tracing; no speculative changes.
- **Security-aware.** No secrets in logs; redact; never debug with production
  data; verify no sensitive output.

## Scalability

- **Measure before optimizing.** No premature optimization; profile real
  bottlenecks; optimize hot path; representative load.
- **Algorithmic efficiency.** Right algorithm/data structure; mind Big-O; avoid
  O(n^2)+ on hot paths; no N+1; pagination; streaming; batching; backpressure.
- **Scale safely.** Stateless where possible; no hidden global state; safe
  concurrency; idempotency; ordering/partitioning/sharding awareness; caching with
  invalidation; queues; rate limits; resource limits; graceful degradation.
- **Data layer.** Appropriate indexes; avoid full scans; transactions/ACID;
  isolation choices; pooling; replicas; safe migrations; no schema changes that
  break readers.
- **Reliability.** Timeouts; retries with backoff; circuit breakers; health checks;
  no silent failure; safe rollback; observability (logs/metrics/traces).
- **Cost at scale.** Follow `project-discipline` FinOps; avoid waste, idle
  resources, and over-fetching/over-provisioning.

## Testing-driven development

- **Test-first where practical.** Red-green-refactor; tests define behavior.
- **Deterministic and independent.** No flaky/time/order/network dependence; no
  sleeps; isolation; clean up; repeatable; seeded randomness; given/when/then.
- **Cover changed behavior.** Happy paths, edges, failures, boundaries, and
  regressions; test behavior, not implementation.
- **Right test level.** Unit/integration/contract/e2e as appropriate; fast unit
  tests with in-memory fakes; keep tests readable.
- **Never weaken tests.** Do not edit tests to make code pass; fix wrong tests
  openly with reason; never skip/disable to hide failure.
- **CI.** Full suite in CI; no bypass; failing test blocks merge.

## Computer science fundamentals

- **Correctness.** Invariants; pre/postconditions; contracts; edge cases;
  termination; no undefined/unspecified behavior reliance; verify, don't assume.
- **Algorithms/data structures.** Appropriate choice; time/space complexity; no
  accidental quadratic hot paths; measure.
- **Discrete math/logic.** Careful boolean logic; no off-by-one; safe integer
  overflow/comparison; NaN/Infinity awareness; exact vs floating point.
- **Computation.** No infinite loops/unbounded recursion without base case; prefer
  total functions.
- **Concurrency.** No races/deadlocks/livelocks; atomicity/ordering/memory model;
  no shared mutable state; no check-then-act; idempotency; safe retries.
- **Data integrity.** Transactions/ACID/isolation; no lost updates/dangling refs;
  referential integrity; no partial writes; safe migrations; no silent data loss.
- **Resources.** No leaks/dangling/use-after-free/double free; bounded memory;
  streaming; cleanup; bounded queues/recursion.
- **Systems.** I/O blocking/async awareness; backpressure; no blocking hot path;
  no accidental quadratic I/O/N+1/thundering herd.
- **Caching.** Invalidation; consistency; no stale unsafe; bounded; no caching
  secrets.
