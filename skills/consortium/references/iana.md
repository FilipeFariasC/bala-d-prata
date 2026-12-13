# IANA

## Scope

IANA operates registries and coordinates assigned values used by Internet
protocols. Software-relevant registries include:

- Media types and content types.
- URI schemes.
- Service names and transport port numbers.
- HTTP field names and other protocol parameters.
- TLS, DNS, SMTP, and other protocol registries.
- Language subtags under BCP 47 processes.
- Root-zone management as an IANA function performed under ICANN arrangements.

IANA assigns and records values. The defining RFC or specification supplies the
semantics and registration policy.

## Authoritative sources

- IANA protocols and registries: <https://www.iana.org/protocols>
- Registry index: <https://www.iana.org/assignments>
- Media types: <https://www.iana.org/assignments/media-types/media-types.xhtml>
- URI schemes: <https://www.iana.org/assignments/uri-schemes/uri-schemes.xhtml>
- Service names and ports: <https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml>
- Language subtag registry: <https://www.iana.org/assignments/language-subtag-registry/language-subtag-registry>

Use the registry entry plus its defining specification. A registry entry alone
does not define wire behavior.

## Publication and status model

Registry entries are created under registration procedures defined by a
specification. Procedures can require expert review, specification required,
IETF review, or designation by an organization. Entries can be current,
deprecated, reserved, historical, or removed.

Check:

- exact registry and assigned value;
- registration status and date;
- defining RFC or specification;
- registration policy and contact where relevant;
- whether the value is standard, vendor-specific, or private-use.

## Version and citation rules

Cite:

```text
IANA <registry name>, <assigned value>, status, retrieved <date>, defining
specification.
```

For media types, include the exact type/subtype and parameters. For ports,
include transport protocol (TCP/UDP/SCTP). For URI schemes, include whether the
scheme is permanent or provisional where the registry distinguishes them.

## Common mistakes

- Treating registration as proof of implementation support.
- Treating a registry as the normative protocol specification.
- Inventing unregistered media types, schemes, ports, or fields for public
  interfaces.
- Using a private-use value where a registered value is required.
- Assuming registered names are case-insensitive when the registry and
  specification say otherwise.
- Treating the language subtag registry as the entire BCP 47 rule set.
- Confusing IANA registry management with ICANN domain policy.

## Cross-body relationships

- IETF RFCs define the protocols and often create IANA registries.
- ICANN oversees policy for the DNS root and domain-name system; IANA performs
  root-zone management functions under that arrangement.
- W3C and WHATWG specifications reference media types, URI schemes, and HTTP
  fields registered with IANA.
- Unicode and CLDR locale identifiers interact with BCP 47 language tags.
- Ecma and OASIS specifications can reference registered values without owning
  the registry.

## Related skills

- `http` — HTTP fields, media types, caching, and status semantics.
- `rest` — media types and content negotiation in API contracts.
- `web-frontend` — registered URL schemes and browser handling.
- `network` — ports, service names, DNS, and protocol parameters.
- `identity-auth-architect` — registered claims, algorithms, and protocol
  identifiers where applicable.
