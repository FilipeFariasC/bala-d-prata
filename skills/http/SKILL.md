---
name: http
description: "Designs, implements, reviews, and audits production HTTP clients, servers, middleware, and gateways: semantics, headers, caching, cookies, RFC 9457 problem+json payloads, connection reuse, compression, waterfall prevention, timeouts, retries, idempotency keys, circuit breakers, HSTS/CSP/CORS/SSRF defenses, and schema/contract validation. Use when authoring or reviewing HTTP APIs, transport behavior, middleware, gateways, or client code."
---

# HTTP Standards and Practice

Senior guidance for production HTTP clients, servers, middleware, and gateways.
This skill defines transport and message behavior. API resource/versioning design
belongs to `rest`; GraphQL/SOAP semantics belong to their own skills.

## Scope and boundaries

- Complements `web-backend`, `rest`, `graphql`, `soap-xml`, `versioning`,
  `testing`, `security`, `privacy`, `devsecops`, and `network`.
- Apply repository rules: `core-design-values`, `engineering-practices`,
  `project-discipline`, `quality-assurance`, `docs`, `local-first`.
- Treat HTTP as a contract: status codes, headers, caching, and failure behavior
  are observable and versioned even when the payload schema is unchanged.
- This skill does not choose frameworks or database access; it defines protocol
  behavior and audit criteria.

## Operating contract

1. **Use HTTP honestly.** Method, status, headers, and body must agree.
2. **Validate at the boundary.** Untrusted requests and responses are parsed,
   sized, typed, and schema-checked before use.
3. **Cache deliberately.** Every cacheable response has explicit freshness and
   privacy semantics.
4. **Bound every operation.** Timeouts, retries, payload sizes, redirects, and
   connection counts are finite.
5. **Make retries safe.** Idempotency keys for unsafe operations; bounded
   exponential backoff with jitter.
6. **Isolate failures.** Circuit breakers, bulkheads, and graceful degradation
   prevent cascading outages.
7. **Secure by default.** TLS, HSTS, CSP, CORS allowlists, SSRF defenses, and no
   secrets in URLs or logs.
8. **Observe the exchange.** Log status, latency, method, route, correlation id,
   and low-cardinality error codes; redact sensitive data.
9. **Test the contract.** Unit, integration, contract, negative, and failure
   tests cover the documented behavior.
10. **Audit with evidence.** Findings cite `file:line`, risk, minimal fix, and
    verification.

## HTTP semantics

| Concern | Rule |
|---|---|
| Safe methods | `GET`, `HEAD`, `OPTIONS` must not mutate state |
| Idempotent methods | `PUT`, `DELETE` are idempotent; `PATCH` only if defined |
| `POST` | Create or submit a command; include `Location` on create |
| Redirects | `301`/`308` preserve method; `302`/`303`/`307` have distinct rules |
| Conditional requests | `If-None-Match`, `If-Modified-Since` → `304` |
| Range | `Accept-Ranges`, `Range`, `206`, `416` for partial content |
| Negotiation | `Accept`, `Content-Type`, `Accept-Language`, `Vary` |

Rules:

- Do not overload `GET` with side effects or `POST` with pure reads.
- Reject unsupported media types with `415`; malformed payloads with `400`;
  semantic validation failures with `422`.
- Do not hide errors as `200` unless the protocol explicitly defines an in-band
  error envelope.
- HTTP methods are case-sensitive: use uppercase method names.
- Prefer canonical URLs and consistent trailing-slash behavior.

## Headers

Classify headers before trusting or forwarding them.

- **End-to-end:** `Authorization`, `Content-Type`, `Accept`, `Cache-Control`,
  `ETag`, `Cookie`, `Referer`, custom headers.
- **Hop-by-hop:** `Connection`, `Keep-Alive`, `Proxy-Authenticate`,
  `Proxy-Authorization`, `TE`, `Trailer`, `Transfer-Encoding`, `Upgrade`.
- Gateways must strip or rewrite hop-by-hop headers and explicitly forward
  trusted client IP headers (`Forwarded`, `X-Forwarded-For`) only from known
  proxies.
- Use tracing/correlation headers (`traceparent`, `X-Request-ID`) with
  generation policy; do not trust incoming ids blindly.
- Avoid header injection: reject CR/LF in untrusted header values.
- Do not log `Authorization`, `Cookie`, `Set-Cookie`, or tokens.

Security headers:

```http
Strict-Transport-Security: max-age=31536000; includeSubDomains; preload
Content-Security-Policy: default-src 'self'; connect-src 'self' https://api.example.com
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=()
```

- HSTS applies only over HTTPS; plan preload carefully because it is hard to
  reverse.
- CSP protects browsers from XSS/data injection; define `connect-src` for API
  clients.
