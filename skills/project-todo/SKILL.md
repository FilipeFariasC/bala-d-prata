---
name: project-todo
description: "Project to-do list management following OpenCode project conventions (`.opencode/TODO.md` or root `TODO.md`): create, add, update, reprioritize, complete, archive, and validate tasks. Use when the user asks to standardize, create, add to, reprioritize, or modify project tasks and to-do files."
---

# Project TODO

Manage persistent project task lists with a small, explicit Markdown format. This skill complements `project-discipline` and `docs`; it does not replace issue trackers.

## Operating contract

1. **Discover first.** Look for an existing TODO file before creating one: `TODO.md`, `.opencode/TODO.md`, `docs/TODO.md`, `TODO/*.md`. Use the existing canonical file unless the user asks to move or split it.
2. **One canonical list per scope.** Do not create parallel TODO files. If multiple exist, report them and ask which is canonical.
3. **Choose location deliberately.**
   - `TODO.md` (repo root): shared/versioned backlog; reviewed like other project docs.
   - `.opencode/TODO.md`: OpenCode-local/tool-specific tasks. If `.opencode/` is gitignored and the user wants shared tracking, use root `TODO.md` and say why.
   - User-specified path: use it.
4. **Minimal, actionable tasks.** Each task states what to do, priority, and status context. Link issues/PRs/docs instead of duplicating them.
5. **Stable IDs.** Use `T-001` style IDs. Never reuse an ID. Assign the next unused numeric ID.
6. **No secrets/PII.** Do not put credentials, tokens, customer data, or sensitive incident details in TODO files.
7. **Validate after edits.** Run `scripts/validate-todo.sh <file>` when available. Report validation result.

## Format

Use the template in `references/format.md`. Required elements:

- `# Project TODO` title.
- `Last updated: YYYY-MM-DD`.
- Sections in this order (omit empty sections only when creating a minimal new file; keep standard sections when editing an established file): `## In progress`, `## Next`, `## Blocked`, `## Backlog`, `## Done`.
- Task line format:

```markdown
- [ ] **T-001** **P1** Short actionable title — context (`#123`, @owner, due YYYY-MM-DD)
- [x] **T-002** **P2** Completed task — result (2026-12-04)
```

Rules:

| Field | Rule |
|---|---|
| Checkbox | `[ ]` open, `[x]` done/cancelled |
| ID | `T-` + zero-padded number, unique, stable |
| Priority | `P0` critical, `P1` high, `P2` normal, `P3` low |
| Title | Imperative, specific, one line |
| Context | Optional: issue/PR, owner, due date, dependency, note |
| Done date | Required for `[x]` items: `(YYYY-MM-DD)` |

Status is represented by the section. A task must appear in only one section.

## Operations

### Create

1. Confirm no canonical TODO exists.
2. Pick location (ask if ambiguous: shared/versioned or OpenCode-local).
3. Write the template from `references/format.md` with `Last updated` set to today.
4. Add only tasks the user asked for; do not invent backlog.

### Add

1. Check for duplicates by ID/title.
2. Assign next ID (`T-###`).
3. Choose section and priority; default new work to `## Next` / `P2` unless the user specifies otherwise.
4. Keep the line single-line and actionable.

### Update

1. Find by ID first, then exact/near title.
2. Change only requested fields.
3. Preserve unrelated tasks and ordering unless reprioritizing.

### Reprioritize / move

1. Change `P#` and/or move the task to the target section.
2. Keep ID, title, and history/context.
3. If blocked, add a short reason in context.

### Complete / cancel

1. Move task to `## Done`.
2. Mark `[x]` and append completion date `(YYYY-MM-DD)`.
3. For cancelled work, keep the task and add `cancelled:` reason in context; do not silently delete.

### Archive

When `## Done` becomes noisy, move old completed items to `TODO-archive.md` in the same directory, preserving IDs and dates. Leave a short note in `TODO.md` if needed.

## Review checklist

- [ ] Canonical file chosen; no duplicate lists.
- [ ] Every task has unique ID and valid priority.
- [ ] No task appears in multiple sections.
- [ ] Open tasks are `[ ]`; done tasks are `[x]` with date.
- [ ] Blocked tasks include reason/dependency.
- [ ] No secrets/PII/sensitive data.
- [ ] `Last updated` refreshed.
- [ ] `scripts/validate-todo.sh` passes (if available).

## Anti-patterns

- Multiple competing TODO files with no canonical owner.
- Vague tasks ("fix stuff", "improve backend").
- Reusing IDs or renumbering completed tasks.
- Deleting cancelled tasks without record.
- Tracking secrets, credentials, or private customer data.
- Using TODO as a dumping ground for full specs (link the spec instead).

## References

- `references/format.md` - canonical template and examples.
- `scripts/validate-todo.sh` - local format validator.
