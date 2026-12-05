# Security Testing

## Threat model

- Token theft/replay.
- Redirect URI manipulation/open redirect.
- CSRF/session fixation.
- JWT confusion (`alg`, audience, issuer, token type).
- SAML signature wrapping/replay.
- Account takeover/recovery abuse.
- Privilege escalation/IDOR/tenant hopping.

## Test matrix

### OAuth/OIDC
- Valid login/code exchange.
- Missing/invalid `state`.
- Missing/invalid `nonce`.
- PKCE missing/wrong verifier.
- Redirect URI mismatch.
- Invalid/expired code.
- Refresh token rotation/reuse detection.

### JWT
- Invalid signature.
- Wrong `iss`/`aud`.
- Expired/nbf future.
- Wrong `alg`/`none`.
- Wrong `kid`/key rotation.

### Sessions
- Cookie flags set.
- Session rotated on login.
- Logout invalidates session.
- CSRF required on state-changing requests.

### WebAuthn
- Wrong challenge/origin/RP ID rejected.
- Replayed assertion rejected.
- User verification policy enforced.

### SAML
- Missing/invalid signature rejected.
- Wrong audience/recipient/InResponseTo rejected.
- Replay rejected.

## Local-first

- Use Keycloak dev realm or mock OIDC provider for local tests.
- Use deterministic fixtures; no real customer IdP data.
- Emulators (e.g., Cognito local) are for wiring, not security proof.
