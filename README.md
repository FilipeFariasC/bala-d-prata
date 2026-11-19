# Bala D. Prata

A tool-agnostic collection of **agents**, **plugins**, **policies**, **skills**, and
**tasks** that works across agentic coding tools such as Cursor, OpenCode, Claude
Code, Codex, Windsurf, Antigravity, and others.

The project keeps a single, portable source of truth and adapts it to each tool
through thin entry points (symlinks). Nothing is tied to a specific editor, CLI,
platform, or user.

## Design principles

- **Tool-agnostic source of truth.** All artifacts live under the canonical
  folders and use a portable format (Markdown with YAML frontmatter).
- **No vendor lock-in.** Each supported tool is opt-in via `setup.sh`; no tool is
  the default.
- **User-agnostic.** The project contains no assumptions about usernames,
  emails, hosts, or personal environment configuration.
- **Always in sync.** Tool entry points are symlinks into `integrations/<tool>/`,
  so edits to the canonical content are reflected immediately — no copies to
  maintain.
- **Whole-operation safety.** When re-applying, `setup.sh` asks once for the
  entire operation, preventing partial or conflicting changes.

## Repository layout

```text
.
├── agents/         # one subfolder per agent        -> agents/<name>/
├── plugins/        # one subfolder per plugin       -> plugins/<name>/
├── policies/       # one subfolder per policy       -> policies/<name>/
├── skills/         # one subfolder per skill        -> skills/<name>/
├── tasks/          # one subfolder per task         -> tasks/<name>/
├── integrations/   # per-tool adapters (entry points)
├── setup.sh        # POSIX setup script (one tool at a time)
├── LICENSE
└── README.md
```

### Artifact convention

Every new artifact gets its **own subfolder** inside its category. Each subfolder
holds a single definition file with portable YAML frontmatter, for example:

```text
skills/
└── example-skill/
    └── SKILL.md
```

```markdown
---
name: example-skill
description: One-line summary of what this artifact does.
version: 0.1.0
applies_to: [cursor, opencode, claude-code, codex, windsurf, antigravity]
---

# Example skill

Instructions, steps, and references go here.
```

Use the matching definition filename per category:

| Category   | Folder        | Definition file |
|------------|---------------|-----------------|
| Agents     | `agents/`     | `AGENT.md`      |
| Plugins    | `plugins/`    | `PLUGIN.md`     |
| Policies   | `policies/`   | `POLICY.md`     |
| Skills     | `skills/`     | `SKILL.md`      |
| Tasks      | `tasks/`      | `TASK.md`       |

## Setup

`setup.sh` configures the project for **one** tool by creating symlinks from the
tool's expected entry point to the matching adapter in `integrations/<tool>/`.

```sh
./setup.sh <tool>
```

Supported tools and aliases:

| Tool          | Aliases                                              |
|---------------|------------------------------------------------------|
| `cursor`      | `cursor`                                             |
| `opencode`    | `opencode`, `oc`                                     |
| `claude-code` | `claude-code`, `claude`, `claude_code`, `claudecode` |
| `codex`       | `codex`                                              |
| `windsurf`    | `windsurf`, `wind`                                   |
| `antigravity` | `antigravity`, `anti`, `ag`                          |

Entry points created per tool:

| Tool          | Entry point (symlink)      |
|---------------|----------------------------|
| `cursor`      | `.cursorrules`             |
| `opencode`    | `AGENTS.md`                |
| `claude-code` | `CLAUDE.md`                |
| `codex`       | `AGENTS.md`                |
| `windsurf`    | `.windsurfrules`           |
| `antigravity` | `.antigravity/rules.md`    |

### Behavior

- **Missing argument** → error, prints usage, exits non-zero.
- **Unknown tool or missing `integrations/<tool>`** → error, exits non-zero.
- **Existing entry point detected** → asks once, for the whole operation:
  `Continue and replace all? [y/N]`. Anything other than `y`/`Y` aborts without
  making changes.
- On success, entry points are symlinked to `integrations/<tool>/` and remain
  automatically up to date.

## License

BSD 3-Clause License. See [LICENSE](LICENSE).
