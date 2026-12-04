# Compliance Mapping

Use compliance as evidence of control operation, not a substitute for security.
Map only frameworks relevant to the system.

## Common control areas

| Area | Examples of evidence |
|---|---|
| Access control | IAM policies, RBAC, MFA, access reviews, Teleport audit logs |
| Change management | MRs, approvals, CI logs, protected branches, release records |
| Vulnerability management | scan reports, triage, SLAs, patch records |
| Logging/monitoring | CloudTrail/audit logs, SIEM alerts, retention config |
| Encryption | KMS config, TLS settings, backup encryption, key rotation |
| Incident response | runbooks, drills, incident tickets, postmortems |
| Backup/DR | backup config, restore tests, RPO/RTO records |
| Supply chain | SBOMs, signatures, provenance, dependency policies |

## Rules

- Collect evidence automatically from CI/IaC/logging where possible.
- Keep evidence immutable/timestamped; include scope and environment.
- Do not claim compliance without control implementation and verification.
- Risk acceptance and exceptions must be documented and time-bound.
