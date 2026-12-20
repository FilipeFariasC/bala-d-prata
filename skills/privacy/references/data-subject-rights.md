# Data-Subject Rights

Design and test flows for the rights applicable to your subjects and
jurisdictions. Coordinate enforcement mechanics with `identity-auth-architect`
(identity verification) and `dba` (data locations).

## Rights catalog

| Right | Engineering surface |
|---|---|
| Access/export | Self-service export; complete inventory scan; portable format |
| Portability | Structured, machine-readable export of data the subject provided |
| Rectification | Correction flows propagating to replicas/caches/processors |
| Erasure | Deletion pipeline per retention-and-deletion, plus processor fan-out |
| Restriction | Processing flag honored by batch and real-time paths |
| Objection | Opt-out honored for the specific processing purpose |
| Consent withdrawal | Stops collection; processes per policy; recorded |
| Automated decisions | Human review path; explanation; contest flow |

## Operations

- **Verify identity before fulfilling.** Strong-enough verification for the
  data's sensitivity; never expose other users' data in the flow.
- **Deadlines and owners:** track request intake, fulfillment, and evidence
  with per-request status; measure against statutory/contractual clocks.
- **Fan-out:** corrections/erasures propagate to processors, backups, and
  caches; unfulfillable copies are documented with expiry.
- **Minimize exposure during fulfillment:** exports are authorized, scoped,
  encrypted in transit, delivered via expiring links, and audited.

## Testing

- Automated tests: access/export completeness against the inventory,
  rectification propagation, erasure including caches/processors,
  restriction and objection honored by both online and batch paths,
  withdrawal stopping collection.
- Negative tests: no cross-subject leakage, no fulfillment for
  unverified/foreign subjects, no residual data in sampled stores after
  erasure.

## Evidence

Per request: identity verification record, scope fulfilled, systems
touched, processor confirmations, timestamps, exceptions. This is the
artifact an auditor or regulator will ask for.
