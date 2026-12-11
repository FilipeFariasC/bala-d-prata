# WSDL and XSD contracts

## Contract-first workflow

1. Model the domain messages and faults in XSD.
2. Compose the WSDL interface/binding/service around those types.
3. Review compatibility against the previous published version.
4. Generate stubs with a pinned tool version; do not hand-edit generated code.
5. Publish WSDL/XSD to a registry/versioned repository.
6. Test schema validity, sample messages, and contract compatibility in CI.

The WSDL/XSD is the contract. Framework-generated WSDL from annotations is
acceptable only if reviewed, versioned, and frozen for consumers.

## WSDL 1.1 structure

| Section | Purpose |
|---|---|
| `types` | XSD schemas for messages |
| `message` | Abstract message parts |
| `portType` | Abstract operations and fault definitions |
| `binding` | SOAP binding, style, transport, headers |
| `service` / `port` | Concrete endpoint address |

WSDL 2.0 separates `interface`, `binding`, and `service` more cleanly and is
worth considering for new greenfield SOAP, but WSDL 1.1 remains the dominant
interoperability target for partners and tooling.

Prefer `document/literal wrapped`:

- request/response are single wrapped elements;
- body elements are schema-validated;
- operations are unambiguous without RPC encoding hints.

Avoid `rpc/encoded`; it has weak interoperability and encoding ambiguity.

## XSD rules

- Set `targetNamespace` explicitly and document version in the namespace URI.
- Decide `elementFormDefault`. Use `qualified` unless partners require otherwise.
- Use `attributeFormDefault` deliberately.
- Define named complex types for reuse; avoid anonymous deeply nested types that
  cannot be evolved cleanly.
- Define fault types in XSD, not only in documentation.
- Use `xs:dateTime` with timezone; avoid locale-dependent date strings.
- Use `xs:decimal` for money, not `xs:double`.
- Represent optional data with `minOccurs="0"` and document null/missing
  semantics.
- Avoid `xs:any` except for explicitly supported extension points; validate
  accepted content.
- Avoid redesigning semantic meaning behind the same element names.

## Compatibility

Safe/additive changes:

- add optional elements or attributes with sensible defaults;
- add new operations or new fault types;
- add new enum values only if consumers tolerate unknown values;
- relax constraints where readers already accept the wider set.

Breaking changes:

- remove/rename elements or operations;
- change element/attribute types or meaning;
- narrow validation or nullability incompatibly;
- change namespace, target namespace, binding style, or endpoint semantics.

Version strategy:

- Prefer additive evolution within the same namespace.
- For breaking changes, publish a new namespace (for example
  `urn:example:orders:v2`) and a new WSDL/service port.
- Keep both versions running with overlap; deprecate the old one with a date.
- Record schema compatibility test results in CI.

## Imports and composition

- Use `xsd:import` for different namespaces; `xsd:include` for same-namespace
  composition.
- Resolve imports locally from pinned artifacts; never fetch schemas from
  untrusted URLs at runtime.
- Keep a dependency lock for schema modules and generator versions.
- Avoid circular imports; document the schema dependency graph.

## Testing

- Validate WSDL/XSD syntax with a local validator.
- Validate representative success and fault messages against schema.
- Run contract compatibility checks against the previous version.
- Test namespace/qualification variants explicitly.
- Keep golden messages under source control with stable hashes.

## Checklist

- [ ] Contract-first source of truth identified and versioned.
- [ ] Document/literal wrapped style used.
- [ ] Namespace and element qualification explicit.
- [ ] Fault types defined in XSD.
- [ ] Money/decimal/time types correct.
- [ ] Imports pinned/local; no runtime schema fetching.
- [ ] Generator versions pinned; generated code not hand-edited.
- [ ] Compatibility and golden message tests pass in CI.
