# Local-first

The application and its test suites run locally and offline, without external
dependencies. Every layer is testable without networking.

## Requirement

- The full test suite passes with networking disabled; no external services,
  SaaS, remote databases, third-party APIs, cloud resources, or remote config.
- Tests are hermetic: deterministic, isolated, repeatable, no shared external
  state. Fixtures/fakes are explicit; cleanup leaves no residue.

## Local boundaries

- **Infrastructure:** emulated locally; no provisioned cloud resources required.
  For AWS-backed projects, prefer MiniStack for local/offline integration and
  IaC wiring tests; it does not validate real IAM/SCP/KMS/network/WAF behavior.
- **Network topology:** reproduced locally; no real DNS, public endpoints, or
  remote network paths.
- **Authentication:** handled locally; no external IdP/OAuth during tests.
- **External APIs:** simulated via contracts, fakes, or recorded fixtures; no
  live third-party calls.
- **Async workers:** run locally in-process or on a local queue; no remote
  worker service.

## Bootstrap

- Documented, reproducible local setup, ideally one command.
- Prerequisites and env vars documented; `.env.example` placeholders only; no
  secrets committed.

## Parity and exceptions

- Local behavior approximates production; exceptions are explicit, isolated,
  documented, and never block the default test run.

## Acceptance

With networking disabled in a fresh environment, local setup and the full test
suite pass; failures are actionable.

References `quality-assurance` for per-change testing obligations and
`engineering-practices` for TDD practices; this rule covers only local/offline
testability.
