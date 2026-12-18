---
name: openspec-setup
description: "Set up, validate, update, and coexist with OpenSpec in OpenCode projects using the official OpenSpec CLI. Covers openspec/config.yaml, openspec/specs and changes, .agents/skills/, project-local vs global skill scope, upgrade dry-runs, validation, and conflict handling with Bala D. Prata artifacts. Use when adding OpenSpec to a project, diagnosing OpenSpec/OpenCode integration, planning OpenSpec changes, or updating official OpenSpec skills."
---

# OpenSpec Setup

Senior guidance for adding OpenSpec to an OpenCode project without duplicating
or weakening either system. Bala D. Prata owns OpenCode artifacts. OpenSpec owns
its specification and skill tree. This skill coordinates them.

## Scope and boundaries

- **Owns:** OpenSpec readiness checks, official setup commands, update/upgrade
  policy, validation workflow, and coexistence rules with Bala artifacts.
- **Does not own:** OpenSpec internals, official skill files, or the
  `openspec` router skill. Use the official CLI and official skills.
- **Does not own:** Bala `dev` implementation policy, testing strategy,
  database review, privacy/security review, or infrastructure work. Load those
  skills as applicable.
- **Never vendor** `@fission-ai/openspec` or copy official OpenSpec skills into
  Bala's `.opencode/skills/`.
- **Never bypass** `openspec validate`, tests, documentation, security, or
  privacy requirements to make an OpenSpec change pass.

## Ownership map

| Path | Owner | Purpose |
|---|---|---|
| `openspec/` | OpenSpec | Specs, changes, archives, project config. |
| `openspec/config.yaml` | OpenSpec | Project configuration and context. |
| `.agents/skills/` | OpenSpec | Official OpenSpec workflow skills. |
| `.opencode/` | Bala D. Prata | OpenCode agents, commands, skills, instructions. |
| `skills/openspec-setup` | Bala D. Prata | Setup and integration guidance. |
| `docs/`, `tests/`, source code | Project | Implementation, verification, and docs. |

Do not create `.opencode/skills/openspec*` copies of OpenSpec's official skills.
Do not create `.opencode/agents/openspec.md` or `.opencode/commands/openspec.md`.

## Operating contract

1. **Detect before modifying.** Check the CLI, `openspec/config.yaml`,
   `.agents/skills/`, `.opencode/`, and existing specs/changes.
2. **Use official OpenSpec commands.** `openspec init`, `openspec update`,
   `openspec validate`, `openspec status`, and `openspec archive` are the
   source of truth.
3. **Prefer project-local skills for team projects.** Commit `openspec/` and
   `.agents/skills/` for reproducible workflows. Use global skills only for
   personal or non-reproducible setups.
4. **Never bundle OpenSpec.** Bala's package and installer do not include the
   OpenSpec CLI or OpenSpec-owned skills.
5. **Keep instructions authoritative.** Project `AGENTS.md` and Bala
   instructions still govern quality, security, privacy, and documentation.
6. **Preserve scope boundaries.** OpenSpec specs describe behavior. Bala skills
   guide implementation quality. Application code and tests remain project-owned.
7. **Review before applying.** OpenSpec proposal/specs/tasks are reviewed before
   implementation; `/dev` still assesses risk and verifies evidence.
8. **Use the update boundary.** Upgrade the CLI with npm or the official
   installer; refresh official skills with `openspec update --dry-run`, then
   `openspec update`.
9. **Validate continuously.** Run `openspec validate --all` and relevant
   project tests before archiving.
10. **Stop on conflict.** If OpenSpec, Bala, or project guidance disagrees,
    report it and ask for an owner decision.

## Setup workflow

Recommended team setup:

```sh
# Install the OpenSpec CLI separately from Bala.
npm install --global @fission-ai/openspec@2.4.1

# Initialize OpenSpec with project-local skills for OpenCode.
openspec init --scope project --tools opencode

# Verify.
openspec validate --all
openspec status --all
```

Use `--tools none` if you only want the `openspec/` structure without tool
integration files. Commit `openspec/` and `.agents/skills/` for project-local
setup. Do not commit generated `.opencode/` links; install them through Bala.

## Update and upgrade workflow

```sh
openspec version
openspec update --dry-run --json
openspec update
openspec validate --all
```

- Upgrade the CLI separately:
  ```sh
  npm install --global @fission-ai/openspec@2.4.1
  ```
- Never use `--force` unless the owner intentionally discards OpenSpec-managed
  edits.
- Review official skill diffs before committing.
- Commit OpenSpec updates separately from Bala updates.
- Keep the tested OpenSpec version documented in CI.
- Do not let Bala's installer manage `.agents/skills/`.

## Validation and lifecycle

OpenSpec's loop is:

```text
explore -> propose -> review -> apply -> verify -> archive
```

Useful commands:

```sh
openspec list
openspec show <change>
openspec status --all
openspec validate --all
openspec archive <change> --yes
```

Apply implementation through OpenSpec's official workflow while preserving Bala
policies. Load `dev`, `testing`, `documentation`, `dba`, `privacy`, `sec`, or
`sysadmin` when the change touches those domains.

## Coexistence rules

- `openspec/` describes behavior; Bala instructions guide engineering quality.
- OpenSpec changes do not replace tests, documentation, security, or privacy
  review.
- `.opencode/todo/` is for small local tasks; OpenSpec changes are for tracked
  spec-driven work. Do not treat them as the same backlog.
- Do not create parallel specs for the same behavior in both systems.
- If both systems conflict, report both sources and ask for an owner decision.
- Do not alter Bala-managed `.opencode/` artifacts from OpenSpec workflows.

## Conflict checks

Use the bundled scripts:

```sh
sh skills/openspec-setup/scripts/detect-openspec.sh .
sh skills/openspec-setup/scripts/check-openspec-setup.sh .
```

They are offline and read-only. They detect CLI presence, OpenSpec paths,
OpenCode integration, and common duplicate-skill conflicts.

## Anti-patterns

- Copying OpenSpec skills into `.opencode/skills/`.
- Creating `.opencode/agents/openspec.md` or `.opencode/commands/openspec.md`.
- Bala's installer writing to `.agents/skills/` or `openspec/`.
- Vendoring OpenSpec CLI or pinning it inside Bala's dependencies.
- Running `openspec update --force` to hide skill-edit conflicts.
- Treating `openspec validate` as a substitute for tests.
- Archiving incomplete changes to satisfy a checklist.
- Replacing OpenSpec's official apply workflow with a Bala-only one.
- Mixing OpenSpec changes with unrelated implementation commits.

## Scripts

```sh
sh scripts/detect-openspec.sh .
sh scripts/check-openspec-setup.sh .
```

Both are offline and read-only.

## References

- `references/native-integration.md` - ownership boundaries and supported paths.
- `references/project-setup.md` - setup, scope, version pinning, and CI.
- `references/workflow-and-lifecycle.md` - explore/propose/apply/verify/archive.
- `references/coexistence-and-conflicts.md` - Bala/OpenSpec boundaries.
- `references/troubleshooting.md` - common failure modes and diagnostics.

## Related skills

- `devsecops`, `testing`, `documentation`, `privacy`, `sec`, `dba`, and
  `sysadmin` for implementation quality and specialist review.
- `node-package-manager`, `mise`, `ci-cd-security`, and `versioning` for
  tooling, releases, and pipeline integration.
