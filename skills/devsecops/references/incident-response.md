# Incident Response

## Preparation

- Runbooks for credential leak, vulnerable dependency, compromised container,
  exposed service, suspicious CI job, and data exposure.
- On-call/escalation contacts, severity definitions, communication channels.
- Centralized logs, audit trails, immutable backups, and tested restore.

## Response flow

1. **Detect/Triage:** confirm signal, scope, severity, affected assets.
2. **Contain:** revoke tokens/keys, isolate workloads/nodes/runners, block IOCs,
   disable compromised paths.
3. **Eradicate:** remove malicious artifact, patch vulnerability, fix root cause.
4. **Recover:** restore trusted state, rotate secrets, redeploy signed artifacts,
   monitor for recurrence.
5. **Postmortem:** timeline, root cause, impact, what worked/failed, corrective
   actions with owners and deadlines.

## Evidence

- Preserve logs, audit records, image digests, pipeline runs, IaC plans, and
  snapshots as allowed by policy.
- Record every action taken during containment/recovery.
- Never destroy evidence before capture unless active harm requires it.

## CI/CD specific

- Revoke exposed CI variables/OIDC trust anomalies immediately.
- Audit recent pipeline runs, artifacts, runner hosts, and deploys.
- Rebuild from clean source; verify signatures/SBOM before redeploy.
