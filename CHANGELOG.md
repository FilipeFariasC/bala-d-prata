# Changelog

All notable changes to `@filipefariasc/silver-bullet` are documented in this
file. The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.2.0] - 2026-12-18

Minor release (pre-1.0): `config/diagram-icons.json` changed schema
incompatibly (`concepts` replaced by `topics`), so consumers of the catalog
must adapt; everything else is additive.

### Added

- `python` skill for senior Python 3 work: modern typing (mypy gate, pyright
  second opinion), architecture and dependency direction, asyncio/threads/
  processes, error and observability design, security hardening, pytest and
  Hypothesis testing, a selectable lint/format toolchain (ruff default; black +
  isort + flake8 and pylint documented), packaging with uv, performance, and
  review checklists.
- `skills/python/scripts/detect-python-stack.sh` (read-only stack inventory)
  with offline tests and a structural skill check.
- `typescript` stack in `project-scaffolding` with `api` (Fastify), `spa`
  (Vite), and `monorepo` (pnpm workspace + Turborepo) variants: strict ESM
  TypeScript, Biome formatting/linting, Vitest, `tsc` type checking, pinned
  Node LTS and pnpm, and a local `mise run ci` graph.
- Opt-in TypeScript `--baseline` modules (typed environment validation,
  redacting logger, security headers, health route, server and SPA entry
  points) with tests, presented as a separate manifest group with its own
  approval.
- `references/javascript-typescript.md` documenting runtime policy, verified
  pins, variants, baseline scope, and handoffs.
- Draw.io documentation reference (`skills/documentation/references/drawio.md`)
  and Draw.io as a documentation diagram tool alongside D2 and Mermaid.
- Draw.io icon library metadata from <https://icons.diagrams.net/> in
  `config/diagram-icons.json`: every set indexed with its library URL, plus
  per-icon remote asset URLs for architecture-relevant sets.

### Changed

- `project-discipline` dependency hygiene now states the stdlib-first policy:
  prefer language built-ins and the standard library, reuse existing
  dependencies, and use a third-party library only for the four documented
  exceptions, never at the cost of existing rules, tests, or security
  constraints. The `javascript` and `python` skills state the same rule.
- `config/diagram-icons.json` schema 2.0.0: `topics` replaces `concepts` and
  maps each topic to an ordered candidate list; the first accessible candidate
  is the one used.
- Only usable references are kept: every tool reference is an accessible URL
  (verified at generation time) or a documented code.

### Fixed

- `skills/brand-identity/scripts/validate-brand.sh` no longer requires the
  style-tile markdown files.

## [0.1.2] - 2026-12-18

### Added

- `config/diagram-icons.json`: icon metadata catalog in a common schema
  covering the D2 hosted icon library (official AWS, Azure, and GCP
  architecture icon packs plus generic tech/infra/dev packs), Mermaid's Font
  Awesome (`fa:`), Google Cloud (`gcp:`), Azure (`azure:`), and AWS (`aws:`)
  icon packs, and the official cloud icon sources. 1,865 icons with
  providers, categories, topics, tags, cross-provider concept index, usage
  syntax, and remote asset URLs.
- Remote-only asset policy: the catalog stores metadata and links only; no
  icon files are downloaded, embedded, or redistributed.
- `scripts/build-icon-catalog.mjs`: reproducible generator that scrapes the
  public sources (run with `npm run catalog`; requires network access).
- `scripts/validate-icon-catalog.mjs`: offline catalog validation, wired into
  the package checks.

## [0.1.1] - 2026-12-18

### Changed

- Renamed the English README from `README.md.en` to `README.en.md` and
  updated every reference (language switch link, package `files` list,
  documentation audit, and skill checks).

## [0.1.0] - 2026-12-17

### Added

- Initial public release of `@filipefariasc/silver-bullet`: OpenCode-native
  agents, commands, skills, and instructions for Bala D. Prata, the shell
  installer (`install.sh`), the npm CLI wrapper (`silver-bullet`), offline
  package and install checks, and the `openspec-setup` skill integrating the
  official OpenSpec CLI (installed separately, never bundled).
