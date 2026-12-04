# Deprecation and Migration

## Purpose

Deprecation communicates intent to remove or change behavior. Migration helps consumers move safely.

## Lifecycle

1. **Announce:** document deprecation in changelog, docs, API/spec, and code comments/annotations.
2. **Provide alternative:** point to replacement with examples.
3. **Set timeline:** state when deprecated surface will be removed or behavior changed.
4. **Observe:** add metrics/logs for deprecated usage (where safe).
5. **Migrate:** provide step-by-step guide, tooling/scripts if helpful.
6. **Remove:** only after window and evidence; verify no critical usage.

## What to document

- What is deprecated and why.
- Replacement and migration steps.
- Timeline (date/version/milestone).
- Risk of not migrating.
- Support/compatibility during overlap.

## Communication

- Changelog entry (Deprecated/Removed sections).
- API docs/OpenAPI deprecation flags.
- Release notes for major changes.
- Direct notification for known high-impact consumers.

## Safety

- Do not break silently before timeline.
- Keep backward compatibility during overlap when feasible.
- For data migrations, prefer reversible steps.
- Document rollback if migration fails.

## Checklist

- [ ] Deprecated surface clearly marked.
- [ ] Migration guide written and tested.
- [ ] Timeline communicated.
- [ ] Usage visibility exists (logs/metrics or known consumers list).
- [ ] Removal only after window/evidence.