# Selection and conformance

This reference defines how to choose, read, and verify standards before
applying them. It is deliberately independent of any one standards body.

## Source hierarchy

Use this order unless a law, contract, or product requirement defines another:

1. **Applicable final standard or approved profile.** Check version, edition,
   amendments, corrigenda, and errata.
2. **Normative annexes and normative references.** These can change the meaning
   of the main text.
3. **Registry values and assigned identifiers.** Authoritative for the value
   itself, not for protocol semantics.
4. **Formal body guidance and implementation reports.** Useful for intent, but
   not a substitute for normative text.
5. **Platform and runtime documentation.** Necessary for actual behavior and
   support limits.
6. **Third-party explanations.** Discovery only; never the sole basis for a
   conformance claim.

Record which level each decision came from. If the authoritative text was not
available offline, state that explicitly.

## Status classification

| Status | Meaning | Engineering treatment |
|---|---|---|
| Final standard / Recommendation / approved specification | Stable published text | Safe basis for conformance, subject to edition and errata |
| Internet Standard / BCP | IETF-designated mature or process-related document | Check its exact designation; not every RFC is an Internet Standard |
| Proposed or draft standard | Normative intent with possible changes | Use cautiously; document risk and version |
| Working Draft / Committee Specification | Work in progress or pre-final approval | Do not claim final conformance; track changes |
| Internet-Draft | Short-lived working document | Never treat as a stable standard |
| Living standard | Continuously updated, versionless text | Record section, retrieval date, and tested engine versions |
| Registry entry | Assigned value or delegation | Validate spelling and version; consult the defining specification for semantics |
| Withdrawn / obsolete / superseded | No longer current | Permit only for documented legacy interop |

A specification can be technically stable but unsupported by the target
runtime. Status and implementation support are separate checks.

## Reading normative text

- Apply RFC 2119/8179-style keywords only as the specification defines them.
- `MUST` and `REQUIRED` are conformance requirements; record how each relevant
  one is satisfied.
- `SHOULD` allows deviation only with a valid reason and documented impact.
- `MAY` is optional capability, not a requirement to implement.
- Examples and informative appendices illustrate but do not override normative
  clauses.
- Follow normative references; they can supply definitions, identifier syntax,
  or error semantics.
- Check ABNF, schemas, and grammar for exact syntax; do not rely on prose alone.
- Distinguish protocol requirements from implementation recommendations and
  security considerations.

## Profile and extension selection

- A profile narrows a standard for a particular use case; identify it before
  implementing.
- Prefer standard extension points over private fields or incompatible
  variants.
- Every extension needs a name, owner, version, syntax, error behavior, and
  fallback for peers that do not support it.
- Unknown fields should be handled according to the base specification, not by
  silent assumption.
- Keep capability negotiation explicit where the standard provides it.
- Avoid local changes that alter the meaning of existing fields or status
  codes.

## Conflict resolution

When two standards cover the same surface:

1. **Separate the layers.** Identify whether the conflict is syntax, transport,
   application semantics, identity, text processing, or policy.
2. **Find the normative reference chain.** One body may incorporate another's
   text by reference.
3. **Prefer the specific profile.** A narrower approved profile often governs
   the concrete use case.
4. **Respect the deployment boundary.** Browser APIs, wire protocols, server
   runtimes, and registries may legitimately differ.
5. **Document the ruling.** State which text governs each layer and why.
6. **Test both sides.** Interoperability failures often occur where standards
   overlap, not where they are identical.

Examples of common overlap:

- HTTP semantics (IETF) versus `fetch` and EventSource behavior (WHATWG).
- HTML conformance (WHATWG living standard) versus W3C-derived accessibility
  guidance and older Recommendations.
- XML syntax (W3C) versus SOAP and WS-* profiles (W3C/OASIS).
- Domain names (ICANN policy and IETF DNS protocol) versus IANA delegations and
  registries.
- ECMAScript language semantics (Ecma) versus Unicode text algorithms and
  browser locale data.

## Version and retrieval discipline

- Cite document title, body, section, version or RFC number, status, and
  retrieval date.
- For living standards, include the fetched date and, where available, a
  commit or edition identifier.
- Pin Unicode, CLDR, ICU, browser, and runtime versions when text behavior is
  part of the contract.
- Keep a copy of the exact normative text used for an audit when policy allows;
  otherwise record a stable URL and retrieval date.
- Re-check standards when dependencies, target platforms, or regulations
  change.

## Conformance evidence

| Evidence | Use |
|---|---|
| Contract tests | Prove documented request/response or schema behavior |
| Schema validation | Prove syntactic and structural conformance |
| Reference examples | Prove compatibility with published cases; never sufficient alone |
| Negative tests | Prove rejection of malformed, unknown, or forbidden inputs |
| Interoperability tests | Prove behavior with independent implementations |
| Version fixtures | Prove old and new peers or payloads remain compatible |
| Runtime matrix | Prove behavior in supported browsers, libraries, or platforms |
| Registry checks | Prove assigned values, media types, ports, or identifiers are valid |

Claim only what was tested. Distinguish "conforms to section X of version Y"
from "works with implementation Z".

## Decision record requirements

A standards decision is incomplete without:

- exact source citation and status;
- selected profile and layer ownership;
- compatibility and deprecation policy;
- cross-cutting security, privacy, accessibility, and internationalization
  decisions;
- tests and fixtures proving conformance;
- deviations and residual risks;
- owner and revisit trigger.

## Review checklist

- [ ] Problem and scope are stated.
- [ ] Applicable body, document, section, and status are cited.
- [ ] Normative versus informative text is identified.
- [ ] Version, edition, errata, and retrieval date are recorded.
- [ ] Profile and extension points are chosen explicitly.
- [ ] Cross-body conflicts are resolved by layer.
- [ ] Compatibility and migration rules are defined.
- [ ] Security, privacy, accessibility, and internationalization are covered.
- [ ] Positive, negative, version, and interoperability tests exist.
- [ ] Claims match the evidence actually collected.
