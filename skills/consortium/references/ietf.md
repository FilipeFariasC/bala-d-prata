# IETF

## Scope

The Internet Engineering Task Force develops open Internet standards published
as RFCs. Software-engineering surfaces include:

- HTTP semantics and message framing.
- TLS, DNS, SMTP, IMAP, and other network/email protocols.
- URI and URI template rules.
- IP routing, congestion control, and transport protocols.
- Security protocols, key exchange, and operational practices.
- BIMI and other application-layer mail specifications.

RFCs vary widely in status and purpose. Identify the exact document before
using it as a normative requirement.

## Authoritative sources

- RFC Editor: <https://www.rfc-editor.org/>
- IETF Datatracker: <https://datatracker.ietf.org/>
- IETF standards process: <https://www.ietf.org/standards/>
- RFC errata: <https://www.rfc-editor.org/errata.php>

Use the RFC Editor text for normative citation and Datatracker for status,
working-group history, and draft evolution.

## Publication and status model

RFC streams include IETF, IRTF, IAB, and independent submissions. Within the
IETF stream, documents can be Standards Track, Best Current Practice,
Experimental, Informational, or Historic. Internet-Drafts expire after a short
lifetime and are not standards.

Check:

- RFC number and title;
- standards-track status or BCP number;
- `Updates`, `Obsoletes`, and `Obsoleted by` relationships;
- errata and their disposition;
- whether a later RFC or BCP changes operational requirements.

An Internet-Draft can be technically influential but must not be cited as a
final requirement without labeling its status.

## Version and citation rules

Cite:

```text
RFC <number>, <title>, <section>, status, published date, errata checked date.
```

For drafts:

```text
draft-<name>-<version>, <section>, expiry date, retrieval date.
```

State when a draft is being implemented experimentally. Track successor drafts
and final RFCs.

## Common mistakes

- Treating every RFC as an Internet Standard.
- Citing an obsolete RFC when a later document updates it.
- Ignoring errata or assuming all reported errata are accepted.
- Treating an expired Internet-Draft as stable.
- Using RFC examples as normative syntax.
- Confusing IETF protocol definitions with IANA registries or ICANN policy.
- Assuming mailbox-provider behavior follows the RFC exactly.

## Cross-body relationships

- IANA maintains registries created by IETF RFCs.
- ICANN coordinates domain-name policy; IETF defines DNS protocol behavior.
- W3C and WHATWG define web APIs that use IETF HTTP, TLS, URI, and WebSocket
  protocols.
- Ecma defines ECMAScript; Fetch is a WHATWG API over IETF HTTP semantics.
- IEEE 802 supplies network layers beneath IETF IP protocols.
- BIMI uses IETF mail and DNS infrastructure plus external evidence/profile
  documents.

## Related skills

- `http` — production HTTP clients, servers, caching, headers, and failures.
- `network` — topology, routing, segmentation, and DNS operations.
- `bimi` — BIMI records, SVG Tiny PS, evidence, and rollout.
- `identity-auth-architect` — OAuth, OIDC, JWT, SAML, and identity protocols.
- `rpc` — gRPC and protobuf contract behavior over HTTP/2.
- `realtime-streams` — WebSocket framing, SSE, and streaming HTTP.
- `versioning` — protocol and contract compatibility policy.
