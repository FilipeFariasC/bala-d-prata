# RPC Security

## Transport

- TLS required.
- mTLS for service identity where appropriate.
- Validate certs/SANs; rotate credentials.

## Authn/Authz

- Authenticate every call (JWT/OAuth2/mTLS/workload identity).
- Authorize per method and resource (tenant/object-level).
- Do not trust client metadata blindly.

## Input validation

- Validate message fields, sizes, enums, strings, IDs.
- Enforce max message size and streaming limits.
- Reject unknown dangerous payloads/oversized metadata.

## Abuse controls

- Rate limit by caller/method/tenant.
- Quotas for expensive/streaming calls.
- Protect health/reflection/admin endpoints.

## Data safety

- No secrets/PII in logs, traces, or error details.
- Redact metadata (authorization/cookies).
- Audit sensitive operations.
