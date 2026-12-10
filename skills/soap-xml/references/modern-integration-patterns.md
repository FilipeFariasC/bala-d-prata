# Modern SOAP/XML integration patterns

SOAP/XML services are often part of current B2B infrastructure. Modernization
usually means wrapping and governing them, not rewriting established contracts.

## Current relevance

| Domain | Common XML/SOAP usage |
|---|---|
| Payments | ISO 20022 messages, often SOAP or MQ transport |
| Capital markets | FpML over SOAP or messaging |
| Insurance | ACORD messages and XML schemas |
| Healthcare | HL7 CDA documents, sometimes SOAP-wrapped |
| Device management | ONVIF SOAP 1.2 services |
| Identity/e-signature | SAML assertions, XML Signature, XAdES/eIDAS profiles |

Partners and regulators may mandate exact schema versions and profiles. Treat
those as external contracts with their own compatibility rules.

## Coexistence with REST/GraphQL

- Keep WSDL/XSD authoritative for SOAP operations; OpenAPI does not replace it.
- Expose REST/JSON facades where modern clients need them, but map through an
  adapter, not by leaking SOAP shapes into domain models.
- Avoid automatic XML-to-JSON mappings that lose namespaces, attributes,
  ordering, QName meaning, or `xsi:nil`.
- Document nullable/missing/empty differences explicitly.
- Use GraphQL or REST at the edge with a service/adapter layer translating to
  SOAP operations.

## Gateway and facade pattern

An API management gateway can provide:

- TLS/mTLS and OAuth2/OIDC enforcement at the edge;
- XML threat protection, schema validation, and size limits;
- SOAP-to-REST/JSON transformation with explicit mappings;
- rate limits, quotas, and per-tenant policies;
- fault mapping to REST problem details or JSON errors;
- observability and correlation ids.

The gateway is not a reason to skip server-side authorization, schema validation,
or parser hardening.

## Strangler and anti-corruption

1. Route requests through a facade.
2. Implement new capabilities behind the same facade.
3. Gradually move operations away from SOAP while keeping old contracts alive.
4. Keep an anti-corruption layer translating vendor XML into domain types.
5. Retire old operations only after usage evidence and partner agreement.

Do not change the SOAP contract to suit internal refactoring.

## Reliability

- Assume at-least-once delivery; use idempotency keys and deduplication.
- Use retry budgets with backoff/jitter for transient faults.
- Apply circuit breakers and bulkheads around slow legacy backends.
- Use outbox/inbox patterns when persisting state and sending messages must be
  consistent.
- Define replay windows and archive strategy for messages.

## Security layering

- TLS 1.2+ everywhere; mTLS for partner-to-gateway links where required.
- OAuth2/OIDC or API keys at the edge; WS-Security for message-level evidence
  when partners require it.
- Least-privilege gateway and broker credentials; rotate certificates.
- No credentials in WSDL URLs, query strings, logs, faults, or docs.
- XML threat gateway rules must be scoped to the endpoint/schema, not disabled
  globally.

## Observability

Track:

- operation and fault code distribution;
- schema validation failures;
- XML parser rejections and reasons;
- signature/token validation failures;
- message size, processing time, retry/replay/dedupe counts;
- backend latency and circuit-breaker state.

Use correlation ids across gateway, adapter, and SOAP endpoint. Redact tokens,
PII, and payloads from logs.

## Testing

- Contract tests against pinned WSDL/XSD and golden messages.
- Compatibility checks before deploying schema changes.
- Security tests from `xml-hardening.md` and replay tests from `ws-security.md`.
- Mapping tests for REST/JSON facade edge cases (namespaces, attributes, nil,
  empty lists, large decimals).
- Load tests reflecting partner message sizes and fanout.

## Checklist

- [ ] SOAP contract authoritative and versioned; facade mappings documented.
- [ ] XML/JSON mapping handles namespaces, attributes, nil, and ordering.
- [ ] Gateway checks complement server-side validation and authz.
- [ ] Idempotency, replay protection, retry budgets, and circuit breakers exist.
- [ ] Modern auth layers coexist with required WS-Security profiles.
- [ ] Observability covers faults, schema/parser failures, and backend health.
- [ ] Modernization follows strangler/adapter pattern with retirement evidence.
