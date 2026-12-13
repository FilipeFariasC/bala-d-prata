---
name: consortium
description: "Selects, interprets, and applies standards, patterns, and good practices when designing, implementing, migrating, or auditing software architectures, APIs, protocols, data formats, identifiers, and code. Resolves IEEE, W3C, WHATWG, IETF RFC/draft, OASIS, OMG, Ecma, Unicode, IANA, and ICANN guidance by status, version, compatibility, security, privacy, accessibility, internationalization, and interoperability. Use for standards selection, conformance review, contract design, migration/deprecation planning, and evidence-based architecture audits."
---

# Consortium: Standards Selection and Conformance

Senior guidance for selecting and applying authoritative standards in software
engineering. This skill answers **which standard applies, which version, which
parts are normative, and how conformance will be proven**. It does not replace
technology-specific implementation skills.

Apply repository rules and `engineering-practices`, `core-design-values`,
`project-discipline`, `quality-assurance`, `documentation`, and `versioning`.
Use `http`, `rest`, `graphql`, `soap-xml`, `rpc`, `realtime-streams`, `bimi`,
`identity-auth-architect`, `shell`, `web-frontend`, `web-backend`, or
`design-patterns` when their detailed mechanics dominate.

## Scope and boundaries

- **Owns:** standards discovery, authority, status, versions, profiles,
  normative interpretation, cross-body conflict resolution, compatibility,
  and conformance evidence.
- **Does not own:** framework code, database schemas, product API design
  details, or a full reimplementation of protocol specifications.
- **Delegates:** transport mechanics to `http`; resource design to `rest`;
  GraphQL, SOAP, RPC, and realtime mechanics to their skills; API evolution to
  `versioning`; POSIX shell authoring to `shell`.
- Treat a standards body as a source of constraints and vocabulary, not as a
  guarantee that a design is secure, usable, or appropriate.
- Standards are evidence-backed inputs. Product requirements, law, contracts,
  threat models, and user needs can impose stricter rules.

## Operating contract

1. **Problem first.** Name the interoperability or conformance problem before
   selecting a standard or body.
2. **Use authoritative sources.** Prefer the issuing body's published text and
   registries over blogs, copied examples, or vendor summaries.
3. **Verify status and version.** Check publication status, edition,
   amendments, corrigenda, errata, and retrieval date. Record what was not
   verified offline.
4. **Separate normative from informative.** Apply `MUST`, `SHOULD`, `MAY`,
   definitions, and examples according to the specification's own rules.
5. **Resolve overlaps explicitly.** When bodies overlap, state which text
   governs which layer and why. Do not merge incompatible vocabularies.
6. **Keep compatibility visible.** Classify changes, preserve readers where
   required, and document migration or deprecation.
7. **Build conformance into the change.** Define observable behavior, tests,
   fixtures, and failure cases before claiming compliance.
8. **Include cross-cutting requirements.** Security, privacy, accessibility,
   internationalization, and operability are part of standards selection.
9. **Pin runtime behavior.** For living standards and evolving data, record
   the version or retrieval point used by browsers, runtimes, libraries, and
   test environments.
10. **Audit with evidence.** Findings cite the exact specification section and
    project location, then state impact, minimal fix, and verification.

## Standards-body map

| Body | Primary engineering surface | Reference |
|---|---|---|
| IEEE | POSIX, 802 networking, numeric and time standards | [IEEE](references/ieee.md) |
| W3C | Web architecture, XML-family specifications, accessibility, Semantic Web | [W3C](references/w3c.md) |
| WHATWG | Living HTML, DOM, Fetch, URL, Streams, Storage | [WHATWG](references/whatwg.md) |
| IETF | RFCs for Internet protocols, HTTP, TLS, DNS, email, URI, routing | [IETF](references/ietf.md) |
| OASIS | SAML, WS-Security, MQTT, AMQP, OData, UBL, XACML | [OASIS](references/oasis.md) |
| OMG | UML, BPMN, SysML, DDS, CORBA, MOF | [OMG](references/omg.md) |
| Ecma | ECMAScript, JSON, internationalization APIs, Office Open XML | [Ecma](references/ecma.md) |
| Unicode | Character encoding, normalization, segmentation, bidi, collation, CLDR | [Unicode](references/unicode.md) |
| IANA | Protocol parameter, media type, URI scheme, port and language subtag registries | [IANA](references/iana.md) |
| ICANN | Domain-name coordination, gTLD policy, IDN rules and registration policy | [ICANN](references/icann.md) |

