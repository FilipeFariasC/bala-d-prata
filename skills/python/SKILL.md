---
name: python
description: "Write, review, and refactor senior-level Python 3 code using production-grade typing, architecture, concurrency, security, and testing standards."
---

# Python 3

Senior guidance for writing, reviewing, and refactoring Python 3 code. This
skill complements repository rules; it does not replace them. Apply
`core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

## Scope

### In scope

- Python 3 language semantics, modern syntax, and typing.
- Application, library, CLI, and worker structure.
- Concurrency: asyncio, threads, processes, and free-threaded builds.
- Secure coding, error handling, logging, and observability.
- Testing with pytest, Hypothesis, and boundary fakes.
- Tooling: uv, ruff, mypy, pyright, bandit, pip-audit.

### Out of scope

- Web framework HTTP policy (FastAPI, Django, Flask): use `web-backend`, `rest`,
  and `http`.
- Database schema, migrations, and query plans: use `dba`.
- Containers, CI pipelines, and cloud infrastructure: use `containers`,
  `ci-cd-security`, and the cloud skills.
- Repository bootstrapping and scaffold manifests: use `project-scaffolding`
  and the `start-project` workflow.
- JavaScript/TypeScript front ends: use `javascript` and the frontend skills.

## Operating contract

1. **Detect the toolchain first.** Read `pyproject.toml`, `uv.lock`,
   `.python-version`, lint/type/test config, CI, and `mise.toml`. Run
   `scripts/detect-python-stack.sh` for a read-only inventory.
2. **Confirm the runtime.** Use the interpreter, package manager, and Python
   version the project already declares. Never invent versions or switch tooling
   silently.
3. **Respect the repository.** Stricter local rules win. When project convention
   conflicts with this skill, state the tradeoff instead of deviating silently.
4. **Type every public API.** Internal code is annotated where it prevents
   ambiguity; public functions, methods, and data models are fully typed.
5. **Keep domain code pure.** No framework, database, or network imports in
   domain modules.
6. **Fail fast and loudly.** No silent exception swallowing and no bare
   `except`.
7. **Never trust input.** Validate at boundaries and use safe parsers.
8. **Test behavior offline.** The default suite uses no network; inject clocks,
   randomness, and external systems.
9. **Measure before optimizing.**
10. **Report what was not run.** Installs, type checks, and tests you did not
    execute are stated explicitly.

## Version model

Status verified on python.org's devguide, 2026-12-18:

| Python | Status | Guidance |
|---|---|---|
| 3.15 | bugfix (stable) | Recommended default for new projects. |
| 3.14 | bugfix (stable) | Accepted alternative. |
| 3.13 | security only | Legacy: keep working, plan the upgrade. |
| 3.12 | security only | Legacy: keep working, plan the upgrade. |
| 3.11 | security only | Legacy: keep working, plan the upgrade. |
| 3.10 and older | end-of-life | Do not start new code; migrate deliberately. |

- `requires-python` must express the real supported range. Never claim support
  you do not test.
- Gate version-specific syntax and standard-library features on the confirmed
  runtime instead of assuming them.
- Free-threaded CPython (3.13+) and deferred annotation evaluation vary by
  version: verify on the chosen runtime before relying on them.

## Tooling baseline

| Concern | Default | Alternatives |
|---|---|---|
| Environment, lockfile, build | uv (`uv.lock`, `uv sync --locked`) | Keep the project's existing tooling |
| Format and lint | ruff (`ruff format`, `ruff check`) | black + isort + flake8; pylint |
| Type checking (gate) | mypy, strict | pyright as a second opinion; ty evaluate-only |
| Tests | pytest | unittest where the project requires it |
| Property tests | Hypothesis | Targeted examples when properties are unclear |
| Security scan | bandit, pip-audit | The project's existing scanners |

Versions and configuration details: `references/tooling-and-packaging.md`.

## Modes

| Mode | Use when | Output |
|---|---|---|
| **Write** | Adding a module, feature, or script | Typed, tested code following the references |
| **Review** | Auditing a diff or file | Findings by severity with `file:line` evidence |
| **Refactor** | Reshaping working code | Behavior-preserving change proved by tests |

## Routing

| Concern | Load |
|---|---|
| Annotations, protocols, dataclasses, modern syntax | `references/language-and-typing.md` |
| Layers, dependency direction, project layout | `references/architecture.md` |
| asyncio, tasks, threads, processes, backpressure | `references/concurrency.md` |
| Exceptions, logging, observability | `references/errors-and-observability.md` |
| Validation, injection, secrets, subprocess | `references/security.md` |
| pytest, fixtures, Hypothesis, async tests | `references/testing.md` |
| uv, ruff, mypy, pyright, packaging, CI | `references/tooling-and-packaging.md` |
| Profiling, complexity, memory | `references/performance.md` |
| Review and refactor gates | `references/review-checklist.md` |

## Core rules

- **Typing:** `list[int]`, `X | None`, `Protocol` for contracts, `TypedDict` for
  structured mappings, `object` instead of `Any`; `cast` only with a stated
  justification.
- **Architecture:** `src/` layout, feature packages, ports and adapters, one
  composition root.
- **Concurrency:** structured concurrency with `asyncio.TaskGroup`; never
  swallow `CancelledError`; no blocking calls in coroutines.
- **Errors:** a domain exception hierarchy, `raise ... from`, no bare `except`,
  logging only at boundaries.
- **Security:** validate input, no `shell=True`, no `eval` or `pickle` on
  untrusted data, `secrets` for tokens, parameterized SQL.
- **Testing:** deterministic, isolated, offline; fakes at boundaries.
- **Stdlib first:** prefer built-ins and the standard library; reuse existing
  dependencies; justify each new third-party library in one line.
- **Tooling:** one formatter per repository; existing toolchains win; mypy is
  the type gate.
- **Performance:** profile first, stream large data, reuse clients.

## Other skills

| When the task is about | Use |
|---|---|
| HTTP API resources, status codes, problem details | `rest`, `http` |
| Server-side application policy, auth, sessions, SSR | `web-backend` |
| Database schemas, migrations, query plans | `dba` |
| Test strategy, acceptance criteria, browser tests | `testing` |
| Threat modeling, supply chain, secrets management | `devsecops` |
| Toolchains and local tasks | `mise` |
| Project bootstrap and manifests | `project-scaffolding` |

## References

| File | Purpose |
|---|---|
| `references/language-and-typing.md` | Modern syntax, annotations, protocols, generics, dataclasses, legacy migrations |
| `references/architecture.md` | Project layout, dependency direction, ports and adapters, composition root |
| `references/concurrency.md` | asyncio, TaskGroup, cancellation, threads, processes, backpressure |
| `references/errors-and-observability.md` | Exception design, logging, structured context, metrics |
| `references/security.md` | Input validation, injection, secrets, subprocess, deserialization, TLS |
| `references/testing.md` | pytest, fixtures, Hypothesis, async tests, fakes, determinism |
| `references/tooling-and-packaging.md` | uv, pyproject, ruff (default) and alternatives, mypy/pyright, CI |
| `references/performance.md` | Profiling, complexity, memory, I/O |
| `references/review-checklist.md` | Review and refactor checklists plus anti-patterns |
