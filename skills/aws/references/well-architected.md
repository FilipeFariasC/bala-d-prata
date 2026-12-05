# AWS Well-Architected

The AWS Well-Architected Framework is a structured set of questions and
practices for evaluating a workload. It is a review aid, not a certification and
not a substitute for account-level audit, threat modeling, or load testing.

## The six pillars

| Pillar | Goal | Core design principles |
|---|---|---|
| Operational excellence | run, monitor, and improve | organize by workload; prepare; operate; evolve |
| Security | protect data, systems, identities | strong identity; traceability; defense in depth; automate; protect data; keep people away from data; prepare for events |
| Reliability | recover from failure | automate recovery; test recovery; scale horizontally; stop guessing capacity; manage change |
| Performance efficiency | use resources efficiently | democratize technology; go global in minutes; use serverless; experiment often; mechanical sympathy |
| Cost optimization | deliver value at lowest price | implement cloud financial management; expenditure awareness; measure efficiency; stop undifferentiated heavy lifting; analyze and attribute |
| Sustainability | minimize environmental impact | understand impact; establish targets; maximize utilization; anticipate and adopt efficient offerings; use managed services; reduce downstream impact |

## Review method

1. **Scope the workload.** Business outcome, owner, environment, boundaries,
   dependencies, data classification, and change horizon.
2. **Collect evidence.** Design docs, diagrams, IaC, IAM policies, network
   configs, SLOs, incident history, cost reports, and backup/restore records.
3. **Answer pillar questions with evidence.** "Configured" is not "verified";
   distinguish design intent, implementation, and tested behavior.
4. **Rate risk.** Use likelihood and impact, not vendor checkboxes.
5. **Agree improvements.** Each item needs a priority, owner, due date, and
   verification method.
6. **Re-review.** After material architecture, scale, or org change.

## Risk rating

| Rating | Meaning | Action |
|---|---|---|
| critical | likely data loss, broad compromise, or prolonged outage | stop/contain; executive owner |
| high | material security, availability, or cost exposure | fix before next release or in a dated wave |
| medium | bounded or conditional impact | schedule with owner |
| low | hygiene or optimization | backlog |
| info | observation or question | no action unless context changes |

## Lenses and scope

Use the Well-Architected Tool and lenses when they match the workload:
serverless, containers, SaaS, data analytics, migration, financial services,
healthcare, games, IoT, HPC, streaming media, SAP, hybrid networking, and
generative AI. A lens adds questions; it does not replace architecture judgment.
For AWS account/landing-zone reviews, combine with Organizations, Control Tower,
IAM, and network evidence.

## Common AWS findings

- Identity: long-lived access keys, wildcard policies, missing MFA, root use,
  cross-account trust without conditions.
- Network: public databases/admin ports, single NAT, overlapping CIDRs, missing
  private endpoints, unrestricted egress.
- Data: unencrypted volumes/buckets, no versioning/backups, untested restore,
  unbounded retention, PII outside the catalog.
- Reliability: single-AZ production, no health checks, retry storms, no DLQ,
  synchronous chains, quotas unmonitored.
- Operations: console drift, no runbooks, alarms without owners, deploy without
  rollback, logs collected but never queried.
- Cost: idle resources, over-provisioning, cross-AZ chatter, NAT for AWS
  traffic, untagged spend, commitments without usage data.
- Sustainability: low utilization, excessive retention, oversized instances,
  unnecessary duplication across regions.

## Review questions

- What is the workload's business criticality and RTO/RPO?
- Which accounts, OUs, regions, and trust boundaries does it touch?
- Who can deploy, read data, change IAM, and access production?
- What is the expected and observed scaling shape (steady, spiky, batch)?
- Which dependencies are synchronous, and what happens when each is slow/down?
- What is backed up, how often, where, and when was restore last tested?
- Which alarms page a human, and what runbook do they follow?
- Which cost drivers are measured per tenant/environment/feature?
- Which controls are preventive, detective, and reactive?

## Output template

```markdown
## Workload and scope
## Evidence reviewed
## Pillar findings
- [severity] pillar — evidence — impact — recommendation — owner
## Risks accepted (owner, rationale, expiry)
## Improvement plan (priority, owner, due date, verification)
## Not verified / limitations
```

## Anti-patterns

- Treating a checklist score as a security certification.
- Reviewing diagrams without IAM, logs, backups, or cost evidence.
- Listing findings without owners or dates.
- Rating every issue "high" until the report is ignored.
- Ignoring operational and sustainability questions because the design "looks"
  resilient.
- Reusing a review after the workload's data class or scale changed.

## Checklist

- [ ] Workload scope, owner, criticality, RTO/RPO documented.
- [ ] All six pillars assessed with evidence.
- [ ] Identity, network, data, logging, and backup controls verified.
- [ ] Failure modes and recovery tested or explicitly untested.
- [ ] Cost drivers and sustainability considered.
- [ ] Risks rated and accepted with owner/expiry.
- [ ] Improvement plan tracked to closure.
