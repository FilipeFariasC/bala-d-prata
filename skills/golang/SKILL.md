---
name: golang
description: "Write idiomatic, production-grade Go (Golang) services, libraries, and CLIs adhering to Effective Go, Go Code Review Comments, structured concurrency, explicit error handling, modern standard library conventions, and vetted ecosystem packages."
---

# Go (Golang)

Senior guidance for writing, reviewing, and refactoring Go code. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the module and toolchain.** Read `go.mod`, `go.work`, `go.sum`, `toolchain` directive, `.go-version`, CI, Makefile, and Dockerfile. Identify Go version, module path, build tags, and linters. `scripts/detect-go-stack.sh` can help.
2. **Respect the version gate.** Use language/stdlib features only supported by the project's Go version. Check `go` directive and toolchain before suggesting newer APIs.
3. **Idiomatic over clever.** Follow Effective Go and Go Code Review Comments. Prefer clear, small APIs and boring code.
4. **Explicit errors.** Handle every error; return, wrap with context, or deliberately document why ignored. No panic for normal control flow.
5. **Structured concurrency.** Every goroutine has an owner, cancellation path, and exit condition. Use `context.Context` for request-scoped work.
6. **Small interfaces, concrete types.** Accept interfaces where needed; return concrete types unless abstraction is required.
7. **Stdlib first.** Prefer standard library; add dependencies only with clear value, maintenance, license, and security review.
8. **Test with the race detector.** Unit/integration tests for changed behavior; run `go test -race` where supported.
9. **Review is read-only by default.** Do not mutate production state or run destructive commands without explicit confirmation.

## Workflow

1. **Inventory.** `go.mod`, packages, entrypoints (`cmd/`, `main.go`), configs, CI, lint config (`.golangci.yml`), generated code.
2. **Classify.** Library, service, CLI, migration, or bug fix.
3. **Design.** Package boundaries, API, errors, context/cancellation, data model, concurrency.
4. **Implement.** Small functions, explicit deps, zero-value useful types where sensible.
5. **Verify.** `gofmt`/`goimports`, `go vet`, lint, tests (`-race`), build, smoke run.
6. **Document.** package docs, README/usage, migration notes, config/env examples.

## Project structure

- `cmd/<app>/main.go` for executables; keep `main` thin (wire config/deps, call run).
- Library packages at module root or internal packages by domain.
- `internal/` for non-public implementation; avoid premature deep nesting.
- Package names: short, lower-case, no underscores/stutter (`store.Store` not `store.StoreStore`).
- Avoid `utils`, `common`, `helpers` grab bags; name by responsibility.

## Style and API design

- `gofmt` is non-negotiable; use `goimports`.
- Names: short for small scope (`i`, `ctx`, `err`), descriptive for exported APIs.
- Exported identifiers need doc comments starting with the name.
- Keep interfaces small (1-3 methods). Define them near the consumer when practical.
- Prefer functional options/builders only when constructors become unstable; otherwise plain structs/params.
- Zero value should be useful when reasonable; document when not.
- Avoid getters/setters style (`Timeout()` not `GetTimeout()`).

## Error handling

- Return errors as the last return value.
- Check errors immediately; avoid `else` after error return.
- Wrap with context: `fmt.Errorf("load config %s: %w", path, err)`.
- Use `errors.Is`/`errors.As` for inspection; do not match strings.
- Sentinel errors (`var ErrNotFound = ...`) or typed errors when callers must branch.
- Do not panic for expected failures, input validation, or I/O errors.
- `panic` only for programmer bugs/unreachable invariants; recover at top-level boundaries (HTTP middleware, worker supervisor) with logging/metrics.
- Log once at the boundary; lower layers return errors.

Details: `references/errors.md`.

## Context and cancellation

- `context.Context` is the first parameter: `ctx context.Context`.
- Never store context in structs.
- Propagate caller context; do not replace with `context.Background()` inside request paths.
- Set deadlines/timeouts at boundaries (`context.WithTimeout`).
- Always `defer cancel()` for contexts you create.
- Check `ctx.Err()` in long loops.
- Do not pass `nil` context; use `context.TODO()` only as a temporary marker.

Details: `references/concurrency.md`.

## Concurrency

