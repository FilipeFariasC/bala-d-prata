# TODO format

Canonical Markdown format for project task lists managed by the `project-todo` skill.

## Template

```markdown
# Project TODO

Last updated: YYYY-MM-DD

## In progress
- [ ] **T-001** **P1** Task title — short context (`#123`, @owner)

## Next
- [ ] **T-002** **P2** Task title — short context

## Blocked
- [ ] **T-003** **P1** Task title — blocked by dependency (`#45`, @owner)

## Backlog
- [ ] **T-004** **P3** Task title — short context

## Done
- [x] **T-000** **P2** Task title — outcome (YYYY-MM-DD)
```

## Field rules

- **ID:** `T-` plus a zero-padded integer (`T-001`). Unique within the file. Never reused.
- **Priority:** `P0` critical, `P1` high, `P2` normal, `P3` low. Exactly one per task.
- **Title:** short, imperative, specific. One line.
- **Context:** optional. Use for issue/PR (`#123`), owner (`@name`), due date (`due YYYY-MM-DD`), dependency, or cancellation reason.
- **Completion date:** required for `[x]` items as `(YYYY-MM-DD)` at the end of the line.
- **Last updated:** set to the date of the latest edit.

## Examples

Add:

```markdown
- [ ] **T-007** **P1** Add install smoke test for piped zsh — covers "$SHELL" absolute path (`#88`, @filipe)
```

Blocked:

```markdown
- [ ] **T-008** **P1** Publish install URL — blocked by DNS record update (`#90`)
```

Completed:

```markdown
- [x] **T-006** **P2** Add --clean to install.sh — removes managed dangling symlinks (2026-12-04)
```

Cancelled:

```markdown
- [x] **T-009** **P3** Evaluate fish install wrapper — cancelled: fish is not POSIX-compatible (2026-12-04)
```

## Location guidance

| Path | Use when |
|---|---|
| `TODO.md` | Shared project backlog committed to the repo |
| `.opencode/TODO.md` | OpenCode-local tasks; only if local/private is intended |
| `docs/TODO.md` | Project already keeps planning docs under `docs/` |

Do not create a new file if a canonical TODO already exists.

## Archive

When `## Done` grows large, move older entries to `TODO-archive.md`:

```markdown
# Project TODO Archive

## 2026-12
- [x] **T-001** **P2** Example archived task (2026-12-01)
```
