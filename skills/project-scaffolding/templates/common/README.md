# __PROJECT_TITLE__

## Purpose

Describe the project goal, users, and explicit non-goals here.

## Prerequisites

- Confirm and record required runtime/tool versions before implementation.
- Install the versions declared in `mise.toml` using the approved developer workflow.
- Generate required lockfiles with the stack's official tooling.

## Layout

Document module/package boundaries in [`docs/architecture.md`](docs/architecture.md).

## Local verification

Add the stack's confirmed `setup`, `lint`, `test`, and `build` tasks to
`mise.toml`, then run:

```sh
mise run ci
```

## Boundaries

This scaffold contains configuration and documentation only. Application code,
migrations, infrastructure, and deployment are separate implementation slices.