- CORS is a browser policy, not server authorization. Use origin/method/header
  allowlists; avoid wildcard origins with credentials.

## Caching

- Use `Cache-Control` for freshness; `ETag`/`Last-Modified` for validation.
- Use `Vary` for any response that changes by `Accept`, `Accept-Language`,
  `Accept-Encoding`, `Authorization`, cookies, or tenant context.
- Personalized/authenticated responses: `private` or `no-store` by default.
- Immutable versioned assets may use long max-age; APIs usually need shorter
  TTL or revalidation.
- `304` responses must include validators and correct headers; do not return a
  body.
- Invalidate deliberately on writes; stale-while-revalidate is a policy, not a
  default.
- Avoid caching error responses unless explicitly safe.

```http
Cache-Control: private, max-age=0, must-revalidate
ETag: "9f8e7d"
Vary: Accept, Accept-Language
```

Shared caches must not store responses containing user-specific data. Verify
CDN/proxy behavior; many headers are stripped or ignored.

## Cookies

- `Secure`, `HttpOnly`, `SameSite=Lax|Strict` by default.
- Use `__Host-` prefix when possible: `Secure`, path `/`, no `Domain`.
- Scope `Domain` and `Path` narrowly; avoid cross-subdomain cookies unless
  required.
- Set expiration and rotate session ids on login/privilege change.
- Do not put secrets, tokens, or PII in cookie values that are readable by
  clients unless required; sign and encrypt where needed.
- CSRF: tokens for cookie-authenticated state changes, plus `SameSite` and
  Origin/Referer checks.
- Do not rely on cookies for API clients that cannot protect them.

## Payloads and serialization

- Set correct `Content-Type` and charset for text; reject unknown types.
- Enforce request/response size limits and decompression limits before parsing.
- Validate against a schema (JSON Schema/OpenAPI/protobuf as applicable).
- Avoid unbounded nesting, duplicate keys, prototype pollution, and unsafe
  deserialization.
- Stream large payloads with bounded buffers; do not load entire bodies into
  memory by default.
- Use gzip/br only when beneficial; verify CPU cost and cache interactions.
- Keep error responses consistent with RFC 9457 `application/problem+json`.

```http
HTTP/1.1 422 Unprocessable Content
Content-Type: application/problem+json

{
  "type": "https://errors.example.com/validation-failed",
  "title": "Validation failed",
  "status": 422,
  "detail": "Field 'quantity' must be between 1 and 100.",
  "instance": "/v1/orders/ord_123/items",
  "errors": [{ "name": "quantity", "reason": "out_of_range" }]
}
```

## Connection reuse and waterfall prevention

- Reuse connections via pools; set max connections per origin and idle timeouts.
- HTTP/2 multiplexes requests but has head-of-line blocking at the transport
  layer; HTTP/3 reduces that but needs client/server support.
- Avoid request waterfalls: batch independent calls, prefetch cautiously, use
  parallel requests with bounded concurrency.
- Compress text responses where the payload is large enough; do not compress
  small messages or already-compressed media.
- Use `preconnect`/`dns-prefetch` sparingly on web clients; measure.
- Close/return connections on all paths; leaks become outages under load.
- Beware connection pools shared across tenants without isolation.

## Timeouts, retries, idempotency, circuit breakers

Every outbound call has:

- connect timeout, read/response timeout, and total deadline;
- bounded retry count with exponential backoff and jitter;
- classification of retryable failures (`429`, `502`, `503`, `504`, timeouts)
  versus permanent (`400`, `401`, `403`, `404`, `422`);
- idempotency key for unsafe operations that may be retried.

```http
POST /payments HTTP/1.1
Idempotency-Key: 7f3b1c9a-...
Content-Type: application/json
```

Rules:

- Retry only when the operation is safe/idempotent or keyed.
- Respect `Retry-After` where provided.
- Use a circuit breaker for repeated downstream failure; half-open probes
  recover conservatively.
- Add bulkheads/concurrency limits so one slow dependency cannot exhaust all
  threads/connections.
- Avoid hedged requests for non-idempotent work unless explicitly designed.
- Do not retry on the client if the gateway already retries; coordinate budgets.

## Security

- TLS 1.2+ everywhere; mTLS where endpoint identity is required.
- HSTS, CSP, `nosniff`, and CORS allowlists are layer-specific controls, not
  substitutes for server authorization.
- SSRF: allowlist outbound hosts/schemes/ports, resolve and validate IP ranges,
  block metadata endpoints, disable redirects or revalidate each hop, and use
  timeouts.
- Validate request line/path; reject path traversal and encoded bypasses.
- Protect against request smuggling: normalize `Content-Length`/`Transfer-Encoding`
  handling at proxies and servers.
- Do not put secrets, tokens, emails, or full PII in query strings or URLs;
  they leak into logs, history, and referrers.
