# Development Mode

Guidance for `dba` when explicitly in **Develop mode**. Review mode remains read-only per `read-only-safety.md`.

## Authorization

- Enter Develop mode only when the request explicitly asks to implement/fix/add/harden database changes, or includes `Mode: develop`.
- If ambiguous, default to Review mode and ask before writing.
- State selected mode before any edit or mutating command.

## Allowed in Develop mode (local/test only)

- Edit schema, migration, query, ORM, trigger/function, RLS/grant, test, and documentation files.
- Run project-defined local/test commands: format, lint, type-check, tests, build.
- Run local/test-only migration commands against a disposable/local database: up, down/rollback, status, generate where safe.
- Run local/test-only query/plan checks, constraint checks, and RLS/tenant tests.
- Use Testcontainers, local Docker/Podman, or project-documented local DB tooling.

## Forbidden

- Production, staging, shared, or customer databases.
- Remote-mutating deploy/apply/push commands.
- Destructive operations without explicit confirmation: drop table/column, truncate, destructive backfill, irreversible data rewrite.
- Production data, secrets, or PII in fixtures/logs.
- Weakening tests/checks to pass.

## Implementation rules

- **Expand/contract:** additive first; backfill; dual-read/write if needed; contract later.
- **Lock safety:** avoid long locks; use online/concurrent DDL where engine supports it; split risky operations.
- **Backfills:** batched, throttled, idempotent, resumable, observable.
- **Compatibility:** old and new app code must work during rollout window.
- **Integrity:** add/verify PK/FK/unique/check/NOT NULL constraints as appropriate.
- **RLS/grants:** least privilege; explicit tenant isolation; test positive and negative cases.
- **Functions/triggers:** deterministic where possible, clear errors, tested, versioned in migrations.

## Verification

- Migration up on clean local DB.
- Migration up on DB with representative prior state.
- Rollback/down where supported; otherwise document forward-fix/stop point.
- Constraint/integrity tests.
- Query/plan smoke checks for changed hot paths.
- RLS/grant/tenant isolation tests when applicable.
- Record commands and results; report not-run checks.

## Deliverables

- Files changed and why.
- Risk, lock impact, and rollback/stop criteria.
- Verification evidence.
- Checks not run and reason.
- Recommended next step: fresh `dba` review (Mode: review) before merge.
