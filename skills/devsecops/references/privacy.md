# Privacy by Design

Privacy engineering guidance for designing, reviewing, and operating systems that
process personal data. This is not legal advice; legal basis, DPIA sign-off,
transfer mechanisms, and regulatory interpretation require qualified counsel.

## Data inventory and classification

- Identify data subjects: users, customers, employees, children, patients, etc.
- Classify data: personal, special-category/sensitive, pseudonymous, anonymous.
- Special-category/high-risk examples: health, biometric, genetic, children's,
  financial, precise location, racial/ethnic origin, political opinions,
  religious/philosophical beliefs, sex life/orientation, union membership,
  government IDs, credentials.
- Map data flows: collection, storage, use, sharing, transfer, retention, deletion.
- Record owners, systems, processors, lawful basis, and retention in a ROPA or
  equivalent inventory where applicable.

## Core principles

| Principle | Practice |
|---|---|
| Lawfulness/fairness/transparency | Define lawful basis; provide clear notices; no deceptive collection |
| Purpose limitation | Collect for explicit purposes; no incompatible reuse without new basis |
| Data minimization | Collect minimum necessary; avoid "just in case" fields/telemetry |
| Accuracy | Provide correction/update flows; validate critical data |
| Storage limitation | Define retention; delete/anonymize; include backups |
| Integrity/confidentiality | Encryption, access control, audit, breach response |
| Accountability | Records, DPAs, DPIA where needed, evidence, owners |

## Lawful basis and consent

- Identify lawful basis before collection (consent, contract, legal obligation,
  vital interests, public task, legitimate interests - as applicable by jurisdiction).
- For consent: freely given, specific, informed, unambiguous, granular, easy to
  withdraw as to give; keep records of consent.
- No dark patterns, pre-ticked boxes, or bundled consent for non-essential processing.
- Special-category/children's data often requires explicit consent or specific
  legal basis/safeguards; flag for legal review.

## Data-subject rights

Design and test flows for applicable rights:

- Access/export (portability where applicable).
- Rectification/correction.
- Erasure/deletion ("right to be forgotten" where applicable).
- Restriction of processing.
- Objection and withdrawal of consent.
- Automated decision-making/profiling safeguards where applicable.

Operational requirements:

- Verify identity and authorization before fulfilling requests.
- Track request deadlines, owners, and evidence.
- Propagate deletions/corrections to processors/backups where feasible.
- Do not expose other users' data while fulfilling requests.

## Retention and deletion

- Define retention period and rationale per data category.
- Automate deletion/anonymization jobs; test them.
- Handle backups: retention window, restore procedures, deletion on restore or
  expiry; document limitations.
- Include processor deletion/return obligations in DPAs.
- Avoid indefinite retention in logs, analytics, exports, and caches.

## Processors, sharing, and transfers

- Inventory third parties, SDKs, tags, pixels, APIs, support tools, and subprocessors.
- For each: purpose, data categories, location, role (processor/controller),
  contract/DPA, security controls, breach notification, deletion/audit rights.
- International transfers: identify mechanism (adequacy, SCCs, BCRs, etc. as
  applicable), perform transfer impact assessment where required, document
  supplementary measures, respect localization constraints.
- Minimize data shared; prefer pseudonymization/tokenization where possible.

## Analytics and tracking

- Inventory cookies, local storage, SDKs, pixels, tags, session replay, fingerprinting.
- Gate non-essential tracking behind valid consent where required.
- Provide opt-out/withdrawal; honor user choices across sessions/devices as applicable.
- Minimize identifiers; avoid collecting PII in URLs, analytics events, or replay.
- Document data sent to analytics/ads providers and their role.

## Privacy in SDLC and verification

- **Design:** data flow diagram, privacy requirements, DPIA trigger assessment.
- **Implementation:** minimization, defaults, access control, encryption, redaction.
- **Tests:** consent gating, DSR flows, retention/deletion, tenant isolation,
  log/analytics redaction, third-party payloads. Use synthetic/anonymized data.
- **Release:** update notices, ROPA, DPA/processor list, config defaults.
- **Incidents:** assess personal-data breach notification obligations; preserve
  evidence; redact PII. Not legal advice.

## Review checklist

- [ ] Data inventory/classification complete; special-category/children's data identified.
- [ ] Purpose and lawful basis/consent documented.
- [ ] Collection minimized; defaults privacy-protective.
- [ ] Notice/transparency updated.
- [ ] Retention/deletion defined and tested, including backups/processors.
- [ ] DSR flows supported and authorized.
- [ ] Processors/third parties assessed; DPAs/transfer mechanisms addressed.
- [ ] Analytics/tracking consented/gated and minimized.
- [ ] No PII/secrets in logs/telemetry/errors.
- [ ] Non-production environments use synthetic/anonymized data.
- [ ] High-risk processing has privacy review/DPIA path and owner.