- Limit header/body size, redirect chains, and connection duration.
- Redact sensitive values from logs, traces, metrics, and error reports.
- Use rate limits per principal/IP/token; never trust spoofable forwarded
  headers without a trusted proxy chain.

## Middleware and gateways

- Order middleware deliberately: tracing/correlation → authn → authz → rate
  limit → validation → handler → error formatter.
- Errors must preserve safe status/codes and not leak internals.
- Gateways must strip hop-by-hop headers, set trusted proxy headers, enforce
  TLS, timeouts, size limits, and circuit breakers.
- Preserve or intentionally rewrite `Host`, `Forwarded`, `Vary`, and cache
  headers; accidental stripping causes subtle bugs.
- Apply CORS at the boundary; do not accept wildcard credentials.
- Ensure health checks do not bypass authz or leak details.
- Version gateway configuration with the service contract.

## Schema and contract validation

- Maintain OpenAPI/AsyncAPI or equivalent contract as source of truth for HTTP
  APIs; validate in CI.
- Validate requests and responses against schema in tests and at runtime where
  the boundary warrants it.
- Test happy paths, edge cases, failure modes, authz, negotiation, and cache
  behavior.
- Run compatibility checks to detect breaking schema changes.
- Fuzz parsers with malformed JSON/XML, oversized bodies, duplicate keys, and
  hostile headers.
- Keep documentation, examples, and implementation synchronized.

## Patterns

| Pattern | Use | Boundary |
|---|---|---|
| Boundary validation | Untrusted input handling | Edge/middleware |
| Problem details error | Consistent safe failures | Error formatter |
| Conditional request | Efficient revalidation | Client/cache |
| Idempotency key | Safe retries | Mutation contract |
| Circuit breaker | Failure isolation | Client/gateway |
| Bulkhead | Resource isolation | Client/server |
| Retry budget | Bounded total retries | Client/gateway |
| Header normalization | Proxy safety | Gateway |
| Cache policy | Freshness/privacy contract | Server/cache |
| Contract test | Behavior guarantee | CI |

## Anti-patterns

- Secrets or PII in query strings or logged URLs.
- `GET` with side effects; errors returned as `200` without an in-band contract.
- Missing timeouts, unbounded retries, or retries on non-idempotent operations.
- Trusting `X-Forwarded-For` from the internet.
- CORS wildcard with credentials; HSTS assumed on HTTP.
- Unbounded body/header sizes and decompression without limits.
- Caching authenticated responses in shared caches.
- Hop-by-hop headers forwarded by proxies.
- Connection pools without limits or leak paths.
- Generic `INTERNAL_SERVER_ERROR` with raw exception text.
- Contract documented in OpenAPI but not tested.

## Audit checklist

- [ ] Methods, status codes, and payloads agree with documented semantics.
- [ ] Headers classified; hop-by-hop stripped; forwarded headers trusted only
      from known proxies.
- [ ] Caching/Vary/validators explicit; personalized responses private/no-store.
- [ ] Cookies use Secure/HttpOnly/SameSite and appropriate scope/expiry.
- [ ] Problem+json or documented equivalent used with safe details.
- [ ] Size, depth, decompression, and timeout limits enforced.
- [ ] Connection reuse bounded; waterfalls reduced with batching/concurrency.
- [ ] Timeouts, retry budgets, idempotency keys, circuit breakers, and bulkheads
      configured.
- [ ] HSTS/CSP/CORS/SSRF defenses and query-string secret policy verified.
- [ ] Schema/contract validation and negative tests present.
- [ ] Logs/traces/metrics redact secrets and use low-cardinality labels.

## Audit output format

Findings must be grouped by **Blocking**, **Warning**, and **Suggestion**.
Each finding cites a file and line, explains risk and evidence, and gives the
smallest practical code fix and verification.

```markdown
## Summary
Scope, clients/servers/gateways reviewed, and overall HTTP readiness.

## Findings

### [Blocking] Title
- File: `path/to/file:line`
- Risk: concrete security, correctness, or availability impact.
- Evidence: request/response, header, config, code, or test result.
- Minimal fix: smallest code/config change that resolves the finding.
- Verification: command, test, or observed response proving the fix.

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
Commands, tests, and evidence.

## Residual risk
Accepted risk, owner, review date.
```

## Scripts

`scripts/check-http-skill.sh` is an offline structural check.

```sh
sh scripts/check-http-skill.sh
```

## References

- `web-backend` — framework implementation, validation, persistence, testing.
- `rest` — resource modeling, URI hierarchy, HATEOAS, versioning.
- `graphql`, `soap-xml` — protocol-specific message contracts.
- `versioning` — compatibility and deprecation lifecycle.
- `devsecops`, `network`, `testing` — deeper security and delivery concerns.
