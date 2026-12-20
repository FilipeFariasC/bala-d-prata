# Minimization and Consent

## Purpose limitation

- State the purpose before the field exists. "Improving the product" is not
  a purpose; specify what, for whom, and which decision uses it.
- No incompatible reuse: new purpose needs a new basis/consent and an
  inventory update.
- Derivatives (profiles, embeddings, scores, aggregates) inherit the
  purpose of their inputs; document the chain.

## Data minimization

- Collect the minimum necessary; avoid "just in case" fields, verbose
  telemetry, and broad permissions.
- Prefer: not collecting > aggregating > pseudonymizing > encrypting >
  raw storage.
- Default to the most privacy-protective option; invasive options are
  opt-in with clear value exchange.
- Trim at the edge: forms, SDK configs, event payloads, and API responses
  declare exactly which personal fields they carry.

## Lawful basis

Identify and record the basis before collection (as applicable by
jurisdiction): consent, contract, legal obligation, vital interests, public
task, legitimate interests. Legitimate interests requires a balancing test
documented with the inventory.

## Consent quality

When consent is the basis:

- **Freely given:** no service denial for non-essential consent; no
  conditional bundling.
- **Specific and informed:** per purpose, plain language, named
  recipients, retention stated.
- **Unambiguous:** no pre-ticked boxes, no dark patterns, no burying
  options; equal-weight accept/reject.
- **Withdrawable:** as easy as granting; withdrawal propagates to
  processors and stops collection promptly.
- **Recorded:** who, when, what version of the notice, via what UI.

## Transparency and notices

- Notices state: what is collected, why, legal basis, recipients,
  international transfers, retention, and rights.
- Material changes are versioned and communicated; consent captured under
  an old notice is re-evaluated.
- In-product signals (badges, just-in-time notices) accompany sensitive
  collection points.

## Children's data

- Age-appropriate design: default strictest privacy, no behavioral
  advertising/profiling to children, parental controls where required.
- Age assurance proportionate; flag for legal review.

## Review anchors

- [ ] Every field maps to a registered purpose and basis.
- [ ] Defaults are the most privacy-protective option.
- [ ] Consent (if used) meets the quality bar and is recorded.
- [ ] Notices current, versioned, and reachable from collection points.
