# Draw.io

## Purpose

Draw.io (diagrams.net) is a general-purpose diagram editor for architecture, flow, network, and cloud diagrams. It is useful when a diagram needs manual layout, rich shape libraries, or non-technical collaborators.

## When to use

- Polished architecture or network diagrams that need manual layout
- Diagrams built from vendor shape libraries (AWS, Azure, GCP, integration)
- Collaborative editing with non-developers
- When Mermaid/D2 layout control is insufficient

Prefer diagram-as-code (Mermaid or D2) when the diagram lives in git and should be reviewed as source. Use Draw.io when manual layout or shape libraries matter more.

## Icon sources

- Extra sets: <https://icons.diagrams.net/> (1,081 icon sets with license and author per set)
- Built-in shapes: search the editor's shape panel
- Open a set directly in the editor:
  `https://app.diagrams.net/?splash=0&clibs=U<url-encoded library.xml>`
- Desktop app: download `library.xml`, then File → Open Library

This repository catalogs icon metadata in `config/diagram-icons.json`:

- `drawioLibraries`: every set with name, family, license, author, page URL, library URL, and open URL
- `icons`: per-icon entries (remote asset URLs) for architecture-relevant sets
- `topics`: topic → ordered candidate list; the first accessible candidate is the one used

Reference icons by URL; never commit icon files.

## Guidelines

- Keep one diagram per purpose; split large ones.
- Use a legend for icons and colors; never rely on color alone.
- Label services next to icons.
- Respect each set's license and attribution (shown on the set page).
- Keep the source file (`.drawio`) in the repo when possible; export SVG/PNG as a build artifact only if the project expects it.
- Alt text/caption in the surrounding Markdown.

## Local validation

There is no CLI for Draw.io rendering in this repository. Open the diagram in the editor, or validate the XML structure when the project has tooling. Report missing tools; do not install.

## Checklist

- [ ] Purpose and audience clear.
- [ ] Source (`.drawio`) committed or diagram documented.
- [ ] Legend for icons/colors.
- [ ] Alt text/caption provided.
- [ ] Icon licenses/attribution respected.
- [ ] Consistent with current system.

## Anti-patterns

- Screenshot-only diagrams with no source.
- Icon soup without labels or legend.
- Committing vendor icon files.
- Unlicensed icon redistribution.
