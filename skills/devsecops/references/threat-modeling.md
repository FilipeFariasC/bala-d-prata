# Threat Modeling

## When to model

- New feature, service, API, data flow, or integration.
- Changes to authentication, authorization, secrets, network exposure, or data storage.
- New dependency, vendor, or infrastructure component.
- Incident, near-miss, or repeated vulnerability class.

## Workflow

1. **Scope.** System boundary, assets, users, operators, attackers, assumptions.
2. **Diagram.** Data flow diagram or architecture sketch: processes, data stores,
   external entities, trust boundaries, protocols.
3. **Enumerate threats.** Apply STRIDE per element/flow.
4. **Prioritize.** Likelihood x impact; consider exploitability, exposure, and
   blast radius.
5. **Mitigate.** Control, owner, deadline, verification method.
6. **Record residual risk.** Accepted risks need owner, expiry, and review.

## STRIDE checklist

| Threat | Question | Typical controls |
|---|---|---|
| Spoofing | Can an actor impersonate user/service? | MFA, mTLS, short-lived certs, signed tokens, audience/issuer checks |
| Tampering | Can data/code/config be modified? | Signing, checksums, immutable artifacts, RBAC, integrity monitoring |
| Repudiation | Can actions be denied? | Audit logs, immutable logs, request IDs, signed events |
| Information disclosure | Can secrets/data leak? | Encryption, least privilege, secret manager, redaction, access logs |
| Denial of service | Can availability be degraded? | Rate limits, quotas, autoscaling, timeouts, backpressure, WAF |
| Elevation of privilege | Can low privilege gain high privilege? | Least privilege, RBAC, admission policy, input validation, no privileged containers |

## Output

Record:
- diagram/link, scope, date, participants;
- threats, mitigations, owners, status;
- residual risks and acceptance;
- verification evidence (tests, scans, policy checks);
- review trigger (next release, architecture change, quarterly).
