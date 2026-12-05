# Passkeys / WebAuthn

## Concepts

- Relying Party (RP): your app.
- Authenticator: device/security key/platform authenticator.
- Credential: public/private key pair; private key never leaves authenticator.

## Registration

1. Server creates challenge and registration options (RP ID, user handle, algorithms).
2. Browser calls `navigator.credentials.create()`.
3. Authenticator creates credential.
4. Server verifies attestation (if required), challenge, origin, RP ID, credential ID, public key.

## Authentication

1. Server creates challenge and request options.
2. Browser calls `navigator.credentials.get()`.
3. Authenticator signs challenge.
4. Server verifies signature, challenge, origin, RP ID, user handle, sign count policy.

## Good practices

- Use unpredictable, single-use challenges with expiry.
- Bind to correct RP ID/origin.
- Store credential public key, credential ID, sign count, transports, backup flags.
- Support multiple passkeys per account.
- Offer passkeys as primary or MFA; allow security keys for high-risk.
- Use conditional UI for low-friction sign-in.

## Recovery

- Register at least two authenticators/passkeys where possible.
- Provide recovery codes or verified fallback with strong controls.
- Admin recovery requires identity verification and audit.

## Testing

- Valid registration/login.
- Wrong origin/RP ID/challenge rejected.
- Replayed challenge rejected.
- Credential removed/disabled rejected.
- User verification required when policy requires.
