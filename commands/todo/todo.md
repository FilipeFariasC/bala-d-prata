---
description: "Add a task under .opencode/todo/<status>/<priority>_<topic>.md with a stable ID, priority, section, and validation"
agent: dev
subagent: false
---

Add the following task to the project TODO tree using the `project-todo` skill.

Task: $ARGUMENTS

Follow these rules:
1. If the task is empty, ask for a one-line actionable title and stop without editing.
2. Use one Markdown file per task: `.opencode/todo/<status>/<priority>_<topic>.md`. Statuses are `backlog`, `next`, `in-progress`, `blocked`, `done`; priorities are `P0`–`P3`; the topic is a lowercase kebab slug derived from the title. The path is authoritative; never duplicate status, priority, or topic inside the file.
3. Parse explicit status, priority, topic, context, blocker, completion date, or outcome from the request. Default to `next` and `P2`. Honor `--topic`, `--context`, `--blocked-by`, `--completed`, and `--outcome` hints.
4. Require a blocker reason for `blocked`. For `done`, default `Completed` to today and `Outcome` to `completed` unless the user says cancelled.
5. Run `scripts/add-task.sh` from the loaded `project-todo` skill directory with the parsed values. It assigns the next stable `T-###` ID, creates directories, handles topic collisions, and writes the validated task file. Never overwrite an existing task.
6. If the request is to move, reprioritize, or complete an existing task, find it by ID and use `scripts/move-task.sh` instead of creating a duplicate.
7. If a legacy `TODO.md` exists and the task tree does not, recommend `scripts/migrate-todo.sh` to preserve IDs; do not silently create a parallel list.
8. Never write secrets, credentials, customer data, or PII.
9. Run `scripts/validate-todo.sh .opencode/todo` and fix all findings before reporting.
10. Do not commit, push, or modify unrelated files.

Report the file path, task ID, status/priority/topic, and validation result.
