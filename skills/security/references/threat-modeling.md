# Threat Modeling

## When to model

- New feature, service, API, data flow, or integration.
- Changes to authentication, authorization, secrets, network exposure, or data
  storage.
- New dependency, vendor, or infrastructure component.
- Incident, near-miss, or repeated vulnerability class.

## Workflow

1. **Scope.** System boundary, assets, users, operators, attackers,
   assumptions, and compliance constraints.
2. **Diagram.** Data flow diagram or architecture sketch: processes, data
   stores, external entities, trust boundaries, protocols.
3. **Enumerate threats.** Apply STRIDE per element and flow; add abuse cases
   (what would an attacker do with this feature?).
4. **Prioritize.** Likelihood x impact; weigh exploitability, exposure, and
   blast radius over control count.
5. **Mitigate.** Control, owner, deadline, verification method. Prefer
   eliminating the threat surface over adding a gate.
6. **Record residual risk.** Accepted risks need owner, expiry, compensating
   control, and review date.

## STRIDE checklist

| Threat | Question | Typical controls |
|---|---|---|
| Spoofing | Can an actor impersonate user/service? | MFA, mTLS, short-lived certs, signed tokens, audience/issuer checks |
| Tampering | Can data/code/config be modified? | Signing, checksums, immutable artifacts, RBAC, integrity monitoring |
| Repudiation | Can actions be denied? | Audit logs, immutable logs, request IDs, signed events |
| Information disclosure | Can secrets/data leak? | Encryption, least privilege, secret manager, redaction, access logs |
| Denial of service | Can availability be degraded? | Rate limits, quotas, autoscaling, timeouts, backpressure, WAF |
| Elevation of privilege | Can low privilege gain high privilege? | Least privilege, RBAC, admission policy, input validation, no privileged containers |

## Trust boundaries

Name every boundary before designing controls: client↔edge, edge↔app,
app↔service, service↔data, tenant↔tenant, human↔automation, build↔deploy,
org↔third party. Every crossing needs authentication, authorization,
validation, and audit. Unknown boundaries are findings, not assumptions.

## Abuse cases

For each user-visible capability, answer:

- How could this be used against another user or the operator?
- What happens at scale (automation, replay, enumeration)?
- What does the feature leak via side effects, errors, timing, or logs?

## Output

Record:

- diagram/link, scope, date, participants;
- threats, mitigations, owners, status;
- residual risks and acceptance (owner, expiry);
- verification evidence (tests, scans, policy checks);
- review trigger (next release, architecture change, quarterly).

A model that produces no accepted-risk record and no review trigger is
incomplete: either it missed the real risks or the output was not kept.
