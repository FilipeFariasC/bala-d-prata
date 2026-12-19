# Language and typing

## Modern Python 3

Use the syntax supported by the confirmed runtime (`requires-python`):

- Built-in generics: `list[int]`, `dict[str, object]`, `tuple[int, ...]`.
- Unions: `int | None` (3.10+), not `Optional[int]` or `Union[int, None]`.
- `match` statements (3.10+) for closed shapes of data, not as a type check.
- Exception groups and `except*` (3.11+) for concurrent failures.
- `typing.Self` (3.11+) for fluent and factory methods.
- Variadic generics `TypeVarTuple` and `Unpack` (3.11+), and `ParamSpec`
  (3.10+) for decorators.
- `@override` (3.12+) to prove a method actually overrides a base member.
- `type Alias = ...` statements (3.12+) for aliases; keep them next to the
  types they name.
- PEP 695 generics (3.12+): `class Repo[T]: ...` and `def get[T](...)`.
- `typing.TypeIs` (3.13+) for custom narrowing predicates; `TypeGuard`
  (3.10+) narrows only one side.

Gate every item on the runtime. Do not introduce syntax that `requires-python`
does not guarantee.

## Annotations

- Annotate all parameters and return types of public functions, methods, and
  module-level constants.
- `-> None` is written explicitly.
- Prefer `collections.abc` types for parameters (`Iterable`, `Sequence`,
  `Mapping`, `Callable`) and concrete types for returns (`list`, `dict`).
- Use `object` for "any value" parameters; `Any` is a last resort that must be
  justified in a comment.
- Use `NoReturn` for functions that never return, and `Never` for values that
  cannot exist.
- `cast(T, value)` is allowed only when the checker cannot know a fact the code
  guarantees, with a comment explaining why. Prefer an assertion helper or an
  overload first.
- Never silence errors with `# type: ignore` without an error code and a
  reason: `# type: ignore[attr-defined]  # dynamic plugin API`.

## Data models

- `@dataclass(frozen=True, slots=True)` for immutable value objects.
- `@dataclass(frozen=True, kw_only=True)` when positional order would be
  error-prone.
- `TypedDict` for JSON-like structures that cross a boundary.
- `NamedTuple` only for small immutable records that need tuple behavior.
- `Enum` + `StrEnum` (3.11+) for closed sets of values.
- `Protocol` for behavior contracts the domain owns. `runtime_checkable` only
  when `isinstance` checks are genuinely needed.
- Validate external data into domain models at the boundary. Do not pass raw
  dicts deep into the domain.

## Functions and APIs

- Small functions with one job; return values instead of mutating arguments
  through output parameters.
- Keyword-only arguments (`*`) for booleans and options.
- Default arguments are immutable. Never use `[]`, `{}`, or `set()` as
  defaults; use `None` and create inside.
- Accept `Iterable`/`Sequence` when only iteration is required.
- Use `functools.cache`/`lru_cache` only for pure functions with bounded keys.
- Context managers for resources (`with`), implemented with
  `contextlib.contextmanager` or `__enter__`/`__exit__` classes.
- `functools.singledispatch` for open extension by type instead of `isinstance`
  chains.

## Patterns

- **Replace conditionals with polymorphism** where a type-driven branch grows.
- **Protocol-based strategy** instead of inheriting from a concrete base.
- **Registry** (`dict[str, Callable]`) for plugin-style dispatch.
- **Factory function** when construction involves validation or wiring.
- **Iterator/generator** for streaming instead of materializing lists.
- Keep objects cohesive; apply Law of Demeter.

## Refactoring legacy code

| Old | New | Note |
|---|---|---|
| `typing.List`, `Dict`, `Optional` | `list`, `dict`, `X \| None` | Built-in generics |
| `os.path.join` | `pathlib.Path` | Path arithmetic |
| `datetime.utcnow()` | `datetime.now(UTC)` | Aware timestamps |
| `get_event_loop()` | `asyncio.run()` / `asyncio.Runner` | Loop ownership |
| `open()` without encoding | `Path.open(encoding="utf-8")` | Explicit encoding |
| `setup.py` / `requirements.txt` | `pyproject.toml` + `uv.lock` | See tooling reference |
| `%` or `.format` in logs | Lazy `%s`-style logger args | Never pre-format log messages |
| `typing.NamedTuple` classes with methods | `@dataclass` | Unless tuple semantics are required |
| `assert x is not None` for input | Explicit `if ... raise` | `assert` is stripped with `-O` |

Refactors are behavior-preserving: add tests first, keep the change reviewable,
and do not mix migration and feature work.

## Anti-patterns

- Untyped public functions or implicit `Any` leakage.
- `# type: ignore` without a code and reason.
- Mutable default arguments.
- `isinstance` chains that a protocol or dispatch table would remove.
- Deep inheritance where composition works.
- `from module import *`.
- Catch-all exception handling to "make it work".
- Wildcard imports and circular imports hidden by function-local imports.
