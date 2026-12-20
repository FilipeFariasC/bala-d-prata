# Observability Redaction

Raw PII must never reach observability surfaces. Redact at emission, not at
read: once emitted to a sink you may not control (vendor, shared SIEM,
crash aggregator), assume it is retained and readable.

## Surfaces and rules

| Surface | Rule |
|---|---|
| Application logs | Identifiers/pseudonyms only; schema-controlled fields; free-form user input truncated or redacted |
| Errors/exceptions | Safe messages; no stack-trace payload dumps, queries, URLs with tokens/PII; breadcrumbs sanitized |
| Traces/spans | Attribute allowlist; no bodies; request IDs, not identities |
| Metrics | Low-cardinality labels; no IDs/emails as label values |
| Crash reports | Scrub stack frames and attachments; strip context/local variables |
| Session replay | Mask inputs and personal widgets; consent-gate capture |
| Analytics/events | No PII in event names/properties/URLs; identifiers pseudonymized |
| URLs | No tokens or personal data in query strings; correlate via IDs |

## Implementation patterns

- Structured logging with a reviewed field schema; deny-list or
  allow-list serializers for objects that may embed PII.
- Central redaction middleware with tested rules (emails, phones, tokens,
  national IDs, addresses) and unit tests proving redaction.
- A redacting logger for agents/automation mirroring `varlock`'s leak
  prevention where shell/tooling emits data.
- Retention: telemetry TTLs follow data retention rules; sampling reduces
  volume but never substitutes for redaction.

## Third-party sinks

- Treat every sink (APM, SIEM, crash aggregator, support tool, chat
  webhook) as a processor: minimize what is sent, check retention, and
  include it in deletion fan-out.
- Verify redaction after every telemetry schema change and vendor change;
  sample real traffic in staging.

## Verification

- [ ] Automated tests prove no raw PII in logs/errors/trace attributes.
- [ ] Sampling replay of representative traffic shows zero PII leaks.
- [ ] Sinks inventoried with retention; deletion obligations covered.
- [ ] Redaction rules versioned and reviewed like code.
