# Backend Web Security

## Auth and sessions

- Secure password hashing: bcrypt/argon2; never MD5/SHA for passwords.
- Short-lived sessions/tokens; rotation on privilege change; invalidate on logout.
- MFA for sensitive/admin flows where applicable.
- Rate limit login, password reset, OTP, and expensive endpoints.

## CSRF

- For cookie-based browser sessions, require CSRF tokens on state-changing requests.
- Set cookies `Secure`, `HttpOnly`, `SameSite=Lax` or `Strict` as appropriate.
- Validate Origin/Referer as defense in depth.
- APIs using `Authorization: Bearer` tokens (not cookies) usually do not need CSRF tokens, but must not accept cookie auth accidentally.

## CORS

- Explicit origin allowlist; never `*` with credentials.
- Allow only required methods/headers; short max age as appropriate.

## Headers

- `Content-Security-Policy` (tailored; avoid unsafe-inline where possible).
- `Strict-Transport-Security` on HTTPS deployments.
- `X-Content-Type-Options: nosniff`.
- `Referrer-Policy` least revealing practical value.
- `Permissions-Policy` disable unused browser features.
- `frame-ancestors`/XFO for clickjacking defense.

## Output and errors

- Escape output by default in templates; sanitize rich HTML narrowly.
- No stack traces/secrets/internal details in responses.
- Log security events with correlation IDs; no secrets/PII.

## Supply chain

- Pin dependencies/lockfiles; audit vulnerabilities; scan in CI.
- Route deep policy to `devsecops` and `ci-cd-security`.
