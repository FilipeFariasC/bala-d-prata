# Local-first

The application and its test suites run locally and offline, without external
dependencies. Every layer — application code, infrastructure, network topology,
authentication, external APIs, and asynchronous workers — is testable without
networking.

## Requirement

- The full test suite passes with networking disabled; no dependency on external
  services, SaaS, remote databases, third-party APIs, cloud resources, or remote
  configuration.
- Tests are hermetic: deterministic, isolated, repeatable, with no shared
  external state. Fixtures/fakes are explicit; test cleanup leaves no residue.

## Local boundaries

- **Infrastructure:** emulated locally; no provisioned cloud resources required.
  For AWS-backed projects, prefer MiniStack for local/offline integration and IaC
  wiring tests; it does not validate real IAM/SCP/KMS/network/WAF behavior.
- **Network topology:** reproduced locally; no reliance on real DNS, public
  endpoints, or remote network paths.
- **Authentication:** handled locally; no external IdP or OAuth provider during
  tests.
- **External APIs:** simulated through contracts, fakes, or recorded fixtures;
  no live third-party calls.
- **Async workers:** run locally in-process or on a local queue; no remote
  worker service.

## Bootstrap

- Documented, reproducible local setup, ideally one command.
- Prerequisites and environment variables documented; `.env.example` uses
  placeholders only; no secrets committed.

## Parity and exceptions

- Local behavior approximates production; exceptions are explicit, isolated, and
  documented, and never block the default test run.

## Acceptance

A fresh environment with networking disabled: local setup plus the full test
suite both pass; failures are actionable.

References `quality-assurance` for per-change testing obligations and
`engineering-practices` for TDD practices; this rule covers only the local /
offline testability requirement.
