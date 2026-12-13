# Architecture and contracts

This reference applies standards decisions to software architecture, APIs,
protocols, data formats, and code. It coordinates with existing repository
skills instead of duplicating their detailed rules.

## Architecture placement

Assign every standard or profile to a role before implementing it:

| Layer | Typical standards | Repository owner |
|---|---|---|
| Hardware/network | IEEE 802, POSIX interfaces | `network`, `shell` where applicable |
| Transport and message semantics | IETF HTTP, TLS, DNS, email | `http`, `network` |
| API style and resources | REST, GraphQL, SOAP, RPC profiles | `rest`, `graphql`, `soap-xml`, `rpc` |
| Streaming and event delivery | WebSocket, SSE, streaming HTTP | `realtime-streams` |
| Data and schema | JSON/XML, Ecma and W3C specifications | API/domain skills |
| Text and identifiers | Unicode, IANA registries, ICANN policy | This skill plus local domain skills |
| Domain and process models | OMG UML/BPMN profiles, OASIS vocabularies | Architecture/design skills |
| Security and evidence | IETF/OASIS security specifications | `devsecops`, `identity-auth-architect` |
| Accessibility and web UI | W3C and WHATWG web standards | `web-frontend`, `pwa` |

Source dependencies must follow the dependency rule: inner policy does not
import outer delivery, storage, or framework types. A standards library belongs
at the boundary that speaks that standard.

## Contract definition

For any external boundary, define:

- stable identifier and canonical form;
- schema, grammar, or media type with version;
- required, optional, and forbidden fields;
- error shape and status mapping;
- extension points and unknown-field behavior;
- authentication and authorization requirements;
- ordering, idempotency, retry, and timeout semantics;
- maximum sizes and resource limits;
- privacy classification and redaction rules;
- compatibility and deprecation policy.

Contracts are testable artifacts. Documentation, schema, fixtures, and runtime
validation must agree.

## Compatibility rules

- Prefer additive, backward-compatible evolution.
- Never silently change the meaning of an existing field, identifier, status,
  or error.
- New enum values are breaking when readers are not required to tolerate
  unknowns.
- Use expand then migrate then contract for data and schema changes.
- Keep old and new readers working during the overlap window.
- Version identifiers, media types, or message envelopes when compatibility
  cannot be represented in-band.
- Provide migration steps and a removal date for deprecated capabilities.
- Test old producers against new consumers and new producers against old
  consumers.

See the `versioning` skill for schemes and release policy.

## Profile-driven implementation

1. Choose the smallest profile meeting the requirement.
2. Implement mandatory features first.
3. Mark optional features as explicit capabilities.
4. Reject unsupported required features clearly.
5. Keep private extensions out of the core model.
6. Add capability negotiation where the standard defines it.
7. Record which optional features are supported in public documentation.

Do not implement an entire broad specification when only one profile is needed.
Do not call a partial implementation "fully conformant".

## Security, privacy, and safety

- Validate input at boundaries; trust only internal invariants.
- Use safe parsers that disable external entities, unsafe DTD processing, and
  unexpected network fetches unless explicitly required.
- Bound message size, nesting depth, decompression ratio, header count, and
  processing time.
- Encode output for its context; do not concatenate untrusted data into
  protocols, paths, queries, headers, or markup.
- Authenticate and authorize each boundary; do not rely on obscurity or
  registry membership.
- Never place secrets, tokens, or personal data in URLs, logs, identifiers,
  or error messages.
- Minimize retained data and define deletion behavior.
- Test malformed input, ambiguous encodings, duplicated fields, unknown
  versions, and downgrade attempts.

## Accessibility and internationalization

- Treat accessibility requirements as conformance requirements for user-facing
  systems, not as optional polish.
- Choose semantic markup and ARIA only according to the applicable web
  specification and tested platform behavior.
- Validate locale, language tags, text direction, normalization, segmentation,
  and collation with the intended runtime data.
- Do not assume byte order, character order, case rules, or date formats from
  the source language.
- Pin Unicode/CLDR/ICU versions when text behavior is part of a contract.
- Test left-to-right and right-to-left languages, decomposed and composed text,
  and edge cases such as combining marks and surrogate pairs.

## Interoperability tests

- Use published conformance examples where available, then add local negative
  cases.
- Test against at least one independent implementation when feasible.
- Include version fixtures for both older and newer peers.
- Test proxies, gateways, caches, and intermediaries that can rewrite messages.
- Verify media types, identifiers, registries, and negotiated capabilities.
- Record environment versions; a pass in one runtime is not universal.

## Observability

For each standards-speaking boundary, expose:

- protocol/version/profile actually used;
- validation and rejection reasons as safe error codes;
- latency and error rate by operation and peer;
- negotiated extensions or capabilities;
- version mismatches and downgrade attempts;
- retry, timeout, and circuit-breaker outcomes;
- resource-limit hits such as size or depth rejections.

Redact payloads, tokens, and personal data. Metrics must not become a side
channel for secrets.

## Migration workflow

1. Identify the current standard, profile, and version.
2. Define why the target version or standard is needed.
3. Compare normative changes and extension points.
4. Identify reader/writer and producer/consumer compatibility.
5. Add dual-read or translation support where possible.
6. Publish the new contract and deprecation timeline.
7. Test old and new peers under representative load.
8. Cut over during a controlled window.
9. Keep rollback artifacts and old fixtures until caches drain.

## Review checklist

- [ ] Standard and profile are assigned to the correct architecture layer.
- [ ] Core code does not import boundary-specific types.
- [ ] Contract defines identifiers, errors, extensions, and limits.
- [ ] Compatibility and deprecation rules are explicit.
- [ ] Security and privacy controls are tested at the boundary.
- [ ] Accessibility and internationalization requirements are addressed.
- [ ] Positive, negative, and independent-implementation tests exist.
- [ ] Observability exposes version, failure, and negotiation signals.
- [ ] Migration and rollback paths are documented.
