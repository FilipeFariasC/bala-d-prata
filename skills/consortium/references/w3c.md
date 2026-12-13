# W3C

## Scope

The World Wide Web Consortium publishes specifications for the open web,
including:

- Web architecture, URIs, media types, and HTTP-related guidance.
- XML-family technologies, XML Schema, namespaces, XSLT, and XQuery.
- Accessibility: WCAG, ARIA, and related WAI guidance.
- Semantic web: RDF, OWL, SPARQL, and vocabularies.
- Web APIs and specifications that remain under W3C process.

W3C is not the publisher of the WHATWG HTML and DOM living standards. Check
which organization currently owns the specification.

## Authoritative sources

- W3C Technical Reports index: <https://www.w3.org/TR/>
- W3C standards index: <https://www.w3.org/standards/>
- Web Accessibility Initiative: <https://www.w3.org/WAI/>
- W3C process: <https://www.w3.org/Consortium/Process/>

Use the dated TR snapshot cited by the project, not an editor's draft or a
retired version, unless that is explicitly the target.

## Publication and status model

W3C documents progress through Working Draft, Candidate Recommendation,
Proposed Recommendation, and Recommendation. Other categories include Working
Group Notes, Group Notes, Interest Group Notes, and retired documents. Some
specifications are superseded by later Recommendations or moved to another
organization.

A Working Draft is not a Recommendation. A Note is informative unless another
contract makes it normative. A retired document can still matter for legacy
interoperability but must be labeled as such.

## Version and citation rules

Cite:

```text
W3C Recommendation <title>, <date>, <section>, URL, retrieval date.
```

For living or regularly updated guidance, use the dated snapshot or section
anchor. For accessibility conformance, record the claimed level, for example
WCAG 2.2 AA, and the exact success criteria tested.

## Common mistakes

- Citing an old W3C HTML Recommendation when the work targets a WHATWG living
  standard.
- Treating a Working Draft or Note as a stable requirement.
- Claiming WCAG conformance from an automated scan alone.
- Assuming ARIA fixes semantics that native elements already provide.
- Treating XML examples as schemas or schemas as process rules.
- Ignoring namespace rules and prefix binding in XML-based standards.

## Cross-body relationships

- WHATWG owns the main living HTML, DOM, Fetch, URL, and Streams specifications.
- IETF defines HTTP, TLS, URI, and email protocol semantics used by the web.
- Ecma defines ECMAScript; web specs define bindings and host behavior.
- IANA manages media types, URI schemes, and other registries referenced by web
  specifications.
- Unicode supplies text representation rules used by web content and browsers.
- OASIS and W3C both have XML-based enterprise specifications; check which body
  owns each profile.

## Related skills

- `web-frontend` — semantic HTML, CSS, accessibility, and browser behavior.
- `web-components` — custom elements, Shadow DOM, slots, and events.
- `pwa` — manifests, service workers, and installability.
- `soap-xml` — XML namespaces and WSDL/SOAP profiles.
- `testing` — browser and accessibility test evidence.
