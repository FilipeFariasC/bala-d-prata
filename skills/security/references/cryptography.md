# Cryptography Usage

## Rules

- Use vetted libraries and platform APIs. Never invent primitives,
  protocols, padding, or key-derivation schemes.
- State the purpose before choosing an algorithm: confidentiality,
  integrity, authentication, key exchange, password storage, or identity.

## Primitive selection

| Purpose | Preferred | Notes |
|---|---|---|
| Symmetric encryption | AES-256-GCM, ChaCha20-Poly1305 | AEAD with unique nonce per key; never ECB |
| Key exchange | X25519 (TLS 1.3), ECDHE P-256 | Forward secrecy required |
| Digital signatures | Ed25519, ECDSA P-256, RSA-PSS | RSA < 2048 forbidden |
| Hashing | SHA-256/384/512, BLAKE3 | SHA-1/MD5 only for non-security legacy with migration plan |
| MAC | HMAC-SHA-256 | Constant-time comparison |
| KDF | HKDF (keys), Argon2id/bcrypt/scrypt (passwords) | Never plain hash for passwords |
| Randomness | CSPRNG (`crypto/rand`, OS CSPRNG) | Never `Math.random`, `rand()` for security values |

## TLS

- TLS 1.2 minimum, TLS 1.3 preferred; modern AEAD suites; disable
  compression and renegotiation.
- Certificate validation always on in production code paths; `InsecureSkipVerify`
  or `verify=False` is a finding. Pin only with a documented rotation plan.
- Internal service traffic: mTLS or an equivalent authenticated transport;
  plaintext inside trust boundaries is a documented exception with
  compensating controls.

## Key lifecycle

1. **Generate:** CSPRNG, correct length, no reuse across purposes.
2. **Store:** KMS/HSM/keystore/secret manager; never in repos, images, logs,
   config files, or client bundles.
3. **Rotate:** scheduled rotation with overlap windows; re-encrypt or
   version data keys; revoke old keys after verification.
4. **Revoke:** immediate on suspicion; verify revocation propagates to
   caches and verification paths.
5. **Destroy:** documented, verified, and audited.

Design for rotation: key IDs in tokens/signatures, dual-read during
rotation, and tests that prove old and new keys work in their windows.

## Common failure modes

- Static IVs/nonces; nonce reuse in AEAD breaks confidentiality
  catastrophically.
- Password "hashing" with fast hashes (MD5/SHA family) or no salt.
- Truncated MACs compared with non-constant-time equality.
- Encryption without integrity; authenticated encryption is the default.
- Hardcoded fallback keys "for local development".
- Using the same key across environments or purposes.
- Crypto agility ignored: no migration path when a primitive weakens.

## Review checklist

- [ ] Algorithms matched to purpose; no deprecated primitives without a
      documented migration.
- [ ] Nonces/IVs unique per key; randomness from CSPRNG.
- [ ] Keys stored in KMS/HSM/keystore; lifecycle (rotate/revoke/destroy)
      documented and exercised.
- [ ] TLS configuration validated; certificate validation never disabled.
- [ ] No custom crypto; library versions pinned and audited.
