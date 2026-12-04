# Pytest

## When to use

- Python unit, integration, API, and async tests.

## Patterns

- Plain `assert` with clear failure messages; `pytest.raises` for errors.
- Use fixtures for setup/teardown; scope appropriately (`function`, `module`, `session`).
- Parametrize with `@pytest.mark.parametrize` for case matrices.
- Mark slow/integration/e2e tests: `@pytest.mark.integration`.
- Use `tmp_path`, `monkeypatch`, and `capsys` appropriately.

## Isolation

- Fresh fixtures per test; avoid mutable module globals.
- For DB, use transaction rollback or ephemeral test DB/container.
- Freeze time/randomness (`freezegun`, seeded random) when relevant.
- Mock external HTTP with `responses`, `respx`, or `httpx` mocks; no live calls.

## Async

- `pytest-asyncio` or project async plugin; await conditions, no sleeps.
- Control event loop/timeouts.

## Local commands

```sh
pytest
pytest tests/test_orders.py -q
pytest -k "checkout and not slow"
python -m pytest
```