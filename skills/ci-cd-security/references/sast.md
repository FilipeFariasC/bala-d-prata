# SAST

## Purpose

Static analysis catches code-level vulnerabilities before merge: injection,
insecure crypto, auth flaws, unsafe deserialization, path traversal, etc.

## Tools (examples)

- **Semgrep:** fast, custom rules, good for PR feedback.
- **CodeQL:** deep semantic analysis; good for supported languages.
- **GitLab SAST:** integrated templates/analyzers.
- **SonarQube:** quality + security rules; track hotspots.

## GitLab CI example

```yaml
include:
  - template: Security/SAST.gitlab-ci.yml

sast:
  stage: scan
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
    - if: '$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
```

For custom Semgrep:

```yaml
semgrep:
  image: semgrep/semgrep@sha256:<digest>
  stage: scan
  script:
    - semgrep scan --config auto --error --sarif -o semgrep.sarif .
  artifacts:
    reports:
      sast: semgrep.sarif
```

## Policy

- Run on MR and default branch; schedule full scan if needed.
- Block new critical/high findings; triage with owner.
- Tune false positives with reviewed suppressions, not blanket disable.
- Track baseline separately; never hide new findings in old baseline.
