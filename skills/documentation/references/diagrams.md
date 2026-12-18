# Diagrams

## Purpose

Diagrams communicate structure, flow, and relationships. They should clarify, not decorate. Prefer diagram-as-code for versioning and review.

## When to use

- Architecture, data flow, sequence, state, deployment, ER, incident timeline
- When text alone is ambiguous or slow to scan

## Tool choice

| Tool | Use when | Strengths | Limits |
|---|---|---|---|
| D2 | Architecture, system/context, deployment, ER-like views | Layout control, readable source, good for polished diagrams | Less common in Markdown renderers |
| Mermaid | Flowchart, sequence, state, class, ER, Gantt in Markdown | Native in many Markdown platforms | Layout/control can be limited for complex diagrams |
| Draw.io | Polished architecture/network diagrams, vendor shape libraries, collaborative editing | Manual layout, rich icon sets, editor ecosystem | Binary-ish source (`.drawio` XML), not Markdown-native |

See `references/d2.md`, `references/mermaid.md`, and `references/drawio.md`.

## Guidelines

- **Source of truth:** keep diagram source in repo (`.d2`, `.mmd`, or Markdown fence).
- **Name and place:** near related doc/spec; clear filename.
- **Scope:** one diagram, one purpose. Split complex diagrams.
- **Labels:** clear node names, directional arrows, legends only when needed.
- **Accessibility:** alt text/caption; do not rely on color alone.
- **Maintenance:** update with code/design changes; remove stale diagrams.
- **Rendering:** document how to render locally/CI if not obvious.

## Checklist

- [ ] Diagram has clear purpose and audience.
- [ ] Source file/fence committed.
- [ ] Labels readable; not overloaded.
- [ ] Alt text/caption provided.
- [ ] Renders/validates with available tooling.
- [ ] Consistent with current system.

## Anti-patterns

- Screenshot-only diagrams with no source.
- Overly complex "everything" diagram.
- Color-only meaning.
- Stale diagram contradicting code/spec.
