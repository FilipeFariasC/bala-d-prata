# Secret Scanning

## Purpose

Detect leaked credentials before and after commit.

## Tools (examples)

- **Gitleaks:** fast repo/pre-commit/CI scanning; custom rules.
- **TruffleHog:** verified secret detection; git/history scanning.
- **GitLab Secret Detection:** integrated template.

## Layers

1. **Pre-commit/local:** developer feedback before push.
2. **MR/push CI:** block merges on detected secrets.
3. **History scan:** periodic or incident-driven full-history scan.
4. **Runtime/image scan:** scan built images/artifacts where appropriate.

## GitLab CI example

```yaml
include:
  - template: Security/Secret-Detection.gitlab-ci.yml

gitleaks:
  image: zricethezav/gitleaks@sha256:<digest>
  stage: scan
  script:
    - gitleaks detect --source . --redact --exit-code 1
```

## Incident response

- Revoke/rotate exposed secret immediately.
- Assess where used and audit access logs.
- Remove from history only after rotation; history rewrite is not remediation.
- Add detection rule if pattern was missed.
- Never print secret values in triage tickets or logs.
