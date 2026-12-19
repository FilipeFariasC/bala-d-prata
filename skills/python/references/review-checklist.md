# Review checklist

Use for review and refactor gates. Apply only the relevant items and report
evidence (`file:line`, commands, results).

## Typing

- [ ] Public APIs are fully annotated.
- [ ] No implicit `Any`; `cast` and `# type: ignore` have a code and reason.
- [ ] Domain data crossing boundaries is typed, not raw dicts.
- [ ] mypy strict passes (report if not run).

## Architecture

- [ ] Domain code imports no frameworks or I/O.
- [ ] Ports are defined by the inner layer; adapters implement them.
- [ ] Composition happens in one root.
- [ ] Configuration is loaded once and validated.
- [ ] No global mutable state.

## Concurrency

- [ ] Tasks are structured (`TaskGroup`) and referenced.
- [ ] `CancelledError` is never swallowed.
- [ ] No blocking calls in coroutines.
- [ ] Timeouts on external calls; bounded queues and fan-out.
- [ ] Locks never held across I/O or `await`.

## Errors and observability

- [ ] No bare `except`; specific errors with `raise ... from`.
- [ ] Errors logged once, at the boundary, with context.
- [ ] No secrets or personal data in logs.
- [ ] Health checks expose no configuration.

## Security

- [ ] Boundary input is validated.
- [ ] No `shell=True`, `eval`, `pickle`, unsafe YAML/XML, or `verify=False`.
- [ ] Paths are confined; SQL is parameterized.
- [ ] Secrets come from the environment or a secret manager.
- [ ] `bandit` and `pip-audit` run in CI.

## Testing

- [ ] Tests are deterministic and offline.
- [ ] Behavior is tested, not implementation.
- [ ] Boundaries use fakes; mocks use `autospec`.
- [ ] Regression test exists for every fixed bug.
- [ ] No weakened or deleted tests.

## Tooling

- [ ] `pyproject.toml` metadata is complete; `uv.lock` committed.
- [ ] Exactly one formatter; ruff rule selection is explicit (if ruff).
- [ ] mypy is the gate; pyright is advisory; ty is not a gate.
- [ ] CI runs locked installs and all gates.
- [ ] Runtime version pinned and matches `requires-python`.

## Performance

- [ ] No N+1 queries or accidental quadratic loops.
- [ ] Clients and compiled patterns are reused.
- [ ] Caches are bounded.
- [ ] Any optimization has a measurement.

## Refactor-specific

- [ ] Behavior preserved; tests added before the change.
- [ ] No mixed migration and feature work.
- [ ] Public API changes documented and versioned.
- [ ] Dead code removed.

## Anti-patterns

| Anti-pattern | Consequence | Correct approach |
|---|---|---|
| Bare `except` | Hides cancellation and bugs | Catch specific errors |
| `shell=True` with user data | Command injection | Argument list, no shell |
| `eval`/`pickle` on untrusted input | Code execution | Safe parsers |
| Mutable default argument | Shared state across calls | `None` sentinel |
| Untyped public API | `Any` leakage | Annotate everything public |
| Fire-and-forget task | Lost errors, GC of running task | `TaskGroup` / keep references |
| Blocking call in async code | Event-loop stall | `to_thread` or async driver |
| Unbounded cache/queue | Memory exhaustion | Bounded sizes |
| Two formatters | Churn and conflicts | One formatter per repo |
| Weakening tests to pass | False green | Fix the cause |
