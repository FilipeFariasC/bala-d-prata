---
name: soap-xml
description: "Designs, implements, and audits SOAP/XML and WSDL services for legacy enterprise integrations and current B2B standards: WSDL/XSD contracts, SOAP 1.1/1.2 envelopes and faults, XML namespaces, WS-Security basics, XXE-safe XML parsing, MTOM, SOAP-to-REST gateways, and schema-first compatibility patterns. Use when authoring or reviewing WSDL contracts, SOAP endpoints, XML payloads, or enterprise integration gateways."
---

# SOAP and XML Services

Senior guidance for SOAP/XML services in legacy enterprise integrations and in
current B2B ecosystems. SOAP is not “dead”: it remains common in finance,
insurance, healthcare, government, telecom, and device management, often behind
modern gateways.

## Scope and boundaries

- This skill covers XML contracts and SOAP message semantics. Transport and
  network controls belong to `http`/HTTP standards and `network` when available;
  application boundaries, validation, and testing belong to `web-backend`.
- It is **not only legacy**: SOAP 1.2, WS-Security, MTOM, XML Signature, and
  domain XML standards are still active in modern regulated integrations.
- Apply repository rules: `core-design-values`, `engineering-practices`,
  `project-discipline`, `quality-assurance`, `docs`, `versioning`, `testing`,
  `security`, `privacy`.
- Treat WSDL/XSD as the public contract. Generate code from contract where
  practical; never hand-edit generated stubs.
- Prefer explicit, schema-validated, document/literal SOAP over loose XML.

## Operating contract

1. **Contract first.** Author XSD/WSDL, review compatibility, then generate or
   implement endpoints/clients.
2. **Know the version.** SOAP 1.1 and 1.2 differ in content type, headers, faults,
   and role semantics.
3. **Namespace deliberately.** Set target namespaces and element qualification
   explicitly; avoid accidental default-namespace drift.
4. **Fail safely.** Map faults to stable, documented codes; never leak stack
   traces, SQL, certificates, or internal endpoints.
5. **Harden XML parsing.** Disable DTDs/external entities, bound size/depth, and
   validate against schema at the boundary.
6. **Protect messages end to end.** Use TLS/mTLS plus WS-Security where
   message-level integrity, confidentiality, or non-repudiation is required.
7. **Replay-safeguard.** Use timestamps, nonces, and idempotency keys where
   messages can be retried.
8. **Bound attachments.** Prefer MTOM/XOP for binary; scan and limit attachments.
9. **Modernize around, not through, the SOAP core.** Use gateways, adapters, and
   strangler patterns instead of rewriting contracts casually.
10. **Audit with evidence.** Findings cite `file:line`, risk, minimal fix, and
    verification.

## Standards map

| Area | Relevant standard |
|---|---|
| SOAP envelopes | SOAP 1.1, SOAP 1.2 |
| Contract | WSDL 1.1 (widely deployed), WSDL 2.0, XML Schema 1.0/1.1 |
| Messaging | WS-Addressing, WS-Policy, MTOM/XOP |
| Security | WS-Security, XML Signature, XML Encryption, SAML 2.0 |
| Transport | SOAP over HTTP (also JMS and other bindings) |
| Domain XML | ISO 20022, FpML, ACORD, HL7 CDA, ONVIF, XAdES/eIDAS profiles |

Verify the exact profiles required by partners; “SOAP compliant” alone does not
define interoperability.

## WSDL and XSD contracts

- Prefer **document/literal wrapped** for interoperability. Avoid `rpc/encoded`
  in new work.
- WSDL separates contract into types (`xsd:schema`), abstract interface
  (`portType`/`interface`), binding (`soap:binding`), and service endpoints.
- Use `elementFormDefault="qualified"` deliberately and document it; mixed
  qualified/unqualified elements cause subtle interop failures.
- Define reusable fault types in XSD; do not describe faults only in prose.
- Keep WSDL stable: add optional elements, new operations, and new fault types;
  do not rename elements, change types, or alter meaning in place.
- Publish WSDL/XSD in a schema registry or version-controlled repository; run
  compatibility checks in CI.
- Avoid `xs:any` and wildcard bypasses unless the extension model requires
  them; validate what is accepted.
- Generate client/server stubs from versioned contracts and pin generator
  versions.

