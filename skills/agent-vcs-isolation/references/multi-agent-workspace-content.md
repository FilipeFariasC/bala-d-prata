# Multi-agent workspace content changes

How parallel mutating agents stage content changes without racing each other.
Applies only when a run fans out into multiple mutating agents. A solo agent
with no fan-out may edit in place. Read-only agents never write and are outside
this protocol.

## Two content classes

| Class | Definition | Staging |
|---|---|---|
| VCS-tracked | Anything that will be committed, including new source files | Isolated VCS workspace (worktree/workspace) |
| Non-tracked | Output that will never be committed: reports, scratch, generated artifacts, copies merged later | Sibling local temp file |

The test is **change intent**, not the current git index: a new source file is
tracked content because it will be committed, even before `git add`.

## Tracked content: isolated workspace

- Create one workspace per mutating agent from the recorded base revision
  (`references/setup-core-logic.md`, `scripts/agent-workspace.sh`).
- Record base SHA, workspace path, branch/change ID, and owned paths in the
  delegation contract.
- One writer per file; disjoint owned paths per slice.
- Subagents produce local commits/diffs; the parent integrates sequentially.
  Never push or rebase shared branches from a slice workspace.

## Non-tracked content: local temp files

### Naming

Insert `.tmp` before the final extension, in the **same directory** as the
target:

| Target | Temp file |
|---|---|
| `poo.xml` | `poo.tmp.xml` |
| `docs/guide.md` | `docs/guide.tmp.md` |
| `Makefile` | `Makefile.tmp` |
| `.gitignore` | `.gitignore.tmp` |

Same directory keeps the later merge an atomic rename (no cross-filesystem
copy). Never stage or commit a temp file.

### Manifest

One JSON file per task at `.opencode/tmp/<task-id>.json` (already ignored via
`.opencode/`). Required fields per entry:

```json
{
  "version": 1,
  "task_id": "<task-id>",
  "base_revision": "<sha or null>",
  "entries": [
    {
      "owner": "<agent-id>",
      "target": "poo.xml",
      "temp": "poo.tmp.xml",
      "action": "replace | create | delete",
      "sha256": "<hash of the temp content>",
      "status": "pending | merged | abandoned"
    }
  ]
}
```

Rules:

- **One owner per target path.** Check the manifest before creating a temp
  file; a second writer for the same target must stop and report.
- Temp paths are unique per task and slice; derive them from the target so
  collisions are visible.
- Record `sha256` at write time so the merge can verify content integrity.
- Never put secrets, credentials, or `.env` content in a temp file or the
  manifest.

## Merge (parent only)

1. Confirm no writer is still active for the target.
2. Verify the target still matches the recorded base (hash or revision); for
   `create`, verify the target is absent.
3. Verify the temp file matches its manifest `sha256`.
4. Apply in order: `mv "<target>.tmp.<ext>" "<target>"` (atomic rename) or
   the recorded `create`/`delete` action.
5. Run the relevant checks/tests.
6. Set the entry to `merged` (or remove it) and record the evidence.

Never merge without base verification: it can silently overwrite another
agent's work.

## Cleanup and verification

- After merge or abandonment: delete remaining temp files, prune manifest
  entries, remove worktrees/branches, and verify a clean tree.
- Fail the run when leftover temp files exist:

```sh
leftovers=$(git status --porcelain | awk '{print $2}' | grep -E '\.tmp(\.[^/]*)?$' || true)
[ -z "$leftovers" ] || { printf 'leftover temp files:\n%s\n' "$leftovers" >&2; exit 1; }
```

- Manifest files under `.opencode/tmp/` are ignored and do not trip the check.

## Anti-patterns

- Editing `poo.xml` directly and "remembering" the original for a later merge.
- Two agents writing the same target or the same temp path.
- Temp files in another directory or another filesystem.
- Committing or staging `*.tmp.*` files.
- Secrets, tokens, or personal data in temp files or manifests.
- Merging before verifying the base, or merging another agent's slice.
- Treating a worktree as a shared scratchpad between writers.

## Review checklist

- [ ] Run actually has multiple mutating agents (otherwise no protocol).
- [ ] Every tracked change is in an isolated workspace with a recorded base.
- [ ] Non-tracked output uses sibling `.tmp` files registered in the manifest.
- [ ] One owner per target; temp hashes recorded.
- [ ] Merge verified the base, applied atomically, and reran checks.
- [ ] No leftover temp files; worktrees/branches cleaned up.
- [ ] No secrets or personal data staged.
