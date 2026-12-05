# Identity/Auth Audit Checklist

## Report template

```markdown
## Scope
- Apps/APIs/IdP reviewed:
- Protocols/flows:

## Findings
- [severity] file/config — issue — impact — recommendation

## Gaps
- ...
```

## Checklist

- [ ] Principals/tenants/roles modeled; least privilege.
- [ ] Auth Code + PKCE used; no implicit/password grant.
- [ ] Redirect URIs exact; `state` and `nonce` validated.
- [ ] JWT validation complete (sig, alg allowlist, iss, aud, exp, nbf, kid).
- [ ] Access tokens short-lived; refresh rotation/revocation.
- [ ] Tokens not in URL/localStorage; cookies secure.
- [ ] CSRF protection for cookie sessions.
- [ ] WebAuthn challenge/origin/RP ID verified; recovery safe.
- [ ] SAML signatures/audience/recipient/InResponseTo/replay validated.
- [ ] IdP keys rotated; JWKS monitored.
- [ ] Admin/support access audited and time-bound.
- [ ] Deprovisioning revokes sessions/tokens.
- [ ] Logs have no secrets/PII.
- [ ] Negative tests cover authn/authz/token failures.
