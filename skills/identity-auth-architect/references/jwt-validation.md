# JWT Validation

## Token types

- JWS: signed token (common).
- JWE: encrypted token.
- JWK/JWKS: keys/key sets.

## Mandatory validation

```text
1. Extract header/payload/signature safely.
2. Allowlist expected alg (e.g. RS256/ES256/EdDSA).
3. Resolve key by kid from trusted JWKS/keystore.
4. Verify signature.
5. Validate iss, aud, exp, nbf, iat (small skew).
6. Validate token-specific claims: nonce, azp, scope/roles, typ.
7. Authorize action based on validated claims.
```

## Pitfalls

- `alg=none` acceptance.
- Algorithm confusion (RS/HS mix-up).
- Trusting payload without signature verification.
- Missing `aud`/`iss` validation.
- Accepting any token from same issuer but wrong audience.
- Confusing ID token and access token.
- Ignoring key rotation / stale JWKS cache.
- Putting secrets/PII in JWT.

## Opaque vs JWT access tokens

| JWT | Opaque |
|---|---|
| stateless verification | introspection/lookup required |
| harder revocation | easier revocation |
| claim leakage risk | no payload to clients by default |
| good for distributed APIs | good for central control |

Choose by revocation, latency, and data-minimization needs.
