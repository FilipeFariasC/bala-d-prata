---
description: "Add a task to the canonical project TODO with stable ID, priority, section, and validation"
agent: dev
subagent: false
---

Add the following task to the project TODO using the `project-todo` skill.

Task: $ARGUMENTS

Follow these rules:
1. If the task is empty, ask for a one-line actionable title and stop without editing.
2. Read the skill's `references/format.md`, then discover the canonical TODO first: `TODO.md`, `.opencode/TODO.md`, `docs/TODO.md`, then `TODO/*.md`. If none exists, create `.opencode/TODO.md` from the skill's template. If more than one exists, report them and ask which is canonical; never create a parallel list.
3. Use `.opencode/TODO.md` for local/OpenCode-only tasks (it may be gitignored). If the user says shared, committed, or versioned, use root `TODO.md` and say why.
4. Honor an explicit priority (`P0`–`P3`) and section (`In progress`, `Next`, `Blocked`, `Backlog`). Default to `## Next` and `P2`.
5. Reject duplicates by ID/title and report the existing ID instead of adding.
6. Assign the next unused `T-###` ID; keep the task on one line; add context (issue/PR, owner, due date, blocker) only when supplied.
7. Update `Last updated: YYYY-MM-DD` to today.
8. Never write secrets, credentials, customer data, or PII.
9. Validate the file with the `project-todo` skill's `scripts/validate-todo.sh <file>` and fix format errors before reporting.
10. Do not commit, push, or modify unrelated files.

Report the file path, task ID, section/priority, exact added line, and validation result.
