# Policy Gates

## Gate model

| Stage | Gate | Action |
|---|---|---|
| MR | SAST/SCA/secret/IaC lint | block merge on new critical/high |
| Build | image scan, SBOM, signing | block publish on failure |
| Staging | DAST/authenticated scan | block release candidate |
| Deploy | protected env approval, signature verify | block deploy |
| Scheduled | full rescan, dependency refresh | create tickets/SLA |

## Rules

- Prefer "block new findings" over failing on all legacy debt; track legacy with owner/expiry.
- Critical/high: block by default; exception requires approver, rationale, compensating control, expiry.
- Never `allow_failure: true` permanently for security scans.
- Security jobs run on protected runners/images; pinned tool versions.
- Gates must produce machine-readable artifacts and human-readable summary.

## Evidence

- Store scan reports, SBOM, signatures, attestations, and approval records.
- Link pipeline/run ID in change/release record.
- Audit gate bypasses as security events.