```xml
<wsdl:definitions targetNamespace="urn:example:orders:v2"
                  xmlns:wsdl="http://schemas.xmlsoap.org/wsdl/"
                  xmlns:soap="http://schemas.xmlsoap.org/wsdl/soap/"
                  xmlns:tns="urn:example:orders:v2">
  <wsdl:types>
    <xsd:schema targetNamespace="urn:example:orders:v2"
                elementFormDefault="qualified">
      <xsd:element name="getOrder" type="tns:getOrderType"/>
    </xsd:schema>
  </wsdl:types>
  <wsdl:portType name="OrderPort">
    <wsdl:operation name="GetOrder">
      <wsdl:input message="tns:getOrder"/>
      <wsdl:output message="tns:getOrderResponse"/>
      <wsdl:fault name="OrderFault" message="tns:orderFault"/>
    </wsdl:operation>
  </wsdl:portType>
</wsdl:definitions>
```

Details: `references/wsdl-and-schema.md`.

## SOAP envelopes

SOAP 1.1 uses `http://schemas.xmlsoap.org/soap/envelope/` and `text/xml`.
SOAP 1.2 uses `http://www.w3.org/2003/05/soap-envelope` and
`application/soap+xml`.

Structure:

- `Envelope` — root; optional `Header`; required `Body`.
- `Header` — out-of-band metadata: security tokens, addressing, correlation,
  routing. Headers can be marked `mustUnderstand="1"` / `"true"`.
- `Body` — the operation payload or fault.

SOAP 1.1 may use the `SOAPAction` HTTP header. SOAP 1.2 typically uses the
`action` parameter on `Content-Type` or WS-Addressing `Action`.

```http
POST /orders HTTP/1.1
Content-Type: application/soap+xml; charset=utf-8; action="urn:GetOrder"
```

```xml
<env:Envelope xmlns:env="http://www.w3.org/2003/05/soap-envelope"
              xmlns:ord="urn:example:orders:v2">
  <env:Header>
    <wsa:Action xmlns:wsa="http://www.w3.org/2005/08/addressing">
      urn:GetOrder
    </wsa:Action>
  </env:Header>
  <env:Body>
    <ord:getOrderRequest>
      <ord:orderId>ord_123</ord:orderId>
    </ord:getOrderRequest>
  </env:Body>
</env:Envelope>
```

Rules:

- Reject messages with the wrong envelope namespace; do not auto-correct.
- Process `mustUnderstand` headers or fail with a `MustUnderstand` fault.
- SOAP 1.1 uses `actor`; SOAP 1.2 uses `role` for targeted headers.
- Do not mix versions or namespace prefixes across envelope/body accidentally.
- Validate the body against the schema before dispatch.
- Keep operations idempotent where retries are possible.

Details: `references/soap-envelopes-and-faults.md`.

## XML namespaces

- Declare the `targetNamespace` in XSD/WSDL and document element qualification.
- Avoid relying on undeclared or default prefixes; prefixes are local aliases,
  not identity. Identity is the namespace URI plus local name.
- Validate QName values against expected namespaces; do not accept arbitrary
  prefixes from untrusted documents.
- Be cautious with namespace declarations in signatures and XPath: canonicalize
  correctly and bind explicitly.
- Reject duplicate attributes, conflicting namespace bindings, and malformed
  QNames at the boundary.
- Preserve namespace context when transforming XML; stripping namespaces can
  change meaning.

## SOAP faults

SOAP 1.1 fault children:

```xml
<soap:Fault>
  <faultcode>soap:Client</faultcode>
  <faultstring>Invalid order id</faultstring>
  <faultactor>urn:example:orders</faultactor>
  <detail>
    <ord:ValidationFault xmlns:ord="urn:example:orders:v2">
      <ord:field>orderId</ord:field>
    </ord:ValidationFault>
  </detail>
</soap:Fault>
```

SOAP 1.2 fault children:

```xml
<env:Fault>
  <env:Code>
    <env:Value>env:Sender</env:Value>
    <env:Subcode>
      <env:Value>ord:InvalidOrderId</env:Value>
    </env:Subcode>
  </env:Code>
  <env:Reason>
    <env:Text xml:lang="en">Invalid order id</env:Text>
  </env:Reason>
  <env:Node>urn:example:node</env:Node>
  <env:Role>urn:example:role</env:Role>
  <env:Detail>
    <ord:ValidationFault xmlns:ord="urn:example:orders:v2"/>
  </env:Detail>
</env:Fault>
```

