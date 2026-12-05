# Identity Providers

## Selection criteria

- Protocols: OIDC, OAuth2, SAML, SCIM, LDAP.
- User type: workforce, B2C, B2B SaaS, machine.
- MFA/passkey support.
- Tenant model, customization, extensibility.
- Residency/compliance/SLA.
- Cost model (MAU/seat/feature).
- Operational burden (SaaS vs self-hosted).
- Migration/export path.

## Quick map

### AWS Cognito
- Strengths: AWS integration, managed user pools/identity pools, OIDC/SAML federation.
- Watch: customization/UX constraints, feature quirks, Lambda trigger complexity, local testing limitations.

### Keycloak
- Strengths: OSS, flexible, OIDC/SAML broker, realms/clients, self-hosted control.
- Watch: HA/upgrade/DB ops, tuning, plugin/version management.

### Okta
- Strengths: enterprise workforce SSO, mature admin/policies, broad integrations.
- Watch: cost, config governance, custom auth complexity.

### Auth0
- Strengths: developer experience, B2C/B2B patterns, Actions/extensibility.
- Watch: MAU cost growth, rule/action sprawl, tenant/environment separation.

### Microsoft Entra ID
- Strengths: Microsoft 365/Azure integration, Conditional Access, workforce federation.
- Watch: app registration complexity, licensing, claims mapping/guest user behavior.

## Portability

- Keep app integration standards-based (OIDC/SAML).
- Isolate provider-specific claims/rules behind an internal identity adapter.
- Keep stable internal user ID mapping.
