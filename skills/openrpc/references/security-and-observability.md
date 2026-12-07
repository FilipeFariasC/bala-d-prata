# Security and observability

## Trust boundaries

- Validate every request, metadata entry, stream message, and remote capability.
- Do not trust generated client assumptions.
- Authorize per method and per resource/object.
- Do not expose internal IDs/capabilities without a permission model.
- Rate limit expensive, public, streaming, and mutation methods.
- Limit payload/message size and in-flight work.

## Authentication/authorization

- Distinguish authentication failure from authorization failure.
- Do not expose whether a resource exists to unauthorized callers unless the API
  contract requires it.
- Check method-level authorization before expensive work.
- For capability-based protocols, treat a capability reference as a permission.
- For Workers RPC, service bindings/RpcTarget methods are not a substitute for
  business authorization.

## Safe errors

- No stack traces, SQL, internal paths, hostnames, secrets, or PII.
- Map transport/protocol errors to safe categories.
- Keep structured details small and intentional.
- Log the full server-side context securely; return only contract-defined data.

## Input/metadata validation

- Validate schema, types, ranges, and constraints.
- Validate optional metadata names and values.
- Reject unknown/unsafe transport metadata or capability assumptions.
- Do not accept unbounded nested objects/arrays without explicit limits.

## Supply chain

- Treat RPC codegen and client libraries as dependencies.
- Pin tool versions and review diffs.
- Do not fetch remote schemas/includes during default verification.
- Verify artifacts where supported.

## Observability

Per-method observability:

- request count by status/error category;
- latency histogram by method/consumer;
- in-flight/queue depth;
- rate-limit/quota events;
- deadline/cancel events;
- payload size/message counts for streaming;
- generated-client version when available.

Tracing/logs:

- propagate trace/correlation IDs at explicit transport boundaries;
- structured, low-cardinality labels;
- no secrets, tokens, personal data, or raw payload dumps;
- errors logged with server context, returned payload contract-safe.

## SLOs

- Define availability, latency, error rate, and saturation for key methods.
- Distinguish client-caused vs service-caused errors.
- Monitor compatibility/migration status.
- Keep rollback trigger and owner documented.
