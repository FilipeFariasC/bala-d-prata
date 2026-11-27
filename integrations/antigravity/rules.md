---
trigger: model_decision
description: "Bala D. Prata project conventions: tool-agnostic canonical artifacts and the read-only ama skill."
---

# Bala D. Prata

This project is tool-agnostic. Read the canonical artifacts below before acting.

- Agents:   ./agents/
- Commands: ./commands/
- Plugins:  ./plugins/
- Policies: ./policies/
- Skills:   ./skills/
- Tasks:    ./tasks/

Each artifact lives in its own subfolder with a portable definition file
(AGENT.md, COMMAND.md, PLUGIN.md, POLICY.md, SKILL.md, or TASK.md) using YAML
frontmatter. Apply the relevant policies and follow the matching skill/task
instructions. Always follow the language policy in
`./policies/portugues-brasileiro/POLICY.md`.

For read-only questions about the codebase, follow the `ama` skill in
`./skills/ama/SKILL.md`. Do not modify files or run shell commands when
answering.
