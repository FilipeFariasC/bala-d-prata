# Ecma

## Scope

Ecma International publishes specifications used across language runtimes and
document formats:

- **ECMA-262** — ECMAScript language specification.
- **ECMA-402** — ECMAScript internationalization API.
- **ECMA-404** — JSON data interchange syntax.
- **ECMA-335** — Common Language Infrastructure.
- **ECMA-376** — Office Open XML file formats.

Do not infer a language proposal's status from an implementation flag. Published
standards and TC39 proposals are different sources.

## Authoritative sources

- Ecma standards: <https://ecma-international.org/publications-and-standards/standards/>
- ECMAScript specification: <https://tc39.es/ecma262/>
- ECMA-402 specification: <https://tc39.es/ecma402/>
- TC39 proposals: <https://github.com/tc39/proposals>
- Test262 conformance suite: <https://github.com/tc39/test262>

Use the published Ecma standard for normative text and the TC39 repository for
proposal status.

## Publication and status model

Ecma standards are published in editions. ECMAScript receives an annual edition
after TC39 reaches consensus on proposals. TC39 proposals have stages; a stage
number is maturity, not a published Ecma Standard. ISO/IEC may adopt Ecma
standards with separate identifiers.

Check:

- standard number and edition/year;
- normative optional features and host-defined behavior;
- ECMA-262 edition and ECMA-402 version;
- proposal stage when discussing unreleased features;
- runtime support and flags;
- Test262 results for claimed language conformance.

## Version and citation rules

Cite:

```text
ECMA-262, <edition/year>, <clause>, URL, retrieval date.
```

For JSON, cite ECMA-404 and the relevant IETF RFC when wire-format constraints
matter. For internationalization, cite ECMA-402 plus the Unicode/CLDR version
used by the runtime.

Record engine and runtime versions. Browser or Node.js behavior can differ even
when both claim ECMAScript conformance.

## Common mistakes

- Treating a stage-3 proposal as part of the annual standard.
- Assuming an engine's shipped feature matches the current editor's draft.
- Treating ECMA-404 JSON syntax as a complete protocol or schema.
- Assuming ECMA-402 locale output is stable across versions and platforms.
- Ignoring host-defined behavior in ECMAScript.
- Confusing ISO/IEC adoption with a different language dialect.

## Cross-body relationships

- WHATWG HTML defines the browser host environment for ECMAScript APIs.
- IETF RFC 8259 defines JSON for Internet protocols; ECMA-404 defines its
  syntax.
- Unicode and CLDR supply text and locale data behind ECMA-402 behavior.
- W3C accessibility and web API guidance depends on browser script behavior.
- IANA media type registries identify `application/json` and related types.

## Related skills

- `web-frontend` — browser JavaScript, DOM, and accessibility.
- `web-backend` — server-side runtime and API behavior.
- `node-package-manager` — Node.js versions and dependency reproducibility.
- `testing` — Test262, browser matrix, and locale regression tests.
- `versioning` — runtime and contract compatibility policy.
