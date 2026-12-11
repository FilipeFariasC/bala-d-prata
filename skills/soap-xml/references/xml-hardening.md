# XML parsing hardening

XML parsers are part of the attack surface. Treat every document, schema,
signature, transform, and attachment as untrusted input.

## Threats

| Threat | Mechanism | Mitigation |
|---|---|---|
| XXE | External entities read local files or URLs | Disable DTD/entity resolution |
| Billion laughs | Nested entity expansion | Reject DTDs; bound expansion |
| Quadratic blowup | Repeated entity expansion | Reject entities; bound input |
| External schema fetch | `xsi:schemaLocation` points to attacker URL | Local trusted schemas only |
| XInclude | Includes external files | Disable XInclude |
| XSLT/XPath injection | Attacker-controlled stylesheet/expression | Reject or strictly allowlist |
| Decompression bomb | Compressed request expands hugely | Bound compressed and inflated size |
| Encoding attack | Unexpected/duplicate encodings | Explicit UTF-8, reject mismatch |
| Depth/size DoS | Deep nesting, huge text nodes | Depth/node/text limits |
| Mass assignment | XML maps into internal objects | Schema-allowlisted DTOs only |

## Parser configuration

Java / JAXP:

```java
DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
factory.setXIncludeAware(false);
factory.setExpandEntityReferences(false);
factory.setNamespaceAware(true);
```

Python:

```python
from defusedxml.ElementTree import fromstring

root = fromstring(payload, forbid_dtd=True, forbid_entities=True)
```

For `lxml`, use a parser with `resolve_entities=False`, `no_network=True`,
`load_dtd=False`, `huge_tree=False`, and `recover=False`.

.NET:

```csharp
var settings = new XmlReaderSettings {
    DtdProcessing = DtdProcessing.Prohibit,
    XmlResolver = null,
    MaxCharactersFromEntities = 0
};
```

Node.js: prefer a maintained XML library with explicit entity/DTD disablement;
verify the library defaults and version. Avoid ad-hoc regex parsing.

## Boundary rules

- Reject documents containing `<!DOCTYPE`, `<!ENTITY`, or external schema
  references unless a specific, reviewed protocol requires them.
- Resolve includes/imports only from pinned local artifacts.
- Set maximum request bytes, decompressed bytes, element depth, element count,
  attribute count, text node length, and attachment size.
- Use streaming parsers for large documents with bounded buffers.
- Validate against the expected XSD before business dispatch.
- Map parser errors to safe faults; never echo parser internals or file paths.
- Do not accept XML with unresolved entities or unexpected encodings.
- Canonicalize with a documented algorithm when verifying signatures.

## Safe validation

- Use local XSDs from the contract registry; do not honor
  `xsi:schemaLocation` from the message for validation.
- Validate both structure and semantic constraints that XSD can express.
- Keep a whitelist of allowed root elements and namespaces per endpoint.
- Reject unknown required namespace/version combinations.
- Avoid validating with a schema chosen by user input.

## Transforms and signatures

- Reject stylesheet XPath/XSLT supplied by clients unless the feature is
  explicitly designed for it and sandboxed.
- For XML Signature, allow only required canonicalization and transform
  algorithms; reject arbitrary XPath transforms.
- Verify the signed reference lands on the expected element; do not accept a
  duplicate “good” element elsewhere in the document.
- Bound canonicalization input size; canonicalization can be expensive.

## Testing

Include malicious fixtures in CI:

- external entity reading a local file or URL;
- nested entity expansion (billion laughs);
- oversized text node, deep nesting, many attributes;
- `xsi:schemaLocation` pointing to an external URL;
- XInclude and DTD variants;
- compression/attachment size bombs;
- signature wrapping and unexpected transforms;
- malformed QNames and duplicate attributes.

Assert: reject before business processing, safe fault, no secrets in logs, memory
stays bounded.

## Checklist

- [ ] DTDs, external entities, XInclude, and external schema fetch disabled.
- [ ] Size, depth, node, and attachment limits enforced.
- [ ] UTF-8/encoding behavior explicit and mismatches rejected.
- [ ] Local trusted XSD validation before dispatch.
- [ ] Streaming/bounded parsing for large documents.
- [ ] XSLT/XPath and signature transforms restricted.
- [ ] Malicious fixtures pass in CI.
