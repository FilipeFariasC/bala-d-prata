# WS-Security basics

WS-Security protects SOAP messages at the message level. Use it when messages
traverse multiple hops, partners require XML Signature/Encryption, or
non-repudiation is part of the contract.

## Transport vs message security

| Layer | Protects | Limitation |
|---|---|---|
| TLS/mTLS | One network hop | Message exposed at intermediaries |
| WS-Security signature | Message integrity and origin evidence | Requires key/canonicalization discipline |
| WS-Security encryption | Message confidentiality end to end | Key management complexity |

Use both where required. TLS alone does not prove who created a message; a
message signature alone does not protect metadata outside the signed elements.

## UsernameToken

A `UsernameToken` may contain username, password text/digest, nonce, and
created timestamp. Prefer digest over plaintext, but never treat it as a
replacement for TLS.

Digest pattern:

```text
Password_Digest = Base64(SHA1(nonce + created + password))
```

Rules:

- Require a fresh nonce and timestamp; cache both within a bounded window to
  prevent replay.
- Define acceptable clock skew and reject stale tokens.
- Never log password text, digests, nonces, or full tokens.
- Prefer certificate/SAML authentication for high-value operations.
- Do not reuse account passwords across integrations; use scoped credentials.

## XML Signature

Key elements:

- `SignedInfo`: canonicalization method, signature method, references.
- `Reference`: what is signed, transforms, digest method/value.
- `SignatureValue`: signature over canonicalized `SignedInfo`.
- `KeyInfo`: hint about verification key.

Rules:

- Sign the elements that determine meaning: body operation, action, timestamp,
  and relevant headers.
- Use a defined canonicalization algorithm (often Exclusive C14N) consistently.
- Validate structure against the schema and the expected partner profile.
- Defend against signature wrapping: ensure the signed reference resolves to
  the expected element in the expected position, not a duplicate hidden
  elsewhere.
- Reject unexpected transforms (especially arbitrary XPath/XSLT).
- Verify certificate chain, validity, revocation, and key usage.
- Confirm the signing key is authorized for this operation/partner.

## XML Encryption

- Encrypt only required elements when intermediaries need routing metadata.
- Use approved algorithms and key sizes; avoid deprecated ciphers.
- Protect symmetric keys with the recipient's key or a negotiated key.
- Validate decrypted XML with the same parser hardening as plain XML.
- Never log decrypted secrets or key material.

## SAML and OAuth coexistence

- SAML 2.0 assertions may appear as WS-Security tokens. Validate issuer,
  audience, conditions, signature, and time window.
- OAuth 2.0/OIDC tokens at the HTTP layer can coexist with WS-Security. Define
  which layer authenticates the caller and which provides message evidence.
- mTLS can identify the calling system while WS-Security signs the payload.
- Avoid duplicating contradictory identity assertions across layers.

## WS-SecurityPolicy

- Publish and pin algorithm suites, token types, transport requirements, and
  header protection rules.
- Validate incoming messages against the agreed policy before business
  processing.
- Fail closed on unsupported algorithms or missing required tokens.
- Rotate certificates with overlap and document Cutover/expiry dates.

## Replay and idempotency

- Timestamp freshness and nonce caches reduce replay risk.
- Business operations still need idempotency keys where delivery may be
  retried.
- Keep replay caches bounded and shared across nodes when requests can land on
  different instances.
- Do not rely on SOAP to guarantee exactly-once processing.

## Observability and testing

- Log token type, issuer, validation result, and correlation id; never raw
  token/password/key material.
- Alert on signature failures, replay detection, expiry, and policy mismatch.
- Test: expired token, replayed nonce, wrong audience, modified signed body,
  signature wrapping, unknown algorithm, revoked certificate.
- Use partner-provided test vectors and keep them offline/synthetic.

## Checklist

- [ ] TLS/mTLS and message-level requirements explicitly assigned.
- [ ] UsernameToken digest/nonce/timestamp controls implemented where used.
- [ ] Signatures cover meaningful elements with safe canonicalization.
- [ ] Signature wrapping and unexpected transforms rejected.
- [ ] Certificates validated: chain, validity, revocation, key usage, issuer.
- [ ] Encryption algorithms and key management documented.
- [ ] Replay cache and idempotency strategy in place.
- [ ] Secrets/tokens excluded from logs and faults.
