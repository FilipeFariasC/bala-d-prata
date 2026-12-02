# Project discipline

This rule defines the default change hygiene for any repository. Apply it only
when the repository does not require stricter standards; when it does, follow
the repository's standards instead. It complements the code rules and does not
authorize rewriting unrelated work.

- When the repository uses a VCS with a specific rule in this collection,
  ensure that rule is applied; it refines and takes precedence over these
  generic defaults.
- Keep changes atomic and focused: one commit per reasonable real change.
- Write messages that state the intent and the reason for the change, not only
  what changed.
- Verify before committing: run the project's checks/tests and review the final
  diff.
- Never commit secrets, credentials, generated artifacts, or local environment
  files; keep them ignored by the repository's ignore mechanism.
- Do not mix unrelated tasks in the same change.
- Synchronize with the shared source frequently and integrate small batches to
  limit conflicts.
- Resolve conflicts locally, verify after integration, and never discard
  someone else's work silently.
- Keep history clean and reviewable: avoid partial or broken changesets when a
  clean one is feasible.
- Respect the repository's existing conventions for naming, structure, and
  commit style.
