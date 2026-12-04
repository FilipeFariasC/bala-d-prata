# Triage

## Confirm and scope

- What is failing? user symptom, error rate, latency, availability, data correctness.
- When did it start? first alert, first bad deploy, first customer report.
- Who/what is impacted? users, regions, tenants, services, dependencies.
- Is it ongoing, intermittent, or recovered?

## Severity

Assess by impact, not only technical symptom:

| Dimension | Questions |
|---|---|
| User impact | how many users/tenants, key workflows blocked? |
| Data/security | data loss, corruption, exposure, integrity risk? |
| SLO/error budget | SLO breach, burn rate, compliance impact? |
| Blast radius | single pod/service/region or systemic? |
| Time sensitivity | worsening, deadline, regulatory/reporting? |

Define severity levels per org; be consistent.

## Roles

- **Incident commander:** coordinates, decisions, cadence.
- **Ops/technical lead:** investigation and mitigation.
- **Communications:** stakeholder updates.
- **Scribe:** timeline, actions, evidence.

Small teams may combine roles, but timeline and communication must still happen.

## Communication

- Open incident channel/doc.
- Post initial update: impact, start time, current status, next update time.
- Update on cadence or meaningful change.
- Record decisions, assumptions, and authorized actions.

## Stabilization

- Prefer reversible, low-risk mitigations.
- Consider rollback, traffic shift, feature flag disable, rate limit, scale (authorized), dependency isolation.
- Avoid risky changes without evidence/approval.
- Declare incident resolved only after verification and observation window.