# GitLab CI Hardening

## Pipeline config

```yaml
stages: [lint, test, scan, build, deploy]

default:
  image: alpine:3.20@sha256:<digest>
  interruptible: true
  timeout: 15m

variables:
  FF_SCRIPT_SECTIONS: "true"

workflow:
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
    - if: '$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS'
      when: never
    - if: '$CI_COMMIT_BRANCH'
```

## Rules

- Pin images by digest; pin includes/templates by version/tag/commit per policy.
- Protect branches/tags/environments; MR approvals; CODEOWNERS for sensitive files.
- `protected: true` and `masked: true` for sensitive variables; prefer external secrets/OIDC.
- Separate jobs by trust level; deploy jobs only on protected env/branches.
- `artifacts: expire_in` short; never include secrets.
- Use `rules` carefully; avoid exposing secrets to fork/unprotected contexts.
- `resource_group` for deploy serialization.
- Avoid `curl | sh`; pin tools; verify checksums.

## Secrets/OIDC

```yaml
deploy:
  id_tokens:
    AWS_ID_TOKEN:
      aud: https://gitlab.com
  environment:
    name: production
  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'
```

Bind cloud trust policy to project, ref, environment, and audience.
