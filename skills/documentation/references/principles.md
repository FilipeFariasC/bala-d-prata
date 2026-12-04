# Documentation Principles

## Audience and Diátaxis

Pick one primary mode per document:

| Mode | Purpose | Reader need | Example |
|---|---|---|---|
| Tutorial | Learn by doing | "Teach me" | Getting started guide |
| How-to | Solve a task | "Help me do X" | Runbook, build/deploy guide |
| Reference | Look up facts | "What is the exact detail?" | API spec, config reference |
| Explanation | Understand | "Why is it this way?" | ADR, technical spec rationale |

Do not blend modes without clear section boundaries.

## Docs-as-code

- Store docs in the repo, versioned with the change.
- Prefer plain text formats: Markdown, OpenAPI YAML/JSON, D2, Mermaid.
- Keep docs near the code or process they describe.
- Review docs in the same PR/MR as related changes.

## Single source of truth

- Link to canonical code/config/tests instead of copying.
- If generated docs exist, edit the source, not the output.
- If duplication is unavoidable, state the canonical source and add a sync check.

## Structure and style

- Start with purpose, audience, scope, and prerequisites.
- Use descriptive headings, short paragraphs, and lists.
- Prefer active voice and concrete examples.
- Put warnings before dangerous steps.
- Include expected outcomes for commands and procedures.

## Commands and examples

- Test commands locally when possible; record what was run.
- Use placeholders for secrets/IDs: `<TOKEN>`, `<PROJECT_ID>`.
- Show both command and expected result when useful.
- Mark environment-specific steps clearly.

## Versioning and freshness

- Note version, date, environment, or applicability when it matters.
- Mark deprecated docs and point to replacements.
- Supersede decisions/docs explicitly; do not silently rewrite history where auditability matters.
- Define owner and review cadence for operational docs.

## Links and cross-references

- Use relative in-repo links.
- Check links locally; avoid network checks by default.
- Keep indexes/READMEs updated when adding docs.

## Accessibility and i18n

- Meaningful heading hierarchy; no heading level skips.
- Alt text for images/diagrams; do not rely on color alone.
- Tables should be readable and not overloaded.
- For i18n/RTL projects, document translation ownership, locale files, and directionality.

## Security and privacy

- Never include secrets, tokens, credentials, or private keys.
- Redact PII, customer data, internal endpoints as needed.
- Incident docs: follow confidentiality and responsible disclosure.
- Do not expose exploit details in public docs without remediation context.

## Documentation debt

Track and fix:

- Stale or contradictory docs
- Broken links and missing anchors
- Missing owners or review dates
- Undocumented decisions and procedures
- Untested runbooks or examples
- Diagrams/specs that drift from code