Shared guidance:

- [Selection and conformance](references/selection-and-conformance.md)
- [Architecture and contracts](references/architecture-and-contracts.md)

## Selection workflow

1. **Frame the requirement.** What must interoperate, with whom, under which
   constraints, and what is out of scope?
2. **List candidate standards and profiles.** Include "no new standard" and
   existing project conventions.
3. **Check authority and status.** Use the relevant body reference. Verify
   current text, normative status, errata, and implementation support.
4. **Map layers.** Place each standard on an architecture layer: syntax,
   transport, application protocol, domain vocabulary, identifier, data
   representation, text processing, or policy.
5. **Resolve conflicts.** Prefer the narrower, more specific normative text
   for the layer; document where living-web, RFC, registry, and policy texts
   interact.
6. **Define the contract.** Record schemas, errors, extension points,
   compatibility rules, versions, and supported profiles.
7. **Prove conformance.** Add contract/interoperability tests, negative cases,
   version fixtures, and current-runtime checks.
8. **Review and record.** Cite sources, decisions, deviations, residual risk,
   and revisit triggers.

## Source authority rules

- Final standards and approved profiles outrank drafts and editor's copies.
- Normative text outrank examples, appendix notes, and informative guidance.
- An IETF RFC is not automatically an Internet Standard; check its status.
- An Internet-Draft is work in progress and can expire or change.
- A WHATWG living standard changes continuously; record retrieval date and
  section, not only a bare URL.
- A W3C Working Draft is not a Recommendation; check the document status.
- An IANA registry value is an assigned fact, not a protocol definition.
- ICANN policy is not an IETF protocol specification.
- Platform and browser support can lag standards; test the installed runtime.

## Decision record template

```markdown
## Standards decision: <name>

- **Problem:** interoperability or conformance requirement and scope.
- **Candidates:** standards, profiles, registries, and "no new standard".
- **Authority:** issuing body, document, section, version/status, retrieval
  date, and errata checked.
- **Decision:** selected standard, profile, and layer ownership.
- **Contract:** schemas, identifiers, errors, extensions, and compatibility.
- **Cross-cutting:** security, privacy, accessibility, internationalization,
  and operational limits.
- **Conformance:** tests, fixtures, negative cases, and expected evidence.
- **Deviations:** differences from the normative text and their rationale.
- **Residual risk:** unsupported features, unverified status, and revisit
  triggers.
```

## Review output format

```markdown
## Summary
Scope, standards identified, and overall conformance readiness.

## Findings
### [Severity] Title
- Evidence: specification section and project file/line.
- Impact: interoperability, compatibility, security, privacy, accessibility,
  internationalization, or operability risk.
- Recommendation: concrete change and tradeoff.
- Verification: test, fixture, command, or external check that proves the fix.

## Authority and status
Versions, document status, errata, and retrieval dates used.

## Alternatives considered
Why other standards or profiles were rejected.

## Residual risk
Unverified status, unsupported features, and owner/review date.
```

Severity: **Critical** (active conformance, security, or data-loss failure),
**High** (likely interoperability failure), **Medium** (degraded compatibility or
operability), **Low** (hygiene).

## Anti-patterns

- Citing a body name without a document, section, version, and status.
- Treating blogs, tutorials, or generated examples as normative text.
- Treating an RFC number, draft, or registry entry as synonymous with a final
  standard.
- Applying every `MUST` from every related standard without identifying the
  applicable profile and layer.
- Claiming conformance without negative or interoperability tests.
- Forcing a single body's vocabulary across another body's protocol layer.
- Ignoring browser/runtime version differences for living standards.
- Adding new identifiers, media types, or extensions without checking
  registries and collision risks.
- Inventing local extensions where a standard extension point exists.
- Confusing legal/domain policy with wire protocol requirements.

## Check

`scripts/check-consortium.sh` is an offline structural check for the description,
frontmatter, links, body coverage, and reference sections.

```sh
sh skills/consortium/scripts/check-consortium.sh
```

## References

- [Selection and conformance](references/selection-and-conformance.md)
- [Architecture and contracts](references/architecture-and-contracts.md)
- [IEEE](references/ieee.md)
- [W3C](references/w3c.md)
- [WHATWG](references/whatwg.md)
- [IETF](references/ietf.md)
- [OASIS](references/oasis.md)
- [OMG](references/omg.md)
- [Ecma](references/ecma.md)
- [Unicode](references/unicode.md)
- [IANA](references/iana.md)
- [ICANN](references/icann.md)
