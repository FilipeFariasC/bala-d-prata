# Local-Only Execution

## Detect first

- Read README, Makefile, package scripts, `pyproject.toml`, `Gemfile`, Maven/Gradle, CI config.
- Use `scripts/detect-test-stack.sh` for a quick inventory.
- Prefer project-documented commands over guessing.

## Common command patterns

| Stack | Typical commands |
|---|---|
| Node/Playwright | `npm test`, `npx playwright test`, `pnpm vitest`, `npm run test:e2e` |
| Python/Pytest | `pytest`, `python -m pytest -q`, `tox` |
| Ruby/RSpec | `bundle exec rspec`, `bin/rails test` |
| Java | `./mvnw test`, `./gradlew test`, `./gradlew check` |
| Contracts/API | project-specific; Microcks/Pact/WireMock containers or CLI |

## Offline/local rules

- No live third-party APIs in default tests; mock/stub/record fixtures.
- Use local DB/queue/container; Testcontainers or docker compose as project defines.
- Use MiniStack for local AWS emulation where applicable; document limits.
- No production data, secrets, or remote environment mutation.

## Missing tools/services

- Report as not run. Include exact command, reason, and suggested install/start command.
- Do not install packages/tools globally without explicit approval.
- If Docker/service unavailable, run lower-level tests where possible and report gaps.

## Evidence

Record command, working directory, relevant env/setup, result, and key failure summary. Distinguish: pass, fail caused by change, pre-existing/unrelated fail, not run.