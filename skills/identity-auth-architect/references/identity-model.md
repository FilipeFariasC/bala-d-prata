# Identity Model

## Principals

| Principal | Examples | Auth method |
|---|---|---|
| Human user | employee, customer, admin | OIDC/SAML + MFA/passkey |
| Workload/service | API, worker, CI job | mTLS, OAuth2 client credentials, workload identity/OIDC |
| Device/agent | CLI, IoT, bot | device code, mTLS, scoped token |

## Model

- **Tenant/Org/Workspace:** isolation and admin boundary.
- **Account/User:** person identity; may have memberships in multiple tenants.
- **Group/Role:** coarse access mapping; prefer groups from IdP mapped to app roles.
- **Permission/Policy:** fine-grained action/resource decision.
- **Credential:** password hash, passkey, cert, federated identity; never store plaintext.

## Claims

- `sub`: stable, unique, immutable identifier (primary key for identity mapping).
- `email`, `phone_number`: contact attributes, not stable IDs.
- `iss`, `aud`, `exp`, `iat`: token validity.
- App claims: tenant, roles/groups, scopes, auth strength (`acr`/`amr`) as needed.

Minimize claims; avoid sensitive PII in tokens.

## Lifecycle

Provision -> activate -> authenticate -> authorize -> rotate/recover -> suspend -> deprovision.

- Provisioning: JIT federation or SCIM.
- Deprovisioning: disable IdP account, revoke sessions/refresh tokens, remove memberships, rotate affected secrets.
- Recovery: strong identity verification; backup factors; audit.

## NIST SP 800-63B (guidance)

- AAL1/2/3 choose by risk.
- Passwords: length over complexity theater; breached-password checks; rate limiting.
- MFA: phishing-resistant preferred (WebAuthn/passkeys) for high-risk.
- No knowledge-based recovery for high assurance.
