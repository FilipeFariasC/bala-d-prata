# Inventory and Classification

## Data subjects

Identify whose data is processed: end users, customers, employees,
contractors, children, patients, and bystanders captured incidentally
(webhooks, logs of third parties). Each subject class may have different
safeguards and rights.

## Classification

| Class | Examples | Handling baseline |
|---|---|---|
| Personal | name, email, phone, address, IP, device/ad IDs | Registered purpose, owner, TTL; minimized |
| Special-category/sensitive | health, biometric, genetic, precise location, racial/ethnic origin, political opinion, religion, sex life/orientation, union membership | Explicit basis or consent, strictest isolation, DPIA flag |
| Financial | card/bank data, transactions, credit scores | PCI scope where applicable; minimal storage; tokenization preferred |
| Children's | any data from minors | Age gates, parental controls, stricter defaults |
| Credentials | passwords, tokens, keys, MFA secrets | Secret-grade storage; never in logs; `security` owns mechanics |
| Pseudonymous | hashed IDs, tokens with held key | Treat as personal data; key separation |
| Anonymous | aggregates meeting documented irreversibility criteria | Usable freely; the claim itself needs risk assessment |

## Flow mapping

For each personal-data category record:

- Collection point and format; the consent/basis captured there.
- Storage systems, regions, replicas, caches, search indexes, queues.
- Processing purposes and retention per purpose.
- Sharing: processors, recipients, transfers, APIs, exports.
- Deletion path: what deletes it, when, verified how.

## Inventory obligations

- Maintain a ROPA (record of processing activities) or equivalent living
  inventory: purposes, categories, recipients, transfers, retention,
  security measures.
- Register every new personal-data field/column/event/telemetry key at
  design time: class, purpose, owner, TTL. Unregistered fields found in
  review are findings.
- Review the inventory when architecture, vendors, or purposes change, and
  at a defined cadence.

## Accuracy and integrity

- Provide correction/update flows for data users can see or that drives
  decisions about them.
- Validate critical data at entry; stale or wrong data that affects people
  is both a quality and a fairness problem.

## Output

The inventory is the primary artifact for privacy review: without it,
retention, DSRs, and processor obligations cannot be verified. Keep it
versioned and linked from the architecture documentation.
