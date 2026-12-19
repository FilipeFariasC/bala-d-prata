# Testing

## Levels

| Level | Purpose | Scope |
|---|---|---|
| Unit | Pure logic, fast, no I/O | One function/class with fakes |
| Integration | Adapters against real local dependencies | DB via container/temp file, filesystem, in-process HTTP |
| Contract | API/schema compatibility | Consumer-driven or schema validation |
| End-to-end | User-visible flow | Only when the risk justifies it |

Default suite is offline and deterministic. External services are faked or
run locally (see `local-first`).

## pytest layout

```text
tests/
  unit/
    test_order_service.py
  integration/
    test_order_repository.py
  conftest.py
```

- Test behavior through public APIs, not private methods.
- One behavior per test; arrange/act/assert or given/when/then.
- `pytest.raises(ErrorType, match="...")` for failures.
- `pytest.mark.parametrize` for tables of cases, including boundaries.
- `pytest.mark.integration` (or a directory) to separate slow tests.
- Keep test names descriptive: `test_rejects_expired_token`.

## Fixtures

- Prefer explicit fixtures over hidden autouse magic.
- `autouse=True` only for isolation (env reset, temp dirs) that every test
  needs.
- Scope: function by default; `session` only for immutable, expensive setup.
- Fixtures must clean up; use `yield` with teardown.
- Compose small fixtures instead of one large one.

## Fakes over mocks

- Define fakes that implement the domain `Protocol` (in-memory repo, fake
  clock, recording notifier).
- When mocking is unavoidable, `unittest.mock` with `autospec=True` and assert
  on calls that express behavior.
- Never mock internals of the code under test or assert call order without a
  behavioral reason.

## Determinism

- Inject clocks (`Clock` protocol), random seeds, and IDs.
- Use `tmp_path` for files and `monkeypatch` for environment variables.
- No `time.sleep`; use events and timeouts.
- No network, no shared database, no test ordering dependencies.
- Reset global state between tests.

## Hypothesis

Use property-based tests for parsers, serializers, invariants, and numeric
code:

```python
from hypothesis import given, strategies as st


@given(st.lists(st.integers()))
def test_sort_is_order_preserving(values: list[int]) -> None:
    result = sorted(values)
    assert result == sorted(result)
```

- Assert invariants (round-trip, idempotence, order), not exact examples.
- Bound generators for performance; keep the deadline reasonable.

## Async tests

- Choose one runner, consistent with the project: `pytest-asyncio`
  (`asyncio_mode = "auto"` or explicit markers) or `anyio` (`pytest.mark.anyio`).
- Test cancellation and timeouts explicitly.
- Never leave tasks running after a test.

## Coverage

Coverage is a signal, not a target. Enforce a floor in CI if the project
already does; do not chase 100% with assertion-free tests. Branch coverage is
preferred over line coverage.

## What to test

- Happy path, boundaries, empty/None, invalid types, and error paths.
- Security-relevant behavior: rejected input, authorization checks, redaction.
- Concurrency: cancellation, timeouts, shared-state safety.
- Regression tests for every bug fix.

## Anti-patterns

- Tests coupled to implementation details.
- Sleep-based timing assertions.
- Network or production data in the default suite.
- Shared mutable fixtures across tests.
- Tests that pass regardless of the code (no meaningful assertion).
- Weakening or deleting tests to make a change pass.
