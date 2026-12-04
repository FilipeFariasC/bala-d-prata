# DAST

## Purpose

Dynamic testing finds runtime/web vulnerabilities in running applications:
auth/session issues, injection, misconfigurations, exposed endpoints.

## Tools (examples)

- **OWASP ZAP:** baseline/full/API scans; scriptable.
- **GitLab DAST:** integrated DAST analyzer.
- **Burp Suite Enterprise:** commercial, deeper workflows.

## Rules

- Scan staging/test environment, not production unless explicitly approved.
- Use authenticated scans for real coverage; scope credentials tightly.
- Rate-limit and scope targets; avoid denial-of-service.
- Seed/test data only; no production data.
- Run scheduled and before major releases; not every tiny MR unless fast baseline.

## GitLab CI example

```yaml
include:
  - template: DAST.gitlab-ci.yml

dast:
  variables:
    DAST_WEBSITE: https://staging.example.test
    DAST_FULL_SCAN_ENABLED: "false"
  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'
```

## Triage

- Confirm exploitability and environment context.
- Block critical auth/injection/exposure findings before release.
- Record false positives with evidence and review date.
