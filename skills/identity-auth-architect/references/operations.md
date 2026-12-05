# Operations

## Key management

- Rotate signing keys/certs regularly and on incident.
- Overlap old/new keys in JWKS during rotation.
- Cache JWKS with TTL and forced refresh on unknown `kid`.
- Keep private keys in KMS/HSM/managed IdP; never in repo.

## Availability

- IdP outage plan: cached JWKS, bounded offline session behavior, maintenance mode.
- Monitor auth success/failure rates, latency, token errors, JWKS fetch failures.

## Audit

Log (no secrets/PII): login success/failure, MFA events, password/passkey changes, role/group changes, consent grants, token revocation, admin/support impersonation, IdP config changes.

## Incident response

- Revoke compromised tokens/keys/clients.
- Rotate secrets/certs.
- Disable affected accounts/sessions.
- Preserve audit evidence.
- Notify per policy.

## Migration

- Inventory users/claims/apps.
- Stable subject mapping (`sub` mapping table).
- Dual-run / phased cutover.
- Test rollback.
- Decommission old clients/secrets after verification.
