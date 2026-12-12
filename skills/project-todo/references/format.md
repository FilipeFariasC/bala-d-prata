# Task-file format

Canonical layout and file format for the `project-todo` skill.

## Tree

```text
.opencode/todo/
├── backlog/P3_example-topic.md
├── next/P2_add-todo-command.md
├── in-progress/P1_installer-smoke-test.md
├── blocked/P1_publish-url.md
└── done/P2_bimi-validation.md
```

Path: `.opencode/todo/<status>/<priority>_<topic>.md`

| Part | Values / rule |
|---|---|
| `<status>` | `backlog`, `next`, `in-progress`, `blocked`, `done` |
| `<priority>` | `P0`, `P1`, `P2`, `P3` |
| `<topic>` | `[a-z0-9]+(-[a-z0-9]+)*`, max 60 chars, no leading/trailing hyphen |
| Root | Only the five status directories; no root-level files |
| Status dirs | Only `<priority>_<topic>.md` files; no subdirectories or symlinks |

The path is authoritative for status, priority, and topic. Do not repeat those
fields in the file. Reference tasks by ID; the path changes on moves.

## File template

```markdown
# T-007 Add /todo slash command

Created: 2026-12-11
Updated: 2026-12-11
Context: #88, @filipe

Optional notes.
```

Field rules:

- **ID:** `T-` plus digits, unique across the tree, never reused.
- **Title:** first line `# T-<id> <title>`, one line, non-empty.
- **Line 2:** blank.
- **Created / Updated:** `YYYY-MM-DD`; `Updated` must be `>= Created`.
- **Context:** optional single line: issue/PR (`#123`), owner (`@name`),
  due date (`due YYYY-MM-DD`), dependency, or note.
- **Blocked by:** required in `blocked/`; forbidden in other statuses.
- **Completed:** required in `done/`; forbidden elsewhere; `>= Created`.
- **Outcome:** optional in `done/`: `completed` or `cancelled`.
- **Body:** optional notes after a blank line following the metadata.
- Unknown metadata lines before the body are validation errors.

## Examples

Add:

```markdown
# T-007 Add install smoke test for piped zsh

Created: 2026-12-11
Updated: 2026-12-11
Context: #88, @filipe
```

Blocked:

```markdown
# T-008 Publish install URL

Created: 2026-12-11
Updated: 2026-12-11
Context: #90
Blocked by: DNS record update
```

Completed:

```markdown
# T-006 Add --clean to install.sh

Created: 2026-12-01
Updated: 2026-12-04
Completed: 2026-12-04
Outcome: completed
```

Cancelled:

```markdown
# T-009 Evaluate fish install wrapper

Created: 2026-12-01
Updated: 2026-12-04
Context: cancelled: fish is not POSIX-compatible
Completed: 2026-12-04
Outcome: cancelled
```

Topics are derived from titles by lowercasing and replacing non-alphanumeric
runs with `-`. Collisions in the target directory get `-2`, `-3`, and so on.

## Status transitions

| From | To | Action |
|---|---|---|
| `backlog` | `next` | `move-task.sh <root> <id> next` |
| `next` | `in-progress` | `move-task.sh <root> <id> in-progress` |
| any open | `blocked` | Add `--blocked-by <reason>` |
| `blocked` | any open | `Blocked by` is removed |
| any | `done` | `Completed` defaults to today; add `--outcome cancelled` if cancelled |
| `done` | any open | `Completed` and `Outcome` are removed |

## Legacy migration

Source line:

```markdown
- [ ] **T-001** **P1** Task title — short context
- [x] **T-002** **P2** Task title — shipped (2026-12-04)
```

Mapping:

| Legacy | Task file |
|---|---|
| `## In progress` | `in-progress/` |
| `## Next` | `next/` |
| `## Blocked` | `blocked/`, context becomes `Blocked by` |
| `## Backlog` | `backlog/` |
| `## Done` | `done/`, trailing date becomes `Completed` |
| `cancelled:` in context | `Outcome: cancelled` |
| `Last updated: YYYY-MM-DD` | `Updated` for every migrated task |

`Created` is approximated: legacy `Last updated` for open tasks and the
completion date for done tasks. IDs are preserved. The original file is moved
to a sibling `todo-archive/` directory. The migration refuses a non-empty
target tree and aborts on malformed lines or duplicate IDs.

## Location guidance

| Root | Use when |
|---|---|
| `.opencode/todo` | Default; OpenCode-local tasks. Gitignored in this repository |
| `TODO/` | Shared/versioned task files committed to the repo |
| `docs/todo/` | Project already keeps planning docs under `docs/` |

Do not create a second tree if a canonical one already exists.

## Validation

Run `sh scripts/validate-todo.sh <root>` after every edit. It reports
`file:line` errors for invalid paths, slugs, fields, dates, and duplicate IDs.
Offline tests: `sh scripts/test-project-todo-scripts.sh`.
