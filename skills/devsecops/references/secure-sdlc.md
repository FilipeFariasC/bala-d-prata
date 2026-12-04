# Secure SDLC

## Phase checklist

### Requirements
- Data classification, compliance scope, retention/deletion needs.
- Security requirements: authn/authz, audit, encryption, availability.
- Abuse cases and misuse cases.

### Design
- Threat model and trust boundaries.
- Identity model, secret handling, logging, error handling.
- Dependency and third-party risk.
- Rollback, migration, and failure mode design.

### Implementation
- Follow `core-design-values` and `engineering-practices`.
- Least privilege code paths; validate inputs; encode outputs.
- No secrets in code/tests; parameterized queries; safe defaults.
- Dependency pinning and review.

### Verification
- Unit/integration tests for security-relevant behavior.
- SAST, SCA, secret scanning on every MR/push.
- DAST for exposed web apps in staging/schedule.
- IaC/container scanning for infra changes.
- Manual review for high-risk auth/crypto/access-control changes.

### Release
- Immutable build artifact; SBOM; signature/provenance.
- Protected environment approvals; change record.
- Deployment rollback plan and health checks.

### Operate
- Monitoring, alerting, SLOs, audit logs.
- Patch/vulnerability management.
- Incident response runbooks and postmortems.
- Periodic access review and risk review.
