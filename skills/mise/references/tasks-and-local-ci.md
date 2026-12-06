# Tasks and local CI

## Task contracts

A task is a project command, not a loose script. Define:

- clear name and description;
- owning package/project;
- required tools and environment;
- dependencies;
- inputs (`sources`) and outputs (`outputs`);
- expected timeout and failure behavior;
- sandbox policy;
- local versus deploy/release intent.

Prefer file tasks for reusable scripts and TOML tasks for declarative commands.
Avoid opaque one-liners that hide side effects.

## Canonical local graph

For projects without an existing equivalent task graph, use these names:

```toml
[tasks.setup]
description = "Set up project dependencies and local files"
run = "<stack-specific setup command>"

[tasks.lint]
description = "Run static checks"
depends = ["setup"]
run = "<stack-specific lint command>"
deny_net = true
allow_write = ["."]

[tasks.test]
description = "Run tests"
depends = ["setup"]
run = "<stack-specific test command>"
deny_net = true
allow_write = ["."]

[tasks.build]
description = "Build artifacts"
depends = ["setup"]
run = "<stack-specific build command>"
deny_net = true
allow_write = ["."]

[tasks.ci]
description = "Run local verification"
depends = ["lint", "test", "build"]
```

Rules:

- `setup` may need network; check tasks generally do not.
- `ci` is local verification only. Do not use it for deploy, release, or remote
  mutation.
- Use existing project task names when they are already established; do not
  duplicate incompatible task graphs.
- For existing build systems (Cargo, Gradle, uv, npm, Bazel, Turborepo), wrap the
  authoritative command in mise instead of duplicating dependency edges.

## Dependencies

Use `depends` for required work and `depends_post` for cleanup/reporting that
must follow regardless of the main task's success. Use `wait_for` only when a
task must wait for an already-scheduled task.

Rules:

- Dependencies should express real data/order relationships.
- Avoid broad wildcard dependencies that accidentally expand scope.
- Do not create cyclic task graphs.
- Use `mise tasks deps` to review the graph.

## Inputs and outputs

Declare sources and outputs for expensive, cacheable work:

```toml
[tasks.build]
run = "make build"
sources = ["src/**"]
outputs = ["dist"]
```

- Narrow `sources` avoid excessive filesystem scans.
- Excluded/generated inputs should be explicit.
- Outputs must be owned by the task.
- Do not cache tasks with secrets or non-deterministic external effects.
- Use `mise run --force` deliberately, not as a workaround for bad freshness rules.

## Parallelism

Use task dependencies and mise's parallel execution, but ensure tasks are safe:

- no shared mutable output directories;
- no fixed/shared ports or databases;
- bounded resource usage;
- deterministic test isolation;
- no order-dependent cleanup.

If tasks use external services, use explicit setup/teardown tasks and document
failure/cleanup behavior.

## Local CI

`ci` is the same graph locally and in CI. Rules:

- CI runs `mise install --locked` then `mise run ci`.
- Developers run the same `mise run ci`.
- CI configuration calls the task; it does not replace the task graph.
- No secret access unless the task explicitly needs it.
- No network unless the task explicitly needs it.
- Report local CI failures with the exact task and evidence.

## Running tasks

- `mise run <task>` — normal execution.
- `mise exec -- <command>` — one-off with project tools/env.
- `mise tasks ls` — discover tasks.
- `mise tasks deps` — inspect order.
- `mise run --dry-run` — preview.
- Do not use shell activation for scripts/CI.

## Checklist

- [ ] Task names/intents consistent.
- [ ] Dependencies intentional and acyclic.
- [ ] `setup`, `lint`, `test`, `build`, `ci` defined or justified.
- [ ] Sources/outputs complete for cacheable work.
- [ ] Sandbox policy reviewed.
- [ ] Local CI graph is verification-only.
- [ ] Task evidence reported.
