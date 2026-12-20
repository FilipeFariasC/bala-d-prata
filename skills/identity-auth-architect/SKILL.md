---
name: identity-auth-architect
description: "Use when designing, implementing, or reviewing authentication, authorization, SSO, OAuth 2.0/2.1, OpenID Connect (OIDC), SAML 2.0, JWT validation, passkeys/WebAuthn, or Identity Providers (AWS Cognito, Keycloak, Okta, Auth0, Entra ID)."
---

# Identity and Auth Architect

Senior guidance for designing, implementing, and reviewing identity, authentication, authorization, and SSO systems. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`. Cryptographic mechanics and application hardening belong to `security`; personal-data governance belongs to `privacy`. The boundary contract is `config/skill-boundaries.json`.

## Operating contract

1. **Model identity before protocol.** Define principals (human, workload, service), tenants, orgs, groups, roles, claims, lifecycle, and trust boundaries first.
2. **Standards, not invention.** Use OAuth 2.0 + Security BCP (RFC 9700), OIDC, SAML 2.0, WebAuthn, NIST SP 800-63B, and OWASP ASVS. Never hand-roll crypto or token formats.
3. **Never trust the client for authorization.** Authenticate identity; authorize every action server-side at the resource server.
4. **Short-lived and revocable.** Prefer short-lived access tokens, rotating refresh tokens, explicit revocation/logout, and sender-constrained tokens where needed.
5. **Least privilege, deny by default.** Minimal scopes/roles/policies; separate admin/support access; time-bound elevation; audit.
6. **Phishing-resistant by preference.** Passkeys/WebAuthn for humans; MFA for privileged flows; recovery is designed and tested.
7. **Secure defaults.** Authorization Code + PKCE, exact redirect URIs, `state`/`nonce`, no implicit/password grants, secure cookies, CSRF protection, strict CORS.
8. **Tokens are sensitive.** Never log tokens/secrets/PII. No tokens in URLs. No access/refresh tokens in localStorage by default; prefer BFF/HttpOnly session cookies.
9. **Operate identity.** Key/JWKS rotation, outage/degraded mode, audit, incident response, migration/cutover, deprovisioning.
10. **Review is read-only by default.** Implementation requires explicit scope, local/dev verification, migration/rollback plan.

## Workflow

1. **Inventory.** IdP, apps, APIs, clients (web/mobile/SPA/CLI/service), protocols, claims, roles, token/session model, MFA, logs.
2. **Classify.** New design, integration, migration, review, or incident.
3. **Model.** Principals, trust boundaries, data classification, threat model.
4. **Choose protocol/flow.** OIDC/OAuth2/SAML/WebAuthn by use case.
5. **Design controls.** Token validation, session, authorization, logout, rotation, recovery.
6. **Verify.** Positive/negative tests, conformance, local IdP/emulator fixtures.
7. **Document.** Flows, claims contract, key rotation, runbooks, rollback.

`scripts/detect-identity-stack.sh` can inventory identity/auth signals (read-only).

## Protocol selection

| Use case | Prefer |
|---|---|
| User login to web/mobile app | OIDC Authorization Code + PKCE |
| SPA calling APIs | BFF (preferred) or OIDC Auth Code + PKCE with strict token handling |
| Server-to-server | OAuth2 Client Credentials (or mTLS/private_key_jwt) |
| Enterprise SSO federation (legacy/SaaS) | SAML 2.0 |
| Workforce SSO to modern apps | OIDC/SAML via IdP (Okta/Entra/Keycloak/Auth0) |
| Phishing-resistant MFA/login | Passkeys/WebAuthn |
| Device/TV/CLI with no browser | OAuth2 Device Authorization Grant |
| Delegation across services | Token exchange (RFC 8693) with narrow audience/scope |

## OAuth 2.0 / 2.1

- **Default flow:** Authorization Code + PKCE for public and confidential user-facing clients.
- **Never use:** Implicit grant, Resource Owner Password Credentials (except tightly constrained legacy migration with plan to remove).
- **Redirect URIs:** exact-match allowlist, HTTPS, no wildcards/open redirects.
- **State:** required anti-CSRF/random per request.
- **PKCE:** required; `S256`.
- **Scopes:** least privilege, coarse by resource/API; document meaning.
- **Refresh tokens:** rotate on use, detect reuse, revoke family on replay.
- **Access tokens:** short-lived; audience-bound; minimal claims.
- **Sender constraint:** DPoP or mTLS for high-risk scenarios.
- **Revocation/introspection:** RFC 7009/7662 when opaque tokens or logout needed.
- OAuth 2.1 is a consolidation draft; implement OAuth 2.0 with Security BCP (RFC 9700).

Details: `references/oauth-oidc.md`.

## OpenID Connect (OIDC)

- Use OIDC for authentication; OAuth2 alone is not authentication.
- Validate ID token: `iss`, `aud` (includes client), `exp`, `iat`, `nbf` if present, `nonce`, signature, key `kid`/`alg`.
- Use discovery (`/.well-known/openid-configuration`) and JWKS.
- `nonce` binds ID token to auth request (replay protection).
- Use `sub` as stable subject identifier; do not use email/name as primary key.
- Logout: local session logout + RP-initiated/front/back-channel as required.
- Use `acr`/`amr`/auth_time only with clear policy.

Details: `references/oauth-oidc.md`.

## SAML 2.0

- Prefer SP-initiated SSO; handle IdP-initiated only with explicit CSRF/replay controls.
- Validate signature, issuer, audience/recipient, `InResponseTo`, `NotBefore`/`NotOnOrAfter`, destination.
- Use signed assertions/responses as required; encrypt assertions when needed.
- Map attributes explicitly (NameID/email/groups/roles) with least privilege.
- Keep metadata/certs managed and rotated.
- Pair with SCIM for provisioning/deprovisioning when needed.

Details: `references/saml-sso.md`.

## JWT validation

Checklist for every JWT:
- [ ] Parse with allowlisted algorithm (`RS256`, `ES256`, `EdDSA` as used); reject `none` and unexpected `alg`.
- [ ] Verify signature using trusted key (JWKS by `kid`; pinned/rotated keys).
- [ ] Validate `iss` exactly.
- [ ] Validate `aud` contains expected audience.
- [ ] Validate `exp`, `nbf`, `iat` with small clock skew.
- [ ] Validate token type/use (`id_token` vs access token; `typ`/claims as applicable).
- [ ] Validate `nonce`/`azp`/`scope`/`client_id` when relevant.
- [ ] Do not trust unverified payload (`jwt.decode` without verify is forbidden).

Prefer opaque access tokens for opaque-resource-server models; use JWTs when stateless verification is needed.
Details: `references/jwt-validation.md`.

## Passkeys / WebAuthn

- Use WebAuthn for phishing-resistant auth/MFA.
- Server generates unpredictable challenge; verifies origin, RP ID, signature, counter/user presence/UV policy.
- Support passkeys (synced) and device-bound credentials per risk policy.
- Do not require attestation unless enterprise policy needs it; if used, validate fully.
- Provide recovery (backup passkey, security key, admin recovery with strong verification) — no weak SMS-only fallback for high-risk.
- Use conditional UI for smooth sign-in.

Details: `references/passkeys-webauthn.md`.

## Sessions and authorization

- **Browser apps:** prefer BFF/server session in HttpOnly/Secure/SameSite cookies; avoid exposing tokens to JS.
- **APIs:** validate bearer/DPoP token on every request.
- **CSRF:** required for cookie-session state-changing requests.
- **Authorization models:** RBAC for simple roles, ABAC for attributes, ReBAC for relationship graphs; choose simplest sufficient.
- **Centralize policy decisions;** do not scatter ad-hoc role checks.
- **Multi-tenant:** tenant context from trusted token/session; enforce tenant + object + action.
- **Admin/support:** separate roles, JIT access, MFA, audit, reason/ticket.

Details: `references/sessions-authorization.md`.

## Identity providers

| Provider | Good fit | Watch for |
|---|---|---|
| AWS Cognito | AWS-native apps, user pools, basic federation | advanced customization limits, token/flow footguns, tenant model constraints |
| Keycloak | self-hosted, customizable federation, SAML/OIDC broker | ops burden, upgrades, HA, performance tuning |
| Okta | workforce/customer IAM, strong SSO ecosystem | cost, tenant config sprawl, feature tier limits |
| Auth0 | developer UX, B2C/B2B SaaS, extensibility | cost at scale, rules/actions complexity, tenant isolation |
| Entra ID | Microsoft ecosystem, workforce SSO, Conditional Access | tenant/app registration complexity, licensing, claims mapping |

Rules: choose by requirements (SLA, compliance, residency, customization, cost, ops). Keep app code OIDC/SAML-standard to reduce lock-in.
Details: `references/identity-providers.md`.

## Security and testing

- Threat model: token theft, replay, redirect abuse, CSRF, session fixation, account takeover, confused deputy, IdP misconfig.
- Test positive/negative authz, expired/invalid signature/issuer/audience/nonce, redirect URI mismatch, PKCE missing, CSRF, logout/revocation.
- WebAuthn: challenge reuse, wrong origin/RP ID, counter regression, user verification policy.
- SAML: signature wrapping/missing signature, audience/recipient mismatch, replay.
- Run local/dev with IdP emulator or test realm (Keycloak dev mode, Cognito emulator only for local wiring). Never treat emulators as production security proof.

Details: `references/security-testing.md`.

## Operations

- Rotate signing keys/certs/JWKS with overlap; publish JWKS; cache with refresh.
- Monitor auth failures, token validation errors, JWKS refresh, MFA failures, admin actions.
- Plan IdP outage: cached JWKS, bounded session validity, graceful degradation.
- Audit: login/logout, MFA, consent, role changes, token issuance anomalies, admin/support access.
- Deprovision fast: disable sessions/refresh tokens/apps/keys on offboarding.
- Migration: dual-run IdP, stable subject mapping, staged cutover, rollback.

Details: `references/operations.md`.

## Anti-patterns

- Implicit flow or password grant for new designs.
- Wildcard redirect URIs / open redirect post-login.
- Skipping JWT signature/issuer/audience/nonce validation.
- `alg=none` or algorithm confusion.
- Access/refresh tokens in localStorage or URL query.
- Long-lived static secrets when OIDC/workload identity is possible.
- Shared admin accounts; no MFA for privileged actions.
- Using email as immutable user ID.
- No logout/revocation/deprovisioning path.
- Logging tokens, secrets, or PII.

## References

- `references/identity-model.md` - principals, lifecycle, SCIM, NIST levels.
- `references/oauth-oidc.md` - OAuth 2.0/2.1/OIDC flows and controls.
- `references/saml-sso.md` - SAML assertions, metadata, SSO/federation.
- `references/jwt-validation.md` - JWT/JWS/JWKS validation and pitfalls.
- `references/passkeys-webauthn.md` - WebAuthn ceremonies and recovery.
- `references/sessions-authorization.md` - sessions, BFF, RBAC/ABAC/ReBAC.
- `references/identity-providers.md` - Cognito/Keycloak/Okta/Auth0/Entra.
- `references/architecture-patterns.md` - BFF, gateway, service identity.
- `references/security-testing.md` - threat model and test matrix.
- `references/operations.md` - rotation, audit, outage, migration.
- `references/audit-checklist.md` - review checklist and report template.
- `scripts/detect-identity-stack.sh` - read-only identity stack detector.
