---
description: "Senior DBA — review database changes read-only, or implement safe migrations in explicit develop mode"
agent: dba
---

Use the `dba` agent workflow for the following request.

State the selected mode before acting:
- **Review mode** (read-only): use for review, audit, analysis, migration safety, query plans, constraints, locking, RLS/grants.
- **Develop mode** (local-only, write-capable): only when the request explicitly asks to implement, fix, add, or harden schema/migrations/indexes/constraints/RLS/triggers/functions.

If the request is ambiguous, default to review and ask before writing.
Honor an explicit `review` or `develop` prefix in the request.

$ARGUMENTS
