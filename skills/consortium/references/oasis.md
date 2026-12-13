# OASIS

## Scope

OASIS publishes interoperability specifications used in enterprise and B2B
systems, including:

- SAML for authentication and authorization assertions.
- WS-Security and related web-services security specifications.
- MQTT and AMQP messaging protocols.
- OData data-access protocol and vocabularies.
- UBL business documents.
- XACML authorization policy.
- TOSCA topology and orchestration models.
- CAP, CIQ, and other domain-specific vocabularies.

Select the exact OASIS standard and version; "OASIS standard" alone is not a
conformance target.

## Authoritative sources

- OASIS standards: <https://www.oasis-open.org/standards/>
- OASIS Committee Specifications and drafts: <https://docs.oasis-open.org/>
- OASIS technical committee pages: <https://www.oasis-open.org/committees/>

Use the approved specification package, normative schemas, errata, and related
namespace documents from the OASIS document repository.

## Publication and status model

OASIS documents can be Committee Specification Drafts, Committee
Specifications, or OASIS Standards. A Committee Specification can be approved
as an OASIS Standard. Specifications can be revised, amended, or withdrawn.
Non-OASIS drafts may remain widely implemented but must be labeled as such.

Check:

- exact title and version;
- approval date and status;
- OASIS Standard versus Committee Specification;
- normative schemas, WSDL/XSD files, and errata;
- related namespaces and normative references.

## Version and citation rules

Cite:

```text
OASIS <title> v<version>, <status>, <section>, <date>, URL, retrieval date.
```

For XML-based specifications, cite schema files and namespace URIs as well as
prose. Record which optional features and profiles are implemented.

For security specifications, pin algorithm suites, token profiles, and
canonicalization rules; interoperability depends on exact combinations.

## Common mistakes

- Treating a Committee Specification Draft as an approved OASIS Standard.
- Implementing prose while ignoring normative XSD/WSDL schemas.
- Assuming SAML, MQTT, or OData versions are interchangeable.
- Confusing XML namespace URIs with endpoint URLs.
- Treating an OASIS profile as identical to a W3C or IETF specification with
  similar vocabulary.
- Claiming security conformance without testing signatures, encryption,
  canonicalization, and rejection paths.

## Cross-body relationships

- W3C owns XML, XML Schema, SOAP envelope, and related core web-service
  specifications; OASIS profiles and extends many of them.
- IETF supplies HTTP, TLS, OAuth, and other transport/security building blocks.
- OMG specifications may model enterprise processes represented by OASIS
  languages.
- IANA registries can define assigned values referenced by OASIS protocols.
- Identity implementations span OASIS SAML and IETF OAuth/OIDC; keep their
  assertion and token models distinct.

## Related skills

- `identity-auth-architect` — SAML, OAuth, OIDC, and federation decisions.
- `soap-xml` — XML namespaces, WSDL/XSD, SOAP envelopes, and WS-Security.
- `rpc` — messaging and service-contract boundaries.
- `devsecops` — secure integration, least privilege, and threat modeling.
- `testing` — interoperability and negative security tests.
