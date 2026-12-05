# Sessions and Authorization

## Session vs token

| Model | Good for | Notes |
|---|---|---|
| Server session + cookie | browser apps | easy revocation; CSRF protection needed |
| BFF session (tokens kept server-side) | SPA/SSR apps | preferred for browser token safety |
| Bearer access token | APIs/mobile/service | validate every request; token storage matters |
| DPoP/mTLS bound token | high risk APIs | mitigates token replay/theft |

## Cookie rules

- `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict` when possible).
- Scope cookie domain/path narrowly.
- Rotate session ID on login/privilege change.
- Invalidate on logout and password/MFA reset.

## Authorization

- **RBAC:** roles -> permissions; simple.
- **ABAC:** attributes (user/resource/env); flexible.
- **ReBAC:** relationships (owner/member/parent); good for collaboration graphs.

Rules:
- Deny by default.
- Check object-level authorization (BOLA/IDOR prevention).
- Centralize policy; log decisions for sensitive actions.
- Separate user, admin, and service permissions.

## Multi-tenant

- Tenant from trusted token/session claim or server-side binding.
- Every query/action scoped by tenant.
- No tenant ID from client as authorization source.

## CSRF

- Required for cookie-auth state-changing requests.
- Use synchronizer token or double-submit with strict origin checks as defense-in-depth.
- SameSite is helpful, not a complete substitute.
