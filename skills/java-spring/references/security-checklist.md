# Security checklist

Apply `engineering-practices` security controls. This checklist is Spring-specific.

## Authentication and authorization
- [ ] `SecurityFilterChain` configured; deny by default.
- [ ] Method security enabled where needed; `@PreAuthorize` for sensitive operations.
- [ ] JWT/resource server validates issuer, audience, expiry, signature, and clock skew.
- [ ] Scopes/roles mapped deliberately; no broad authorities.
- [ ] Object-level authorization checked (IDOR prevention).
- [ ] Negative authz tests cover 401/403 and missing scope.

## Web/API
- [ ] CSRF enabled for browser session flows; disabled only for justified stateless APIs.
- [ ] CORS explicit and minimal; no wildcard credentials.
- [ ] Security headers configured (HSTS, CSP, content type, frame options).
- [ ] Input validated at boundaries; output encoded; errors do not leak internals.
- [ ] Rate limiting / abuse protection for sensitive endpoints.

## Secrets and data
- [ ] No secrets in code, config, logs, tests, or commit messages.
- [ ] Secrets from env/secret manager; least privilege; rotation plan.
- [ ] PII handled minimally; redacted from logs and telemetry.

## Dependencies and operations
- [ ] Dependencies scanned; SBOM considered; vulnerable deps patched.
- [ ] Actuator endpoints secured; management port/network policy considered.
- [ ] Audit events for security-relevant actions.
- [ ] HTTPS everywhere; TLS configured correctly.