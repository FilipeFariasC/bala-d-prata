# Test Data Isolation

## Rules

- Every test owns its data. No shared mutable fixtures across parallel tests.
- Use synthetic data; never production data, PII, or real secrets.
- Make setup explicit: factories/builders/fixtures visible in test or helper.
- Clean up state or use disposable environments.

## Database

- **Transactions/rollback:** fast for many integration tests; watch transactional boundary differences.
- **Truncation/reset:** reliable between tests; slower; use targeted tables.
- **Ephemeral DB/schema/container:** best parity for integration/contract suites.
- Use migrations/schema setup identical to app; avoid ad-hoc schema drift.

## Auth and sessions

- Create test users per suite/test as needed; avoid shared mutable accounts.
- Reuse auth state only when read-only and isolated (e.g., Playwright storageState per worker).
- Test authorization with explicit roles/permissions.

## Files, queues, caches

- Use temp dirs per test; clean after.
- Purge queues/topics or use unique names/namespaces.
- Reset caches or use isolated cache keys/namespaces.

## Parallel safety

- Unique identifiers (UUID/random suffix) where records persist.
- No fixed ports unless isolated.
- No global env mutation without restore.
- Avoid order dependence and shared singletons.

## Cleanup checklist

- Records removed/rolled back
- Uploaded files deleted
- Mocks/servers stopped
- Time/random/env restored
- Background jobs drained or isolated