- SOAP 1.1 standard codes: `VersionMismatch`, `MustUnderstand`, `Client`,
  `Server`.
- SOAP 1.2 standard codes: `VersionMismatch`, `MustUnderstand`, `DataEncodingUnknown`,
  `Sender`, `Receiver`.
- Define application subcodes/fault types in XSD; keep them stable.
- Map authn/authz, validation, not-found, conflict, and backend failure
  consistently; never use one generic fault for everything.
- Return safe details. Log correlation ids internally; do not include stack
  traces, connection strings, SQL, certificates, or hostnames.
- Document HTTP status mapping; SOAP servers often return `500` for faults,
  with some gateways using `400` for sender faults.

## WS-Security basics

Use WS-Security when protections must travel with the message across multiple
hops, or when partners require XML Signature/Encryption.

- Transport TLS/mTLS protects a hop; message security protects the message.
- `UsernameToken` may include username, password digest, nonce, and timestamp.
  Password digest is `Base64(SHA1(nonce + created + password))`; it is not a
  replacement for TLS or a password hash store.
- Cache nonces/timestamps within a bounded window to prevent replay; define
  allowed clock skew.
- Prefer certificates/SAML for stronger authentication and non-repudiation.
- Sign and encrypt only required elements; define algorithm suites and key
  management in WS-SecurityPolicy.
- Validate signatures against expected elements and schema, not arbitrary XPath;
  defend against signature wrapping attacks.
- Never log tokens, passwords, nonces, private keys, or full assertions.
- Apply timestamp freshness and revocation checks; rotate keys with overlap.

Details: `references/ws-security.md`.

## XML parsing hardening

XML is an active input format, not inert data.

Hardening checklist:

- Disable DTD processing and external entity resolution.
- Disable XInclude and external stylesheet resolution.
- Set entity expansion and element depth limits; reject entity declarations.
- Bound request size, decompressed size, attachment size, and processing time.
- Validate against a local, trusted XSD; never fetch schemas from message URLs.
- Use streaming parsers for large documents with bounded buffers.
- Reject unexpected encodings, duplicate attributes, malformed QNames, and
  oversized text nodes.
- Do not evaluate XSLT or XPath from untrusted input with privileged resolvers.
- Canonicalize with a defined algorithm when verifying signatures.

Examples:

```java
DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
factory.setXIncludeAware(false);
factory.setExpandEntityReferences(false);
```

```python
from defusedxml.ElementTree import fromstring

root = fromstring(payload, forbid_dtd=True, forbid_entities=True)
```

```csharp
var settings = new XmlReaderSettings {
    DtdProcessing = DtdProcessing.Prohibit,
    XmlResolver = null,
    MaxCharactersFromEntities = 0
};
```

Details: `references/xml-hardening.md`.

## MTOM and attachments

- Use MTOM/XOP for binary payloads; avoid large base64 blobs in the SOAP body.
- Limit attachment count, size, and total message size.
- Scan attachments for malware; store outside the webroot with generated names.
- Validate content types and XOP references; reject attachments not referenced by
  the body.
- Keep checksums/hashes for integrity where contracts require them.
- Prefer streaming transfer with bounded buffers.

## Modern patterns

SOAP/XML integrations today are often wrapped, not exposed raw.

| Pattern | Use | Boundary |
|---|---|---|
| Contract-first schema | Stable B2B interoperability | XSD/WSDL registry |
| Anti-corruption layer | Keep domain clean from vendor XML | Adapter/service |
| SOAP-to-REST facade | Modern clients over legacy capabilities | Gateway |
| Strangler fig | Incrementally replace SOAP services | Routing layer |
| Bulkhead/circuit breaker | Isolate slow legacy backends | Gateway/client |
| Idempotency key/retry | Safe replay and unreliable links | Message contract |
| Schema registry check | Compatible evolution | CI/deploy gate |
| Message-level security | Multi-hop integrity/non-repudiation | WS-Security |
| XML threat gateway | Central XXE/schema/attachment defense | Edge |
| Snapshot/resync | State recovery after failed exchanges | Application |

