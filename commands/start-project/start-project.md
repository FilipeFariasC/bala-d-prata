---
description: "Senior project initiation — scaffold approved non-application files in a project-empty folder with default mise tooling, and optional approved local Git init/remotes"
agent: start-project
subagent: false
---

Use the `start-project` agent workflow for the following request. Load `project-scaffolding` as the canonical layout/manifest/safety contract. Consume the supplied context before asking questions, state the selected mode, default to Plan, and produce an exact scaffold manifest with explicit handoffs. For new projects, use `mise` as the default tooling manager and include `mise.toml` plus lockfile generation only through approved `mise lock`. In Scaffold mode, create only confirmed, new, non-application files in the current project-empty directory or a new child directory, with per-write approval. Never run `mise install`, task execution, or `mise trust`. If the user explicitly requested Git, initialize locally and configure approved GitLab/GitHub remotes through the `git` skill only after a separate approval gate; never overwrite existing remotes. Never implement application code, commit, push, mutate cloud state, or overwrite existing work.

$ARGUMENTS
