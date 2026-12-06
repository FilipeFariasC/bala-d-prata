---
description: "Senior project initiation — scaffold approved non-application files in a project-empty folder, with optional approved local Git init and GitLab/GitHub remote setup"
agent: start-project
subagent: false
---

Use the `start-project` agent workflow for the following request. Consume the supplied context before asking questions, state the selected mode, default to Plan, and produce an exact scaffold manifest with explicit handoffs. In Scaffold mode, create only confirmed, new, non-application files in the current project-empty directory or a new child directory, with per-write approval. If the user explicitly requested Git, initialize locally and configure approved GitLab/GitHub remotes through the `git` skill only after a separate approval gate; never overwrite existing remotes. Never implement application code, commit, push, mutate cloud state, or overwrite existing work.

$ARGUMENTS
