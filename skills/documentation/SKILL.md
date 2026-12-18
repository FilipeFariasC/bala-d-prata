---
name: documentation
description: "Senior documentation guidance for creating, reviewing, and maintaining project documentation: READMEs, technical specs, ADRs, runbooks, postmortems, API specs (OpenAPI/Swagger), changelogs, DoD/DoR, build/deploy guides, IaC documentation, and Mermaid/D2 diagrams. Use when writing or updating docs, choosing document structure, or keeping documentation accurate and consistent with code, operations, and delivery."
---

# Documentation

Senior guidance for producing and maintaining project documentation. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`.

## Relationship to rules

- `instructions/docs/AGENTS.md` defines **what must be documented** and the required patterns per change type.
- This skill defines **how to produce each artifact well**: structure, audience, examples, validation, ownership, and freshness.
- Use this skill when the task is documentation authoring, review, restructuring, or audit. Use domain skills for technical content that belongs to them.

## Operating contract

1. **Identify the artifact and audience.** Name the document type, primary readers, and the decision it supports.
2. **Establish the single source of truth.** Prefer docs-as-code near the code or process they describe. Do not duplicate canonical content; link to it.
3. **Derive from reality.** Base content on code, configs, tests, AC, incidents, and decisions. Do not guess.
4. **Keep it minimal and scannable.** Use short sections, headings, lists, and examples. Remove stale content.
5. **Validate locally.** Check links, commands, examples, schemas, and diagrams with available tools. Do not run network link checks by default.
6. **Assign ownership and freshness.** State owner or maintainer and a review/expiry expectation when operationally relevant.
7. **Protect sensitive information.** No secrets, tokens, PII, customer data, or unnecessary incident details. Follow `engineering-practices` security rules.
8. **Report evidence.** Record what was verified and what was not.

## Artifact selection

| Artifact | Reference | Use when |
|---|---|---|
| README | `references/readme.md` | Project/service/library/CLI entry point, setup, usage, troubleshooting |
| Technical spec | `references/technical-spec.md` | Design for a feature/change before or during implementation |
| ADR | `references/adr.md` | Recording an architectural or technical decision and its consequences |
| Changelog | `references/changelog.md` | Release-facing history of user-visible or operationally relevant changes |
| Postmortem | `references/postmortem.md` | Blameless incident analysis with corrective actions |
| Runbook | `references/runbook.md` | Operational procedure to detect, verify, mitigate, or recover |
| API spec (OpenAPI/Swagger) | `references/api-spec.md` | Contract for HTTP APIs, client/server agreement, codegen, validation |
| IaC documentation | `references/iac-docs.md` | Documenting modules, inputs/outputs, usage, security, cost, state |
| Build/deploy guide | `references/build-deploy.md` | Developer/handoff guide for build, release, deploy, verify, rollback |
| DoD/DoR | `references/dod-dor.md` | Team/project checklists for readiness and completion |
| Diagrams | `references/diagrams.md` | Choosing diagram type, tool, placement, and maintenance |
| D2 | `references/d2.md` | Diagram-as-code with D2 |
| Mermaid | `references/mermaid.md` | Diagram-as-code with Mermaid |
| Draw.io | `references/drawio.md` | Editor-based diagrams with vendor icon libraries |

## Universal principles

- **Diátaxis:** choose one mode per document: tutorial, how-to, reference, or explanation. Do not mix modes without clear separation.
- **Audience first:** state who the reader is and what they should be able to do after reading.
- **Structure:** use descriptive headings, short paragraphs, lists, and concrete examples.
- **Commands and examples:** prefer tested commands and copy-pasteable snippets. Show expected outcome when helpful.
- **Single source of truth:** link to canonical code/config/tests instead of copying them. If duplication is unavoidable, mark it and justify.
- **Versioning:** note applicability (versions, environments, date) when it matters.
- **Links:** use relative links in-repo. Avoid broken or orphaned references.
- **Accessibility:** meaningful headings, alt text for images/diagrams, readable tables, sufficient contrast. For i18n/RTL projects, document direction and translation ownership.
- **Security and privacy:** never document secrets. Redact sensitive values. For incidents, follow responsible disclosure and confidentiality.
- **Freshness:** remove or update stale docs. Prefer automation (generated inputs/outputs, schema renderers) where it reduces drift.
- **Documentation debt:** flag stale content, broken links, missing owners, undocumented decisions, and untested procedures.

Details: `references/principles.md`.

## Workflow

1. **Discover:** read the code, configs, CI, tests, existing docs, and related issues/ADRs/incidents.
2. **Outline:** confirm artifact type, audience, sections, and source of truth.
3. **Draft:** write minimal, accurate content with examples and links.
4. **Validate:** run local checks for links, lint, schema, diagrams, and command sanity where possible.
5. **Review:** verify accuracy, completeness, freshness, security, and ownership.
6. **Publish:** place in the agreed location; update indexes/links.
7. **Maintain:** update in the same change as code/process changes; record follow-ups.

## Local validation

Use project-defined commands when available. Common tools (report missing tools; do not install):

| Area | Tools | Notes |
|---|---|---|
| Markdown | `markdownlint`, `vale`, `lychee`, `markdown-link-check` | No network link checks by default |
| OpenAPI/Swagger | `spectral`, `redocly`, `swagger-cli` | Validate and lint specs |
| Diagrams | `d2`, `mmdc` (Mermaid CLI) | Render/validate locally |
| IaC docs | `terraform-docs` | Generate/update module docs where adopted |
| Changelog | `git-cliff`, `release-please`, `changesets` | Follow project tooling |

Audit inventory: run `scripts/audit-docs.sh .` to list docs, diagrams, configs, and tooling presence (read-only).

## Anti-patterns

- Documentation dump with no audience or structure.
- Stale README that contradicts setup or commands.
- Implementation diary instead of decision/spec/runbook.
- Undocumented decisions for non-trivial changes.
- Diagrams without source files or regeneration steps.
- API spec drift from implementation or tests.
- Untested runbooks with unsafe or incomplete commands.
- Postmortems without owned, tracked corrective actions.
- Changelog written as raw commit log.
- DoD/DoR used as checkbox theater with no enforcement.

## Cross-references

- `docs` instruction: required documentation by change type.
- `quality-assurance`: evidence, review, risk notes.
- `testing`: AC traceability and test evidence for docs that claim coverage.
- `git`: changelog and commit conventions.
- `devsecops`: incident response, secrets handling, compliance evidence.
- `incident`: outage triage, RCA, evidence preservation, and postmortem analysis quality.
- `infrastructure-as-code`: IaC module/state details to document.
- `ci-cd-security` / `sysadmin`: pipeline and deploy mechanics to document.

## References

- `references/principles.md`
- `references/readme.md`
- `references/technical-spec.md`
- `references/adr.md`
- `references/changelog.md`
- `references/postmortem.md`
- `references/runbook.md`
- `references/api-spec.md`
- `references/iac-docs.md`
- `references/build-deploy.md`
- `references/dod-dor.md`
- `references/diagrams.md`
- `references/d2.md`
- `references/mermaid.md`
