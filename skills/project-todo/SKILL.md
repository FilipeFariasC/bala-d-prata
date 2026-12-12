---
name: project-todo
description: "Project task management with one Markdown file per task under `.opencode/todo/<status>/<priority>_<topic>.md`: create, add, move, complete, migrate legacy TODO.md, and validate task files with stable IDs. Use when the user asks to create, add to, reprioritize, complete, archive, or standardize project tasks and to-do files."
---

# Project TODO

Manage persistent project tasks as one small Markdown file per task. The path
encodes status, priority, and topic; the file carries a stable ID, title, dates,
and optional context. This skill complements `project-discipline` and `docs`;
it does not replace an issue tracker.

## Operating contract

1. **Discover first.** Look for `.opencode/todo/` before creating anything.
   Treat `TODO.md`, `.opencode/TODO.md`, and `docs/TODO.md` as migration input,
   not as parallel canonical lists.
2. **One task per file.** Never put multiple tasks in one task file, and never
   keep a second list that competes with the tree.
3. **Path is authoritative.** Status, priority, and topic come from the path;
   do not repeat them inside the file.
4. **Stable IDs.** Use `T-001`-style IDs, unique across the whole tree and
   never reused. Reference tasks by ID, not path, because paths change on move.
5. **Topic is a stable file identifier.** Derive it from the title on add, keep
   it on moves, and suffix collisions with `-2`, `-3`.
6. **Minimal, actionable tasks.** One imperative title line, optional context,
   optional notes. Link issues/PRs/docs instead of duplicating them.
7. **No secrets or PII.** No credentials, tokens, customer data, or sensitive
   incident details in task files.
8. **Validate after edits.** Run `scripts/validate-todo.sh <root>` and fix all
   findings before reporting.
9. **Move, do not copy.** Use `scripts/move-task.sh` for status/priority changes
   so metadata and paths stay consistent.
10. **Choose the root deliberately.** Default to `.opencode/todo`. That directory
    is gitignored in this repository, so the tree is local-only; if the user
    wants shared/versioned tasks, pass a tracked root such as `TODO/` to the
    scripts and say why.

## Layout

```text
.opencode/todo/
├── backlog/P3_example-topic.md
├── next/P2_add-todo-command.md
├── in-progress/P1_installer-smoke-test.md
├── blocked/P1_publish-url.md
└── done/P2_bimi-validation.md
```

Path grammar: `.opencode/todo/<status>/<priority>_<topic>.md`

| Part | Rule |
|---|---|
| `<status>` | `backlog`, `next`, `in-progress`, `blocked`, `done` |
| `<priority>` | `P0` critical, `P1` high, `P2` normal, `P3` low |
| `<topic>` | lowercase kebab slug: `[a-z0-9]+(-[a-z0-9]+)*`, max 60 chars |
| Root files | None; only the five status directories |
| Nesting | None; no subdirectories inside status directories |
| Symlinks | Not allowed in the tree |

Example: `.opencode/todo/in-progress/P1_add-todo-command.md`

## File format

```markdown
# T-007 Add /todo slash command

Created: 2026-12-11
Updated: 2026-12-11
Context: #88, @filipe

Optional notes, links, or acceptance criteria.
```

Rules:

| Field | Requirement |
|---|---|
| Title line | First line: `# T-<id> <title>`; ID digits only, title non-empty |
| Line 2 | Blank |
| `Created` | Required, `YYYY-MM-DD` |
| `Updated` | Required, `YYYY-MM-DD`, `>= Created` |
| `Context` | Optional, single line: issue/PR, owner, due date, note |
| `Blocked by` | Required in `blocked/`; forbidden elsewhere |
| `Completed` | Required in `done/`; forbidden elsewhere; `>= Created` |
| `Outcome` | Optional in `done/`: `completed` or `cancelled` |
| Body | Optional, after a blank line following the metadata |

Cancelled work stays in `done/` with `Outcome: cancelled` and a reason in
`Context`; it is never silently deleted. Unknown metadata lines before the body
are validation errors. The canonical template and examples are in
`references/format.md`.

## Operations

### Create the tree

`add-task.sh` creates the root and target status directory when needed. Do not
pre-create empty status directories unless migrating.

### Add a task

1. Parse status, priority, topic, context, and blocker from the request.
   Default to `next` / `P2`; derive the topic from the title when omitted.
