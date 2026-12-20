---
name: privacy
description: "Senior privacy engineering and data protection: data classification and inventory, minimization, TTL retention and automated erasure, consent and transparency, data-subject rights, de-identification (anonymization, pseudonymization, masking), data isolation and residency, PII redaction in logs/traces/errors, vendor and AI/LLM data boundaries, and sanitized non-production data. Use when designing or reviewing data flows that touch personal or sensitive data; hand encryption mechanics and app/network hardening to security, authentication/authorization to identity-auth-architect, and legal conclusions to counsel."
---

# Privacy Engineering

Senior guidance for designing and reviewing data flows so personal and
sensitive data is strictly necessary, classified, isolated, and deleted on
schedule. This skill complements repository rules; it does not replace them.
Apply `core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

The authoritative boundary contract is `config/skill-boundaries.json`.

## Scope and boundaries

- **Owns:** data inventory and classification, minimization, consent and
  transparency, retention/erasure, data-subject rights, de-identification,
  isolation/residency, PII redaction in observability, vendor and AI/LLM
  data boundaries, non-production data requirements.
- **Delegates:** `security` for encryption mechanics and application/network
  hardening; `identity-auth-architect` for authentication, authorization,
  and access flows; `dba` for database mechanics; `multitenant` for tenant
  architecture; `testing` for test strategy.
- **Does not own:** legal conclusions; lawful basis, DPIA sign-off, transfer
  mechanisms, and regulatory interpretation require qualified counsel.

## Operating contract

1. **Strictly necessary.** Every personal-data field has a purpose, owner,
   and lawful basis; "just in case" collection is rejected.
2. **Classify before storing.** Personal, special-category, financial,
   children's, credentials: each class has handling rules, not vibes.
3. **Store and transmit less.** Prefer aggregates, tokens, and references
   over raw personal data; drop fields nobody reads.
4. **Everything expires.** Data without a TTL is a defect; deletion is
   automated and tested, including backups, caches, and processors.
5. **Consent is real or absent.** Freely given, specific, informed,
   unambiguous, withdrawable; no dark patterns; non-essential tracking is
   off by default.
6. **Redact at the edge.** Logs, traces, errors, analytics, crash reports,
   and third-party sinks never receive raw PII.
7. **Isolate by design.** Tenant, environment, and residency boundaries are
   enforced in data stores and queries, not only in code review.
8. **De-identify deliberately.** Anonymization and pseudonymization are
   chosen per purpose, with re-identification risk assessed.
9. **Verify privacy controls.** Consent gating, DSR flows, retention
   deletion, redaction, and isolation have automated tests.
10. **Escalate high risk.** High-risk processing needs privacy review/DPIA
    and recorded residual risk; this skill flags, counsel decides.

## Inventory and classification

- Identify data subjects: users, customers, employees, children, patients.
- Classify data: personal, special-category/sensitive, pseudonymous,
  anonymous. Special-category/high-risk examples: health, biometric,
  genetic, children's, financial, precise location, racial/ethnic origin,
  political opinions, religious beliefs, sex life/orientation, union
  membership, government IDs, credentials.
- Map flows: collection, storage, use, sharing, transfer, retention,
  deletion. Record owners, systems, processors, purposes, and retention in
  a ROPA or equivalent inventory.
- Every new field/column/event touching personal data is registered with
  class, purpose, owner, and TTL at design time.

Details: `references/inventory-and-classification.md`.

## Minimization and consent

- Collect the minimum necessary for an explicit, legitimate purpose;
  defaults are the most privacy-protective option; invasive options opt-in.
- No incompatible reuse without a new basis; no bundling consent;
  no pre-ticked boxes; withdrawal as easy as granting.
- Lawful basis is identified before collection and recorded (consent,
  contract, legal obligation, vital interests, public task, legitimate
  interests as applicable by jurisdiction).
- Notices state what is collected, why, recipients, retention, and rights
  in plain language.

Details: `references/minimization-and-consent.md`.

## Retention and deletion

- Every data category has a retention period and rationale; automate
  TTL/expiry deletion and anonymization jobs; test them on schedule.
- Cover backups, caches, logs, analytics, exports, queues, and processor
  copies; document limitations (e.g., backup expiry) explicitly.
- Processor deletion/return obligations are contractual; verify them, don't
  assume.
- Deletion propagates: primary store, replicas, search indexes, ML
  training sets, third parties.

Details: `references/retention-and-deletion.md`.

## Data-subject rights

- Design and test flows for: access/export (portability), rectification,
  erasure, restriction, objection, consent withdrawal, and automated
  decision-making safeguards where applicable.
- Verify identity/authorization before fulfilling; never expose another
  user's data while servicing a request.
- Track deadlines, owners, and evidence; propagate corrections/erasures to
  processors and backups where feasible.

Details: `references/data-subject-rights.md`.

## De-identification

- Choose per purpose: masking (display), pseudonymization (linkable with
  held key), tokenization (vaulted reference), anonymization (irreversible,
  risk-assessed), aggregation (statistics).
- "Anonymized" claims require re-identification risk assessment
  (uniqueness, joinability, auxiliary data); quasi-identifiers are treated
  as personal data until proven otherwise.
- Pseudonymization keys are secrets: held separately, access-controlled,
  rotated; never co-located with pseudonyms.
- Synthetic data for development/testing is generated from schemas, not
  sampled from production.

Details: `references/de-identification.md`.

## Isolation and residency

- Tenant isolation in queries and storage, not only in application code;
  cross-tenant access requires explicit, audited authorization.
- Environment isolation: production personal data never flows to
  non-production systems, tools, or AI providers.
- Residency: record where data is stored, replicated, backed up, served,
  and processed; confirm legal/contractual constraints before region
  selection; document transfer mechanisms for cross-border flows.

Details: `references/isolation-and-residency.md`.

## Observability redaction

- No PII/secrets in logs, traces, metrics, errors, analytics, crash
  reports, session replays, or URLs. Redact at emission, not at read.
- Prefer identifiers/pseudonyms in telemetry; correlate via IDs held in the
  system, not raw attributes.
- Error payloads and breadcrumbs are schema-controlled; free-form user
  input is truncated, redacted, or dropped.
- Sampling/retention of telemetry follows the same TTL rules as data.

Details: `references/observability-redaction.md`.

## Vendors and AI boundaries

- Inventory processors: purpose, data categories, location, role, DPA,
  security controls, breach notification, deletion/audit rights; minimize
  what is shared (pseudonymize/tokenize first).
- AI/LLM: no raw personal data in prompts, fine-tuning sets, evaluation
  sets, or agent memory without a documented basis; redact/transform
  before third-party model calls; record provider retention/training
  policies, opt-outs, and zero-retention agreements.
- Training/eval opt-outs and retention windows are configuration, verified
  per provider; assume logs are retained unless proven otherwise.
- Third-party SDKs/tags/pixels are processors: consent-gate them, minimize
  identifiers, honor opt-outs across sessions/devices.

Details: `references/vendors-and-ai.md`.

## Non-production data

- Sanitized or synthetic datasets only: generated from schema and
  constraints, not sampled, copied, or "anonymized on the fly" from
  production.
- Production data never enters dev/test/staging, screenshots, ticket
  systems, chats, or local machines.
- Refresh jobs that clone production are prohibited unless every personal
  field is transformed by a reviewed, tested process.

## Verification and tests

- Automated tests for: consent gating, DSR flows, retention/deletion
  (including caches/backups), redaction in logs/errors, tenant isolation,
  third-party payloads, and opt-out propagation.
- Fixtures use synthetic/anonymized data; no production PII in test
  repositories.
- Observability samples reviewed for redaction; processors' deletion
  verified at least on vendor changes.

## Boundary contract

- Registry: `config/skill-boundaries.json` (validated by
  `scripts/check-skill-boundaries.sh`).
- Encryption mechanics, network/app hardening → `security`.
- Authentication/authorization/access flows → `identity-auth-architect`.
- Database mechanics → `dba`; tenant architecture → `multitenant`.
- Legal conclusions → qualified counsel (this skill flags, never decides).

## Anti-patterns

- "We'll delete it later": no TTL, no automated deletion, backups ignored.
- Raw PII in logs/errors/analytics/URLs "temporarily".
- Production data copied into staging to "fix a bug faster".
- Consent requested via pre-ticked boxes, bundles, or burying withdrawal.
- Email or name as the stable identifier; sensitive attributes in tokens
  or URLs.
- Claiming anonymization for pseudonymized or joinable datasets.
- Sending raw customer data to LLM/third-party APIs without redaction or
  retention controls.
- Consent-gated tracking that fires before consent resolution.
- Indefinite telemetry retention; processors with no deletion rights.

## Review checklist

- [ ] New personal-data fields registered: class, purpose, owner, TTL.
- [ ] Purpose limitation respected; no incompatible reuse.
- [ ] Defaults privacy-protective; invasive options opt-in.
- [ ] Consent flows valid and withdrawable; tracking consent-gated.
- [ ] Retention TTLs set; automated deletion implemented and tested,
      including backups/caches/processors.
- [ ] DSR flows supported, authorized, and deadline-tracked.
- [ ] De-identity chosen per purpose; re-identification risk assessed.
- [ ] Tenant/environment/residency isolation enforced and tested.
- [ ] No raw PII in logs/traces/errors/analytics/third-party sinks.
- [ ] Vendors/AI providers assessed; redaction and opt-outs in place.
- [ ] Non-production data sanitized/synthetic.
- [ ] High-risk processing flagged for privacy review/DPIA.

## References

- `references/inventory-and-classification.md` - subjects, classes, flows, ROPA.
- `references/minimization-and-consent.md` - purpose limitation, consent, notices.
- `references/retention-and-deletion.md` - TTLs, automated erasure, backups, processors.
- `references/data-subject-rights.md` - rights flows and operations.
- `references/de-identification.md` - masking, pseudonymization, anonymization risk.
- `references/isolation-and-residency.md` - tenant/environment/residency controls.
- `references/observability-redaction.md` - logs, traces, errors, analytics.
- `references/vendors-and-ai.md` - processors, transfers, LLM boundaries.
- `references/review-checklist.md` - full review checklist and evidence.
- `scripts/detect-privacy-stack.sh` - read-only privacy signal inventory.
