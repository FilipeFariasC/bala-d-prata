# Architecture Patterns

## BFF (Backend for Frontend)

Best default for browser SPAs:
- Browser keeps session cookie with backend.
- BFF holds tokens server-side.
- BFF calls APIs with access token.

Benefits: reduces token theft surface, simpler CSRF model.

## API gateway + resource servers

- Gateway handles edge concerns (TLS, rate limit, routing).
- Resource servers validate tokens and authorize.
- Do not let gateway-only checks replace service authorization.

## Service-to-service

- Prefer workload identity / mTLS / client credentials.
- No shared static API keys when platform identity exists.
- Scope tokens to audience/service.

## Token exchange

- Use RFC 8693 token exchange to narrow audience/scope when crossing trust boundaries.
- Never forward end-user token broadly.

## Multi-tenant identity

- Tenant claim/realm/organization model explicit.
- Tenant-aware issuer/audience/policy.
- Prevent tenant hopping via token confusion.

## CI/CD identity

- Use OIDC federation to cloud/IdP where possible.
- Bind trust to repo/project, branch/tag, environment, audience.