2. Require `--blocked-by` for `blocked`. For `done`, default `Completed` to
   today and `Outcome` to `completed`.
3. Run:
   ```sh
   sh scripts/add-task.sh <root> <status> <priority> <title> \
     [--topic slug] [--context text] [--blocked-by text] \
     [--completed YYYY-MM-DD] [--outcome completed|cancelled]
   ```
4. Report the new ID and path from the script output. Never overwrite an
   existing task file; the script suffixes collisions.

### Update a task

1. Find the file by ID (`grep -R "^# T-007 " <root>`), not by title.
2. Change only the requested fields and refresh `Updated`.
3. Keep the topic filename stable unless the user asks to rename it.

### Move or reprioritize

Run `scripts/move-task.sh <root> <id> <status> [priority] [options]`. It moves
the file, updates `Updated`, adds or removes `Blocked by`, `Completed`, and
`Outcome` as required, resolves filename collisions, and validates the tree.

| From | To | Notes |
|---|---|---|
| `backlog` / `next` / `in-progress` / `blocked` | any open status | Provide `--blocked-by` when target is `blocked` |
| any | `done` | Provide `--outcome cancelled` when cancelled |
| `done` | any open status | `Completed` and `Outcome` are removed |
| `blocked` | any non-blocked status | `Blocked by` is removed |

### Migrate a legacy TODO

`scripts/migrate-todo.sh <legacy-file> [<root>]` splits an existing `TODO.md`
into task files while preserving `T-###` IDs. Section mapping:

| Legacy section | Status |
|---|---|
| `In progress` | `in-progress` |
| `Next` | `next` |
| `Blocked` | `blocked` |
| `Backlog` | `backlog` |
| `Done` | `done` |

The script refuses a non-empty target, aborts on malformed lines or duplicate
IDs, uses legacy `Last updated` as `Updated`, approximates `Created`, takes
`Completed` from the trailing date on done lines, detects `cancelled:` in
context, and moves the original file to a sibling `todo-archive/` directory.
Run it once, after confirming which legacy file is canonical.

### Archive done tasks

`done/` is the archive. If it grows large, move older files to a sibling
`todo-archive/` directory (outside the validated tree), preserving IDs and
dates. Do not add an `archive` status directory.

## Validation

`scripts/validate-todo.sh [<root>]` checks directory shape, filenames, topic
slugs, title lines, required and status-specific fields, date format/order,
and duplicate IDs across the tree. It is read-only and offline. Tests:

```sh
sh scripts/test-project-todo-scripts.sh
```

`TODO_DATE=YYYY-MM-DD` makes date-writing scripts deterministic for tests.

## Review checklist

- [ ] Canonical tree chosen; no competing single-file TODO left in place.
- [ ] Every file matches `<status>/<priority>_<topic>.md` with a valid slug.
- [ ] Every task has a unique, stable ID and valid priority.
- [ ] No task appears in more than one file.
- [ ] Open tasks use open statuses; done tasks have `Completed`.
- [ ] Blocked tasks include `Blocked by`; cancelled tasks include `Outcome`.
- [ ] `Updated >= Created`; `Completed >= Created`.
- [ ] No secrets, credentials, customer data, or PII.
- [ ] `validate-todo.sh` passes.

## Anti-patterns

- A single `TODO.md` kept alongside the new task tree.
- Multiple tasks in one task file.
- Duplicating status, priority, or topic inside a file.
- Reusing or renumbering IDs; deleting cancelled tasks without a record.
- Uppercase or underscored topic slugs; nested status directories.
- Renumbering completed tasks or tracking full specs in body text.
- Assuming the local `.opencode/` tree is committed or shared.

## Scripts

| Script | Purpose |
|---|---|
| `scripts/add-task.sh` | Add one task with next ID and validated path |
| `scripts/move-task.sh` | Move/reprioritize a task and update metadata |
| `scripts/next-id.sh` | Print the next unused `T-###` ID |
| `scripts/slugify.sh` | Produce a lowercase kebab topic slug |
| `scripts/validate-todo.sh` | Validate the whole tree |
| `scripts/migrate-todo.sh` | Split a legacy `TODO.md` into task files |
| `scripts/test-project-todo-scripts.sh` | Offline behavioural tests |

## References

- `references/format.md` — canonical template, examples, and migration mapping.
