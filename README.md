# Bala D. Prata

A tool-agnostic collection of **agents**, **plugins**, **policies**, **skills**, and
**tasks** that works across agentic coding tools such as Cursor, OpenCode, Claude
Code, Codex, Windsurf, Antigravity, and others.

The project keeps a single, portable source of truth and adapts it to each tool
through thin entry points (symlinks). Nothing is tied to a specific editor, CLI,
platform, or user.

## Design principles

- **Tool-agnostic source of truth.** Artifacts live under the canonical folders
  and use portable formats, with skills following the open
  [Agent Skills](https://agentskills.io) standard.
- **No vendor lock-in.** Each supported tool is opt-in via `setup.sh`; no tool is
  the default.
- **User-agnostic.** The project contains no assumptions about usernames,
  emails, hosts, or personal environment configuration.
- **Symlink, never copy.** Every tool entry point is a relative symlink to the
  canonical artifact, so edits are reflected immediately and nothing is
  duplicated.
- **Whole-operation safety.** When re-applying, `setup.sh` asks once for the
  entire operation, preventing partial or conflicting changes.

## Repository layout

```text
.
├── agents/         # one subfolder per agent        -> agents/<name>/
├── commands/       # one subfolder per command      -> commands/<name>/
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
holds a single definition file:

| Category   | Folder        | Definition file |
|------------|---------------|-----------------|
| Agents     | `agents/`     | `AGENT.md`      |
| Commands   | `commands/`   | `COMMAND.md`    |
| Plugins    | `plugins/`    | `PLUGIN.md`     |
| Policies   | `policies/`   | `POLICY.md`     |
| Skills     | `skills/`     | `SKILL.md`      |
| Tasks      | `tasks/`      | `TASK.md`       |

Skills use the standard `SKILL.md` format with `name` and `description`
frontmatter:

```markdown
---
name: example-skill
description: What this skill does and when to use it.
---

Instructions, steps, and references go here.
```

## The `ama` skill

`ama` is a read-only Q&A agent that explores the codebase without making changes.
Its single source of truth is [`skills/ama/SKILL.md`](skills/ama/SKILL.md), written
in the Agent Skills standard:

```markdown
---
name: ama
description: "Read-only Q&A agent for exploring code. Use when the user asks questions about the codebase, wants explanations of how things work, or needs help debugging by reading files without making changes."
license: BSD-3-Clause
allowed-tools: Read Grep Glob
metadata:
  version: "1.0"
---

You are a read-only assistant. Your job is to answer questions about the
codebase, explain how things work, and help debug by reading files. You must
never suggest or attempt to modify files or run shell commands.
```

Every tool points to this one file. Nothing is copied.

The `/ama` command is a separate canonical artifact at
[`commands/ama/COMMAND.md`](commands/ama/COMMAND.md), tool-agnostic and also
symlinked:

```markdown
---
name: ama
description: "Read-only Q&A agent — explores code without making changes"
---

Follow the `ama` skill and answer: $ARGUMENTS
```

## Setup

`setup.sh` configures the project for **one** tool by creating relative symlinks
from the tool's expected entry points to the canonical artifacts.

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

Entry points created per tool (all symlinks):

| Tool          | Entry points |
|---------------|--------------|
| `cursor`      | `.cursor/skills/ama/SKILL.md`<br>`.cursor/commands/ama.md`<br>`.cursorrules` |
| `opencode`    | `.opencode/skills/ama/SKILL.md`<br>`.opencode/commands/ama.md`<br>`AGENTS.md` |
| `claude-code` | `.claude/skills/ama/SKILL.md`<br>`CLAUDE.md` |
| `codex`       | `.codex/skills/ama/SKILL.md`<br>`AGENTS.md` |
| `windsurf`    | `.windsurf/skills/ama/SKILL.md`<br>`.windsurf/workflows/ama.md`<br>`.windsurfrules` |
| `antigravity` | `.agents/skills/ama/SKILL.md`<br>`.agents/rules/ama.md` |

The skill entry points link to `skills/ama/SKILL.md`. Command entry points link to
the canonical `commands/ama/COMMAND.md`.

`.agents/skills/` is the Agent Skills location shared by Antigravity and OpenCode,
so a single `ama` skill serves both. Antigravity only loads rule files under
`.agents/rules/` that declare a `trigger` in their frontmatter.

### Behavior

- **Missing argument** → error, prints usage, exits non-zero.
- **Unknown tool or missing `integrations/<tool>`** → error, exits non-zero.
- **Existing entry point detected** → asks once, for the whole operation:
  `Continue and replace all? [y/N]`. Anything other than `y`/`Y` aborts without
  making changes.
- On success, entry points are relative symlinks to the canonical content and
  remain automatically up to date.

## License

BSD 3-Clause License. See [LICENSE](LICENSE).
