# Mermaid

## Purpose

Mermaid is a Markdown-friendly diagram-as-code format supported by many platforms. Good for flowcharts, sequences, state, and simple architecture diagrams.

## When to use

- Diagrams embedded in Markdown/README/ADR/spec
- Sequence, flowchart, state, ER, Gantt, journey diagrams
- When portability in Markdown renderers matters

## Basics

```mermaid
flowchart LR
  User --> API
  API --> DB[(Database)]
```

```mermaid
sequenceDiagram
  participant U as User
  participant A as API
  U->>A: POST /orders
  A-->>U: 201 Created
```

## Guidelines

- Keep diagrams small; split complex flows.
- Use participant aliases for readability.
- Prefer `flowchart`/`sequenceDiagram` etc. explicitly.
- Add caption/alt text in surrounding Markdown.
- Validate with Mermaid CLI (`mmdc`) when available.
- Be aware of renderer differences; keep syntax portable.

## Icons

Mermaid Chart supports icon packs via `icon: "pack:code"`: `fa:` (Font
Awesome), `aws:`, `azure:`, and `gcp:`. The supported set, codes, and remote
asset URLs are cataloged in `config/diagram-icons.json` under `topics` (ordered
candidates per topic; the first accessible candidate is the one used). Only
documented codes are listed: the full `aws:`/`azure:` code lists are not
published, so they are documented as formats only. See also
`skills/documentation/references/d2.md` and `drawio.md`.


## Local validation/render

```sh
mmdc -i diagram.mmd -o diagram.svg
```

Report if `mmdc` is missing; do not install.

## Checklist

- [ ] Source committed (fence or `.mmd`).
- [ ] Renders in target platform/tool.
- [ ] Labels readable.
- [ ] Alt text/caption provided.
- [ ] Complexity controlled.

## Anti-patterns

- Overloaded diagram with crossing arrows.
- Renderer-specific syntax without note.
- Diagram without source in Markdown.
