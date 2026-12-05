# OAuth 2.0 / 2.1 / OIDC

## OAuth 2.0 roles

Resource Owner, Client, Authorization Server, Resource Server.

## Safe defaults

- Authorization Code + PKCE (`S256`) for web/mobile/SPA.
- Client Credentials for service-to-service.
- Device Authorization Grant for input-constrained devices.
- Exact redirect URI matching.
- `state` for CSRF binding; `nonce` for OIDC replay binding.
- Short-lived access tokens; rotating refresh tokens.
- Least-privilege scopes and audience.

## Avoid

- Implicit grant.
- Resource Owner Password Credentials grant (new systems).
- Wildcard redirect URIs.
- Tokens in URL query/fragment leakage paths.
- Long-lived opaque secrets in public clients.

## Authorization Code + PKCE

1. Client creates `code_verifier` and `code_challenge`.
2. Redirect to `/authorize` with `response_type=code`, `client_id`, `redirect_uri`, `scope`, `state`, `nonce` (OIDC), `code_challenge`, `code_challenge_method=S256`.
3. User authenticates at IdP.
4. IdP redirects back with `code` and `state`.
5. Client validates `state`, exchanges code at token endpoint with verifier.
6. Validate tokens.

## OIDC

- ID token proves authentication to client; access token authorizes API calls.
- Discovery: `GET /.well-known/openid-configuration`.
- JWKS: `jwks_uri`.
- Validate ID token: `iss`, `aud`, `exp`, `iat`, `nonce`, signature, `azp` when multiple audiences.

## Token lifecycle

- Access token: short (minutes).
- Refresh token: longer, rotated, revocable, bound to client/user/device where possible.
- Reuse detection: revoke token family.
- Revocation endpoint for logout/compromise.
- Introspection for opaque tokens.

## Logout

- Clear local app session.
- Revoke refresh tokens.
- RP-initiated logout / front/back-channel logout where supported.
- Handle global logout carefully in multi-app tenants.
