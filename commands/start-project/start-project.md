---
description: "Senior project initiation — plan from available context, then scaffold only approved non-application files after explicit confirmation"
agent: start-project
subagent: false
---

Use the `start-project` agent workflow for the following request. Consume the supplied context before asking questions, state the selected mode, default to Plan, and produce an exact scaffold manifest with explicit handoffs. In Scaffold mode, create only confirmed, new, non-application files with per-write approval. Never implement application code, run shell commands, mutate VCS or cloud state, or overwrite existing work.

$ARGUMENTS
