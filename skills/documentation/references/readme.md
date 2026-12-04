# README

## Purpose

A README is the entry point. It tells the reader what the project is, whether it is for them, how to get started, and where to go next.

## When to use

- Repository root
- Service/package/library/CLI directory
- Any component that a new contributor or user must understand quickly

## Required sections (adapt to project)

| Section | Include when |
|---|---|
| Title and summary | Always |
| Status/badges | CI, release, license, maturity if useful |
| Key features/scope | Always |
| Prerequisites | Setup depends on tools/runtime |
| Quickstart/install | Always |
| Usage/examples | Always |
| Configuration | Env vars, flags, config files |
| Development/test | Contributors need local workflow |
| Architecture/links | Complex project |
| Troubleshooting | Common setup/runtime failures |
| Contributing/support | Repo accepts contributions or has support path |
| License | Always for distributable repos |

## Template

```markdown
# Project Name

Short description of what it does and who it is for.

## Status

- Maturity: alpha/beta/stable
- Owners: <team/person>

## Features

- ...

## Prerequisites

- Tool/runtime versions

## Quickstart

```sh
# install
# run
```

## Usage

```sh
# common command
```

## Configuration

| Name | Required | Default | Description |
|---|---|---|---|

## Development

```sh
# test/lint/build
```

## Troubleshooting

- Symptom -> cause -> fix

## License

<license>
```

## Variants

- **Library:** API surface, install, minimal example, compatibility/versioning.
- **CLI:** install, command synopsis, flags, examples, exit codes.
- **Service:** run locally, config, endpoints/health, deploy/ops links, runbook.
- **Monorepo:** repo purpose, package map, common commands, per-package READMEs.

## Checklist

- [ ] Purpose and audience clear in first screen.
- [ ] Quickstart commands tested or clearly marked.
- [ ] No secrets or machine-specific paths.
- [ ] Links are relative and valid.
- [ ] Config/env vars documented.
- [ ] Troubleshooting covers common failures.
- [ ] License and ownership clear.

## Anti-patterns

- Marketing-only intro with no setup.
- Stale commands or versions.
- Huge README with no links to deeper docs.
- Copying generated API/config docs that will drift.
