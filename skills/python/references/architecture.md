# Architecture

## Project layout

Use the `src/` layout so tests import the installed package, not the working
tree:

```text
project/
  pyproject.toml
  uv.lock
  .python-version
  README.md
  src/<package>/
    __init__.py
    domain/          # entities, value objects, policies, protocols
    application/     # use cases orchestrating one task
    adapters/        # HTTP, database, queue, external clients
    config/          # settings loading and validation
    main.py          # composition root / entry point
  tests/
    unit/
    integration/
  docs/
```

Monorepos: one package per bounded context with its own `pyproject.toml`, and a
workspace tool (uv workspaces) at the root. Do not share a mutable global
package across contexts.

## Dependency rule

Source dependencies point inward:

```text
adapters -> application -> domain
config, main: outermost (may import everything)
```

- `domain` imports only the standard library and its own modules. No
  `fastapi`, `django`, `sqlalchemy`, `requests`, `httpx`, or database drivers.
- `application` defines ports (Protocols) for anything it needs from the
  outside and receives implementations at runtime.
- `adapters` convert external input to domain types and domain results back to
  external formats. They own serialization and framework details.
- Boundary data uses plain domain-owned structures, never raw ORM entities or
  request objects.

Enforce the rule mechanically with ruff's `flake8-tidy-imports` banned-import
rules per directory (`per-file-ignores`), or with an import-linter contract.

## Ports and adapters

```python
# domain/ports.py
from typing import Protocol


class Clock(Protocol):
    def now(self) -> datetime: ...


class PaymentGateway(Protocol):
    def charge(self, amount: Money) -> Receipt: ...
```

```python
# adapters/system_clock.py
class SystemClock:
    def now(self) -> datetime:
        return datetime.now(UTC)
```

Tests provide in-memory fakes implementing the same Protocol. Adapters are
replaceable without touching domain logic.

## Use cases

- One class or function per application task.
- Constructor injection of ports; no service locator and no global container.
- Return explicit result objects for expected failures; raise for bugs and
  unrecoverable states.
- Transaction boundaries live in the application layer or in an adapter that
  implements a port, not in domain entities.

## Composition root

`main.py` is the only place that constructs concrete adapters:

```python
def build_application(settings: Settings) -> Application:
    repo = PostgresOrderRepository(settings.database_url)
    clock = SystemClock()
    return Application(orders=OrderService(repo=repo, clock=clock))
```

Keep it small and testable by calling it with test doubles.

## Configuration

- Load once at startup into a frozen settings object (pydantic-settings,
  `dataclasses` + explicit parsing, or `os.environ` mapping).
- Validate and fail fast with a clear, secret-free error.
- Never read `os.environ` deep inside business logic.
- Never put secrets in default values, logs, or exception messages.

## Modules and packages

- Feature-oriented packages over layer-only directories in large codebases.
- `__init__.py` re-exports the public API intentionally and stays light; avoid
  import side effects.
- No circular imports: move shared contracts to a lower module.
- Keep modules small and cohesive; split by reason to change.

## CLI entry points

- `[project.scripts]` in `pyproject.toml` points to `package.main:main`.
- `argparse`/`click`/`typer` parsing at the edge; the command dispatches to use
  cases.
- Exit codes: `0` success, non-zero for failures with actionable stderr
  messages.

## Review checklist

- [ ] Domain imports no frameworks or I/O.
- [ ] Ports are defined by the inner layer.
- [ ] Composition happens in one root.
- [ ] Configuration is validated once.
- [ ] No global mutable state.
- [ ] Package layout matches the project's declared standard.
