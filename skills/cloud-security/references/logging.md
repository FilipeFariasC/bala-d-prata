# Cloud Logging and Detection

## What to log

- Identity/auth: sign-ins, MFA, role assumptions, API token use.
- Control plane: IAM changes, network/firewall changes, key/KMS changes, storage policy changes.
- Data access: object access, DB audit (where appropriate), secret reads.
- Network: flow logs, WAF logs, DNS logs, load balancer logs.
- Workload: app logs, runtime/security events, CI/CD audit.

## Requirements

- Centralize to SIEM/log platform; immutable/tamper-aware retention for critical logs.
- Time sync, structured logs, correlation IDs.
- Alert on high-signal events: root use, privilege escalation, public exposure, secret access anomalies, WAF spikes.
- No secrets/PII in logs; redaction.
- Define retention, access control, and deletion policy.

## Verification

- Test alert paths; confirm logs arrive and are queryable.
- Include logging in IaC; detect drift.
- Incident response has log access/runbooks.
