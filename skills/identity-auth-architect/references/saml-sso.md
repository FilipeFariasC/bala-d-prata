# SAML 2.0 SSO

## Roles

- Identity Provider (IdP): authenticates user, issues assertion.
- Service Provider (SP): consumes assertion, creates local session.

## SP-initiated (preferred)

1. User visits SP.
2. SP sends AuthnRequest to IdP.
3. User authenticates at IdP.
4. IdP posts signed SAMLResponse/assertion to SP ACS.
5. SP validates response and starts session.

## Validation checklist

- [ ] Verify XML signature with trusted IdP cert.
- [ ] Validate `Issuer`.
- [ ] Validate `Audience`/Recipient/`Destination`.
- [ ] Validate `InResponseTo` (SP-initiated).
- [ ] Validate `NotBefore`/`NotOnOrAfter` (clock skew small).
- [ ] Reject replayed assertion IDs.
- [ ] Require expected binding and ACS URL.

## Security

- Sign responses/assertions; encrypt assertions for sensitive attributes.
- Avoid accepting unsigned assertions.
- Protect against XML signature wrapping; use hardened SAML libraries.
- IdP-initiated SSO: add CSRF/replay defenses and clear user intent.
- Rotate metadata/certs with overlap.

## Mapping

- Map NameID/subject to stable internal user ID.
- Map groups/roles explicitly; default deny.
- Use SCIM for lifecycle when available.
