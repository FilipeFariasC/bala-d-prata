# Native OpenSpec integration

OpenSpec is integrated as a **separate specification layer**, not as a copy of
Bala D. Prata's skills. This keeps both systems upgradeable and avoids duplicate
skill discovery.

## Official artifacts

OpenSpec creates and owns:

```text
openspec/
├── config.yaml
├── specs/
└── changes/
    └── archive/

.agents/skills/
├── openspec/
├── openspec-explore/
├── openspec-propose/
├── openspec-apply-change/
├── openspec-update-change/
├── openspec-sync-specs/
└── openspec-archive-change/
```

OpenSpec may also add optional workflows such as `openspec-verify-change` or
`openspec-bulk-archive-change` depending on the selected profile.

Bala D. Prata creates and owns:

```text
.opencode/
├── agents/
├── commands/
├── skills/
│   └── openspec-setup/
└── instructions/
```

## Why not copy OpenSpec skills?

- OpenSpec updates official skills through `openspec update`.
- Copying them into `.opencode/` creates duplicate skill discovery.
- Bala's installer should not manage files owned by another tool.
- OpenSpec's edit detection and update logic rely on its own file layout.
- Future OpenSpec versions may change workflow sets.

## Scope options

| Scope | Skills location | Use |
|---|---|---|
| Project (`--scope project`) | `.agents/skills/` | Team projects, reproducibility, hosted agents, code review. |
| Global (`--scope global`) | `~/.agents/skills/` | Personal use where no shared skill history is needed. |

Prefer project scope when teammates or CI consume the same workflows. Commit
`openspec/` and `.agents/skills/`. Do not commit `.opencode/` generated links;
those come from Bala's installer.

## OpenCode integration

OpenSpec supports OpenCode as a tool. Initialize with:

```sh
openspec init --scope project --tools opencode
```

This does not mean OpenSpec should write into `.opencode/`. It uses
`.agents/skills/` and its own `openspec/` tree. Bala's `.opencode/` remains the
OpenCode entry-point layer.

## Bala integration skill

`skills/openspec-setup` is Bala-owned. It:

- detects OpenSpec state;
- explains official setup commands;
- validates coexistence;
- guides update and upgrade decisions;
- routes implementation quality to Bala's existing skills.

It does not replace OpenSpec's official router or workflows.

## Upgrade independence

OpenSpec, Bala, and project code are versioned independently:

```sh
npm install --global @fission-ai/openspec@2.4.1
openspec update --dry-run
openspec update
```

Bala artifacts update through their own package or shell installer. Project code
updates through normal Git and CI. Never combine OpenSpec skill updates with
unrelated Bala or application changes.