Modern context:

- SOAP 1.2 and WS-Security remain relevant in payments (ISO 20022), insurance
  (ACORD), capital markets (FpML), healthcare (HL7 CDA), device management
  (ONVIF), and e-signature (XAdES/eIDAS) ecosystems.
- API management platforms can expose SOAP operations as REST/JSON facades while
  keeping WSDL as the authoritative contract.
- OAuth 2.0/OIDC or mTLS at the edge can coexist with WS-Security; define which
  layer authenticates the caller and which protects the message.
- XML threat protection, schema validation, and rate limits should be enforced
  at gateways and servers, not only in clients.
- Prefer incremental modernization over rewriting established partner contracts.

## Anti-patterns

- Hand-editing generated WSDL stubs or letting code generation redefine the
  contract implicitly.
- `rpc/encoded`, ambiguous element qualification, or changing XSD types in
  place.
- Mixing SOAP 1.1 and 1.2 namespaces/content types.
- `mustUnderstand` headers ignored silently.
- Generic faults with raw exception details.
- DTD/external entity support left enabled in XML parsers.
- Password in plaintext `UsernameToken`, no nonce/timestamp replay defense.
- Large base64 attachments instead of MTOM.
- Treating SOAP as exactly-once without idempotency or replay protection.
- Exposing WSDL and fault details publicly without review.
- Rewriting legacy contracts instead of wrapping with adapters/facades.

## Audit checklist

- [ ] WSDL/XSD are versioned, generated-from, and compatibility-checked.
- [ ] Document/literal wrapped style used; element qualification documented.
- [ ] SOAP version, content type, action, and envelope namespace are correct.
- [ ] `mustUnderstand`, `actor`/`role`, and header processing are explicit.
- [ ] Faults are typed in XSD, stable, safe, and mapped to HTTP statuses.
- [ ] Namespaces, QNames, and prefix handling are explicit and validated.
- [ ] WS-Security tokens/signatures have replay, clock-skew, and key controls.
- [ ] XML parsers disable DTD/XXE/XInclude and bound size/depth/entities.
- [ ] Attachments use MTOM where appropriate with size and malware controls.
- [ ] Gateways/schema validators enforce contract and XML threat protection.
- [ ] Modern facade/adapter patterns isolate legacy contracts from domain code.
- [ ] No secrets, PII, tokens, or internal details in faults/logs/docs.
- [ ] Contract, security, parser, and replay tests exist.

## Audit output format

Findings must be grouped by **Blocking**, **Warning**, and **Suggestion**.
Each finding cites a file and line, explains risk and evidence, and gives the
smallest practical fix and verification.

```markdown
## Summary
Scope, WSDL/endpoints/XML parsers reviewed, and overall readiness.

## Findings

### [Blocking] Title
- File: `path/to/file:line`
- Risk: concrete security, interoperability, or availability impact.
- Evidence: WSDL, XSD, SOAP message, parser config, or test result.
- Minimal fix: smallest change that resolves the finding.
- Verification: command, contract test, or parser test proving the fix.

### [Warning] Title
- File: `path/to/file:line`
- Risk:
- Evidence:
- Minimal fix:
- Verification:

### [Suggestion] Title
- File: `path/to/file:line`
- Risk:
- Evidence:
- Minimal fix:
- Verification:

## Assumptions and open questions

## Validation performed
Commands, schema checks, security tests, and evidence.

## Residual risk
Accepted risk, owner, review date.
```

## Scripts

`scripts/check-soap-xml-skill.sh` is an offline structural check.

```sh
sh scripts/check-soap-xml-skill.sh
```

## References

- `references/wsdl-and-schema.md` — WSDL/XSD contract mechanics and evolution.
- `references/soap-envelopes-and-faults.md` — SOAP 1.1/1.2 envelopes, headers,
  faults, MTOM.
- `references/ws-security.md` — tokens, signatures, encryption, replay defense.
- `references/xml-hardening.md` — XXE, entity expansion, parser limits, schema
  validation.
- `references/modern-integration-patterns.md` — gateways, facades, domain XML
  standards, modernization.
- `web-backend`, `network`, `versioning`, `devsecops`, `testing` — supporting
  guidance.
