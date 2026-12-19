# Tooling and packaging

## Runtime and environment

- Python: 3.15 or 3.14 recommended, 3.13-3.11 legacy (python.org status,
  2026-12-18). Record the exact version in `.python-version` and
  `requires-python`.
- uv manages the interpreter, environment, lockfile, and builds. Use
  `uv sync --locked`, `uv run`, `uv lock`, and `uv build`.
- Never install into the system interpreter. No `pip install` without an
  activated project environment.

## pyproject.toml

```toml
[project]
name = "example"
version = "0.1.0"
description = "Short description."
readme = "README.md"
requires-python = ">=3.14"
license = "MPL-2.0"
license-files = ["LICENSE"]
dependencies = []

[dependency-groups]
dev = ["pytest", "mypy", "ruff", "hypothesis"]

[build-system]
requires = ["uv_build>=0.14,<0.15"]
build-backend = "uv_build"
```

- PEP 621 metadata; no `setup.py` or `setup.cfg` for new projects.
- PEP 639 license expression plus license files.
- Runtime dependencies in `[project].dependencies`; dev tools in
  `[dependency-groups].dev`.
- Bounds for libraries, exact pins only in the lockfile.
- `uv.lock` is committed.

## Lint and format toolchain

One formatter per repository. Mixed formatters are a review blocker.

| Option | Covers | Choose when | Tradeoff |
|---|---|---|---|
| **ruff** (default) | `ruff format` + `ruff check` | New projects; no established toolchain | Very fast, single config; not every niche plugin or pylint semantic rule exists |
| black + isort + flake8 | Format, import order, lint | The repo already uses them | Three tools to pin; formatting differs slightly from ruff (migrate in one reformat commit) |
| pylint | Semantic lint | Deep checks are required | Slow, noisy by default; overlaps ruff and mypy |

Rules:

- Existing toolchain wins until an explicit, reviewed migration.
- Ruff configuration is explicit; no "select everything".

```toml
[tool.ruff]
line-length = 100
target-version = "py314"

[tool.ruff.lint]
select = ["E", "F", "W", "I", "N", "UP", "B", "S", "A", "C4", "DTZ", "PT", "SIM", "TID", "RUF"]
# Security (S) findings are triaged, not blanket-ignored.
```

- Per-file ignores need a reason. `# noqa: CODE  # reason` is code-specific.
- Ruff is not a type checker. It never replaces mypy/pyright.

## Type checking

- **mypy is the gate** (strict):

```toml
[tool.mypy]
strict = true
warn_unreachable = true
```

- **pyright is a second opinion** (advisory unless the team decides):
  `pyrightconfig.json` with `"typeCheckingMode": "strict"`.
- **ty** is evaluate-only; do not make it a gate.
- Disagreement between checkers: resolve the annotation, do not silence both.

## Test configuration

```toml
[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "-ra --strict-markers"
markers = ["integration: slow local integration tests"]
```

## CI (lightweight)

Run in this order, cached:

1. `uv sync --locked`
2. `ruff format --check .`
3. `ruff check .`
4. `mypy`
5. `pytest`
6. `bandit -r src`
7. `pip-audit`

No network in the unit suite. Integration jobs use services declared by the pipeline.

## Versions seen on the registry (2026-12-18)

Re-verify before pinning; these move.

| Tool | Version |
|---|---|
| uv | 0.14.0 |
| ruff | 0.17.8 |
| mypy | 2.5.0 |
| pyright | 1.1.414 |
| ty | 1.5.0 |
| pytest | 9.2.0 |
| hypothesis | 6.177.1 |
| bandit | 1.9.4 |
| pip-audit | 2.10.1 |

## Packaging

- Build with `uv build`; publish via an explicit release process.
- Wheel is the default artifact; include typed marker
  (`py.typed`) for typed libraries.
- Keep entry points in `[project.scripts]`.
- Do not commit build artifacts (`dist/`, `*.egg-info/`, `__pycache__/`).

## Anti-patterns

- Unpinned dependencies or an uncommitted lockfile.
- Mixing pip, poetry, pipenv, and uv in one project.
- Two formatters writing the same files.
- Type ignores without codes or reasons.
- Dev tools in runtime dependencies.
- Running CI with unlocked installs.
