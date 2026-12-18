# Coexistence and conflicts

## Ownership boundaries

| Area | Owner | Do not change from the other system |
|---|---|---|
| `openspec/config.yaml` | OpenSpec | Do not rewrite from Bala installer. |
| `openspec/specs/` | OpenSpec | Do not edit as app code. |
| `openspec/changes/` | OpenSpec | Do not use as TODO list. |
| `.agents/skills/` | OpenSpec | Do not add Bala skills here. |
| `.opencode/` | Bala D. Prata | Do not add OpenSpec skills or commands. |
| `skills/openspec-setup` | Bala D. Prata | Setup/integration guidance only. |
| Project source, tests, docs | Project | Implement and verify normally. |

## Duplicate-skill conflicts

Do not place OpenSpec's official skills in `.opencode/skills/`. In particular:

```text
.opencode/skills/openspec/
.opencode/skills/openspec-explore/
.opencode/skills/openspec-propose/
.opencode/skills/openspec-apply-change/
.opencode/skills/openspec-archive-change/
```

Also avoid:

```text
.opencode/agents/openspec.md
.opencode/commands/openspec.md
```

Bala's `openspec-setup` skill is allowed because it is Bala-owned setup
guidance, not OpenSpec's official router.

## OpenSpec vs Bala TODO

- `openspec/changes/` is for spec-driven change lifecycle.
- `.opencode/todo/` is for small local task files.
- Do not move OpenSpec change tasks into Bala TODO.
- Do not use Bala TODO as a substitute for OpenSpec requirements.
- If a task is large enough to need specs, propose an OpenSpec change instead.

## Existing TODO.md

If a legacy `TODO.md` exists:

1. Inventory its items.
2. Small local tasks can remain in Bala TODO.
3. Behavior changes should become OpenSpec changes.
4. Do not duplicate the same item in both systems.
5. Record the decision in the change or PR description.

## Configuration and instructions

Project `AGENTS.md` and Bala instructions remain authoritative for:

- code quality and architecture;
- security and privacy;
- testing and local-first execution;
- documentation and change control.

OpenSpec requirements do not override these. If they conflict, report both and
ask the owner.

## Implementation changes

Do not let OpenSpec apply workflow bypass Bala's `dev` risk assessment. Load the
applicable skills before implementing:

- `dev`;
- `testing`;
- `documentation`;
- `privacy` or `sec` for sensitive changes;
- `dba` for schema/data changes;
- `sysadmin` for infrastructure/CI changes.

The OpenSpec change remains the specification. Bala skills guide implementation
quality.

## Multiple specifications

Do not create parallel sources for the same behavior. If another specification
system already exists:

1. Identify the authoritative source.
2. Record the overlap.
3. Ask the owner to choose one.
4. Migrate or deprecate deliberately.
5. Do not silently copy specs into OpenSpec.

## Rollback and separation

Keep commits separated:

- OpenSpec skill updates;
- OpenSpec spec/change edits;
- application implementation;
- Bala artifact updates.

This makes rollback and review safer.
