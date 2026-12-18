# Workflow and lifecycle

OpenSpec's intended loop is:

```text
explore -> propose -> review -> apply -> verify -> archive
```

Use OpenSpec's official skills. Bala skills add quality gates and specialist
routing.

## Explore

Use `openspec-explore` to understand a problem before proposing a change. It is
read-only by default. For Bala-dependent policy, also load:

- `core-design-values` and `engineering-practices`;
- `privacy` for data-bearing designs;
- `dba` for data-model changes;
- `sysadmin` for infrastructure implications.

## Propose

Use `openspec-propose` to create a change folder under `openspec/changes/`.
The change contains:

- `proposal.md`
- `specs/`
- `design.md` when needed
- `tasks.md`

Review before implementation:

- Is the problem and scope correct?
- Are requirements testable and complete?
- Are scenarios explicit?
- Are non-goals recorded?
- Is rollback or migration considered?

## Apply

Use OpenSpec's official `openspec-apply-change` workflow. Bala does not replace
it.

Before implementation, load:

- project `AGENTS.md` and instructions;
- `dev` for risk assessment and implementation policy;
- `testing` for acceptance criteria and verification;
- `documentation` for documentation obligations;
- `dba`, `privacy`, `sec`, or `sysadmin` when relevant.

Keep `tasks.md` truthful. Check off only completed tasks. Do not archive an
incomplete change unless the owner explicitly accepts residual work.

## Verify

Use OpenSpec's optional `openspec-verify-change` profile or equivalent review
workflow. In addition:

- run project tests;
- run `openspec validate --all`;
- run linters/formatters/security scans per project policy;
- verify documentation, observability, rollback, and privacy controls;
- confirm OpenSpec deltas match shipped behavior.

## Archive

Use OpenSpec's official `openspec-archive-change` workflow. Archiving updates
main specs and moves the change to the archive.

Before archive:

- tasks complete or explicitly accepted;
- tests and validation pass;
- documentation updated;
- specialist reviews complete when applicable;
- implementation committed separately from OpenSpec skill updates.

## Relationship to Bala workflows

| OpenSpec stage | Bala role |
|---|---|
| Explore | Specialist skills advise; `ama`, `arch`, `spec` remain available. |
| Propose | Requirements and scope review; no implementation. |
| Apply | `dev` and domain skills guide implementation quality. |
| Verify | `testing`, `quality-assurance`, and specialist checks. |
| Archive | Documentation/versioning/release discipline. |

Do not merge OpenSpec and Bala task lists. They serve different purposes.