- Goroutines must have a clear lifecycle: who starts, how they stop, how errors return.
- Use `errgroup.Group` (`golang.org/x/sync/errgroup`) for bounded parallel work with cancellation.
- Prefer channels for ownership/coordination; prefer mutexes for shared state protection.
- Avoid channel leaks: ensure sender/receiver exits on context cancel.
- Close channels only from the sender/owner.
- Protect shared maps/slices/struct fields; run `-race`.
- Worker pools: bound concurrency; avoid unbounded goroutine fan-out.
- Avoid `time.After` in tight loops (alloc/leak patterns on old Go); prefer `time.NewTimer`/`Reset`.

Details: `references/concurrency.md`.

## HTTP services

- Use `net/http` for simple services; use a router/framework only when it adds clear value.
- Construct server with timeouts: `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, `IdleTimeout`.
- Use `http.Server` + `Shutdown(ctx)` for graceful shutdown.
- Pass dependencies explicitly (handlers/structs), not globals.
- Validate input; return safe errors; map domain errors to status codes.
- Use `slog` (Go 1.21+) for structured logs; avoid secrets/PII.
- Add health/readiness endpoints; separate liveness from readiness.
- Instrument with metrics/traces; keep label cardinality bounded.

Details: `references/http-services.md`.

## CLI

- `main` calls `run(ctx context.Context, args []string, stdout, stderr io.Writer) error`.
- Use `flag`/`pflag`/`cobra` as appropriate; stdlib `flag` is enough for simple CLIs.
- Print usage/errors to stderr; normal output to stdout.
- Exit codes: `0` success, non-zero failure; map errors in `main` only.
- Support `-h`/`--help`, `-version` where useful.
- Respect signals (`SIGINT`/`SIGTERM`) via `signal.NotifyContext`.

Details: `references/cli.md`.

## Data, encoding, and I/O

- Use `encoding/json` with explicit struct tags; validate unknown/required fields as needed.
- Set decoder limits (`http.MaxBytesReader`, `DisallowUnknownFields` when appropriate).
- Use `io.Reader`/`io.Writer` interfaces for streaming.
- Close resources with `defer` and check close/write errors when they matter.
- Use `database/sql`/`sqlx`/`pgx` appropriately; always pass context; prepared/parameterized queries only.
- Avoid time zone ambiguity; prefer UTC in storage/APIs (`time.Time`).

## Testing

- Table-driven tests with `t.Run`.
- Use `t.Context()` (Go 1.24+) or `context.Background()`; keep tests deterministic.
- Prefer real behavior; use fakes at boundaries.
- `t.Helper()` in helpers; clear failure messages.
- Golden files only when stable and reviewed.
- `go test ./... -race -count=1` for changed packages where feasible.
- Benchmarks for hot paths (`testing.B`); fuzz for parsers/decoders (`testing.F`).

Details: `references/testing.md`.

## Tooling

- `gofmt` / `goimports`.
- `go vet ./...`.
- `go test ./...`.
- `go test -race ./...` where supported.
- `staticcheck` / `golangci-lint` if configured by project.
- `govulncheck` for dependency vulnerabilities.
- `go mod tidy` (do not add unrelated churn).

## Dependency policy

- Stdlib first.
- Prefer vetted, maintained packages (`x/sync`, `x/text`, official protobuf/grpc, OpenTelemetry).
- Avoid abandoned or mega-framework dependencies for small needs.
- Pin module versions in `go.mod`; keep `go.sum` committed.
- Review licenses and transitive risk.

## Anti-patterns

- Ignoring errors (`_ = f()` without reason).
- Goroutine leak / no cancellation.
- `context.Background()` in request path.
- Global mutable state and hidden `init()` side effects.
- Overusing interfaces/mocks.
- `panic` for normal errors.
- Naked returns in non-trivial functions.
- Data races on maps/slices.
- Unbounded concurrency.
- Reflection-heavy magic when plain code is clear.

## References

- `references/errors.md` - error wrapping, sentinels, typed errors, boundaries.
- `references/concurrency.md` - goroutines, errgroup, channels, mutexes, race safety.
- `references/http-services.md` - server timeouts, handlers, shutdown, middleware.
- `references/cli.md` - run() pattern, flags, signals, exit codes.
- `references/testing.md` - table tests, race, fuzz, benchmarks.
- `scripts/detect-go-stack.sh` - read-only Go stack detector.
