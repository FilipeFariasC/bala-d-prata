# De-identification

Choose the technique per purpose; document the choice and the
re-identification risk assessment in the inventory.

## Techniques

| Technique | Reversible? | Use for |
|---|---|---|
| Masking | No | Display, demos, docs (e.g., `jo••@example.com`) |
| Pseudonymization | Yes, with held key | Analytics, joins, debugging with governance |
| Tokenization | Yes, via vault | Payments/shared identifiers (PCI-style flows) |
| Hashing | One-way | Join keys; still personal if input space is small |
| Aggregation | No | Statistics, dashboards, release metrics |
| Anonymization | No (claimed) | Research/open data; requires risk proof |

## Rules

- **Pseudonymization keys are secrets:** held in a separate system with
  access control, audit, and rotation; never co-located with pseudonyms.
  Coordinate with `security`.
- **Hashed identifiers are not anonymous:** small input spaces (emails,
  phones, IPs) are re-identifiable by enumeration; salt/pepper with a
  protected key or treat as personal data.
- **Quasi-identifiers:** birth date + ZIP + gender famously re-identify;
  treat combinations of quasi-identifiers as personal data until a
  documented risk assessment proves otherwise.
- **Aggregation thresholds:** suppress or merge small cells; protect
  against differencing attacks over repeated queries.
- **Anonymization claims** require assessing uniqueness, joinability with
  auxiliary datasets, and population context; keep the assessment with the
  dataset.

## Non-production data

- Development, test, staging, demos, and screenshots use synthetic or
  properly anonymized data generated from schemas and constraints.
- Never sample, copy, or "quickly anonymize on the fly" from production;
  refresh jobs cloning production must transform every personal field via
  a reviewed, tested process.
- Seed fixtures are committed synthetic data; production PII in test
  repositories is a finding.

## Verification

- Automated tests: pseudonymization determinism within a key rotation
  window, key separation, masking completeness on display paths.
- Risk review for any dataset leaving the production trust boundary.
